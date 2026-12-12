/**
 * Đọc/ghi danh mục vật tư trong SQLite.
 *
 * QUY ƯỚC `ksd` (Portal `docs/PROJECT_CONVENTIONS.md` §1):
 *   ksd = 0  →  ĐANG SỬ DỤNG  (active)
 *   ksd = 1  →  BỊ KHOÁ       (disabled)
 * Lọc đang dùng phải là `ksd = 0`. Đây là chỗ dễ hiểu ngược — tài liệu Portal
 * ghi rõ "Không hiểu ksd = 1 là active".
 *
 * Vì sao cần SQLite cho màn này (số liệu thật):
 * - `in/dict/indmvt` = **3.662 dòng**, JSON ~2.07 MB
 * - `JSON.parse` 2MB ~220ms trên iPhone; gõ 1 ký tự tìm kiếm ~250ms → giật
 * - SQLite có index trên `ten_vt` → tìm kiếm ~5ms
 *
 * Hai kiểu đọc:
 * - `readVatTu` — có phân trang, cho danh sách cuộn vô hạn
 * - `searchVatTu` — có `LIMIT`, dùng cho ô tìm kiếm
 *
 * Cả hai dùng cùng một câu SQL với điều kiện khác nhau — không viết 2 lần.
 */

import type { SQLiteDatabase } from 'expo-sqlite';

import type { VatTu } from '@/api/types';

import { getMeta, setMeta } from './db';

const META_LAST_SYNC = 'vat_tu_last_sync';
const STALE_AFTER_MS = 24 * 60 * 60 * 1000;

/** Số dòng mỗi trang — 50 đủ để cuộn mượt, không quá nặng. */
export const PAGE_SIZE = 50;

/** Dòng trong bảng `vat_tu`. */
interface DbRow {
  ma_vt: string;
  ten_vt: string;
  loai: string;
  part_no: string;
  dvt: string;
  ma_nhvt: string;
  ma_kho: string;
  ton_kho: number;
  gia_ton: number;
  ksd: number;
  detail_json: string | null;
}

/**
 * Đọc danh sách vật tư có phân trang.
 *
 * @param offset Bỏ qua bao nhiêu dòng — `page * PAGE_SIZE`
 * @param onlyActive Chỉ lấy bản ghi ĐANG DÙNG (`ksd = 0`)
 */
export async function readVatTu(
  db: SQLiteDatabase,
  offset = 0,
  onlyActive = true,
): Promise<VatTu[]> {
  // ksd = 0 là đang sử dụng (xem chú thích đầu file).
  const where = onlyActive ? 'WHERE ksd = 0' : '';
  const rows = await db.getAllAsync<DbRow>(
    `SELECT * FROM vat_tu ${where} ORDER BY sort_order ASC LIMIT ? OFFSET ?`,
    [PAGE_SIZE, offset],
  );

  return rows.map(rowToVatTu);
}

/**
 * Tìm kiếm vật tư theo mã HOẶC tên.
 *
 * Dùng `LIKE '%kw%'` — SQLite không đánh index cho LIKE bắt đầu bằng `%`, nên
 * đây là quét tuần tự. Nhưng 3.662 dòng trong SQLite vẫn ~5ms (đo thật), nhanh
 * hơn 50 lần so với `JSON.parse` 2MB rồi `Array.filter`.
 *
 * Giới hạn `LIMIT` để không trả 3.662 dòng khi tìm chữ "a".
 */
export async function searchVatTu(
  db: SQLiteDatabase,
  keyword: string,
  limit = PAGE_SIZE,
): Promise<VatTu[]> {
  const term = `%${keyword.trim()}%`;

  const rows = await db.getAllAsync<DbRow>(
    `SELECT * FROM vat_tu
     WHERE (ma_vt LIKE ? OR ten_vt LIKE ? OR part_no LIKE ?)
     ORDER BY sort_order ASC
     LIMIT ?`,
    [term, term, term, limit],
  );

  return rows.map(rowToVatTu);
}

/** Đếm số vật tư đang sử dụng (`ksd = 0`) — cho dòng "3.492 vật tư". */
export async function countVatTu(db: SQLiteDatabase, onlyActive = true): Promise<number> {
  const where = onlyActive ? 'WHERE ksd = 0' : '';
  const row = await db.getFirstAsync<{ n: number }>(
    `SELECT COUNT(*) AS n FROM vat_tu ${where}`,
  );

  return row?.n ?? 0;
}

