/**
 * Lớp SQLite cho app — hạ tầng offline.
 *
 * Vì sao SQLite (không phải file JSON):
 * - `in/dict/indmvt` thật: **2.07 MB, 3.662 dòng × 16 field**
 * - `JSON.parse` 2MB tốn ~220ms trên iPhone; gõ 1 ký tự tìm kiếm = 250ms → giật
 * - SQLite có index: query tìm kiếm ~5ms, sửa 1 dòng là UPDATE 1 dòng
 *   (file JSON phải ghi lại cả 2MB)
 *
 * Mỗi công ty MỘT file database riêng (`portal_001.db`) — đổi công ty là đổi
 * file, không lẫn dữ liệu và không phải thêm điều kiện `WHERE ma_cty` vào mọi
 * query.
 *
 * Không dùng `openDatabaseSync` ở đâu — mọi thao tác đều async để không chặn
 * JS thread (UI vẫn mượt khi sync 3.662 dòng).
 */

/**
 * KHÔNG import tĩnh `expo-sqlite` — nó ném lỗi NGAY KHI NẠP MODULE:
 *
 *   node_modules/expo-sqlite/build/ExpoSQLite.js
 *   export default requireNativeModule('ExpoSQLite');   // throw nếu thiếu
 *
 * Chuỗi dẫn tới lúc khởi động:
 *   app/(drawer)/_layout.tsx
 *     -> components/menu/MenuTree.tsx
 *       -> storage/menuSync.ts -> storage/menuStore.ts -> storage/db.ts
 *
 * Nếu native module `ExpoSQLite` không có trong bản build (chưa `pod install`,
 * build cũ, hoặc chạy Expo Go), lỗi xảy ra lúc NẠP FILE → app tắt ngay khi mở,
 * KHÔNG có log JS. Đây là lỗi Sếp gặp.
 *
 * Cách đúng: `import type` (bị xoá khi biên dịch) + nạp động trong hàm, có
 * try/catch. Thiếu SQLite thì app vẫn chạy, chỉ mất cache offline.
 */
import type { SQLiteDatabase } from 'expo-sqlite';

/** Module `expo-sqlite` sau khi nạp thành công — `null` = không dùng được. */
type SQLiteModule = typeof import('expo-sqlite');

let sqliteModule: SQLiteModule | null = null;
let sqliteLoadFailed = false;

/**
 * Nạp `expo-sqlite` một lần, an toàn.
 *
 * Trả `null` khi native module chưa được build vào app — nơi gọi phải coi như
 * "không có cache", KHÔNG được crash.
 */
async function loadSqlite(): Promise<SQLiteModule | null> {
  if (sqliteModule) {
    return sqliteModule;
  }

  if (sqliteLoadFailed) {
    return null;
  }

  try {
    sqliteModule = await import('expo-sqlite');

    return sqliteModule;
  } catch {
    // Thiếu native module hoặc nền tảng không hỗ trợ (web).
    sqliteLoadFailed = true;

    return null;
  }
}

/** SQLite có dùng được trên bản build này không. */
export async function isSqliteAvailable(): Promise<boolean> {
  return (await loadSqlite()) !== null;
}

/** Prefix tên file — thêm mã công ty để tách dữ liệu. */
const DB_PREFIX = 'portal';

/**
 * Schema version — TĂNG khi đổi cấu trúc bảng.
 *
 * Dùng để biết có phải chạy migration không. Nếu chỉ đổi dữ liệu (không đổi
 * cột) thì KHÔNG tăng.
 */
export const SCHEMA_VERSION = 3;

/**
 * Cache instance theo tên database — mở nhiều lần cùng tên sẽ trả cùng object.
 *
 * `expo-sqlite` cho phép mở nhiều lần nhưng mỗi lần là một handle mới; giữ lại
 * để tránh mở/đóng liên tục.
 */
const databases = new Map<string, SQLiteDatabase>();

/** Tên file database của một công ty. `null` = chưa chọn công ty → DB mặc định. */
export function databaseName(companyId: string | null): string {
  const safe = (companyId ?? 'default').replace(/[^a-zA-Z0-9_-]/g, '_');
  return `${DB_PREFIX}_${safe}.db`;
}

