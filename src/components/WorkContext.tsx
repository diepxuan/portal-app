/**
 * Khối ngữ cảnh làm việc — tên/email user + 2 nút chọn Công ty và Năm.
 *
 * Dùng ở HAI nơi:
 * - Ngăn kéo menu (phía trên cây menu)
 * - Trang chủ (khi cần xem nhanh ngữ cảnh)
 *
 * Tách component để hai nơi không lệch nhau: sửa một chỗ là cả hai đúng. Nhãn
 * "Công ty"/"Năm" và cách hiển thị `ten_cty (ma_cty)` chép từ Portal.
 */

import { router } from 'expo-router';
import { Pressable, StyleSheet, Text, View } from 'react-native';

import { useAuth } from '@/hooks/useAuth';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

interface WorkContextProps {
  /** Ẩn tên/email — ngăn kéo đã có tiêu đề riêng. */
  hideIdentity?: boolean;
}

export function WorkContext({ hideIdentity = false }: WorkContextProps) {
  const { user, companyId, companies, year } = useAuth();
  const company = companies.find((item) => item.ma_cty === companyId);

  return (
    <View style={styles.wrapper}>
      {!hideIdentity && user ? (
        <View style={styles.identity}>
          <Text style={styles.name}>{user.name}</Text>
          <Text style={styles.email}>{user.email}</Text>
        </View>
      ) : null}

      <View style={styles.card}>
        <Pressable
          accessibilityRole="button"
          accessibilityLabel="Chọn công ty"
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
          accessibilityLabel="Chọn năm"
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
    </View>
  );
}

const styles = StyleSheet.create({
  wrapper: { gap: spacing.md },
  identity: { gap: spacing.xs },
  name: {
    fontSize: fontSize.xl,
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  email: { fontSize: fontSize.sm, color: colors.secondary },
  card: {
    backgroundColor: colors.surface,
    borderRadius: radius.lg,
    borderWidth: 1,
    borderColor: colors.border,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    gap: spacing.sm,
  },
  row: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: spacing.md,
    paddingVertical: spacing.xs,
  },
  rowPressed: { opacity: 0.55 },
  rowLabel: { fontSize: fontSize.sm, color: colors.secondary },
  rowRight: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    flexShrink: 1,
  },
  rowValue: {
    fontSize: fontSize.sm,
    fontWeight: fontWeight.medium,
    color: colors.onSurface,
    flexShrink: 1,
    textAlign: 'right',
  },
  chevron: { fontSize: fontSize.lg, color: colors.secondary },
});