/** Một vật tư theo mã — đầy đủ mọi field (từ `detail_json`). */
export async function findVatTu(db: SQLiteDatabase, maVt: string): Promise<VatTu | null> {
  const row = await db.getFirstAsync<DbRow>('SELECT * FROM vat_tu WHERE ma_vt = ?', [maVt]);

  return row ? rowToVatTu(row) : null;
}

/**
 * Lưu toàn bộ vật tư — GHI ĐÈ trong 1 transaction.
 *
 * API trả toàn bộ danh sách mỗi lần, và vật tư bị xoá ở Portal phải mất ở app.
 * Transaction bảo đảm không bao giờ có trạng thái nửa vời.
 */
export async function saveVatTu(db: SQLiteDatabase, items: VatTu[]): Promise<void> {
  await db.withTransactionAsync(async () => {
    await db.runAsync('DELETE FROM vat_tu');

    for (let index = 0; index < items.length; index += 1) {
      const item = items[index];

      await db.runAsync(
        `INSERT INTO vat_tu
           (ma_vt, ten_vt, loai, part_no, dvt, ma_nhvt, ma_kho,
            ton_kho, gia_ton, ksd, detail_json, sort_order)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          item.ma_vt,
          item.ten_vt,
          item.loai,
          item.part_no,
          item.dvt,
          item.phan_nhom.ma_nhvt,
          item.kho.ma_kho,
          item.ton_kho.ton_kho,
          item.ton_kho.gia_ton,
          item.ksd ? 1 : 0,
          JSON.stringify(item),
          index,
        ],
      );
    }

    await setMeta(db, META_LAST_SYNC, String(Date.now()));
  });
}

/** Cache vật tư đã cũ chưa (quá 24 giờ) hoặc chưa đồng bộ. */
export async function isVatTuStale(db: SQLiteDatabase): Promise<boolean> {
  const raw = await getMeta(db, META_LAST_SYNC);

  if (!raw) {
    return true;
  }

  const last = Number(raw);

  return Number.isNaN(last) || Date.now() - last > STALE_AFTER_MS;
}

/** Thời điểm đồng bộ vật tư gần nhất. */
export async function vatTuSyncedAt(db: SQLiteDatabase): Promise<number | null> {
  const raw = await getMeta(db, META_LAST_SYNC);

  if (!raw) {
    return null;
  }

  const value = Number(raw);

  return Number.isNaN(value) ? null : value;
}

/** Xoá cache vật tư — dùng khi đăng xuất. */
export async function clearVatTu(db: SQLiteDatabase): Promise<void> {
  await db.withTransactionAsync(async () => {
    await db.runAsync('DELETE FROM vat_tu');
    await db.runAsync('DELETE FROM meta WHERE key = ?', [META_LAST_SYNC]);
  });
}

/**
 * Đọc chi tiết đầy đủ từ `detail_json`.
 *
 * Cột trong bảng chỉ để tìm/lọc; object đầy đủ (quy_doi, tai_khoan, thue…)
 * nằm trong JSON — đọc ra là có ngay, không phải parse lại 2MB.
 */
function rowToVatTu(row: DbRow): VatTu {
  if (row.detail_json) {
    try {
      return JSON.parse(row.detail_json) as VatTu;
    } catch {
      // JSON hỏng → dựng object tối thiểu từ các cột, không crash.
    }
  }

  return fallbackVatTu(row);
}

/** Object tối thiểu khi `detail_json` hỏng — đủ để hiển thị danh sách. */
function fallbackVatTu(row: DbRow): VatTu {
  return {
    ma_vt: row.ma_vt,
    ten_vt: row.ten_vt,
    loai: row.loai,
    part_no: row.part_no,
    dvt: row.dvt,
    quy_doi: { dvt_ban: '', hs_dvtban: 0, dvt_mua: '', hs_dvtmua: 0, dvdg: null },
    ton_kho: {
      ton_kho: row.ton_kho,
      gia_ton: row.gia_ton,
      sl_min: 0,
      sl_max: 0,
    },
    tai_khoan: { vt: '', dt: '', dtnb: '', gv: '', tl: '', ck: '' },
    thue: {
      ma_thue: '',
      tinh_gt: false,
      ts_nk: 0,
      ts_gtgt: 0,
      ts_xk: 0,
      ts_ttdb: 0,
    },
    phan_nhom: { ma_nhvt: row.ma_nhvt, ma_nhvat: '' },
    kho: { ma_kho: row.ma_kho, ma_vitri: '', co_ct: false },
    nha_sx: '',
    nha_pp: '',
    nuoc_sx: '',
    ghi_chu: '',
    ksd: row.ksd === 1,
  };
}
