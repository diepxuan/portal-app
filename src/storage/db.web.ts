/**
 * Bản WEB của lớp SQLite — KHÔNG dùng SQLite.
 *
 * Vì sao có file này: bản web của `expo-sqlite` kéo theo `wa-sqlite.wasm`, và
 * Metro của Expo SDK 58 không resolve được wasm → bundle web chết:
 *
 *   Unable to resolve module ./wa-sqlite/wa-sqlite.wasm
 *
 * Import động (`import('./db')`) KHÔNG đủ — Metro vẫn phân tích tĩnh và gom
 * module vào bundle. Cách duy nhất chắc chắn là để Metro chọn file theo nền
 * tảng: `db.web.ts` thay cho `db.ts` khi build web.
 *
 * Web dùng localStorage — xem `menuStore.ts`. Các hàm dưới đây ném lỗi để
 * KHÔNG AI vô tình gọi SQLite trên web mà không biết.
 */

/** Web không có SQLite — luôn ném lỗi để phát hiện sớm nếu bị gọi nhầm. */
export async function openDatabase(_companyId: string | null): Promise<never> {
  throw new Error('SQLite không dùng được trên web — dùng menuStore (localStorage).');
}

export async function closeDatabase(_companyId: string | null): Promise<void> {
  // Không có gì để đóng — im lặng để luồng đăng xuất không lỗi.
}

export async function closeAllDatabases(): Promise<void> {
  // Không có gì để đóng.
}

export async function getMeta(_db: unknown, _key: string): Promise<null> {
  return null;
}

export async function setMeta(_db: unknown, _key: string, _value: string): Promise<void> {
  // Không lưu gì trên web.
}

export const SCHEMA_VERSION = 0;

export function databaseName(companyId: string | null): string {
  return `web_${companyId ?? 'default'}`;
}

// `any` để khớp chữ ký của `db.ts` khi module này được nạp thay thế.
export type SQLiteDatabase = any;
