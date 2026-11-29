/**
 * Tầng gọi API auth — theo endpoint THẬT của Portal.
 *
 * Đã đối chiếu code, không suy đoán:
 * - `diepxuan/laravel-catalog/routes/api.php`: auth/token, auth/revoke, me
 * - `diepxuan/laravel-catalog/src/Http/Api/V1/AuthController.php`
 * - `diepxuan/laravel-catalog/src/Http/Api/V1/MeController.php`
 *
 * Khác biệt so với bản nháp trước (đã sai, ghi lại để không lặp):
 *   auth/login  → phải là auth/token
 *   auth/logout → phải là auth/revoke
 *   auth/me     → phải là me (không có prefix auth)
 *   auth/token KHÔNG trả companies → phải gọi /me riêng
 */

import { apiRequest } from './client';
import type { MeResponse, TokenResponse } from './types';

/**
 * POST /api/v1/auth/token
 *
 * Server: `AuthController::token()`. Validate email + password + device_name.
 * Quy tắc nghiệp vụ của Portal: **1 thiết bị = 1 token** — đăng nhập lại cùng
 * `device_name` sẽ thu hồi token cũ (AuthController dòng 69). Nên `deviceName`
 * phải ỔN ĐỊNH giữa các lần đăng nhập trên cùng máy.
 *
 * Rate limit: `throttle:5,1` — 5 lần/phút mỗi IP.
 * Sai mật khẩu trả 422 (ValidationException), không phải 401.
 */
export async function requestToken(input: {
  email: string;
  password: string;
  deviceName: string;
}): Promise<TokenResponse> {
  return apiRequest<TokenResponse>('/auth/token', {
    method: 'POST',
    body: {
      email: input.email,
      password: input.password,
      device_name: input.deviceName,
    },
  });
}

/** POST /api/v1/auth/revoke — thu hồi token hiện tại. Nguồn: AuthController::revoke(). */
export async function revokeToken(token: string): Promise<void> {
  await apiRequest<void>('/auth/revoke', { method: 'POST', token });
}

/**
 * GET /api/v1/me — nguồn duy nhất của context (công ty + năm).
 *
 * MeController đọc `catalog()->company()`, `catalog()->companies()`,
 * `catalog()->year()`. Các hàm này trong Portal đọc session; gọi từ API không
 * có session nên hiện trả giá trị mặc định ('001' / năm hiện tại).
 * App vẫn phải lấy từ đây thay vì đoán.
 */
export async function fetchMe(token: string): Promise<MeResponse> {
  return apiRequest<MeResponse>('/me', { token });
}