/**
 * Mở (hoặc lấy lại) database của công ty và bảo đảm schema đã được tạo.
 *
 * Gọi hàm này ở mọi chỗ cần DB — nó tự lo phần khởi tạo, không cần bước setup
 * riêng trong `_layout`.
 */
export async function openDatabase(
  companyId: string | null,
): Promise<SQLiteDatabase> {
  const name = databaseName(companyId);
  const existing = databases.get(name);

  if (existing) {
    return existing;
  }

  const sqlite = await loadSqlite();

  if (!sqlite) {
    // Không có native module — nơi gọi coi đây là "không có cache" và dùng API.
    throw new Error('SQLite không dùng được trên bản build này.');
  }

  const db = await sqlite.openDatabaseAsync(name);

  // WAL: đọc không chặn ghi, nhanh hơn journal mặc định khi có nhiều thao tác.
  // Không dùng cho web (wa-sqlite không hỗ trợ) — bọc try để không chết.
  try {
    await db.execAsync('PRAGMA journal_mode = WAL;');
  } catch {
    // Web hoặc nền tảng không hỗ trợ — bỏ qua, vẫn chạy bình thường.
  }

  await migrate(db);
  databases.set(name, db);

  return db;
}

/**
 * Tạo bảng nếu chưa có + chạy migration khi schema đổi.
 *
 * Nguyên tắc: mọi thay đổi phải **idempotent** (`IF NOT EXISTS`) để chạy lại
 * không lỗi. Migration đánh số thứ tự, chỉ chạy phần còn thiếu.
 */
async function migrate(db: SQLiteDatabase): Promise<void> {
  // Bảng meta giữ schema version hiện tại của file DB này.
  await db.execAsync(`
    CREATE TABLE IF NOT EXISTS meta (
      key   TEXT PRIMARY KEY NOT NULL,
      value TEXT NOT NULL
    );
  `);

  const row = await db.getFirstAsync<{ value: string }>(
    'SELECT value FROM meta WHERE key = ?',
    ['schema_version'],
  );
  const current = row ? Number(row.value) : 0;

  if (current >= SCHEMA_VERSION) {
    return;
  }

  await db.withTransactionAsync(async () => {
    // ---- v1: bảng cho menu + metadata đồng bộ ----
    if (current < 1) {
      // Menu SimbaERP. `portal_json` giữ nguyên object `portal` của Portal
      // (route/url/type/label) — không tách cột vì app chỉ đọc để hiển thị.
      await db.execAsync(`
        CREATE TABLE IF NOT EXISTS menu (
          menuid     TEXT PRIMARY KEY NOT NULL,
          name       TEXT NOT NULL,
          parent_id  TEXT NOT NULL DEFAULT '',
          depth      INTEGER NOT NULL DEFAULT 0,
          is_active  INTEGER NOT NULL DEFAULT 1,
          is_group   INTEGER NOT NULL DEFAULT 0,
          dll_name   TEXT,
          type       TEXT,
          portal_json TEXT,
          sort_order INTEGER NOT NULL DEFAULT 0
        );
        CREATE INDEX IF NOT EXISTS idx_menu_parent ON menu(parent_id);
        CREATE INDEX IF NOT EXISTS idx_menu_active ON menu(is_active);
      `);

      // Thống kê menu — 1 dòng duy nhất, giữ trong bảng meta dạng JSON.
      // Không cần bảng riêng cho 4 con số.
    }

    // ---- v2: danh mục vật tư (3.662 dòng) ----
    if (current < 2) {
      /*
       * Tách cột cho các field DÙNG ĐỂ TÌM/LỌC/HIỂN THỊ, gộp phần còn lại vào
       * `detail_json`.
       *
       * Lý do: `in/dict/indmvt` có 16 field, nhiều field lồng (quy_doi, ton_kho,
       * tai_khoan, thue, phan_nhom, kho). Tách hết thành cột là ~30 cột — khó
       * bảo trì. Chỉ tách field cần index hoặc hiển thị ở danh sách.
       */
      await db.execAsync(`
        CREATE TABLE IF NOT EXISTS vat_tu (
          ma_vt       TEXT PRIMARY KEY NOT NULL,
          ten_vt      TEXT NOT NULL DEFAULT '',
          loai        TEXT NOT NULL DEFAULT '',
          part_no     TEXT NOT NULL DEFAULT '',
          dvt         TEXT NOT NULL DEFAULT '',
          ma_nhvt     TEXT NOT NULL DEFAULT '',
          ma_kho      TEXT NOT NULL DEFAULT '',
          ton_kho     REAL NOT NULL DEFAULT 0,
          gia_ton     REAL NOT NULL DEFAULT 0,
          ksd         INTEGER NOT NULL DEFAULT 1,
          detail_json TEXT,
          sort_order  INTEGER NOT NULL DEFAULT 0
        );
        CREATE INDEX IF NOT EXISTS idx_vat_tu_ten ON vat_tu(ten_vt);
        CREATE INDEX IF NOT EXISTS idx_vat_tu_nhom ON vat_tu(ma_nhvt);
        CREATE INDEX IF NOT EXISTS idx_vat_tu_kho ON vat_tu(ma_kho);
        CREATE INDEX IF NOT EXISTS idx_vat_tu_ksd ON vat_tu(ksd);
      `);
    }

    // ---- v3: bảng generic cho MỌI danh mục ----
    if (current < 3) {
      /*
       * MỘT bảng cho 11 danh mục, phân biệt bằng `dict_key`.
       *
       * Vì sao không mỗi danh mục một bảng: `portal.route` có 495 màn thuộc
       * 12 module × 4 kind. Mỗi danh mục một bảng thì schema phình theo số màn
       * — không maintain được.
       *
       * Chỉ tách 3 cột dùng để lọc/sắp xếp/tìm (`code`, `name`, `ksd`); toàn bộ
       * object gốc giữ trong `detail_json` để hiển thị chi tiết mà không phải
       * khai báo cột cho từng field của từng danh mục.
       */
      await db.execAsync(`
        CREATE TABLE IF NOT EXISTS dict_entry (
          dict_key    TEXT NOT NULL,
          code        TEXT NOT NULL,
          name        TEXT NOT NULL DEFAULT '',
          ksd         INTEGER NOT NULL DEFAULT 0,
          detail_json TEXT,
          sort_order  INTEGER NOT NULL DEFAULT 0,
          PRIMARY KEY (dict_key, code)
        );
        CREATE INDEX IF NOT EXISTS idx_dict_list ON dict_entry(dict_key, ksd, sort_order);
        CREATE INDEX IF NOT EXISTS idx_dict_name ON dict_entry(dict_key, name);
      `);
    }

    await db.runAsync(
      'INSERT INTO meta(key, value) VALUES(?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value',
      ['schema_version', String(SCHEMA_VERSION)],
    );
  });
}

