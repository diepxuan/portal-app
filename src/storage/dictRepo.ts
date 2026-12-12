/**
 * Đọc/ghi MỌI danh mục trong một bảng `dict_entry` — generic theo `dict_key`.
 *
 * Vì sao generic thay vì mỗi danh mục một bảng:
 * - `portal.route` có 495 màn / 12 module / 4 kind. Mỗi danh mục một bảng thì
 *   schema phình theo số màn — không maintain được.
 * - 11 danh mục hiện tại khác nhau về field, nhưng thao tác giống nhau:
 *   liệt kê, tìm theo mã/tên, lọc `ksd`, đọc chi tiết. Chỉ cần 3 cột chung.
 *
 * Cấu trúc: `(dict_key, code)` là khoá chính. `detail_json` giữ nguyên object
 * của API để bottom sheet hiển thị đủ field mà không cần khai báo cột.
 *
 * QUY ƯỚC `ksd` (Portal `docs/PROJECT_CONVENTIONS.md` §1):
 *   ksd = 0  →  ĐANG SỬ DỤNG
 *   ksd = 1  →  BỊ KHOÁ
 */

import type { SQLiteDatabase } from 'expo-sqlite';

import type { DictConfig } from '@/api/dictConfigs';

import { getMeta, setMeta } from './db';

/** Số dòng mỗi trang. */
export const DICT_PAGE_SIZE = 50;

/** Một dòng trong bảng. */
interface DbRow {
  dict_key: string;
  code: string;
  name: string;
  ksd: number;
  detail_json: string | null;
}

/** Khoá meta lưu thời điểm đồng bộ của từng danh mục. */
function metaKey(config: DictConfig): string {
  return `dict_last_sync:${config.key}`;
}

/**
 * Đọc một trang danh mục.
 *
 * `config.hasKsd = false` (vd `codmbom`) → không lọc `ksd`, nếu không sẽ ra
 * rỗng vì bảng đó không có trường này.
 */
export async function readDict(
  db: SQLiteDatabase,
  config: DictConfig,
  offset = 0,
  onlyActive = true,
): Promise<Record<string, unknown>[]> {
  // ksd = 0 là đang sử dụng.
  const where = onlyActive && config.hasKsd ? 'AND ksd = 0' : '';

  const rows = await db.getAllAsync<DbRow>(
    `SELECT * FROM dict_entry
     WHERE dict_key = ? ${where}
     ORDER BY sort_order ASC
     LIMIT ? OFFSET ?`,
    [config.key, DICT_PAGE_SIZE, offset],
  );

  return rows.map(rowToObject);
}

/**
 * Tìm theo mã HOẶC tên.
 *
 * `LIKE '%kw%'` quét tuần tự nhưng 3.662 dòng trong SQLite ~5ms (đo thật),
 * nhanh hơn 50 lần so với `JSON.parse` rồi `filter`.
 */
export async function searchDict(
  db: SQLiteDatabase,
  config: DictConfig,
  keyword: string,
  limit = DICT_PAGE_SIZE,
): Promise<Record<string, unknown>[]> {
  const term = `%${keyword.trim()}%`;

  const rows = await db.getAllAsync<DbRow>(
    `SELECT * FROM dict_entry
     WHERE dict_key = ? AND (code LIKE ? OR name LIKE ?)
     ORDER BY sort_order ASC
     LIMIT ?`,
    [config.key, term, term, limit],
  );

  return rows.map(rowToObject);
}

/** Đếm số dòng đang dùng của một danh mục. */
export async function countDict(
  db: SQLiteDatabase,
  config: DictConfig,
  onlyActive = true,
): Promise<number> {
  const where = onlyActive && config.hasKsd ? 'AND ksd = 0' : '';

  const row = await db.getFirstAsync<{ n: number }>(
    `SELECT COUNT(*) AS n FROM dict_entry WHERE dict_key = ? ${where}`,
    [config.key],
  );

  return row?.n ?? 0;
}

/** Một dòng theo mã. */
export async function findDict(
  db: SQLiteDatabase,
  config: DictConfig,
  code: string,
): Promise<Record<string, unknown> | null> {
  const row = await db.getFirstAsync<DbRow>(
    'SELECT * FROM dict_entry WHERE dict_key = ? AND code = ?',
    [config.key, code],
  );

  return row ? rowToObject(row) : null;
}

/**
 * Lưu toàn bộ danh mục — GHI ĐÈ phần của `config.key` trong 1 transaction.
 *
 * Chỉ xoá dòng của danh mục này, không đụng danh mục khác — nhờ vậy đồng bộ
 * từng màn độc lập.
 */
export async function saveDict(
  db: SQLiteDatabase,
  config: DictConfig,
  items: Record<string, unknown>[],
): Promise<void> {
  await db.withTransactionAsync(async () => {
    await db.runAsync('DELETE FROM dict_entry WHERE dict_key = ?', [config.key]);

    for (let index = 0; index < items.length; index += 1) {
      const item = items[index];
      const code = String(item[config.codeField] ?? '');
      const name = String(item[config.nameField] ?? '');

      // Dòng không có mã thì bỏ — không thể là khoá chính.
      if (code === '') {
        continue;
      }

      await db.runAsync(
        `INSERT INTO dict_entry (dict_key, code, name, ksd, detail_json, sort_order)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [
          config.key,
          code,
          name,
          // ksd = true nghĩa là BỊ KHOÁ, lưu 1 để khớp quy ước Portal.
          config.hasKsd && item.ksd ? 1 : 0,
          JSON.stringify(item),
          index,
        ],
      );
    }

    await setMeta(db, metaKey(config), String(Date.now()));
  });
}

/** Danh mục đã cũ chưa (quá 24 giờ) hoặc chưa đồng bộ. */
export async function isDictStale(
  db: SQLiteDatabase,
  config: DictConfig,
): Promise<boolean> {
  const raw = await getMeta(db, metaKey(config));

  if (!raw) {
    return true;
  }

  const last = Number(raw);

  return Number.isNaN(last) || Date.now() - last > 24 * 60 * 60 * 1000;
}

/** Thời điểm đồng bộ gần nhất của một danh mục. */
export async function dictSyncedAt(
  db: SQLiteDatabase,
  config: DictConfig,
): Promise<number | null> {
  const raw = await getMeta(db, metaKey(config));

  if (!raw) {
    return null;
  }

  const value = Number(raw);

  return Number.isNaN(value) ? null : value;
}

/** Xoá cache một danh mục. */
export async function clearDict(
  db: SQLiteDatabase,
  config: DictConfig,
): Promise<void> {
  await db.runAsync('DELETE FROM dict_entry WHERE dict_key = ?', [config.key]);
}

/** Đọc lại object gốc từ `detail_json`. */
function rowToObject(row: DbRow): Record<string, unknown> {
  if (row.detail_json) {
    try {
      return JSON.parse(row.detail_json) as Record<string, unknown>;
    } catch {
      // JSON hỏng → dựng object tối thiểu, không crash.
    }
  }

  return { code: row.code, name: row.name };
}
