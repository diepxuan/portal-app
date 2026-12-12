/**
 * Gọi API danh mục vật tư.
 *
 * Nguồn: `Http/Api/V1/In/Dict/IndmvtController.php` + `IndmvtResource.php`.
 *
 * `GET /api/v1/in/dict/indmvt` trả **toàn bộ 3.662 dòng** (~2.07 MB) — không
 * phân trang ở server. App tải một lần rồi lưu SQLite, sau đó tìm/lọc local.
 *
 * Tham số `search` của API giới hạn `max:20` ký tự và tìm trên SP gốc — dùng
 * khi cần tìm chính xác theo cách Portal, còn tìm offline thì dùng SQLite
 * (`vatTuRepo.searchVatTu`).
 */

import { apiRequest } from './client';
import type { VatTu } from './types';

/**
 * Lấy toàn bộ danh mục vật tư.
 *
 * `ma_cty` do client gửi qua header `X-Company-Id` (xem `client.ts`), nên
 * KHÔNG truyền tham số này ở đây — tránh lệch với context đang dùng.
 */
export async function fetchVatTu(token: string): Promise<VatTu[]> {
  const response = await apiRequest<{ data: VatTu[] }>('/in/dict/indmvt', { token });

  return response.data;
}

/** Chi tiết một vật tư theo mã — dùng khi cần dữ liệu tươi từ server. */
export async function fetchVatTuDetail(token: string, maVt: string): Promise<VatTu> {
  const response = await apiRequest<{ data: VatTu }>(
    `/in/dict/indmvt/${encodeURIComponent(maVt)}`,
    { token },
  );

  return response.data;
}
