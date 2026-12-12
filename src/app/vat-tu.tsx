/**
 * Màn hình danh mục vật tư — 3.662 dòng, tìm kiếm local bằng SQLite.
 *
 * Nguồn: `GET /api/v1/in/dict/indmvt` (`In/Dict/IndmvtController.php`).
 * Cấu trúc field: `Http/Resources/V1/In/Dict/IndmvtResource.php`.
 *
 * Chiến lược:
 * 1. Đọc SQLite trang đầu (50 dòng) → hiện NGAY
 * 2. Cache cũ (>24h) → đồng bộ nền (2.07 MB — chỉ khi cần)
 * 3. Gõ tìm kiếm → query SQLite (~5ms), có debounce 300ms
 * 4. Chạm một dòng → mở modal chi tiết đầy đủ (từ `detail_json`)
 *
 * Vì sao không tải hết 3.662 dòng vào state: 2.07 MB trong RAM + re-render
 * toàn bộ danh sách sẽ giật. Phân trang 50 dòng, cuộn tới đâu tải tới đó.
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

import type { VatTu } from '@/api/types';
import { BackButton } from '@/components/BackButton';
import { useAuth } from '@/hooks/useAuth';
import { PAGE_SIZE } from '@/storage/vatTuRepo';
import {
  countVatTuLocal,
  findVatTuLocal,
  openVatTuStore,
  readVatTuPage,
  searchVatTuLocal,
  type VatTuStore,
} from '@/storage/vatTuStore';
import { syncVatTu } from '@/storage/vatTuSync';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

/** Chờ 300ms sau khi ngừng gõ mới query — tránh query mỗi ký tự. */
const SEARCH_DEBOUNCE_MS = 300;

