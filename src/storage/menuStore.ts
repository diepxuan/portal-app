/**
 * Menu store — trừu tượng hoá nơi lưu menu, có 2 backend.
 *
 * | Nền tảng | Backend | Vì sao |
 * |---|---|---|
 * | iOS / Android | **SQLite** (`expo-sqlite`) | Query có index, sửa 1 dòng, chứa được nhiều danh mục |
 * | Web | **localStorage** | `expo-sqlite` bản web cần `wa-sqlite.wasm` + worker; Metro của Expo SDK 58 chưa resolve được wasm → lỗi "Unable to resolve ./wa-sqlite.wasm". localStorage đủ dùng cho web (dev/preview), không phải nền tảng chính. |
 *
 * Vì sao web quan trọng nhưng không cần SQLite: app này dùng trên iPhone là
 * chính. Web chỉ để xem nhanh khi phát triển. Dữ liệu menu 218 KB vừa
 * localStorage (~5 MB) nên vẫn ổn.
 *
 * CẢ HAI backend cùng một interface, nơi gọi không cần biết đang chạy nền tảng
 * nào. Khi Expo hỗ trợ wasm trên web, chỉ cần đổi `isSqliteAvailable`.
 */

import { Platform } from 'react-native';

import type { MenuNode, MenuStats } from '@/api/types';

/**
 * Nạp lớp SQLite — Metro tự chọn bản theo nền tảng:
 *   iOS/Android → `db.ts`, `menuRepo.ts`  (dùng expo-sqlite)
 *   Web         → `db.web.ts`, `menuRepo.web.ts`  (không chạm expo-sqlite)
 *
 * Vì sao phải có bản web riêng: `expo-sqlite` bản web kéo `wa-sqlite.wasm`, và
 * Metro của Expo SDK 58 không resolve được wasm → bundle web chết. Import động
 * KHÔNG đủ vì Metro vẫn phân tích tĩnh.
 */
import { openDatabase } from './db';
import {
  clearMenu as sqliteClearMenu,
  isStale as sqliteIsStale,
  lastSyncedAt as sqliteLastSyncedAt,
  readMenu as sqliteReadMenu,
  readMenuStats as sqliteReadMenuStats,
  saveMenu as sqliteSaveMenu,
} from './menuRepo';

const useSqlite = Platform.OS !== 'web';

/** Kết quả đọc menu từ cache. */
export interface CachedMenu {
  roots: MenuNode[];
  stats: MenuStats | null;
  hasCache: boolean;
  stale: boolean;
  lastSyncedAtMs: number | null;
}

/**
 * Handle tới store — với SQLite là database, với web là `null` (localStorage
 * là API đồng bộ, không cần handle).
 */
export type MenuStore = { db: unknown } | null;

const WEB_KEY_PREFIX = 'portal_app:menu:';

/** Khoá localStorage theo công ty — tránh lẫn dữ liệu giữa các công ty. */
function webKey(companyId: string | null, suffix: string): string {
  return `${WEB_KEY_PREFIX}${companyId ?? 'default'}:${suffix}`;
}

/**
 * Mở store cho công ty. Trả `null` khi đang ở web (không cần handle) hoặc khi
 * SQLite không mở được (rơi về API-only).
 */
export async function openMenuStore(companyId: string | null): Promise<MenuStore> {
  if (!useSqlite) {
    return null;
  }

  try {
    const db = await openDatabase(companyId);
    return { db };
  } catch {
    // SQLite lỗi (hiếm: hết dung lượng, file hỏng) → trả null, nơi gọi sẽ
    // dùng API trực tiếp. KHÔNG crash app chỉ vì cache hỏng.
    return null;
  }
}

/** Đọc menu từ cache. Trả `null` khi không có cache (phải gọi API). */
export async function readCachedMenu(
  store: MenuStore,
  companyId: string | null,
): Promise<CachedMenu | null> {
  if (store) {
    const db = store.db as Parameters<typeof sqliteReadMenu>[0];
    const [roots, stats, stale, lastSyncedAtMs] = await Promise.all([
      sqliteReadMenu(db),
      sqliteReadMenuStats(db),
      sqliteIsStale(db),
      sqliteLastSyncedAt(db),
    ]);

    if (roots.length === 0) {
      return null;
    }

    return { roots, stats, hasCache: true, stale, lastSyncedAtMs };
  }

  // ---- web: localStorage ----
  try {
    const raw = localStorage.getItem(webKey(companyId, 'tree'));

    if (!raw) {
      return null;
    }

    const parsed = JSON.parse(raw) as {
      roots: MenuNode[];
      stats: MenuStats | null;
      savedAt: number;
    };

    if (!Array.isArray(parsed.roots) || parsed.roots.length === 0) {
      return null;
    }

    const age = Date.now() - (parsed.savedAt ?? 0);

    return {
      roots: parsed.roots,
      stats: parsed.stats ?? null,
      hasCache: true,
      stale: age > STALE_AFTER_MS,
      lastSyncedAtMs: parsed.savedAt ?? null,
    };
  } catch {
    // localStorage bị chặn (chế độ riêng tư) hoặc JSON hỏng → coi như không có.
    return null;
  }
}

/** Lưu menu vào cache. */
export async function writeCachedMenu(
  store: MenuStore,
  companyId: string | null,
  roots: MenuNode[],
  stats: MenuStats | null,
): Promise<void> {
  if (store) {
    const db = store.db as Parameters<typeof sqliteSaveMenu>[0];
    await sqliteSaveMenu(db, roots, stats);
    return;
  }

  try {
    localStorage.setItem(
      webKey(companyId, 'tree'),
      JSON.stringify({ roots, stats, savedAt: Date.now() }),
    );
  } catch {
    // Hết dung lượng localStorage (~5MB) hoặc bị chặn — bỏ qua, app vẫn chạy
    // bằng API. Không ném lỗi làm hỏng luồng tải menu.
  }
}

/** Xoá cache của công ty. Gọi khi đăng xuất. */
export async function clearCachedMenu(
  store: MenuStore,
  companyId: string | null,
): Promise<void> {
  if (store) {
    const db = store.db as Parameters<typeof sqliteClearMenu>[0];
    await sqliteClearMenu(db);
    return;
  }

  try {
    localStorage.removeItem(webKey(companyId, 'tree'));
  } catch {
    // bỏ qua
  }
}

/** Cache cũ quá 24 giờ chưa. */
export async function isCacheStale(store: MenuStore): Promise<boolean> {
  if (!store) {
    return true;
  }

  const db = store.db as Parameters<typeof sqliteIsStale>[0];
  return sqliteIsStale(db);
}

/** Menu đổi rất ít — 24 giờ là đủ tươi. */
const STALE_AFTER_MS = 24 * 60 * 60 * 1000;
