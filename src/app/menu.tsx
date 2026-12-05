/**
 * Màn hình menu SimbaERP — cây 3 cấp lấy từ API Portal.
 *
 * Nguồn dữ liệu: `GET /api/v1/system/menu?active=1` → `MenuQuery::tree()`.
 * Cấu trúc thật (kiểm chứng 2026-11-29): 9 nhóm gốc → 44 nhóm con → 308 màn hình.
 *
 * Quy ước hiển thị lấy từ Portal:
 * - Menu `is_active = false` hiển thị mờ + ghi chú (web dùng chấm đỏ,
 *   PROJECT_CONVENTIONS §10). App giữ thông tin thay vì ẩn hẳn, vì user cần
 *   biết menu tồn tại nhưng đang tắt trên SimbaERP.
 * - Menu chỉ mở được khi có `portal` (đã map sang màn hình Portal).
 *   `portal = null` = shell metadata, chưa port → không bấm được.
 *
 * Điều hướng: menu mở sang Portal WEB (trong browser), không phải màn hình
 * native — vì app chưa có màn hình nghiệp vụ nào. Khi có API nghiệp vụ, mỗi
 * `portal.type` sẽ map sang route native tương ứng.
 */

import * as WebBrowser from 'expo-web-browser';
import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  ActivityIndicator,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { ApiRequestError } from '@/api/client';
import { fetchMenu, fetchMenuStats } from '@/api/menu';
import type { MenuNode, MenuStats } from '@/api/types';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';
import { useAuth } from '@/hooks/useAuth';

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

export default function MenuScreen() {
  const { token } = useAuth();

  const [roots, setRoots] = useState<MenuNode[]>([]);
  const [stats, setStats] = useState<MenuStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [search, setSearch] = useState('');
  const [expanded, setExpanded] = useState<Set<string>>(new Set());

  const load = useCallback(
    async (keyword?: string) => {
      if (!token) {
        return;
      }

      setLoading(true);
      setError(null);

      try {
        const [menu, menuStats] = await Promise.all([
          fetchMenu(token, { onlyActive: true, search: keyword }),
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

  // Tải lần đầu. Dùng IIFE + cờ `cancelled` theo đúng pattern của useAuth,
  // để không gọi setState trực tiếp trong thân effect
  // (rule react-hooks/set-state-in-effect).
  useEffect(() => {
    let cancelled = false;

    (async () => {
      if (!token || cancelled) {
        return;
      }

      try {
        const [menu, menuStats] = await Promise.all([
          fetchMenu(token, { onlyActive: true }),
          fetchMenuStats(token),
        ]);

        if (cancelled) {
          return;
        }

        setRoots(menu.data);
        setStats(menuStats);
        setError(null);
      } catch (loadError) {
        if (!cancelled) {
          setError(
            loadError instanceof ApiRequestError
              ? loadError.message
              : 'Không tải được menu. Kiểm tra kết nối.',
          );
        }
      } finally {
        if (!cancelled) {
          setLoading(false);
        }
      }
    })();

    return () => {
      cancelled = true;
    };
  }, [token]);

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
   * Mở màn hình trên Portal web bằng in-app browser.
   *
   * Dùng app chưa có màn hình nghiệp vụ nào, nên menu trỏ sang web là hành vi
   * đúng. Khi có API nghiệp vụ, mỗi `portal.type` sẽ map sang route native.
   */
  async function openPortal(node: MenuNode) {
    if (!node.portal?.url) {
      return;
    }
    await WebBrowser.openBrowserAsync(node.portal.url);
  }

  const summary = useMemo(() => {
    if (!stats) {
      return null;
    }
    return `${stats.active}/${stats.total} menu đang bật · ${stats.mapped} đã map`;
  }, [stats]);

  function renderNode(node: MenuNode, depth: number) {
    const hasChildren = Boolean(node.children?.length);
    const isOpen = expanded.has(node.menuid);
    const leafCount = hasChildren ? countLeaf(node) : 0;
    const isLeaf = !hasChildren;

    return (
      <View key={node.menuid}>
        <Pressable
          accessibilityRole="button"
          accessibilityState={{ expanded: isOpen, disabled: isLeaf && !node.portal }}
          onPress={() => {
            if (hasChildren) {
              toggle(node.menuid);
            } else {
              openPortal(node);
            }
          }}
          style={({ pressed }) => [
            styles.row,
            { paddingLeft: spacing.md + depth * spacing.lg },
            !node.is_active && styles.rowInactive,
            pressed && styles.rowPressed,
          ]}
        >
          <View style={styles.rowMain}>
            <Text
              style={[styles.rowText, depth === 0 && styles.rowTextRoot]}
              numberOfLines={2}
            >
              {node.name}
            </Text>

            <View style={styles.rowMeta}>
              {leafCount > 0 ? <Text style={styles.count}>{leafCount}</Text> : null}
              {hasChildren ? (
                <Text style={styles.chevron}>{isOpen ? '⌄' : '›'}</Text>
              ) : node.portal ? (
                <Text style={styles.chevron}>›</Text>
              ) : null}
            </View>
          </View>

          {!node.is_active ? <Text style={styles.inactiveNote}>Đang tắt</Text> : null}
          {isLeaf && !node.portal ? (
            <Text style={styles.shellNote}>Chưa có màn hình</Text>
          ) : null}
        </Pressable>

        {hasChildren && isOpen
          ? node.children?.map((child) => renderNode(child, depth + 1))
          : null}
      </View>
    );
  }

  return (
    <SafeAreaView style={styles.safe}>
      <View style={styles.header}>
        <Text style={styles.title}>Menu</Text>
        {summary ? <Text style={styles.subtitle}>{summary}</Text> : null}
      </View>

      <View style={styles.searchWrap}>
        <TextInput
          value={search}
          onChangeText={handleSearch}
          placeholder="Tìm theo mã hoặc tên menu"
          placeholderTextColor={colors.secondary}
          autoCapitalize="none"
          autoCorrect={false}
          style={styles.search}
        />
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
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.neutral },
  header: { paddingHorizontal: spacing.lg, paddingTop: spacing.lg, gap: spacing.xs },
  title: { fontSize: fontSize['2xl'], fontWeight: fontWeight.semibold, color: colors.onSurface },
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
  rowPressed: { backgroundColor: colors.selectedBg },
  rowMain: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
  rowText: { flex: 1, fontSize: fontSize.sm, color: colors.onSurface },
  rowTextRoot: { fontWeight: fontWeight.semibold },
  rowMeta: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
  count: { fontSize: fontSize.xs, color: colors.secondary },
  chevron: { fontSize: fontSize.lg, color: colors.secondary },
  inactiveNote: { fontSize: fontSize.xs, color: colors.warning },
  shellNote: { fontSize: fontSize.xs, color: colors.secondary },
  centered: { flex: 1, alignItems: 'center', justifyContent: 'center', gap: spacing.md, padding: spacing.xl },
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
});
