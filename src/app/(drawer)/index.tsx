/**
 * Màn hình khởi đầu — rẽ nhánh theo trạng thái đăng nhập.
 *
 * Chưa đăng nhập → chuyển sang /login
 * Đang đăng nhập → hiển thị dashboard khung (chờ API nghiệp vụ)
 *
 * Chưa có dữ liệu nghiệp vụ vì Portal mới mở 3 endpoint auth (xem docs/api/ROADMAP.md).
 * KHÔNG hiển thị số liệu giả.
 */

import { Redirect, useNavigation } from 'expo-router';
import { ActivityIndicator, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { useAuth } from '@/hooks/useAuth';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

export default function HomeScreen() {
  const { user, restoring } = useAuth();
  // TAM
  const nav = useNavigation() as unknown as { openDrawer?: () => void };
  if (typeof window !== 'undefined' && window.location.search.includes('open=1')) {
    setTimeout(() => nav.openDrawer?.(), 1200);
  }

  // Đọc secure store là async — chưa biết trạng thái thì chưa được điều hướng.
  if (restoring) {
    return (
      <SafeAreaView style={styles.centered}>
        <ActivityIndicator color={colors.primary} />
        <Text style={styles.loadingText}>Đang kiểm tra phiên đăng nhập…</Text>
      </SafeAreaView>
    );
  }

  if (!user) {
    return <Redirect href="/login" />;
  }

  return (
    <SafeAreaView style={styles.safe}>
      <ScrollView contentContainerStyle={styles.content}>
        {/*
          Dashboard: CHỈ card này. Tên/email + Công ty/Năm đã chuyển sang ngăn
          kéo menu (WorkContext) — trang chủ để trống cho thông báo/số liệu sau
          này. Không hiện số liệu giả (AGENTS.md §1).
        */}
        <View style={styles.card}>
          <Text style={styles.cardTitle}>Bảng điều khiển</Text>
          <Text style={styles.cardBody}>
            Đây là trang dashboard — nơi hiển thị thông báo và số liệu tổng hợp.
          </Text>
          <Text style={styles.cardBody}>
            Hiện chưa có dữ liệu. Mở menu ở góc trái để vào các màn hình nghiệp vụ.
          </Text>
        </View>

      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: {
    flex: 1,
    backgroundColor: colors.neutral,
  },
  centered: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: spacing.md,
    backgroundColor: colors.neutral,
  },
  loadingText: {
    fontSize: fontSize.sm,
    color: colors.secondary,
  },
  content: {
    padding: spacing.xl,
    gap: spacing.lg,
  },
  card: {
    backgroundColor: colors.surface,
    borderRadius: radius.lg,
    borderWidth: 1,
    borderColor: colors.border,
    padding: spacing.lg,
    gap: spacing.sm,
  },
  cardTitle: {
    fontSize: fontSize.xs,
    fontWeight: fontWeight.semibold,
    textTransform: 'uppercase',
    letterSpacing: 0.5,
    color: colors.secondary,
  },
  cardBody: {
    fontSize: fontSize.sm,
    color: colors.onSurface,
    lineHeight: 20,
  },
});
