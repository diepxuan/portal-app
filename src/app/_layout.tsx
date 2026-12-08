import { Drawer } from 'expo-router/drawer';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import { StatusBar } from 'expo-status-bar';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { SafeAreaProvider } from 'react-native-safe-area-context';

import { MenuTree } from '@/components/menu/MenuTree';
import { AuthProvider } from '@/hooks/useAuth';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

/**
 * Root navigator — ngăn kéo menu (drawer).
 *
 * Cử chỉ:
 * - Vuốt từ MÉP TRÁI sang phải → mở ngăn kéo menu.
 * - Vuốt sang TRÁI khi đang mở → đóng, về màn hình chính.
 * - Bấm ra ngoài cũng đóng. Nút 'Đóng' cho người không quen vuốt.
 *
 * `drawerType: 'front'` — ngăn kéo trượt đè lên màn hình chính, không đẩy
 * nội dung sang ngang (kiểu sidebar mobile thông thường).
 *
 * `swipeEdgeWidth: 40` — vùng nhận cử chỉ rộng 40px từ mép trái: đủ rộng để
 * vuốt dễ, đủ hẹp để không cản thao tác cuộn danh sách.
 *
 * Ngăn kéo chứa `MenuTree` dạng `drawer`: bỏ tiêu đề lớn, giữ ô tìm kiếm vì
 * 665 menu không cuộn tay tìm được.
 */
export default function RootLayout() {
  return (
    // GestureHandlerRootView BẮT BUỘC bọc ngoài để cử chỉ vuốt hoạt động.
    // Thiếu nó, drawer vẫn hiển thị và nút 'Menu' vẫn mở được, nhưng VUỐT
    // KHÔNG ăn trên native — lỗi rất khó phát hiện vì web không cần.
    <GestureHandlerRootView style={styles.root}>
      <SafeAreaProvider>
        <AuthProvider>
          <Drawer
            screenOptions={{
              headerShown: false,
              drawerType: 'front',
              drawerPosition: 'left',
              swipeEnabled: true,
              swipeEdgeWidth: 40,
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
            <Drawer.Screen name="company" />
            <Drawer.Screen name="year" />
            <Drawer.Screen name="login" />
          </Drawer>
          <StatusBar style="auto" />
        </AuthProvider>
      </SafeAreaProvider>
    </GestureHandlerRootView>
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
          style={({ pressed }) => [
            styles.closeButton,
            pressed && styles.closePressed,
          ]}
        >
          <Text style={styles.closeText}>Đóng</Text>
        </Pressable>
      </View>

      <MenuTree variant="drawer" />
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1 },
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
