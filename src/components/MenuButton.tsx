/**
 * Nút mở ngăn kéo menu — dùng ở header các màn hình.
 *
 * Vuốt từ mép trái là cử chỉ chính, nhưng KHÔNG phải ai cũng biết, và trên máy
 * to một tay khó vuốt hết màn hình. Nút này là đường thay thế rõ ràng.
 *
 * Dùng `navigation.openDrawer()` từ expo-router thay vì `DrawerActions` của
 * react-navigation — expo-router đã bọc sẵn, không cần import thêm.
 */

import { useNavigation } from 'expo-router';
import { Pressable, StyleSheet, Text } from 'react-native';

import { colors, fontSize, radius, spacing } from '@/tokens';

export function MenuButton({ label = 'Menu' }: { label?: string }) {
  const navigation = useNavigation();

  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel="Mở menu"
      onPress={() => {
        // `openDrawer` có trên drawer navigator; kiểu union của expo-router
        // không khai báo nên phải ép kiểu hẹp.
        const drawer = navigation as unknown as { openDrawer?: () => void };
        drawer.openDrawer?.();
      }}
      style={({ pressed }) => [styles.button, pressed && styles.pressed]}
    >
      <Text style={styles.icon}>☰</Text>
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
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    borderRadius: radius.md,
    borderWidth: 1,
    borderColor: colors.border,
    backgroundColor: colors.surface,
  },
  pressed: { backgroundColor: colors.neutral },
  icon: { fontSize: fontSize.lg, color: colors.onSurface, lineHeight: 20 },
  label: {
    fontSize: fontSize.sm,
    color: colors.onSurface,
    // Dùng medium thay vì semibold: nút phụ, không tranh với tiêu đề.
    fontWeight: '500',
  },
});
