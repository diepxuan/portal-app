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