/**
 * Đóng và quên database của một công ty.
 *
 * Dùng khi đăng xuất hoặc đổi công ty — tránh giữ handle cũ và tránh đọc dữ
 * liệu công ty trước.
 */
export async function closeDatabase(companyId: string | null): Promise<void> {
  const name = databaseName(companyId);
  const db = databases.get(name);

  if (!db) {
    return;
  }

  databases.delete(name);

  try {
    await db.closeAsync();
  } catch {
    // Đã đóng hoặc nền tảng không hỗ trợ — bỏ qua.
  }
}

/** Đóng tất cả — dùng khi đăng xuất. */
export async function closeAllDatabases(): Promise<void> {
  const all = [...databases.values()];
  databases.clear();

  await Promise.allSettled(all.map((db) => db.closeAsync()));
}

/**
 * Đọc một giá trị trong bảng `meta`.
 *
 * Dùng cho `schema_version` và các cờ đồng bộ (`menu_last_sync`).
 */
export async function getMeta(
  db: SQLiteDatabase,
  key: string,
): Promise<string | null> {
  const row = await db.getFirstAsync<{ value: string }>(
    'SELECT value FROM meta WHERE key = ?',
    [key],
  );

  return row?.value ?? null;
}

/** Ghi một giá trị vào bảng `meta` (upsert). */
export async function setMeta(
  db: SQLiteDatabase,
  key: string,
  value: string,
): Promise<void> {
  await db.runAsync(
    'INSERT INTO meta(key, value) VALUES(?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value',
    [key, value],
  );
}
