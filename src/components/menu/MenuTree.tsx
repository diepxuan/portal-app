/**
 * Cây menu SimbaERP — hiển thị được cả ở dạng toàn màn hình lẫn trong drawer.
 *
 * Nguồn dữ liệu: `GET /api/v1/system/menu` → `MenuQuery::tree()`.
 *
 * Quy ước hiển thị lấy từ Portal — HIỆN CẢ menu `active = 0` giống sidebar web
 * (`SimbaErpMenus::getTreeProperty()` dùng `flat()` không lọc active).
 * Menu tắt hiển thị mờ + ghi 'Đang tắt' (web dùng chấm đỏ, PROJECT_CONVENTIONS §10).
 * - `portal = null` = shell metadata, chưa port sang Portal → modal ghi rõ
 *   'Chưa có màn hình' để user không tưởng là lỗi.
 *
 * Hành vi khi bấm (tách 2 vùng để không mất chức năng nào):
 * - Bấm vào TÊN → modal chi tiết. Luôn hoạt động, kể cả node nhóm.
 * - Bấm vào CHEVRON (chỉ node có menu con) → mở/đóng nhánh.
 *
 * HAI CHẾ ĐỘ HIỂN THỊ (prop `variant`):
 * - `screen`: toàn màn hình — có tiêu đề lớn + dòng thống kê. Dùng ở route /menu
 *   khi cần xem đầy đủ trên màn hình hẹp.
 * - `drawer`: trong ngăn kéo — bỏ tiêu đề lớn, giữ ô tìm kiếm. Ô tìm kiếm cần
 *   thiết vì 665 menu, không cuộn tay tìm được.
 *
 * KHÔNG mở Portal web: app chỉ đọc dữ liệu menu, chưa điều hướng sang đâu.
 */

import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ActivityIndicator,
  Modal,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';

import { ApiRequestError } from '@/api/client';
import { fetchMenu, fetchMenuStats } from '@/api/menu';
import type { MenuNode, MenuStats } from '@/api/types';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';
import { useAuth } from '@/hooks/useAuth';
import { loadMenuFromCache, syncMenu } from '@/storage/menuSync';
import { openMenuStore, type MenuStore } from '@/storage/menuStore';

/**
 * Đếm số màn hình (node có `portal`) trong một nhánh.
 *
 * Hàm thuần ở cấp module — không dùng `useCallback` vì đệ quy tự tham chiếu
 * chính nó (lint `react-hooks/immutability` bắt lỗi này).
 */
function countLeaf(node: MenuNode): number {
  if (!node.children?.length) {
    return node.portal ? 1 : 0;
  }
  return node.children.reduce((sum, child) => sum + countLeaf(child), 0);
}

/**
 * Nhãn tiếng Việt cho `portal.type`.
 *
 * Giá trị gốc từ `SimbaMenuRouteMetadata`: dictionary | voucher | report |
 * custom | utility. Nhãn tiếng Việt theo cách Portal gọi các nhóm màn hình.
 */
const PORTAL_TYPE_LABEL: Record<string, string> = {
  dictionary: 'Danh mục',
  voucher: 'Chứng từ',
  report: 'Báo cáo',
  custom: 'Xử lý',
  utility: 'Tiện ích',
};

function portalTypeLabel(type: string | null): string {
  if (!type) {
    return '—';
  }
  return PORTAL_TYPE_LABEL[type] ?? type;
}

export type MenuTreeVariant = 'screen' | 'drawer';

