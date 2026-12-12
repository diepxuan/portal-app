/**
 * Đồng bộ vật tư: API Portal → SQLite.
 *
 * Khác menu ở chỗ: vật tư **2.07 MB** nên lần đầu tải lâu (~6s trên mạng LAN).
 * Vì vậy:
 * - Chỉ đồng bộ khi cache cũ (>24h) hoặc người dùng bấm "làm mới"
 * - Không tự đồng bộ nền khi mở màn nếu đã có cache (tránh tốn 2MB data)
 */

import { ApiRequestError } from '@/api/client';
import { fetchVatTu } from '@/api/vatTu';

import { isVatTuCacheStale, saveVatTuLocal, type VatTuStore } from './vatTuStore';

export type VatTuSyncResult =
  | { status: 'ok'; count: number }
  | { status: 'skipped'; reason: 'fresh' }
  | { status: 'failed'; message: string };

/**
 * Đồng bộ danh mục vật tư vào SQLite.
 *
 * @param force `true` = luôn gọi API (nút "làm mới"). Mặc định chỉ gọi khi cũ.
 */
export async function syncVatTu(
  store: VatTuStore,
  token: string,
  force = false,
): Promise<VatTuSyncResult> {
  if (!force && !(await isVatTuCacheStale(store))) {
    return { status: 'skipped', reason: 'fresh' };
  }

  try {
    const items = await fetchVatTu(token);
    await saveVatTuLocal(store, items);

    return { status: 'ok', count: items.length };
  } catch (error) {
    return {
      status: 'failed',
      message:
        error instanceof ApiRequestError
          ? error.message
          : 'Không tải được danh mục vật tư. Kiểm tra kết nối.',
    };
  }
}
