/**
 * Bản WEB của menu repo — không dùng SQLite.
 *
 * Web dùng localStorage trong `menuStore.ts`. File này chỉ tồn tại để Metro
 * KHÔNG kéo `expo-sqlite` vào bundle web (xem `db.web.ts`).
 *
 * Mọi hàm trả rỗng/throwing — nhánh web không bao giờ đi vào đây.
 */

import type { MenuNode, MenuStats } from '@/api/types';

export async function readMenu(_db: any): Promise<MenuNode[]> {
  return [];
}

export async function readMenuStats(_db: any): Promise<MenuStats | null> {
  return null;
}

export async function saveMenu(_db: any, _roots: MenuNode[], _stats: MenuStats | null): Promise<void> {
  // Web lưu bằng localStorage — xem menuStore.ts.
}

export async function isStale(_db: any): Promise<boolean> {
  return true;
}

export async function lastSyncedAt(_db: any): Promise<number | null> {
  return null;
}

export async function clearMenu(_db: any): Promise<void> {
  // Web xoá bằng localStorage — xem menuStore.ts.
}
