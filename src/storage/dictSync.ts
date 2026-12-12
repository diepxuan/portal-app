/**
 * Đồng bộ danh mục: API Portal → storage.
 *
 * Khác menu ở chỗ mỗi danh mục độc lập — đồng bộ `in/dict/indmvt` (2.07 MB)
 * không ảnh hưởng `in/dict/indmkho` (19 dòng).
 */

import { ApiRequestError } from '@/api/client';
import { fetchDict } from '@/api/dict';
import type { DictConfig } from '@/api/dictConfigs';

import { isDictCacheStale, saveDictLocal, type DictStore } from './dictStore';

export type DictSyncResult =
  | { status: 'ok'; count: number }
  | { status: 'skipped'; reason: 'fresh' }
  | { status: 'failed'; message: string };

/**
 * Đồng bộ một danh mục.
 *
 * @param force `true` = luôn gọi API (nút làm mới). Mặc định chỉ khi cũ.
 */
export async function syncDict(
  store: DictStore,
  config: DictConfig,
  token: string,
  force = false,
): Promise<DictSyncResult> {
  if (!force && !(await isDictCacheStale(store, config))) {
    return { status: 'skipped', reason: 'fresh' };
  }

  try {
    const items = await fetchDict(token, config.endpoint);
    await saveDictLocal(store, config, items);

    return { status: 'ok', count: items.length };
  } catch (error) {
    return {
      status: 'failed',
      message:
        error instanceof ApiRequestError
          ? error.message
          : 'Không tải được danh mục. Kiểm tra kết nối.',
    };
  }
}
