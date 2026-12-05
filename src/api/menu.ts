/**
 * API menu SimbaERP.
 *
 * Nguồn: `diepxuan/laravel-catalog/src/Http/Api/V1/System/MenuController.php`
 * và `Queries/System/MenuQuery.php`.
 *
 * Endpoint:
 *   GET /api/v1/system/menu              cây đầy đủ (gồm active=0)
 *   GET /api/v1/system/menu?active=1     chỉ menu đang bật
 *   GET /api/v1/system/menu?flat=1       dạng phẳng
 *   GET /api/v1/system/menu?search=...   lọc menuid/tên/dll/route
 *   GET /api/v1/system/menu-stats        thống kê
 *
 * LƯU Ý đã kiểm chứng 2026-11-29: `?flat=1` đang lỗi 500 trên server
 * (`array_filter(): Argument #1 must be of type array, Collection given` tại
 * MenuController.php:58). App KHÔNG dùng `flat` — chỉ dùng cây.
 * Không tự sửa Portal; báo Sếp để agent Portal fix.
 */

import { apiRequest } from './client';
import type { MenuResponse, MenuStats } from './types';

/**
 * Lấy cây menu.
 *
 * @param options.onlyActive chỉ lấy menu đang bật. Portal giữ nhóm nếu còn
 *   menu con đang bật, kể cả nhóm đó đang tắt — nên cây vẫn đủ nhánh dùng được.
 * @param options.search lọc theo menuid / tên / dllName / route name.
 */
export async function fetchMenu(
  token: string,
  options: { onlyActive?: boolean; search?: string } = {},
): Promise<MenuResponse> {
  const params = new URLSearchParams();

  if (options.onlyActive) {
    params.set('active', '1');
  }
  if (options.search?.trim()) {
    params.set('search', options.search.trim());
  }

  const query = params.toString();
  return apiRequest<MenuResponse>(`/system/menu${query ? `?${query}` : ''}`, { token });
}

/** Thống kê menu — dùng cho dòng phụ ở đầu sidebar. */
export async function fetchMenuStats(token: string): Promise<MenuStats> {
  const response = await apiRequest<{ data: MenuStats }>('/system/menu-stats', { token });
  return response.data;
}
