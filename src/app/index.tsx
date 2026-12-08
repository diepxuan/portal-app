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

import { MenuButton } from '@/components/MenuButton';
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
        <MenuButton />

        <View style={styles.header}>
          <Text style={styles.eyebrow}>Diepxuan</Text>
          <Text style={styles.title}>Xin chào, {user.name}</Text>
          <Text style={styles.subtitle}>{user.email}</Text>
        </View>

        <View style={styles.card}>
          <Text style={styles.cardTitle}>Ngữ cảnh làm việc</Text>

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

          <Text style={styles.hint}>
            Hai giá trị này được gửi kèm mọi request qua header X-Company-Id và X-Year.
          </Text>
        </View>

        <Pressable
          accessibilityRole="button"
          onPress={() => router.push('/menu')}
          style={({ pressed }) => [styles.card, styles.cardAction, pressed && styles.rowPressed]}
        >
          <View style={styles.rowRight}>
            <View style={styles.menuLabel}>
              <Text style={styles.cardTitle}>Menu</Text>
              <Text style={styles.cardBody}>Danh sách màn hình SimbaERP theo phân quyền</Text>
            </View>
            <Text style={styles.chevron}>›</Text>
          </View>
        </Pressable>

        <View style={styles.card}>
          <Text style={styles.cardTitle}>Chưa có màn hình nghiệp vụ</Text>
          <Text style={styles.cardBody}>
            Đăng nhập đã hoạt động. Portal mới mở 3 endpoint xác thực; danh mục và
            báo cáo chưa có. App không hiển thị số liệu giả.
          </Text>
        </View>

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
  eyebrow: {
    fontSize: fontSize.xs,
    fontWeight: fontWeight.semibold,
    letterSpacing: 1,
    textTransform: 'uppercase',
    color: colors.secondary,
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
  cardAction: {
    paddingVertical: spacing.lg,
  },
  menuLabel: {
    flex: 1,
    gap: spacing.xs,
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
  hint: {
    fontSize: fontSize.xs,
    color: colors.secondary,
    lineHeight: 18,
  },
});
