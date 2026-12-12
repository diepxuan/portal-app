/**
 * Kiểu dữ liệu theo API THẬT của Portal.
 *
 * Nguồn sự thật (đã đọc code, không suy đoán):
 * - `diepxuan/laravel-catalog/src/Http/Api/V1/AuthController.php`
 * - `diepxuan/laravel-catalog/src/Http/Api/V1/MeController.php`
 * - `diepxuan/laravel-catalog/routes/api.php`
 * - `docs/api/AUTH.md`
 *
 * Nguyên tắc: field name giữ ĐÚNG tên cột Simba (`ma_cty`, `ten_cty`...).
 */

/** Một công ty user được phép truy cập. Nguồn: MeController::companies(). */
export interface Company {
  /** Mã công ty — cột `ma_cty` trong Simba */
  ma_cty: string;
  /** Tên công ty — cột `ten_cty` trong Simba */
  ten_cty: string;
}

/** User cơ bản — dùng chung cho auth/token và me. */
export interface AuthUser {
  id: number;
  name: string;
  email: string;
}

/**
 * Response của `POST /api/v1/auth/token`.
 *
 * LƯU Ý: response này KHÔNG có `companies` và KHÔNG có `year`. Muốn lấy context
 * phải gọi thêm `GET /api/v1/me`. Đọc code AuthController::token() để xác nhận.
 */
export interface TokenResponse {
  /** Sanctum Bearer token (plain text, chỉ trả 1 lần) */
  token: string;
  /** Quyền của token, hiện Portal cấp ['*'] */
  abilities: string[];
  /** ISO 8601 — token hết hạn sau 30 ngày (AuthController::TOKEN_TTL_DAYS) */
  expires_at: string;
  user: AuthUser;
}

/**
 * Response của `POST /api/v1/auth/token` khi user ĐÃ BẬT 2FA.
 *
 * Cùng endpoint nhưng HTTP **200** và KHÔNG cấp token — đây là bước xác thực
 * bổ sung, không phải lỗi. Đọc `AuthController::token()`:
 *
 * ```php
 * if (self::requiresTwoFactor($user)) {
 *     return response()->json([
 *         'two_factor_required' => true,
 *         'challenge_token'     => $challenge['token'],
 *         'expires_at'          => $challenge['expires_at'],
 *         'ttl'                 => $challenge['ttl'],
 *         'methods'             => ['totp', 'recovery_code'],
 *         'message'             => '...',
 *     ]);
 * }
 * ```
 *
 * Chỉ dựa vào `two_factor_required` để phân biệt, KHÔNG dựa vào `token` rỗng —
 * response thành công cũng có thể thiếu field nếu Portal đổi.
 */
export interface TwoFactorChallengeResponse {
  two_factor_required: true;
  /** Chuỗi 64 ký tự, sống 5 phút, dùng 1 lần */
  challenge_token: string;
  /** ISO 8601 — hết hạn sau `ttl` giây */
  expires_at: string;
  /** Số giây còn lại (TwoFactorChallenge::TTL_MINUTES * 60 = 300) */
  ttl: number;
  /** Phương thức Portal chấp nhận */
  methods: string[];
  message?: string;
}

/**
 * Response của `POST /api/v1/auth/two-factor` khi xác thực thành công.
 *
 * Giống `TokenResponse` nhưng có thêm `two_factor_confirmed` — Portal dùng
 * chung `AuthController::issueToken()` cho cả hai luồng.
 */
export interface TwoFactorVerifiedResponse extends TokenResponse {
  two_factor_confirmed: boolean;
}

/**
 * Kết quả `POST /api/v1/auth/token` — hoặc cấp token luôn, hoặc yêu cầu 2FA.
 *
 * Dùng union có discriminant `two_factor_required` để TypeScript ép xử lý
 * cả hai nhánh, không quên nhánh 2FA.
 */
export type SignInResponse = TokenResponse | TwoFactorChallengeResponse;

/** Type guard: response có phải yêu cầu 2FA không. */
export function isTwoFactorChallenge(
  response: SignInResponse,
): response is TwoFactorChallengeResponse {
  return 'two_factor_required' in response && response.two_factor_required === true;
}

/**
 * Response của `GET /api/v1/me` — nguồn của context công ty/năm.
 *
 * MeController bọc trong key `data`.
 */
export interface MeResponse {
  data: {
    user: AuthUser;
    /** Công ty hiện tại theo session Portal, null nếu user chưa bind Simba */
    company: Company | null;
    /** Toàn bộ công ty user được phép truy cập, rỗng nếu chưa bind Simba */
    companies: Company[];
    /** Năm làm việc hiện tại theo session Portal */
    year: number;
  };
}

