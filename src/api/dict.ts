/**
 * Gọi API danh mục — generic cho mọi `DictConfig`.
 *
 * Nguồn: `Http/Api/V1/{Module}/Dict/{Slug}Controller.php` của Portal, tự sinh
 * route theo convention `api.v1.{module}.dict.{slug}`.
 *
 * Response luôn bọc `{ data: [...] }` (AnonymousResourceCollection).
 */

import { apiRequest } from './client';

/** Lấy toàn bộ danh mục theo endpoint trong config. */
export async function fetchDict(
  token: string,
  endpoint: string,
): Promise<Record<string, unknown>[]> {
  const response = await apiRequest<{ data: Record<string, unknown>[] }>(endpoint, {
    token,
  });

  return response.data;
}