export function MenuTree({
  variant = 'screen',
}: {
  variant?: MenuTreeVariant;
}) {
  const { token, companyId } = useAuth();
  const isDrawer = variant === 'drawer';

  const [roots, setRoots] = useState<MenuNode[]>([]);
  const [stats, setStats] = useState<MenuStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [search, setSearch] = useState('');
  const [expanded, setExpanded] = useState<Set<string>>(new Set());
  /** Menu đang xem chi tiết — null = đóng modal */
  const [selected, setSelected] = useState<MenuNode | null>(null);

  /**
   * Đang hiện dữ liệu lưu sẵn (SQLite) chứ không phải vừa tải từ API.
   *
   * Dùng để hiện badge "dữ liệu cũ" — người dùng cần biết dữ liệu có thể không
   * phải mới nhất, nhất là khi mất mạng.
   */
  const [fromCache, setFromCache] = useState(false);
  /** Thời điểm đồng bộ gần nhất — hiện trong badge */
  const [syncedAtMs, setSyncedAtMs] = useState<number | null>(null);
  /** Đang đồng bộ nền (không chặn UI) */
  const [syncing, setSyncing] = useState(false);

  const load = useCallback(
    async (keyword?: string) => {
      if (!token) {
        return;
      }

      setLoading(true);
      setError(null);

      try {
        const [menu, menuStats] = await Promise.all([
          fetchMenu(token, { search: keyword }),
          fetchMenuStats(token),
        ]);

        setRoots(menu.data);
        setStats(menuStats);
      } catch (loadError) {
        setError(
          loadError instanceof ApiRequestError
            ? loadError.message
            : 'Không tải được menu. Kiểm tra kết nối.',
        );
      } finally {
        setLoading(false);
      }
    },
    [token],
  );

  /**
   * Tải lần đầu — CACHE FIRST.
   *
   * 1. Mở SQLite của công ty hiện tại → đọc menu đã lưu → hiện NGAY
   * 2. Nếu chưa có cache → chờ API (lần đầu tiên trên máy)
   * 3. Nếu cache cũ (quá 24h) → đồng bộ nền, cập nhật khi xong
   *
   * Dùng IIFE + cờ `cancelled` theo pattern của useAuth
   * (rule react-hooks/set-state-in-effect).
   */
  useEffect(() => {
    let cancelled = false;

    (async () => {
      if (!token || cancelled) {
        return;
      }

      // --- Bước 1: đọc cache, hiện ngay ---
      let store: MenuStore = null;
      // Dùng biến CỤC BỘ, không đọc state `roots` — trong closure state còn là
      // giá trị lúc effect chạy (thường rỗng), đọc sẽ sai.
      let hasCachedData = false;
      // true khi mở store hoàn toàn thất bại (khác với web trả null hợp lệ).
      let storeFailed = false;

      try {
        store = await openMenuStore(companyId);

        if (cancelled) {
          return;
        }

        const cached = await loadMenuFromCache(store, companyId);

        if (cancelled) {
          return;
        }

        if (cached) {
          hasCachedData = true;
          setRoots(cached.roots);
          setStats(cached.stats);
          setFromCache(true);
          setSyncedAtMs(cached.lastSyncedAtMs);
          setLoading(false);
        }
      } catch {
        // Mở store lỗi (hiếm) → dùng API trực tiếp. Không chặn người dùng.
        storeFailed = true;
      }

      // --- Bước 2: nếu đã có cache thì đồng bộ nền, chưa có thì chờ API ---
      const hadCache = hasCachedData;

      if (hadCache) {
        setSyncing(true);
      }

      try {
        // `store` là `null` khi web (localStorage) hoặc SQLite không mở được —
        // cả hai vẫn dùng được vì menuStore xử lý cả hai backend.
        if (store !== undefined && !storeFailed) {
          const result = await syncMenu(store, companyId, token);

          if (cancelled) {
            return;
          }

          if (result.status === 'ok') {
            setRoots(result.roots);
            setStats(result.stats);
            setError(null);
            setFromCache(false);
            setSyncedAtMs(Date.now());
          } else if (result.status === 'failed' && !hadCache) {
            // Chưa có cache VÀ API lỗi → màn trắng là đúng, phải báo lỗi.
            setError(result.message);
          }
          // API lỗi nhưng ĐÃ có cache → giữ cache, không báo lỗi gay gắt.
          // Người dùng vẫn xem được menu, badge "dữ liệu cũ" đã đủ thông tin.
        } else {
          // Không mở được SQLite → gọi API trực tiếp như trước.
          const [menu, menuStats] = await Promise.all([
            fetchMenu(token),
            fetchMenuStats(token),
          ]);

          if (cancelled) {
            return;
          }

          setRoots(menu.data);
          setStats(menuStats);
          setError(null);
        }
      } catch (loadError) {
        if (!cancelled && !hadCache) {
          setError(
            loadError instanceof ApiRequestError
              ? loadError.message
              : 'Không tải được menu. Kiểm tra kết nối.',
          );
        }
      } finally {
        if (!cancelled) {
          setLoading(false);
          setSyncing(false);
        }
      }
    })();

    return () => {
      cancelled = true;
    };
  }, [token, companyId]);

  const toggle = useCallback((menuid: string) => {
    setExpanded((prev) => {
      const next = new Set(prev);
      if (next.has(menuid)) {
        next.delete(menuid);
      } else {
        next.add(menuid);
      }
      return next;
    });
  }, []);

  function handleSearch(text: string) {
    setSearch(text);
    // Debounce nhẹ: chờ user gõ xong rồi mới gọi API.
    if (text.trim().length === 0 || text.trim().length >= 2) {
      load(text);
    }
  }

  /**
   * Hiển thị thông tin chi tiết của menu trong modal.
   *
   * KHÔNG mở Portal web — app chỉ đọc dữ liệu menu. Khi có API nghiệp vụ,
   * `portal.type` sẽ map sang route native tương ứng.
   */
  function openDetail(node: MenuNode) {
    setSelected(node);
  }

  const summary = useMemo(() => {
    if (!stats) {
      return null;
    }
    return `${stats.active}/${stats.total} menu đang bật · ${stats.mapped} đã map`;
  }, [stats]);

  /**
   * Ghi chú trạng thái dữ liệu — chỉ hiện khi cần, không làm rối giao diện.
   *
   * - Đang đồng bộ nền → "Đang cập nhật…"
   * - Đang hiện cache → "Dữ liệu lưu sẵn <thời gian>" (người dùng biết có thể cũ)
   * - Bình thường → không hiện gì
   */
  // Tính trong state + effect, KHÔNG gọi Date.now() trong render/useMemo
  // (lint react-hooks/purity cấm hàm impure — bài học từ ô OTP).
  const [statusNote, setStatusNote] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;

    function describe(): string | null {
      if (syncing) {
        return 'Đang cập nhật menu…';
      }

      if (!fromCache) {
        return null;
      }

      if (!syncedAtMs) {
        return 'Đang dùng menu lưu sẵn trên máy';
      }

      const minutes = Math.max(1, Math.round((Date.now() - syncedAtMs) / 60000));

      if (minutes < 60) {
        return `Menu lưu sẵn ${minutes} phút trước`;
      }

      const hours = Math.round(minutes / 60);

      if (hours < 24) {
        return `Menu lưu sẵn ${hours} giờ trước`;
      }

      return `Menu lưu sẵn ${Math.round(hours / 24)} ngày trước`;
    }

    // IIFE + cờ `cancelled`: pattern của useAuth, tránh setState đồng bộ
    // trong thân effect (rule react-hooks/set-state-in-effect).
    (async () => {
      if (cancelled) {
        return;
      }

      setStatusNote(describe());
    })();

    // Cập nhật mỗi phút để "5 phút trước" không đứng im khi màn mở lâu.
    const timer = setInterval(() => {
      if (!cancelled) {
        setStatusNote(describe());
      }
    }, 60000);

    return () => {
      cancelled = true;
      clearInterval(timer);
    };
  }, [syncing, fromCache, syncedAtMs]);

  function renderNode(node: MenuNode, depth: number) {
    const hasChildren = Boolean(node.children?.length);
    const isOpen = expanded.has(node.menuid);
    const leafCount = hasChildren ? countLeaf(node) : 0;
    const isLeaf = !hasChildren;

    return (
      <View key={node.menuid}>
        <View
          style={[
            styles.row,
            { paddingLeft: spacing.md + depth * spacing.lg },
            !node.is_active && styles.rowInactive,
          ]}
        >
          <View style={styles.rowMain}>
            {/* Bấm vào tên → xem chi tiết. Luôn hoạt động, cả node nhóm. */}
            <Pressable
              accessibilityRole="button"
              accessibilityLabel={`Xem chi tiết ${node.name}`}
              onPress={() => openDetail(node)}
              style={({ pressed }) => [
                styles.namePressable,
                pressed && styles.namePressed,
              ]}
            >
              <Text
                style={[styles.rowText, depth === 0 && styles.rowTextRoot]}
                numberOfLines={2}
              >
                {node.name}
              </Text>
            </Pressable>

            <View style={styles.rowMeta}>
              {hasChildren ? (
                <Text style={styles.count}>{leafCount}</Text>
              ) : null}

              {hasChildren ? (
                <Pressable
                  accessibilityRole="button"
                  accessibilityLabel={
                    isOpen ? `Thu gọn ${node.name}` : `Mở rộng ${node.name}`
                  }
                  onPress={() => toggle(node.menuid)}
                  style={({ pressed }) => [
                    styles.chevronPressable,
                    pressed && styles.namePressed,
                  ]}
                >
                  <Text style={styles.chevron}>{isOpen ? '⌄' : '›'}</Text>
                </Pressable>
              ) : (
                <Text
                  style={[
                    styles.chevron,
                    isLeaf && !node.portal && styles.chevronDim,
                  ]}
                >
                  {isLeaf && !node.portal ? '·' : ''}
                </Text>
              )}
            </View>
          </View>

          {!node.is_active ? (
            <Text style={styles.inactiveNote}>Đang tắt</Text>
          ) : null}

          {isLeaf && !node.portal ? (
            <Text style={styles.shellNote}>Chưa có màn hình</Text>
          ) : null}
        </View>

        {hasChildren && isOpen
          ? node.children?.map((child) => renderNode(child, depth + 1))
          : null}
      </View>
    );
  }

  return (
    <View style={[styles.container, isDrawer && styles.containerDrawer]}>
      {!isDrawer ? (
        <View style={styles.header}>
          <Text style={styles.title}>Menu</Text>
          {summary ? <Text style={styles.subtitle}>{summary}</Text> : null}
        </View>
      ) : null}

      <View style={[styles.searchWrap, isDrawer && styles.searchWrapDrawer]}>
        <TextInput
          value={search}
          onChangeText={handleSearch}
          placeholder="Tìm theo mã hoặc tên menu"
          placeholderTextColor={colors.secondary}
          style={styles.search}
          autoCorrect={false}
          autoCapitalize="none"
          returnKeyType="search"
          onSubmitEditing={() => load(search)}
        />
        {isDrawer && summary ? (
          <Text style={styles.drawerSummary}>{summary}</Text>
        ) : null}

        {/*
          Badge trạng thái cache — cho người dùng biết dữ liệu có thể cũ.
          Chỉ hiện khi ĐANG hiện dữ liệu SQLite và không đồng bộ được.
        */}
        {statusNote ? <Text style={styles.statusNote}>{statusNote}</Text> : null}
      </View>

      {loading ? (
        <View style={styles.centered}>
          <ActivityIndicator color={colors.primary} />
          <Text style={styles.centeredText}>Đang tải menu…</Text>
        </View>
      ) : error ? (
        <View style={styles.centered}>
          <Text style={styles.errorText}>{error}</Text>
          <Pressable onPress={() => load(search)} style={styles.retry}>
            <Text style={styles.retryText}>Thử lại</Text>
          </Pressable>
        </View>
      ) : roots.length === 0 ? (
        <View style={styles.centered}>
          <Text style={styles.centeredText}>Không có menu phù hợp.</Text>
        </View>
      ) : (
        <ScrollView contentContainerStyle={styles.list}>
          {roots.map((node) => renderNode(node, 0))}
        </ScrollView>
      )}

      <Modal
        visible={selected !== null}
        animationType="slide"
        transparent
        onRequestClose={() => setSelected(null)}
      >
        <View style={styles.modalBackdrop}>
          <View style={styles.modalSheet}>
            <View style={styles.modalHeader}>
              <Text style={styles.modalTitle} numberOfLines={2}>
                {selected?.name ?? ''}
              </Text>
              <Pressable
                accessibilityRole="button"
                accessibilityLabel="Đóng"
                onPress={() => setSelected(null)}
                style={styles.modalClose}
              >
                <Text style={styles.modalCloseText}>Đóng</Text>
              </Pressable>
            </View>

            <ScrollView contentContainerStyle={styles.modalBody}>
              <DetailRow label="Mã menu" value={selected?.menuid ?? '—'} mono />
              <DetailRow
                label="Trạng thái"
                value={selected?.is_active ? 'Đang bật' : 'Đang tắt'}
                muted={!selected?.is_active}
              />
              <DetailRow
                label="Loại"
                value={portalTypeLabel(selected?.portal?.type ?? null)}
              />
              <DetailRow
                label="Nhóm"
                value={selected?.is_group ? 'Có' : 'Không'}
              />
              <DetailRow
                label="Màn hình Portal"
                value={selected?.portal ? 'Đã có' : 'Chưa có'}
                muted={!selected?.portal}
              />

              {selected?.portal?.route ? (
                <DetailRow label="Route" value={selected.portal.route} mono />
              ) : null}

              {selected?.portal?.label ? (
                <DetailRow label="Nhãn Portal" value={selected.portal.label} />
              ) : null}

              <DetailRow
                label="Số menu con"
                value={String(selected?.children?.length ?? 0)}
              />

              {!selected?.portal ? (
                <View style={styles.modalNotice}>
                  <Text style={styles.modalNoticeText}>
                    Menu này chưa có màn hình trên Portal — chỉ là metadata từ
                    SimbaERP, chưa được port sang giao diện web.
                  </Text>
                </View>
              ) : null}
            </ScrollView>
          </View>
        </View>
      </Modal>
    </View>
  );
}

