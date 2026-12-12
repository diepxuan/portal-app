/**
 * Đồng bộ menu: API Portal → SQLite.
 *
 * Chiến lược "cache-first, cập nhật nền":
 *   1. Đọc SQLite → hiện ngay (không chờ mạng)
 *   2. Nếu cũ (quá 24h) → gọi API nền → ghi lại SQLite → báo UI đọc lại
 *   3. Mất mạng / API lỗi → vẫn dùng dữ liệu cũ, UI báo "dữ liệu cũ"
 *
 * Vì sao không chặn chờ API: mở app phải thấy menu ngay. Chờ 1-6 giây là trải
 * nghiệm kém, và mất mạng thì app thành vô dụng.
 *
 * KHÔNG tự xoá cache khi API lỗi — dữ liệu cũ vẫn tốt hơn màn trắng.
 */

import { ApiRequestError } from '@/api/client';
import { fetchMenu, fetchMenuStats } from '@/api/menu';
import type { MenuNode, MenuStats } from '@/api/types';

import {
  isCacheStale,
  readCachedMenu,
  writeCachedMenu,
  type CachedMenu,
  type MenuStore,
} from './menuStore';

/** Kết quả đọc cache — đủ để UI quyết định hiển thị gì. */
export type MenuCacheResult = CachedMenu;

/**
 * Đọc menu từ cache, kèm trạng thái cũ/mới.
 *
 * Trả `null` khi chưa có cache — nơi gọi phải gọi API.
 */
export async function loadMenuFromCache(
  store: MenuStore,
  companyId: string | null,
): Promise<MenuCacheResult | null> {
  return readCachedMenu(store, companyId);
}

/** Kết quả một lần đồng bộ. */
export type SyncResult =
  | { status: 'ok'; roots: MenuNode[]; stats: MenuStats | null }
  | { status: 'skipped'; reason: 'fresh' }
  | { status: 'failed'; message: string; offline: boolean };

/**
 * Đồng bộ menu từ API vào SQLite.
 *
 * @param force `true` = bỏ qua kiểm tra 24h, luôn gọi API (dùng cho nút "làm mới"
 *   và pull-to-refresh). Mặc định `false` = chỉ gọi khi cache cũ.
 */
export async function syncMenu(
  store: MenuStore,
  companyId: string | null,
  token: string,
  force = false,
): Promise<SyncResult> {
  // Chưa cũ và không ép → không gọi mạng. Tiết kiệm pin, dữ liệu, rate limit.
  if (!force && !(await isCacheStale(store))) {
    return { status: 'skipped', reason: 'fresh' };
  }

  try {
    // Gọi song song: 2 endpoint độc lập, gộp lại nhanh hơn gọi tuần tự.
    const [menu, stats] = await Promise.all([
      fetchMenu(token),
      // Thống kê lỗi không được làm hỏng cả lần sync — menu mới là chính.
      fetchMenuStats(token).catch(() => null),
    ]);

    await writeCachedMenu(store, companyId, menu.data, stats);

    return { status: 'ok', roots: menu.data, stats };
  } catch (error) {
    const offline = !(error instanceof ApiRequestError);

    return {
      status: 'failed',
      message:
        error instanceof ApiRequestError
          ? error.message
          : 'Không kết nối được máy chủ. Đang dùng dữ liệu đã lưu.',
      offline,
    };
  }
}
