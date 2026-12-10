/**
 * Nút quay lại — dùng ở header các màn con (`/company`, `/year`, ...).
 *
 * Vì sao cần cả nút lẫn cử chỉ:
 * - Cử chỉ vuốt từ mép trái là chuẩn iOS nhưng KHÔNG phải ai cũng biết.
 * - Trên máy to, một tay khó vuốt hết mép màn hình.
 * - Người dùng Android quen nút back cứng, không quen vuốt.
 *
 * Dùng `router.back()` của expo-router. Nếu không có lịch sử (mở thẳng bằng
 * deep link) thì `router.canGoBack()` trả false → về trang chủ thay vì kẹt.
 */

import { router } from 'expo-router';
import { Pressable, StyleSheet, Text } from 'react-native';

import { colors, fontSize, radius, spacing } from '@/tokens';

export function BackButton({ label = 'Quay lại' }: { label?: string }) {
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={label}
      onPress={() => {
        if (router.canGoBack()) {
          router.back();
        } else {
          // Mở thẳng bằng deep link → không có gì để back, đưa về trang chủ.
          router.replace('/');
        }
      }}
      style={({ pressed }) => [styles.button, pressed && styles.pressed]}
    >
      <Text style={styles.icon}>‹</Text>
      <Text style={styles.label}>{label}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  button: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
    alignSelf: 'flex-start',
    // Vùng chạm tối thiểu 44px theo quy ước mobile (UI-STYLE.md §7.1).
    minHeight: 44,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    borderRadius: radius.md,
    borderWidth: 1,
    borderColor: colors.border,
    backgroundColor: colors.surface,
  },
  pressed: { backgroundColor: colors.neutral },
  icon: {
    fontSize: fontSize.xl,
    color: colors.onSurface,
    lineHeight: 22,
  },
  label: {
    fontSize: fontSize.sm,
    color: colors.onSurface,
    fontWeight: '500',
  },
});
