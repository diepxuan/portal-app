/**
 * Đọc/ghi menu trong SQLite — nguồn dữ liệu offline cho cây menu.
 *
 * Luồng dùng:
 *   1. `readMenu()` → hiện NGAY (SQLite, ~5ms cho 665 dòng)
 *   2. Nếu `isStale()` → gọi API nền → `saveMenu()` → đọc lại
 *   3. Offline → vẫn dùng dữ liệu cũ, UI báo "dữ liệu cũ"
 *
 * Cây được dựng trong JS sau khi đọc phẳng từ SQLite (không đệ quy SQL) vì:
 * - 665 dòng đọc 1 lần nhanh hơn 665 query
 * - Dựng cây bằng JS dễ kiểm soát hơn đệ quy SQL
 */

import type { SQLiteDatabase } from 'expo-sqlite';

import type { MenuNode, MenuPortal, MenuStats } from '@/api/types';

import { getMeta, setMeta } from './db';

/** Khoá meta lưu thời điểm đồng bộ gần nhất. */
const META_LAST_SYNC = 'menu_last_sync';
/** Khoá meta lưu thống kê menu (JSON). */
const META_STATS = 'menu_stats';

/** Menu cũ sau 24 giờ — menu đổi rất ít nên không cần tươi hơn. */
const STALE_AFTER_MS = 24 * 60 * 60 * 1000;

/** Một dòng trong bảng `menu`. */
interface MenuRow {
  menuid: string;
  name: string;
  parent_id: string;
  depth: number;
  is_active: number;
  is_group: number;
  dll_name: string | null;
  type: string | null;
  portal_json: string | null;
  sort_order: number;
}

/**
 * Đọc toàn bộ menu từ SQLite và dựng lại cây.
 *
 * Trả `[]` nếu chưa có dữ liệu — nơi gọi coi như cache rỗng và phải gọi API.
 */
export async function readMenu(db: SQLiteDatabase): Promise<MenuNode[]> {
  const rows = await db.getAllAsync<MenuRow>(
    'SELECT * FROM menu ORDER BY sort_order ASC',
  );

  if (rows.length === 0) {
    return [];
  }

  // Dựng cây: object tạm để tra nhanh theo menuid, giữ nguyên thứ tự đã lưu.
  const nodes = new Map<string, MenuNode>();

  for (const row of rows) {
    nodes.set(row.menuid, rowToNode(row));
  }

  const roots: MenuNode[] = [];

  for (const row of rows) {
    const node = nodes.get(row.menuid);

    if (!node) {
      continue;
    }

    // `parent_id` trỏ tới node không tồn tại (dữ liệu mồ côi) → coi là gốc,
    // không được bỏ mất node đó.
    if (row.parent_id && nodes.has(row.parent_id)) {
      const parent = nodes.get(row.parent_id);

      if (parent) {
        parent.children = [...(parent.children ?? []), node];
      }
    } else {
      roots.push(node);
    }
  }

  return roots;
}

/** Đọc thống kê menu đã lưu. `null` nếu chưa có. */
export async function readMenuStats(db: SQLiteDatabase): Promise<MenuStats | null> {
  const raw = await getMeta(db, META_STATS);

  if (!raw) {
    return null;
  }

  try {
    return JSON.parse(raw) as MenuStats;
  } catch {
    // Dữ liệu hỏng (app crash giữa lúc ghi, đổi cấu trúc) → bỏ, không crash app.
    return null;
  }
}

/**
 * Lưu menu + thống kê vào SQLite — GHI ĐÈ toàn bộ trong 1 transaction.
 *
 * Vì sao ghi đè chứ không upsert từng dòng: API trả TOÀN BỘ cây mỗi lần, và
 * menu bị xoá ở Portal cũng phải mất ở app. Upsert sẽ để lại rác.
 *
 * Transaction bảo đảm: hoặc có menu mới đầy đủ, hoặc giữ nguyên menu cũ —
 * không bao giờ ở trạng thái nửa vời (tắt app giữa lúc ghi).
 */
