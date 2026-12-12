/**
 * Màn hình danh mục GENERIC — dùng chung cho 11 danh mục.
 *
 * Không viết 11 màn riêng: mọi danh mục có cùng thao tác (liệt kê, tìm, lọc
 * `ksd`, xem chi tiết). Khác nhau chỉ ở `DictConfig` — tiêu đề, field mã/tên,
 * danh sách dòng chi tiết.
 *
 * Thêm danh mục mới = thêm 1 object vào `DICT_CONFIGS` + 1 file route 5 dòng.
 * Không sửa màn hình này.
 *
 * QUY ƯỚC `ksd` (Portal `docs/PROJECT_CONVENTIONS.md` §1):
 *   ksd = 0 → ĐANG SỬ DỤNG · ksd = 1 → BỊ KHOÁ
 */

import { useCallback, useEffect, useRef, useState } from 'react';
import {
  ActivityIndicator,
  FlatList,
  Pressable,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import type { DictConfig, DictDetailField } from '@/api/dictConfigs';
import { fetchDict } from '@/api/dict';
import { BackButton } from '@/components/BackButton';
import { useAuth } from '@/hooks/useAuth';
import {
  countDictLocal,
  openDictStore,
  readDictPage,
  searchDictLocal,
  type DictStore,
} from '@/storage/dictStore';
import { syncDict } from '@/storage/dictSync';
import { DICT_PAGE_SIZE } from '@/storage/dictRepo';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

/** Chờ 300ms sau khi ngừng gõ mới query. */
const SEARCH_DEBOUNCE_MS = 300;

type Row = Record<string, unknown>;

/**
 * Store có dùng được không.
 *
 * `kind: 'none'` = thiếu native module SQLite trên bản build này. Nơi gọi phải
 * chuyển sang dùng API trực tiếp thay vì crash.
 */
function isUsable(store: DictStore | null): store is DictStore {
  return store !== null && store.kind !== 'none';
}

export function DictListScreen({ config }: { config: DictConfig }) {
  const { token, companyId } = useAuth();
  const storeRef = useRef<DictStore | null>(null);

  const [items, setItems] = useState<Row[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [syncing, setSyncing] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const [selected, setSelected] = useState<Row | null>(null);
  const [hasMore, setHasMore] = useState(true);

  const debounceRef = useRef<ReturnType<typeof setTimeout> | null>(null);

  /** Nạp một trang. `reset` = xoá danh sách cũ (khi đổi từ khoá). */
  const loadPage = useCallback(
    async (offset: number, keyword: string, reset: boolean) => {
      const store = storeRef.current;

      if (!isUsable(store)) {
        return;
      }

      try {
        const rows = keyword.trim()
          ? await searchDictLocal(store, config, keyword, DICT_PAGE_SIZE)
          : await readDictPage(store, config, offset);

        setItems((prev) => (reset ? rows : [...prev, ...rows]));

        if (!keyword.trim()) {
          setHasMore(rows.length === DICT_PAGE_SIZE);
        }
      } catch (loadError) {
        setError(
          loadError instanceof Error ? loadError.message : 'Không đọc được dữ liệu.',
        );
      } finally {
        setLoading(false);
      }
    },
    [config],
  );

  // Khởi tạo: mở store, đọc trang đầu, đồng bộ nếu cũ.
  useEffect(() => {
    let cancelled = false;

    (async () => {
      if (!token) {
        return;
      }

      try {
        const store = await openDictStore(companyId);

        if (cancelled) {
          return;
        }

        storeRef.current = store;

        /*
         * Không có backend (thiếu native module SQLite) → KHÔNG crash: đồng bộ
         * thẳng từ API rồi hiện kết quả, chỉ là mất cache offline.
         */
        if (!isUsable(store)) {
          setSyncing(true);
          setLoading(false);

          const result = await syncDict(store, config, token, true);

          if (cancelled) {
            return;
          }

          if (result.status === 'ok') {
            // Không có store để đọc lại — gọi API trực tiếp để hiện.
            const items = await fetchDict(token, config.endpoint);

            if (cancelled) {
              return;
            }

            setItems(items);
            setTotal(items.length);
            setHasMore(items.length === DICT_PAGE_SIZE);
          } else if (result.status === 'failed') {
            setError(result.message);
          }

          return;
        }

        const [count, firstPage] = await Promise.all([
          countDictLocal(store, config),
          readDictPage(store, config, 0),
        ]);

        if (cancelled) {
          return;
        }

        setTotal(count);
        setItems(firstPage);
        setHasMore(firstPage.length === DICT_PAGE_SIZE);
        setLoading(false);

        // Chưa có cache → phải tải (lần đầu). Có cache → đồng bộ nền.
        const empty = count === 0;

        if (empty) {
          setSyncing(true);
        }

        const result = await syncDict(store, config, token);

        if (cancelled) {
          return;
        }

        if (result.status === 'ok') {
          const [newCount, newFirst] = await Promise.all([
            countDictLocal(store, config),
            readDictPage(store, config, 0),
          ]);

          if (cancelled) {
            return;
          }

          setTotal(newCount);
          setItems(newFirst);
          setHasMore(newFirst.length === DICT_PAGE_SIZE);
          setError(null);
        } else if (result.status === 'failed' && empty) {
          setError(result.message);
        }
      } catch (initError) {
        if (!cancelled) {
          setError(
            initError instanceof Error
              ? initError.message
              : 'Không mở được dữ liệu lưu sẵn.',
          );
          setLoading(false);
        }
      } finally {
        if (!cancelled) {
          setSyncing(false);
        }
      }
    })();

    return () => {
      cancelled = true;
    };
  }, [token, companyId, config]);

  // Đổi khoá tìm kiếm → debounce rồi query.
  useEffect(() => {
    if (!isUsable(storeRef.current)) {
      return;
    }

    if (debounceRef.current) {
      clearTimeout(debounceRef.current);
    }

    debounceRef.current = setTimeout(() => {
      setLoading(true);
      void loadPage(0, search, true);
    }, SEARCH_DEBOUNCE_MS);

    return () => {
      if (debounceRef.current) {
        clearTimeout(debounceRef.current);
      }
    };
  }, [search, loadPage]);

  function renderItem({ item }: { item: Row }) {
    const code = String(item[config.codeField] ?? '');
    const name = String(item[config.nameField] ?? '');
    const side = config.sideField ? String(item[config.sideField] ?? '') : '';

    return (
      <Pressable
        accessibilityRole="button"
        accessibilityLabel={`Chi tiết ${name || code}`}
        onPress={() => setSelected(item)}
        style={({ pressed }) => [styles.row, pressed && styles.rowPressed]}
      >
        <View style={styles.rowMain}>
          <Text style={styles.code} numberOfLines={1}>
            {code}
          </Text>
          <Text style={styles.name} numberOfLines={2}>
            {name || '—'}
          </Text>
        </View>

        <View style={styles.rowRight}>
          {side ? <Text style={styles.side}>{side}</Text> : null}
          <Text style={styles.chevron}>›</Text>
        </View>
      </Pressable>
    );
  }

  const summary = search.trim()
    ? `${items.length} kết quả cho "${search.trim()}"`
    : config.hasKsd
      ? `${total.toLocaleString('vi-VN')} đang sử dụng`
      : `${total.toLocaleString('vi-VN')} bản ghi`;

  return (
    <SafeAreaView style={styles.safe}>
      <View style={styles.header}>
        <BackButton />
        <Text style={styles.title}>{config.title}</Text>
        <Text style={styles.subtitle}>{summary}</Text>
      </View>

      <View style={styles.searchWrap}>
        <TextInput
          value={search}
          onChangeText={setSearch}
          placeholder="Tìm theo mã hoặc tên"
          placeholderTextColor={colors.secondary}
          style={styles.search}
          autoCorrect={false}
          autoCapitalize="none"
          returnKeyType="search"
        />
        {syncing ? (
          <View style={styles.syncRow}>
            <ActivityIndicator color={colors.primary} size="small" />
            <Text style={styles.syncText}>Đang tải danh mục…</Text>
          </View>
        ) : null}
      </View>

      {loading ? (
        <View style={styles.centered}>
          <ActivityIndicator color={colors.primary} />
          <Text style={styles.centeredText}>Đang đọc dữ liệu…</Text>
        </View>
      ) : error ? (
        <View style={styles.centered}>
          <Text style={styles.errorText}>{error}</Text>
          <Pressable
            onPress={() => {
              setError(null);
              setLoading(true);
              void loadPage(0, search, true);
            }}
            style={styles.retry}
          >
            <Text style={styles.retryText}>Thử lại</Text>
          </Pressable>
        </View>
      ) : items.length === 0 ? (
        <View style={styles.centered}>
          <Text style={styles.centeredText}>Không có dữ liệu phù hợp.</Text>
        </View>
      ) : (
        <FlatList
          data={items}
          keyExtractor={(item) => String(item[config.codeField] ?? '')}
          renderItem={renderItem}
          contentContainerStyle={styles.list}
          onEndReached={() => {
            if (hasMore && !search.trim()) {
              void loadPage(items.length, '', false);
            }
          }}
          onEndReachedThreshold={0.4}
        />
      )}

      {selected ? (
        <DetailSheet config={config} item={selected} onClose={() => setSelected(null)} />
      ) : null}
    </SafeAreaView>
  );
}

/** Bottom sheet chi tiết — dựng dòng từ `config.details`. */
function DetailSheet({
  config,
  item,
  onClose,
}: {
  config: DictConfig;
  item: Row;
  onClose: () => void;
}) {
  const title = String(item[config.nameField] ?? item[config.codeField] ?? '');

  return (
    <View style={styles.sheetBackdrop}>
      <Pressable style={styles.backdropPress} onPress={onClose} accessibilityLabel="Đóng" />

      <View style={styles.sheet}>
        <View style={styles.sheetHeader}>
          <Text style={styles.sheetTitle} numberOfLines={2}>
            {title}
          </Text>
          <Pressable onPress={onClose} style={styles.sheetClose}>
            <Text style={styles.sheetCloseText}>Đóng</Text>
          </Pressable>
        </View>

        <FlatList
          data={config.details}
          keyExtractor={(field) => field.path}
          contentContainerStyle={styles.sheetBody}
          renderItem={({ item: field }) => (
            <View style={styles.detailRow}>
              <Text style={styles.detailLabel}>{field.label}</Text>
              <Text style={[styles.detailValue, field.mono && styles.detailMono]}>
                {formatField(item, field)}
              </Text>
            </View>
          )}
        />
      </View>
    </View>
  );
}

/** Đọc giá trị theo `path` (hỗ trợ lồng `a.b`), định dạng theo `field`. */
function formatField(item: Row, field: DictDetailField): string {
  const raw = field.path.split('.').reduce<unknown>((acc, key) => {
    if (acc && typeof acc === 'object') {
      return (acc as Record<string, unknown>)[key];
    }

    return undefined;
  }, item);

  if (raw === null || raw === undefined || raw === '') {
    return '—';
  }

  if (field.bool) {
    // ksd = true là BỊ KHOÁ — nhãn phải phản ánh đúng.
    if (field.path === 'ksd') {
      return raw ? 'Đã khoá sử dụng' : 'Đang sử dụng';
    }

    return raw ? 'Có' : 'Không';
  }

  if (field.number && typeof raw === 'number') {
    return raw.toLocaleString('vi-VN');
  }

  return String(raw);
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.neutral },
  header: { paddingHorizontal: spacing.lg, paddingTop: spacing.md, gap: spacing.xs },
  title: {
    fontSize: fontSize['2xl'],
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
    marginTop: spacing.sm,
  },
  subtitle: { fontSize: fontSize.xs, color: colors.secondary },
  searchWrap: { paddingHorizontal: spacing.lg, paddingVertical: spacing.md },
  search: {
    borderWidth: 1,
    borderColor: colors.border,
    backgroundColor: colors.surface,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.md,
    fontSize: fontSize.sm,
    color: colors.onSurface,
  },
  syncRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
    marginTop: spacing.xs,
    paddingHorizontal: spacing.xs,
  },
  syncText: { fontSize: fontSize.xs, color: colors.secondary },
  list: { paddingBottom: spacing.xxl },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    borderBottomWidth: 1,
    borderBottomColor: colors.border,
    backgroundColor: colors.surface,
    paddingHorizontal: spacing.lg,
    paddingVertical: spacing.md,
  },
  rowPressed: { backgroundColor: colors.selectedBg },
  rowMain: { flex: 1, gap: 2 },
  code: { fontSize: fontSize.xs, color: colors.secondary, fontFamily: 'monospace' },
  name: { fontSize: fontSize.sm, color: colors.onSurface },
  rowRight: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
  side: { fontSize: fontSize.xs, color: colors.secondary },
  chevron: { fontSize: fontSize.lg, color: colors.secondary },
  centered: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: spacing.md,
    padding: spacing.xl,
  },
  centeredText: { fontSize: fontSize.sm, color: colors.secondary },
  errorText: { fontSize: fontSize.sm, color: colors.error, textAlign: 'center' },
  retry: {
    borderWidth: 1,
    borderColor: colors.primary,
    borderRadius: radius.md,
    paddingHorizontal: spacing.lg,
    paddingVertical: spacing.sm,
  },
  retryText: { fontSize: fontSize.sm, color: colors.primary, fontWeight: fontWeight.medium },
  sheetBackdrop: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    backgroundColor: 'rgba(17, 24, 39, 0.45)',
    justifyContent: 'flex-end',
  },
  backdropPress: { flex: 1 },
  sheet: {
    backgroundColor: colors.surface,
    borderTopLeftRadius: radius.lg,
    borderTopRightRadius: radius.lg,
    maxHeight: '80%',
  },
  sheetHeader: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: spacing.md,
    paddingHorizontal: spacing.lg,
    paddingTop: spacing.lg,
    paddingBottom: spacing.md,
    borderBottomWidth: 1,
    borderBottomColor: colors.border,
  },
  sheetTitle: {
    flex: 1,
    fontSize: fontSize.lg,
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  sheetClose: {
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs,
    borderRadius: radius.md,
    backgroundColor: colors.neutral,
  },
  sheetCloseText: { fontSize: fontSize.sm, color: colors.primary, fontWeight: fontWeight.medium },
  sheetBody: { padding: spacing.lg, gap: spacing.md, paddingBottom: spacing.xxl },
  detailRow: { gap: 2 },
  detailLabel: { fontSize: fontSize.xs, color: colors.secondary },
  detailValue: { fontSize: fontSize.sm, color: colors.onSurface },
  detailMono: { fontFamily: 'monospace' },
});
