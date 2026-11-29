/**
 * Auth context cho toàn app.
 *
 * Luồng thật của Portal (đọc từ code, không suy đoán):
 *   1. POST /api/v1/auth/token  → token + user (KHÔNG có companies)
 *   2. GET  /api/v1/me          → company + companies + year
 *   3. POST /api/v1/auth/revoke → thu hồi token
 *
 * Vì bước 1 không trả context, app BẮT BUỘC gọi /me sau khi đăng nhập. Nếu bỏ
 * bước này, mọi request nghiệp vụ sẽ chạy với context rỗng → Portal tự rơi về
 * công ty '001', sai dữ liệu mà không báo lỗi.
 *
 * Token lưu trong expo-secure-store (Keychain iOS / Keystore Android). Trên web
 * dùng localStorage — xem src/api/tokenStorage.ts để biết lý do.
 */

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react';

import { fetchMe, requestToken, revokeToken } from '@/api/auth';
import { ApiRequestError } from '@/api/client';
import { setApiContext } from '@/api/context';
import { deleteItem, getItem, setItem } from '@/api/tokenStorage';
import type { AuthUser, Company } from '@/api/types';

const TOKEN_KEY = 'portal_app_token';
const COMPANY_KEY = 'portal_app_company_id';
const YEAR_KEY = 'portal_app_year';

/**
 * Tên thiết bị gửi lên Portal.
 *
 * QUAN TRỌNG: Portal áp quy tắc "1 thiết bị = 1 token" và xoá token cũ cùng
 * `device_name` (AuthController dòng 69). Vì vậy giá trị này phải ỔN ĐỊNH giữa
 * các lần đăng nhập trên cùng máy — nếu đổi mỗi lần, token cũ sẽ tích tụ.
 */
const DEVICE_NAME = 'portal-app-mobile';

interface AuthState {
  /** null = chưa đăng nhập */
  user: AuthUser | null;
  token: string | null;
  /** Công ty đang chọn — header X-Company-Id */
  companyId: string | null;
  /** Danh sách công ty user được phép — từ /me */
  companies: Company[];
  /** Năm đang chọn — header X-Year */
  year: number;
  /** true khi đang đọc secure store lần đầu */
  restoring: boolean;
  /** true khi đang gọi API đăng nhập */
  signingIn: boolean;
  /** Lỗi gần nhất, đã là tiếng Việt */
  error: string | null;
}

