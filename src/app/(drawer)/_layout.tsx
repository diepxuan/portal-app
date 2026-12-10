import { Drawer } from 'expo-router/drawer';
import { Pressable, StyleSheet, Text, View } from 'react-native';

import { MenuTree } from '@/components/menu/MenuTree';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

/**
 * Ngăn kéo menu — nằm TRONG Stack (xem `app/_layout.tsx`).
 *
 * Cử chỉ:
 * - Vuốt từ MÉP TRÁI sang phải → mở ngăn kéo menu.
 * - Vuốt sang TRÁI khi đang mở → đóng, về màn hình chính.
 * - Bấm ra ngoài hoặc nút 'Đóng' cũng đóng.
 *
 * VÌ SAO `swipeEdgeWidth` NHỎ (20px) Ở ĐÂY:
 * Stack ở ngoài cũng dùng cử chỉ mép trái để back. Nếu drawer chiếm vùng mép
 * rộng, Sếp ở màn con sẽ mở menu thay vì back. Để 20px — vẫn vuốt mở được,
 * nhưng nhường ưu tiên cho Stack. Nút 'Menu' ở header là đường chính.
 *
 * `drawerType: 'front'` — trượt đè lên màn hình chính, không đẩy nội dung.
 */
export default function DrawerLayout() {
  return (
    <Drawer
      screenOptions={{
        headerShown: false,
        drawerType: 'front',
        drawerPosition: 'left',
        swipeEnabled: true,
        swipeEdgeWidth: 20,
        drawerStyle: styles.drawer,
        overlayColor: 'rgba(17, 24, 39, 0.45)',
      }}
      drawerContent={({
        navigation,
      }: {
        navigation: { closeDrawer: () => void };
      }) => <DrawerPanel onClose={() => navigation.closeDrawer()} />}
    >
      <Drawer.Screen name="index" />
      <Drawer.Screen name="menu" />
    </Drawer>
  );
}

/**
 * Nội dung ngăn kéo: tiêu đề + nút đóng + cây menu.
 *
 * Nút 'Đóng' cần thiết vì không phải ai cũng biết vuốt trái, và trên máy to
 * một tay khó vuốt hết màn hình.
 */
function DrawerPanel({ onClose }: { onClose: () => void }) {
  return (
    <View style={styles.panel}>
      <View style={styles.panelHeader}>
        <Text style={styles.panelTitle}>Menu</Text>
        <Pressable
          accessibilityRole="button"
          accessibilityLabel="Đóng menu"
          onPress={onClose}
          style={({ pressed }) => [styles.closeButton, pressed && styles.closePressed]}
        >
          <Text style={styles.closeText}>Đóng</Text>
        </Pressable>
      </View>

      <MenuTree variant="drawer" />
    </View>
  );
}

const styles = StyleSheet.create({
  drawer: {
    backgroundColor: colors.surface,
    width: '86%',
    maxWidth: 360,
  },
  panel: { flex: 1, backgroundColor: colors.surface },
  panelHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: spacing.lg,
    paddingTop: spacing.lg,
    paddingBottom: spacing.sm,
    borderBottomWidth: 1,
    borderBottomColor: colors.border,
  },
  panelTitle: {
    fontSize: fontSize.xl,
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  closeButton: {
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs,
    borderRadius: radius.md,
    backgroundColor: colors.neutral,
  },
  closePressed: { opacity: 0.6 },
  closeText: {
    fontSize: fontSize.sm,
    fontWeight: fontWeight.medium,
    color: colors.primary,
  },
});
