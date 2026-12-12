/**
 * Trừu tượng nơi lưu vật tư — 2 backend như menu.
 *
 * | Nền tảng | Backend | Vì sao |
 * |---|---|---|
 * | iOS / Android | SQLite (`vatTuRepo.ts`) | Có index, tìm 3.662 dòng ~5ms |
 * | Web | localStorage (`vatTuRepo.web.ts`) | `expo-sqlite` web cần wasm, Metro SDK 58 không resolve |
 *
 * Metro tự chọn `vatTuRepo.web.ts` khi build web → bundle web không chạm
 * `expo-sqlite`. Nhờ vậy import tĩnh ở đây là an toàn.
 */

import { Platform } from 'react-native';

import type { VatTu } from '@/api/types';

import { openDatabase } from './db';
import {
  clearVatTu as sqliteClearVatTu,
  countVatTu as sqliteCountVatTu,
  findVatTu as sqliteFindVatTu,
  isVatTuStale as sqliteIsVatTuStale,
  readVatTu as sqliteReadVatTu,
  saveVatTu as sqliteSaveVatTu,
  searchVatTu as sqliteSearchVatTu,
} from './vatTuRepo';

/** Web không dùng SQLite — xem giải thích đầu file. */
const useSqlite = Platform.OS !== 'web';

/**
 * Handle tới store.
 *
 * Mobile: `{ db }` — SQLiteDatabase thật.
 * Web: `{ companyId }` — repo web đọc localStorage theo khoá công ty.
 */
export type VatTuStore =
  | { kind: 'sqlite'; db: unknown }
  | { kind: 'web'; companyId: string };

/** Mở store cho công ty hiện tại. */
export async function openVatTuStore(companyId: string | null): Promise<VatTuStore> {
  if (!useSqlite) {
    return { kind: 'web', companyId: companyId ?? 'default' };
  }

  const db = await openDatabase(companyId);

  return { kind: 'sqlite', db };
}

/**
 * Repo interface — hai backend cùng hợp đồng nhưng tham số `handle` khác nhau.
 *
 * Ép kiểu `as never` sẽ che mất lỗi thật, nên tách 2 nhánh gọi rõ ràng. Mỗi
 * hàm dưới đây chỉ có 2 dòng: nhánh web và nhánh SQLite.
 */

/** Đọc một trang vật tư. */
export async function readVatTuPage(
  store: VatTuStore,
  offset: number,
  onlyActive = true,
): Promise<VatTu[]> {
  if (store.kind === 'web') {
    // Metro đã thay `vatTuRepo` bằng `vatTuRepo.web.ts` khi build web.
    return sqliteReadVatTu(
      { companyId: store.companyId } as unknown as Parameters<typeof sqliteReadVatTu>[0],
      offset,
      onlyActive,
    );
  }

  return sqliteReadVatTu(
    store.db as Parameters<typeof sqliteReadVatTu>[0],
    offset,
    onlyActive,
  );
}

/** Tìm kiếm vật tư. */
export async function searchVatTuLocal(
  store: VatTuStore,
  keyword: string,
  limit?: number,
): Promise<VatTu[]> {
  if (store.kind === 'web') {
    return sqliteSearchVatTu(
      { companyId: store.companyId } as unknown as Parameters<typeof sqliteSearchVatTu>[0],
      keyword,
      limit,
    );
  }

  return sqliteSearchVatTu(
    store.db as Parameters<typeof sqliteSearchVatTu>[0],
    keyword,
    limit,
  );
}

/** Đếm tổng số vật tư. */
export async function countVatTuLocal(
  store: VatTuStore,
  onlyActive = true,
): Promise<number> {
  if (store.kind === 'web') {
    return sqliteCountVatTu(
      { companyId: store.companyId } as unknown as Parameters<typeof sqliteCountVatTu>[0],
      onlyActive,
    );
  }

  return sqliteCountVatTu(
    store.db as Parameters<typeof sqliteCountVatTu>[0],
    onlyActive,
  );
}

/** Một vật tư theo mã. */
export async function findVatTuLocal(
  store: VatTuStore,
  maVt: string,
): Promise<VatTu | null> {
  if (store.kind === 'web') {
    return sqliteFindVatTu(
      { companyId: store.companyId } as unknown as Parameters<typeof sqliteFindVatTu>[0],
      maVt,
    );
  }

  return sqliteFindVatTu(
    store.db as Parameters<typeof sqliteFindVatTu>[0],
    maVt,
  );
}

/** Lưu toàn bộ danh sách. */
export async function saveVatTuLocal(
  store: VatTuStore,
  items: VatTu[],
): Promise<void> {
  if (store.kind === 'web') {
    await sqliteSaveVatTu(
      { companyId: store.companyId } as unknown as Parameters<typeof sqliteSaveVatTu>[0],
      items,
    );
    return;
  }

  await sqliteSaveVatTu(
    store.db as Parameters<typeof sqliteSaveVatTu>[0],
    items,
  );
}

/** Cache đã cũ chưa. */
export async function isVatTuCacheStale(store: VatTuStore): Promise<boolean> {
  if (store.kind === 'web') {
    return sqliteIsVatTuStale(
      { companyId: store.companyId } as unknown as Parameters<typeof sqliteIsVatTuStale>[0],
    );
  }

  return sqliteIsVatTuStale(
    store.db as Parameters<typeof sqliteIsVatTuStale>[0],
  );
}

/** Xoá cache. */
export async function clearVatTuLocal(store: VatTuStore): Promise<void> {
  if (store.kind === 'web') {
    await sqliteClearVatTu(
      { companyId: store.companyId } as unknown as Parameters<typeof sqliteClearVatTu>[0],
    );
    return;
  }

  await sqliteClearVatTu(
    store.db as Parameters<typeof sqliteClearVatTu>[0],
  );
}