export async function saveMenu(
  db: SQLiteDatabase,
  roots: MenuNode[],
  stats: MenuStats | null,
): Promise<void> {
  // Duyệt cây thành mảng phẳng, giữ thứ tự hiển thị (cha trước con).
  const flat: MenuNode[] = [];

  function walk(nodes: MenuNode[]): void {
    for (const node of nodes) {
      flat.push(node);

      if (node.children?.length) {
        walk(node.children);
      }
    }
  }

  walk(roots);

  await db.withTransactionAsync(async () => {
    await db.runAsync('DELETE FROM menu');

    // Chuẩn bị sẵn statement sẽ nhanh hơn runAsync 665 lần, nhưng expo-sqlite
    // không cho dùng statement trong transaction một cách đơn giản — dùng
    // runAsync trong transaction là đủ nhanh (655 lần insert < 100ms).
    for (let index = 0; index < flat.length; index += 1) {
      const node = flat[index];

      await db.runAsync(
        `INSERT INTO menu
           (menuid, name, parent_id, depth, is_active, is_group, dll_name, type, portal_json, sort_order)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          node.menuid,
          node.name,
          node.parent_id ?? '',
          node.depth ?? 0,
          node.is_active ? 1 : 0,
          node.is_group ? 1 : 0,
          node.dll_name ?? null,
          node.type ?? null,
          node.portal ? JSON.stringify(node.portal) : null,
          index,
        ],
      );
    }

    await setMeta(db, META_LAST_SYNC, String(Date.now()));

    if (stats) {
      await setMeta(db, META_STATS, JSON.stringify(stats));
    }
  });
}

/**
 * Cache đã cũ chưa (quá 24 giờ) hoặc chưa từng đồng bộ.
 *
 * Cũ KHÔNG có nghĩa là không dùng được — vẫn hiện dữ liệu cũ, chỉ là nên gọi
 * API để cập nhật.
 */
export async function isStale(db: SQLiteDatabase): Promise<boolean> {
  const raw = await getMeta(db, META_LAST_SYNC);

  if (!raw) {
    return true;
  }

  const last = Number(raw);

  if (Number.isNaN(last)) {
    return true;
  }

  return Date.now() - last > STALE_AFTER_MS;
}

/** Thời điểm đồng bộ gần nhất (epoch ms), `null` nếu chưa từng. */
export async function lastSyncedAt(db: SQLiteDatabase): Promise<number | null> {
  const raw = await getMeta(db, META_LAST_SYNC);

  if (!raw) {
    return null;
  }

  const value = Number(raw);

  return Number.isNaN(value) ? null : value;
}

/** Xoá sạch menu — dùng khi đăng xuất. */
export async function clearMenu(db: SQLiteDatabase): Promise<void> {
  await db.withTransactionAsync(async () => {
    await db.runAsync('DELETE FROM menu');
    await db.runAsync('DELETE FROM meta WHERE key IN (?, ?)', [
      META_LAST_SYNC,
      META_STATS,
    ]);
  });
}

/** Chuyển dòng SQLite thành `MenuNode`. */
function rowToNode(row: MenuRow): MenuNode {
  let portal: MenuPortal | null = null;

  if (row.portal_json) {
    try {
      portal = JSON.parse(row.portal_json) as MenuPortal;
    } catch {
      // JSON hỏng → coi như không có portal, không crash.
      portal = null;
    }
  }

  return {
    menuid: row.menuid,
    name: row.name,
    dll_name: row.dll_name,
    // `MenuNode.type` khai báo là `string` (không nullable) — dữ liệu cũ có thể
    // NULL từ SQLite, quy về chuỗi rỗng để không phá type của API.
    type: row.type ?? '',
    parent_id: row.parent_id,
    depth: row.depth,
    is_active: row.is_active === 1,
    is_group: row.is_group === 1,
    has_children: false,
    portal,
  };
}