interface AuthContextValue extends AuthState {
  signIn: (email: string, password: string) => Promise<boolean>;
  signOut: () => Promise<void>;
  selectCompany: (company: Company) => Promise<void>;
  setYear: (year: number) => Promise<void>;
  clearError: () => void;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(null);
  const [token, setToken] = useState<string | null>(null);
  const [companyId, setCompanyId] = useState<string | null>(null);
  const [companies, setCompanies] = useState<Company[]>([]);
  const [year, setYearState] = useState<number>(new Date().getFullYear());
  const [restoring, setRestoring] = useState(true);
  const [signingIn, setSigningIn] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // Khôi phục phiên khi mở app.
  useEffect(() => {
    let cancelled = false;

    (async () => {
      try {
        const [savedToken, savedCompany, savedYear] = await Promise.all([
          getItem(TOKEN_KEY),
          getItem(COMPANY_KEY),
          getItem(YEAR_KEY),
        ]);

        if (cancelled || !savedToken) {
          return;
        }

        // Token còn hiệu lực không? /me là nguồn xác thực duy nhất, đồng thời
        // trả lại context mới nhất (công ty có thể đã đổi phía Portal).
        const me = await fetchMe(savedToken);
        if (cancelled) {
          return;
        }

        const companyList = me.data.companies;
        const restoredCompany =
          savedCompany && companyList.some((item) => item.ma_cty === savedCompany)
            ? savedCompany
            : (me.data.company?.ma_cty ?? companyList[0]?.ma_cty ?? null);

        const savedYearNumber = savedYear ? Number(savedYear) : Number.NaN;

        setToken(savedToken);
        setUser(me.data.user);
        setCompanies(companyList);
        setCompanyId(restoredCompany);
        setYearState(
          Number.isFinite(savedYearNumber) && savedYearNumber > 1900
            ? savedYearNumber
            : me.data.year,
        );
      } catch (restoreError) {
        // Token hết hạn / bị thu hồi / sai → xoá, về trạng thái chưa đăng nhập.
        if (!cancelled) {
          await Promise.allSettled([
            deleteItem(TOKEN_KEY),
            deleteItem(COMPANY_KEY),
            deleteItem(YEAR_KEY),
          ]);

          if (restoreError instanceof ApiRequestError && restoreError.status === 401) {
            setError('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
          }
        }
      } finally {
        if (!cancelled) {
          setRestoring(false);
        }
      }
    })();

    return () => {
      cancelled = true;
    };
  }, []);

  const signIn = useCallback(async (email: string, password: string): Promise<boolean> => {
    setSigningIn(true);
    setError(null);

    try {
      // Bước 1: lấy token.
      const issued = await requestToken({
        email: email.trim(),
        password,
        deviceName: DEVICE_NAME,
      });

      await setItem(TOKEN_KEY, issued.token);

      // Bước 2: lấy context. auth/token KHÔNG trả companies — bắt buộc gọi /me.
      const me = await fetchMe(issued.token);

      const companyList = me.data.companies;
      const activeCompany = me.data.company?.ma_cty ?? companyList[0]?.ma_cty ?? null;

      if (activeCompany) {
        await setItem(COMPANY_KEY, activeCompany);
      }
      await setItem(YEAR_KEY, String(me.data.year));

      setToken(issued.token);
      setUser(me.data.user);
      setCompanies(companyList);
      setCompanyId(activeCompany);
      setYearState(me.data.year);
      return true;
    } catch (signInError) {
      setError(toVietnameseMessage(signInError));
      return false;
    } finally {
      setSigningIn(false);
    }
  }, []);

  const signOut = useCallback(async () => {
    if (token) {
      // Thu hồi phía server; lỗi mạng vẫn phải xoá local.
      await revokeToken(token).catch(() => undefined);
    }

    await Promise.allSettled([
      deleteItem(TOKEN_KEY),
      deleteItem(COMPANY_KEY),
      deleteItem(YEAR_KEY),
    ]);

    setToken(null);
    setUser(null);
    setCompanies([]);
    setCompanyId(null);
    setError(null);
  }, [token]);

  const selectCompany = useCallback(
    async (company: Company) => {
      if (!companies.some((item) => item.ma_cty === company.ma_cty)) {
        return;
      }
      await setItem(COMPANY_KEY, company.ma_cty);
      setCompanyId(company.ma_cty);
    },
    [companies],
  );

  const setYear = useCallback(async (nextYear: number) => {
    if (!Number.isFinite(nextYear) || nextYear < 1900) {
      return;
    }
    await setItem(YEAR_KEY, String(nextYear));
    setYearState(nextYear);
  }, []);

  /**
   * Đồng bộ context xuống tầng API để mọi request tự có header
   * X-Company-Id / X-Year. Thiếu bước này thì Portal rơi về '001'.
   */
  useEffect(() => {
    if (companyId) {
      setApiContext({ companyId, year });
    } else {
      setApiContext(null);
    }
  }, [companyId, year]);

  const clearError = useCallback(() => setError(null), []);

  const value = useMemo<AuthContextValue>(
    () => ({
      user,
      token,
      companyId,
      companies,
      year,
      restoring,
      signingIn,
      error,
      signIn,
      signOut,
      selectCompany,
      setYear,
      clearError,
    }),
    [
      user,
      token,
      companyId,
      companies,
      year,
      restoring,
      signingIn,
      error,
      signIn,
      signOut,
      selectCompany,
      setYear,
      clearError,
    ],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthContextValue {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth phải dùng bên trong <AuthProvider>');
  }
  return context;
}

/**
 * Chuyển lỗi kỹ thuật sang câu tiếng Việt.
 *
 * Lưu ý: Portal `AuthController::token()` ném ValidationException khi sai mật
 * khẩu → Laravel trả **422**, không phải 401. Nên phải xử lý cả 422.
 */
function toVietnameseMessage(error: unknown): string {
  if (error instanceof ApiRequestError) {
    if (error.status === 401) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    }
    if (error.status === 422) {
      const fieldError = error.errors?.email?.[0];
      return fieldError ?? 'Email hoặc mật khẩu không đúng.';
    }
    if (error.status === 423) {
      return 'Tài khoản đang bị tạm khoá. Liên hệ quản trị viên.';
    }
    if (error.status === 429) {
      return 'Bạn đã thử quá nhiều lần. Vui lòng chờ một phút rồi thử lại.';
    }
    if (error.status === 404) {
      return 'Máy chủ Portal chưa mở API đăng nhập. Vui lòng báo quản trị viên.';
    }
    return error.message;
  }
  return 'Đăng nhập thất bại. Vui lòng thử lại.';
}