export default function VatTuScreen() {
  const { token, companyId } = useAuth();

  const storeRef = useRef<VatTuStore | null>(null);

  const [items, setItems] = useState<VatTu[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [syncing, setSyncing] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const [selected, setSelected] = useState<VatTu | null>(null);
  /** Đã tải hết chưa — chặn gọi thêm khi cuối danh sách. */
  const [hasMore, setHasMore] = useState(true);

  const debounceRef = useRef<ReturnType<typeof setTimeout> | null>(null);

  /**
   * Nạp dữ liệu theo `offset`.
   *
   * @param reset `true` = xoá danh sách cũ (khi đổi từ khoá tìm kiếm)
   */
  const loadPage = useCallback(
    async (offset: number, keyword: string, reset: boolean) => {
      const store = storeRef.current;

      if (!store) {
        return;
      }

      try {
        const rows = keyword.trim()
          ? await searchVatTuLocal(store, keyword, PAGE_SIZE)
          : await readVatTuPage(store, offset);

        setItems((prev) => (reset ? rows : [...prev, ...rows]));

        // Không còn dòng nào mới → đã hết (chỉ áp dụng khi không tìm kiếm).
        if (!keyword.trim()) {
          setHasMore(rows.length === PAGE_SIZE);
        }
      } catch (loadError) {
        setError(
          loadError instanceof Error
            ? loadError.message
            : 'Không đọc được dữ liệu lưu sẵn.',
        );
      } finally {
        setLoading(false);
      }
    },
    [],
  );

  // Khởi tạo: mở DB, đọc trang đầu, đồng bộ nếu cũ.
  useEffect(() => {
    let cancelled = false;

    (async () => {
      if (!token) {
        return;
      }

      try {
        const store = await openVatTuStore(companyId);

        if (cancelled) {
          return;
        }

        storeRef.current = store;

        const [count, firstPage] = await Promise.all([
          countVatTuLocal(store),
          readVatTuPage(store, 0),
        ]);

        if (cancelled) {
          return;
        }

        setTotal(count);
        setItems(firstPage);
        setHasMore(firstPage.length === PAGE_SIZE);
        setLoading(false);

        // Chưa có cache → phải tải (lần đầu, ~6s với 2.07 MB).
        // Có cache cũ → đồng bộ nền, không chặn UI.
        const needsSync = count === 0;

        if (needsSync) {
          setSyncing(true);
        }

        const result = await syncVatTu(store, token);

        if (cancelled) {
          return;
        }

        if (result.status === 'ok') {
          const [newCount, newFirst] = await Promise.all([
            countVatTuLocal(store),
            readVatTuPage(store, 0),
          ]);

          if (cancelled) {
            return;
          }

          setTotal(newCount);
          setItems(newFirst);
          setHasMore(newFirst.length === PAGE_SIZE);
          setError(null);
        } else if (result.status === 'failed' && count === 0) {
          // Chưa có cache VÀ API lỗi → màn trắng là đúng, phải báo.
          setError(result.message);
        }
        // API lỗi nhưng đã có cache → giữ cache, không báo lỗi gay gắt.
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
  }, [token, companyId]);

  // Đổi khoá tìm kiếm → debounce rồi query.
  useEffect(() => {
    if (!storeRef.current) {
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

  /** Mở modal chi tiết — đọc từ `detail_json` để có đầy đủ field. */
  async function openDetail(item: VatTu) {
    const store = storeRef.current;
    const full = store ? await findVatTuLocal(store, item.ma_vt) : null;

    setSelected(full ?? item);
  }

  function renderItem({ item }: { item: VatTu }) {
    return (
      <Pressable
        accessibilityRole="button"
        accessibilityLabel={`Chi tiết ${item.ten_vt}`}
        onPress={() => openDetail(item)}
        style={({ pressed }) => [styles.row, pressed && styles.rowPressed]}
      >
        <View style={styles.rowMain}>
          <Text style={styles.code} numberOfLines={1}>
            {item.ma_vt}
          </Text>
          <Text style={styles.name} numberOfLines={2}>
            {item.ten_vt}
          </Text>
        </View>

        <View style={styles.rowRight}>
          <Text style={styles.dvt}>{item.dvt || '—'}</Text>
          <Text style={styles.chevron}>›</Text>
        </View>
      </Pressable>
    );
  }

  const summary = search.trim()
    ? `${items.length} kết quả cho "${search.trim()}"`
    : `${total.toLocaleString('vi-VN')} vật tư đang sử dụng`;

  return (
    <SafeAreaView style={styles.safe}>
      <View style={styles.header}>
        <BackButton />
        <Text style={styles.title}>Danh mục vật tư</Text>
        <Text style={styles.subtitle}>{summary}</Text>
      </View>

      <View style={styles.searchWrap}>
        <TextInput
          value={search}
          onChangeText={setSearch}
          placeholder="Tìm theo mã, tên hoặc part number"
          placeholderTextColor={colors.secondary}
          style={styles.search}
          autoCorrect={false}
          autoCapitalize="none"
          returnKeyType="search"
        />
        {syncing ? (
          <View style={styles.syncRow}>
            <ActivityIndicator color={colors.primary} size="small" />
            <Text style={styles.syncText}>Đang tải danh mục (2 MB)…</Text>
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
          <Text style={styles.centeredText}>Không có vật tư phù hợp.</Text>
        </View>
      ) : (
        <FlatList
          data={items}
          keyExtractor={(item) => item.ma_vt}
          renderItem={renderItem}
          contentContainerStyle={styles.list}
          // Cuộn gần cuối → tải thêm 50 dòng (chỉ khi không tìm kiếm).
          onEndReached={() => {
            if (hasMore && !search.trim()) {
              void loadPage(items.length, '', false);
            }
          }}
          onEndReachedThreshold={0.4}
        />
      )}

      {selected ? (
        <DetailSheet item={selected} onClose={() => setSelected(null)} />
      ) : null}
    </SafeAreaView>
  );
}

/** Bottom sheet chi tiết — hiển thị đầy đủ field nhóm theo mục. */
function DetailSheet({ item, onClose }: { item: VatTu; onClose: () => void }) {
  return (
    <View style={styles.sheetBackdrop}>
      <Pressable style={styles.backdropPress} onPress={onClose} accessibilityLabel="Đóng" />

      <View style={styles.sheet}>
        <View style={styles.sheetHeader}>
          <Text style={styles.sheetTitle} numberOfLines={2}>
            {item.ten_vt}
          </Text>
          <Pressable onPress={onClose} style={styles.sheetClose}>
            <Text style={styles.sheetCloseText}>Đóng</Text>
          </Pressable>
        </View>

        <FlatList
          data={detailRows(item)}
          keyExtractor={(row) => row.label}
          contentContainerStyle={styles.sheetBody}
          renderItem={({ item: row }) => (
            <View style={styles.detailRow}>
              <Text style={styles.detailLabel}>{row.label}</Text>
              <Text style={[styles.detailValue, row.mono && styles.detailMono]}>
                {row.value}
              </Text>
            </View>
          )}
        />
      </View>
    </View>
  );
}

/** Dựng danh sách dòng chi tiết — nhãn tiếng Việt theo cách Portal gọi. */
function detailRows(item: VatTu): { label: string; value: string; mono?: boolean }[] {
  const money = (n: number) => n.toLocaleString('vi-VN');
  const rows = [
    { label: 'Mã vật tư', value: item.ma_vt, mono: true },
    { label: 'Tên vật tư', value: item.ten_vt },
    { label: 'Đơn vị tính', value: item.dvt || '—' },
    { label: 'Loại', value: item.loai || '—' },
    { label: 'Part number', value: item.part_no || '—', mono: true },
    { label: 'Nhóm vật tư', value: item.phan_nhom.ma_nhvt || '—' },
    { label: 'Kho mặc định', value: item.kho.ma_kho || '—' },
    { label: 'Tồn kho', value: money(item.ton_kho.ton_kho) },
    { label: 'Giá tồn', value: money(item.ton_kho.gia_ton) },
    { label: 'SL tối thiểu', value: money(item.ton_kho.sl_min) },
    { label: 'SL tối đa', value: money(item.ton_kho.sl_max) },
    { label: 'ĐVT bán', value: item.quy_doi.dvt_ban || '—' },
    { label: 'Hệ số bán', value: String(item.quy_doi.hs_dvtban) },
    { label: 'ĐVT mua', value: item.quy_doi.dvt_mua || '—' },
    { label: 'Hệ số mua', value: String(item.quy_doi.hs_dvtmua) },
    { label: 'TK vật tư', value: item.tai_khoan.vt || '—', mono: true },
    { label: 'TK doanh thu', value: item.tai_khoan.dt || '—', mono: true },
    { label: 'TK giá vốn', value: item.tai_khoan.gv || '—', mono: true },
    { label: 'Mã thuế', value: item.thue.ma_thue || '—' },
    { label: 'Thuế GTGT', value: `${item.thue.ts_gtgt}%` },
    { label: 'Nhà sản xuất', value: item.nha_sx || '—' },
    { label: 'Nước sản xuất', value: item.nuoc_sx || '—' },
    { label: 'Ghi chú', value: item.ghi_chu || '—' },
    // ksd = true là BỊ KHOÁ (Portal PROJECT_CONVENTIONS §1) — không phải đang dùng.
    { label: 'Trạng thái', value: item.ksd ? 'Đã khoá sử dụng' : 'Đang sử dụng' },
  ];

  return rows;
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.neutral },
  header: {
    paddingHorizontal: spacing.lg,
    paddingTop: spacing.md,
    gap: spacing.xs,
  },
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
  code: {
    fontSize: fontSize.xs,
    color: colors.secondary,
    fontFamily: 'monospace',
  },
  name: { fontSize: fontSize.sm, color: colors.onSurface },
  rowRight: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
  dvt: { fontSize: fontSize.xs, color: colors.secondary },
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

  // Bottom sheet chi tiết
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
  sheetCloseText: {
    fontSize: fontSize.sm,
    color: colors.primary,
    fontWeight: fontWeight.medium,
  },
  sheetBody: { padding: spacing.lg, gap: spacing.md, paddingBottom: spacing.xxl },
  detailRow: { gap: 2 },
  detailLabel: { fontSize: fontSize.xs, color: colors.secondary },
  detailValue: { fontSize: fontSize.sm, color: colors.onSurface },
  detailMono: { fontFamily: 'monospace' },
});
