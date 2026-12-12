/**
 * Bản WEB của dict repo — dùng localStorage thay SQLite.
 *
 * Vì sao: `expo-sqlite` bản web cần `wa-sqlite.wasm` mà Metro SDK 58 không
 * resolve được (xem `db.web.ts`). Cùng interface với `dictRepo.ts`.
 *
 * QUY ƯỚC `ksd` (Portal `docs/PROJECT_CONVENTIONS.md` §1):
 *   ksd = 0 / false  →  ĐANG SỬ DỤNG
 *   ksd = 1 / true   →  BỊ KHOÁ
 * Nên lọc "đang dùng" là `!item.ksd`.
 */

import type { DictConfig } from '@/api/dictConfigs';

/** Số dòng mỗi trang — khớp bản mobile. */
export const DICT_PAGE_SIZE = 50;

const KEY_PREFIX = 'portal_app:dict:';

/** Bóc mã công ty từ handle do `dictStore` truyền vào. */
function companyOf(handle: unknown): string {
  return (handle as { companyId?: string }).companyId ?? 'default';
}

function keyOf(handle: unknown, config: DictConfig): string {
  return `${KEY_PREFIX}${companyOf(handle)}:${config.key}`;
}

function readRaw(handle: unknown, config: DictConfig): Record<string, unknown>[] {
  try {
    const raw = localStorage.getItem(keyOf(handle, config));

    if (!raw) {
      return [];
    }

    const parsed = JSON.parse(raw) as Record<string, unknown>[];

    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

/** Lọc theo `ksd` khi danh mục có trường này. */
function isActive(item: Record<string, unknown>, config: DictConfig): boolean {
  // ksd = true là BỊ KHOÁ.
  return !config.hasKsd || !item.ksd;
}

/** Đọc một trang. */
export async function readDict(
  handle: unknown,
  config: DictConfig,
  offset = 0,
  onlyActive = true,
): Promise<Record<string, unknown>[]> {
  const all = readRaw(handle, config);
  const filtered = onlyActive ? all.filter((item) => isActive(item, config)) : all;

  return filtered.slice(offset, offset + DICT_PAGE_SIZE);
}

/** Tìm theo mã hoặc tên. */
export async function searchDict(
  handle: unknown,
  config: DictConfig,
  keyword: string,
  limit = DICT_PAGE_SIZE,
): Promise<Record<string, unknown>[]> {
  const term = keyword.trim().toLowerCase();

  if (!term) {
    return [];
  }

  return readRaw(handle, config)
    .filter((item) => {
      const code = String(item[config.codeField] ?? '').toLowerCase();
      const name = String(item[config.nameField] ?? '').toLowerCase();

      return code.includes(term) || name.includes(term);
    })
    .slice(0, limit);
}

/** Đếm số dòng đang dùng. */
export async function countDict(
  handle: unknown,
  config: DictConfig,
  onlyActive = true,
): Promise<number> {
  const all = readRaw(handle, config);

  return onlyActive ? all.filter((item) => isActive(item, config)).length : all.length;
}

/** Một dòng theo mã. */
export async function findDict(
  handle: unknown,
  config: DictConfig,
  code: string,
): Promise<Record<string, unknown> | null> {
  return (
    readRaw(handle, config).find(
      (item) => String(item[config.codeField] ?? '') === code,
    ) ?? null
  );
}

/** Lưu toàn bộ. */
export async function saveDict(
  handle: unknown,
  config: DictConfig,
  items: Record<string, unknown>[],
): Promise<void> {
  try {
    localStorage.setItem(keyOf(handle, config), JSON.stringify(items));
    localStorage.setItem(`${keyOf(handle, config)}:synced`, String(Date.now()));
  } catch {
    // Hết dung lượng (~5MB) hoặc bị chặn — bỏ qua, app vẫn dùng API.
  }
}

/** Cache đã cũ chưa. */
export async function isDictStale(
  handle: unknown,
  config: DictConfig,
): Promise<boolean> {
  try {
    const raw = localStorage.getItem(`${keyOf(handle, config)}:synced`);

    if (!raw) {
      return true;
    }

    return Date.now() - Number(raw) > 24 * 60 * 60 * 1000;
  } catch {
    return true;
  }
}

/** Thời điểm đồng bộ gần nhất. */
export async function dictSyncedAt(
  handle: unknown,
  config: DictConfig,
): Promise<number | null> {
  try {
    const raw = localStorage.getItem(`${keyOf(handle, config)}:synced`);

    return raw ? Number(raw) : null;
  } catch {
    return null;
  }
}

/** Xoá cache một danh mục. */
export async function clearDict(
  handle: unknown,
  config: DictConfig,
): Promise<void> {
  try {
    localStorage.removeItem(keyOf(handle, config));
    localStorage.removeItem(`${keyOf(handle, config)}:synced`);
  } catch {
    // bỏ qua
  }
}