/** Lỗi chuẩn của Portal — Laravel trả { message, errors? }. */
export interface ApiError {
  message: string;
  errors?: Record<string, string[]>;
}

/** Tham số ngữ cảnh công ty/năm — gửi qua header. */
export interface ContextHeaders {
  companyId: string;
  year: number;
}

/**
 * Menu SimbaERP — nguồn: `Queries\System\MenuQuery` của Portal.
 *
 * Shape lấy từ `MenuQuery::nodeToArray()` (dùng cho API), KHÔNG phải
 * `buildFlat()` (dùng cho web). Khác biệt: API dùng snake_case và gói link
 * web trong object `portal`.
 *
 * Kiểm chứng: `GET /api/v1/system/menu?active=1` trả 9 node gốc, 661 menu
 * tổng, 261 node có `portal` (xem `menu-stats`).
 */

/** Link mở màn hình tương ứng trên Portal web — null nếu menu chưa port. */
export interface MenuPortal {
  /** Route name, vd `gl.vch.glvchgl1` */
  route: string | null;
  /** URL đầy đủ trên Portal web */
  url: string | null;
  /** Loại màn hình: voucher | report | master_data | custom | ... */
  type: string | null;
  /** Nhãn do Portal gán */
  label: string | null;
}

/** Một node menu (có thể có `children`). */
export interface MenuNode {
  /** Mã menu SimbaERP, vd `02.10.02` */
  menuid: string;
  /** Tên hiển thị — tiếng Việt, do Portal trả */
  name: string;
  dll_name: string | null;
  type: string;
  parent_id: string;
  /** 0 = nhóm chính, 1 = nhóm con, 2 = màn hình */
  depth: number;
  /**
   * Menu đang bật trên SimbaERP. Portal hiển thị menu tắt bằng chấm đỏ
   * (PROJECT_CONVENTIONS §10) — app quyết định ẩn hay làm mờ dựa vào đây.
   */
  is_active: boolean;
  has_children: boolean;
  is_group: boolean;
  /** null = menu chưa có màn hình tương ứng (shell metadata) */
  portal: MenuPortal | null;
  children?: MenuNode[];
}

/** Response của `GET /api/v1/system/menu`. */
export interface MenuResponse {
  data: MenuNode[];
  meta: MenuStats;
}

/** Thống kê menu — `GET /api/v1/system/menu-stats`. */
export interface MenuStats {
  /** Tổng số menu trong sysMenu */
  total: number;
  /** Số menu đang bật */
  active: number;
  /** Số menu đang tắt */
  disabled: number;
  /** Số menu đã map được route sang Portal */
  mapped: number;
}

/**
 * Danh mục vật tư — `GET /api/v1/in/dict/indmvt`.
 *
 * Cấu trúc lấy từ `Http/Resources/V1/In/Dict/IndmvtResource.php`, không tự đặt.
 * Các nhóm lồng (quy_doi, ton_kho, tai_khoan, thue, phan_nhom, kho) giữ nguyên
 * shape của Portal để khỏi phải map lại ở mọi nơi.
 */
export interface VatTuQuyDoi {
  dvt_ban: string;
  hs_dvtban: number;
  dvt_mua: string;
  hs_dvtmua: number;
  dvdg: string | null;
}

export interface VatTuTonKho {
  ton_kho: number;
  gia_ton: number;
  sl_min: number;
  sl_max: number;
}

export interface VatTuTaiKhoan {
  vt: string;
  dt: string;
  dtnb: string;
  gv: string;
  tl: string;
  ck: string;
}

export interface VatTuThue {
  ma_thue: string;
  tinh_gt: boolean;
  ts_nk: number;
  ts_gtgt: number;
  ts_xk: number;
  ts_ttdb: number;
}

export interface VatTuPhanNhom {
  ma_nhvt: string;
  ma_nhvat: string;
}

export interface VatTuKho {
  ma_kho: string;
  ma_vitri: string;
  co_ct: boolean;
}

export interface VatTu {
  ma_vt: string;
  ten_vt: string;
  loai: string;
  part_no: string;
  dvt: string;
  quy_doi: VatTuQuyDoi;
  ton_kho: VatTuTonKho;
  tai_khoan: VatTuTaiKhoan;
  thue: VatTuThue;
  phan_nhom: VatTuPhanNhom;
  kho: VatTuKho;
  nha_sx: string;
  nha_pp: string;
  nuoc_sx: string;
  ghi_chu: string;
  ksd: boolean;
}
