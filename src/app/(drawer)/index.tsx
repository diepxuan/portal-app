/**
 * Màn hình khởi đầu — rẽ nhánh theo trạng thái đăng nhập.
 *
 * Chưa đăng nhập → chuyển sang /login
 * Đang đăng nhập → hiển thị dashboard khung (chờ API nghiệp vụ)
 *
 * Chưa có dữ liệu nghiệp vụ vì Portal mới mở 3 endpoint auth (xem docs/api/ROADMAP.md).
 * KHÔNG hiển thị số liệu giả.
 */

import { Redirect, router } from 'expo-router';
import { ActivityIndicator, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { MenuTree } from '@/components/menu/MenuTree';
import { PrimaryButton } from '@/components/PrimaryButton';
import { useAuth } from '@/hooks/useAuth';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

export default function HomeScreen() {
  const { user, restoring, companyId, companies, year, signOut } = useAuth();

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

  const company = companies.find((item) => item.ma_cty === companyId);

  return (
    <SafeAreaView style={styles.safe}>
      <ScrollView contentContainerStyle={styles.content}>
        {/* Header: chỉ tên + email, không có dòng thương hiệu. */}
        <View style={styles.header}>
          <Text style={styles.title}>{user.name}</Text>
          <Text style={styles.subtitle}>{user.email}</Text>
        </View>

        <View style={styles.card}>
          <Pressable
            accessibilityRole="button"
            onPress={() => router.push('/company')}
            style={({ pressed }) => [styles.row, pressed && styles.rowPressed]}
          >
            <Text style={styles.rowLabel}>Công ty</Text>
            <View style={styles.rowRight}>
              <Text style={styles.rowValue} numberOfLines={1}>
                {company ? `${company.ten_cty} (${company.ma_cty})` : '—'}
              </Text>
              <Text style={styles.chevron}>›</Text>
            </View>
          </Pressable>

          <Pressable
            accessibilityRole="button"
            onPress={() => router.push('/year')}
            style={({ pressed }) => [styles.row, pressed && styles.rowPressed]}
          >
            <Text style={styles.rowLabel}>Năm</Text>
            <View style={styles.rowRight}>
              <Text style={styles.rowValue}>{year}</Text>
              <Text style={styles.chevron}>›</Text>
            </View>
          </Pressable>
        </View>

        {/*
          Menu hiển thị NGAY trên trang chủ, mở rộng bên dưới phần ngữ cảnh.
          `embedded` để MenuTree không tự cuộn — ScrollView này cuộn.
        */}
        <View style={styles.menuSection}>
          <MenuTree variant="screen" embedded />
        </View>

        {/* Đăng xuất ở CUỐI trang — sau khi hết menu. */}
        <PrimaryButton label="Đăng xuất" onPress={signOut} />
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
  header: {
    gap: spacing.xs,
  },
  title: {
    fontSize: fontSize['2xl'],
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  subtitle: {
    fontSize: fontSize.sm,
    color: colors.secondary,
  },
  card: {
    backgroundColor: colors.surface,
    borderRadius: radius.lg,
    borderWidth: 1,
    borderColor: colors.border,
    padding: spacing.lg,
    gap: spacing.sm,
  },
  row: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: spacing.md,
  },
  rowPressed: {
    backgroundColor: colors.neutral,
  },
  rowRight: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    flexShrink: 1,
  },
  chevron: {
    fontSize: fontSize.lg,
    color: colors.secondary,
  },
  menuSection: {
    // Khối menu trên trang chủ — tách khỏi card ngữ cảnh để cây menu
    // trải rộng hết bề ngang, không bị padding của card bóp lại.
    gap: spacing.sm,
  },
  rowLabel: {
    fontSize: fontSize.sm,
    color: colors.secondary,
  },
  rowValue: {
    fontSize: fontSize.sm,
    fontWeight: fontWeight.medium,
    color: colors.onSurface,
    flexShrink: 1,
    textAlign: 'right',
  },
});