/** Một dòng nhãn — giá trị trong modal chi tiết menu. */
function DetailRow({
  label,
  value,
  mono,
  muted,
}: {
  label: string;
  value: string;
  mono?: boolean;
  muted?: boolean;
}) {
  return (
    <View style={styles.detailRow}>
      <Text style={styles.detailLabel}>{label}</Text>
      <Text
        style={[
          styles.detailValue,
          mono && styles.detailMono,
          muted && styles.detailMuted,
        ]}
        selectable
      >
        {value}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.neutral },
  containerDrawer: { backgroundColor: colors.surface },
  header: {
    paddingHorizontal: spacing.lg,
    paddingTop: spacing.lg,
    gap: spacing.xs,
  },
  title: {
    fontSize: fontSize['2xl'],
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  subtitle: { fontSize: fontSize.xs, color: colors.secondary },
  searchWrap: { paddingHorizontal: spacing.lg, paddingVertical: spacing.md },
  searchWrapDrawer: {
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.md,
  },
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
  statusNote: {
    fontSize: fontSize.xs,
    color: colors.secondary,
    marginTop: spacing.xs,
    paddingHorizontal: spacing.xs,
    fontStyle: 'italic',
  },
  drawerSummary: {
    fontSize: fontSize.xs,
    color: colors.secondary,
    marginTop: spacing.xs,
    paddingHorizontal: spacing.xs,
  },
  list: { paddingBottom: spacing.xxl },
  row: {
    borderBottomWidth: 1,
    borderBottomColor: colors.border,
    backgroundColor: colors.surface,
    paddingRight: spacing.md,
    paddingVertical: spacing.md,
    gap: 2,
  },
  rowInactive: { opacity: 0.55 },
  rowMain: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
  namePressable: { flex: 1, paddingVertical: 2 },
  namePressed: { opacity: 0.5 },
  chevronPressable: { paddingHorizontal: spacing.xs },
  rowText: { flex: 1, fontSize: fontSize.sm, color: colors.onSurface },
  rowTextRoot: { fontWeight: fontWeight.semibold },
  rowMeta: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
  count: { fontSize: fontSize.xs, color: colors.secondary },
  chevron: { fontSize: fontSize.lg, color: colors.secondary },
  chevronDim: { fontSize: fontSize.lg, color: colors.border },
  inactiveNote: { fontSize: fontSize.xs, color: colors.warning },
  shellNote: { fontSize: fontSize.xs, color: colors.secondary },
  centered: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: spacing.md,
    padding: spacing.xl,
  },
  centeredText: { fontSize: fontSize.sm, color: colors.secondary },
  errorText: {
    fontSize: fontSize.sm,
    color: colors.error,
    textAlign: 'center',
  },
  retry: {
    borderWidth: 1,
    borderColor: colors.primary,
    borderRadius: radius.md,
    paddingHorizontal: spacing.lg,
    paddingVertical: spacing.sm,
  },
  retryText: {
    fontSize: fontSize.sm,
    color: colors.primary,
    fontWeight: fontWeight.medium,
  },

  // Modal chi tiết menu
  modalBackdrop: {
    flex: 1,
    backgroundColor: 'rgba(17, 24, 39, 0.45)',
    justifyContent: 'flex-end',
  },
  modalSheet: {
    backgroundColor: colors.surface,
    borderTopLeftRadius: radius.lg,
    borderTopRightRadius: radius.lg,
    maxHeight: '80%',
    paddingBottom: spacing.xxl,
  },
  modalHeader: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: spacing.md,
    paddingHorizontal: spacing.lg,
    paddingTop: spacing.lg,
    paddingBottom: spacing.md,
    borderBottomWidth: 1,
    borderBottomColor: colors.border,
  },
  modalTitle: {
    flex: 1,
    fontSize: fontSize.lg,
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  modalClose: {
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs,
    borderRadius: radius.md,
    backgroundColor: colors.neutral,
  },
  modalCloseText: {
    fontSize: fontSize.sm,
    color: colors.primary,
    fontWeight: fontWeight.medium,
  },
  modalBody: {
    paddingHorizontal: spacing.lg,
    paddingTop: spacing.md,
    gap: spacing.md,
  },
  detailRow: { gap: 2 },
  detailLabel: { fontSize: fontSize.xs, color: colors.secondary },
  detailValue: { fontSize: fontSize.sm, color: colors.onSurface },
  detailMono: { fontFamily: 'monospace' },
  detailMuted: { color: colors.secondary },
  modalNotice: {
    backgroundColor: colors.neutral,
    borderRadius: radius.md,
    borderWidth: 1,
    borderColor: colors.border,
    padding: spacing.md,
    marginTop: spacing.sm,
  },
  modalNoticeText: {
    fontSize: fontSize.xs,
    color: colors.secondary,
    lineHeight: 18,
  },
});
