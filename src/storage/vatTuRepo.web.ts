/**
 * Bản WEB của vật tư repo — dùng localStorage thay SQLite.
 *
 * QUY ƯỚC `ksd` (Portal `docs/PROJECT_CONVENTIONS.md` §1):
 *   ksd = 0 / false  →  ĐANG SỬ DỤNG
 *   ksd = 1 / true   →  BỊ KHOÁ
 * Nên lọc đang dùng là `!item.ksd` — KHÔNG phải `item.ksd`.
 *
 * Vì sao: `expo-sqlite` bản web cần `wa-sqlite.wasm` mà Metro SDK 58 không
 * resolve được (xem `db.web.ts`). Web dùng localStorage, cùng interface với
 * bản mobile (`vatTuRepo.ts`).
 *
 * Vì sao KHÔNG phân trang trên web: localStorage là API đồng bộ, đọc cả mảng
 * 2.07 MB một lần — chấp nhận được vì web chỉ để xem nhanh khi phát triển,
 * nền tảng chính là iPhone (dùng SQLite có index).
 */

import type { VatTu } from '@/api/types';

/** Số dòng mỗi trang — khớp bản mobile để UI không lệch. */
export const PAGE_SIZE = 50;

const KEY_PREFIX = 'portal_app:vat_tu:';

/** Khoá theo công ty — tránh lẫn dữ liệu giữa các công ty. */
function keyOf(companyId: string): string {
  return `${KEY_PREFIX}${companyId}`;
}

/**
 * Bóc mã công ty từ handle do `vatTuStore` truyền vào.
 *
 * Nhận `unknown` để chữ ký KHỚP với bản mobile (`db: SQLiteDatabase`) —
 * TypeScript resolve theo `vatTuRepo.ts` nên nơi gọi luôn truyền đúng kiểu.
 */
function companyOf(handle: unknown): string {
  const value = (handle as { companyId?: string }).companyId;

  return value ?? 'default';
}

function readRaw(handle: unknown): VatTu[] {
  try {
    const raw = localStorage.getItem(keyOf(companyOf(handle)));

    if (!raw) {
      return [];
    }

    const parsed = JSON.parse(raw) as VatTu[];

    return Array.isArray(parsed) ? parsed : [];
  } catch {
    // localStorage bị chặn hoặc JSON hỏng → coi như rỗng.
    return [];
  }
}

/** Đọc một trang vật tư. Web đọc cả mảng rồi cắt — chấp nhận được. */
export async function readVatTu(
  handle: unknown,
  offset = 0,
  onlyActive = true,
): Promise<VatTu[]> {
  const all = readRaw(handle);
  // ksd = false là đang sử dụng (xem chú thích đầu file).
  const filtered = onlyActive ? all.filter((item) => !item.ksd) : all;

  return filtered.slice(offset, offset + PAGE_SIZE);
}

/** Tìm kiếm theo mã / tên / part number. */
export async function searchVatTu(
  handle: unknown,
  keyword: string,
  limit = PAGE_SIZE,
): Promise<VatTu[]> {
  const term = keyword.trim().toLowerCase();

  if (!term) {
    return [];
  }

  const all = readRaw(handle);

  return all
    .filter(
      (item) =>
        item.ma_vt.toLowerCase().includes(term) ||
        item.ten_vt.toLowerCase().includes(term) ||
        (item.part_no ?? '').toLowerCase().includes(term),
    )
    .slice(0, limit);
}

/** Đếm tổng số vật tư đang dùng. */
export async function countVatTu(handle: unknown, onlyActive = true): Promise<number> {
  const all = readRaw(handle);

  // ksd = false là đang sử dụng.
  return onlyActive ? all.filter((item) => !item.ksd).length : all.length;
}

/** Một vật tư theo mã. */
export async function findVatTu(handle: unknown, maVt: string): Promise<VatTu | null> {
  return readRaw(handle).find((item) => item.ma_vt === maVt) ?? null;
}

/** Lưu toàn bộ — ghi đè. */
export async function saveVatTu(handle: unknown, items: VatTu[]): Promise<void> {
  try {
    localStorage.setItem(keyOf(companyOf(handle)), JSON.stringify(items));
    localStorage.setItem(`${keyOf(companyOf(handle))}:synced`, String(Date.now()));
  } catch {
    // Hết dung lượng (~5MB) hoặc bị chặn — bỏ qua, app vẫn dùng API.
  }
}

/** Cache đã cũ chưa. */
export async function isVatTuStale(handle: unknown): Promise<boolean> {
  try {
    const raw = localStorage.getItem(`${keyOf(companyOf(handle))}:synced`);

    if (!raw) {
      return true;
    }

    return Date.now() - Number(raw) > 24 * 60 * 60 * 1000;
  } catch {
    return true;
  }
}

/** Thời điểm đồng bộ gần nhất. */
export async function vatTuSyncedAt(handle: unknown): Promise<number | null> {
  try {
    const raw = localStorage.getItem(`${keyOf(companyOf(handle))}:synced`);

    return raw ? Number(raw) : null;
  } catch {
    return null;
  }
}

/** Xoá cache. */
export async function clearVatTu(handle: unknown): Promise<void> {
  try {
    localStorage.removeItem(keyOf(companyOf(handle)));
    localStorage.removeItem(`${keyOf(companyOf(handle))}:synced`);
  } catch {
    // bỏ qua
  }
}
