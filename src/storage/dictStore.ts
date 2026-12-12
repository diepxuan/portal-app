/**
 * Trừu tượng nơi lưu danh mục — 2 backend như menu/vật tư.
 *
 * | Nền tảng | Backend | Vì sao |
 * |---|---|---|
 * | iOS / Android | SQLite (`dictRepo.ts`) | index, tìm nhanh, nhiều danh mục |
 * | Web | localStorage (`dictRepo.web.ts`) | `expo-sqlite` web cần wasm |
 *
 * Metro tự chọn `.web.ts` khi build web → bundle web không chạm `expo-sqlite`.
 */

import { Platform } from 'react-native';

import type { DictConfig } from '@/api/dictConfigs';

import { openDatabase } from './db';
import {
  clearDict as sqliteClearDict,
  countDict as sqliteCountDict,
  findDict as sqliteFindDict,
  isDictStale as sqliteIsDictStale,
  readDict as sqliteReadDict,
  saveDict as sqliteSaveDict,
  searchDict as sqliteSearchDict,
} from './dictRepo';

const useSqlite = Platform.OS !== 'web';

/** Handle tới store: SQLite ở mobile, mã công ty ở web. */
export type DictStore =
  | { kind: 'sqlite'; db: unknown }
  | { kind: 'web'; companyId: string };

/** Mở store cho công ty hiện tại. */
export async function openDictStore(companyId: string | null): Promise<DictStore> {
  if (!useSqlite) {
    return { kind: 'web', companyId: companyId ?? 'default' };
  }

  const db = await openDatabase(companyId);

  return { kind: 'sqlite', db };
}

/** Tham số cho repo tương ứng — web cần `companyId`, mobile cần db. */
function handleOf(store: DictStore): unknown {
  return store.kind === 'web'
    ? { companyId: store.companyId }
    : (store as { db: unknown }).db;
}

/** Đọc một trang danh mục. */
export async function readDictPage(
  store: DictStore,
  config: DictConfig,
  offset: number,
  onlyActive = true,
): Promise<Record<string, unknown>[]> {
  return sqliteReadDict(
    handleOf(store) as Parameters<typeof sqliteReadDict>[0],
    config,
    offset,
    onlyActive,
  );
}

/** Tìm theo mã/tên. */
export async function searchDictLocal(
  store: DictStore,
  config: DictConfig,
  keyword: string,
  limit?: number,
): Promise<Record<string, unknown>[]> {
  return sqliteSearchDict(
    handleOf(store) as Parameters<typeof sqliteSearchDict>[0],
    config,
    keyword,
    limit,
  );
}

/** Đếm số dòng đang dùng. */
export async function countDictLocal(
  store: DictStore,
  config: DictConfig,
  onlyActive = true,
): Promise<number> {
  return sqliteCountDict(
    handleOf(store) as Parameters<typeof sqliteCountDict>[0],
    config,
    onlyActive,
  );
}

/** Một dòng theo mã. */
export async function findDictLocal(
  store: DictStore,
  config: DictConfig,
  code: string,
): Promise<Record<string, unknown> | null> {
  return sqliteFindDict(
    handleOf(store) as Parameters<typeof sqliteFindDict>[0],
    config,
    code,
  );
}

/** Lưu toàn bộ danh mục. */
export async function saveDictLocal(
  store: DictStore,
  config: DictConfig,
  items: Record<string, unknown>[],
): Promise<void> {
  await sqliteSaveDict(
    handleOf(store) as Parameters<typeof sqliteSaveDict>[0],
    config,
    items,
  );
}

/** Cache đã cũ chưa. */
export async function isDictCacheStale(
  store: DictStore,
  config: DictConfig,
): Promise<boolean> {
  return sqliteIsDictStale(
    handleOf(store) as Parameters<typeof sqliteIsDictStale>[0],
    config,
  );
}

/** Xoá cache một danh mục. */
export async function clearDictLocal(
  store: DictStore,
  config: DictConfig,
): Promise<void> {
  await sqliteClearDict(
    handleOf(store) as Parameters<typeof sqliteClearDict>[0],
    config,
  );
}
