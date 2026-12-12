import { Drawer } from 'expo-router/drawer';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { MenuTree } from '@/components/menu/MenuTree';
import { PrimaryButton } from '@/components/PrimaryButton';
import { WorkContext } from '@/components/WorkContext';
import { useAuth } from '@/hooks/useAuth';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

/**
 * Ngăn kéo menu — nằm TRONG Stack (xem `app/_layout.tsx`).
 *
 * Cử chỉ:
 * - Vuốt từ MÉP TRÁI sang phải → mở ngăn kéo menu.
 * - Vuốt sang TRÁI khi đang mở → đóng, về màn hình chính.
 * - Bấm ra ngoài hoặc nút 'Đóng' cũng đóng.
 *
 * VÌ SAO `swipeEdgeWidth` LÀ 40px:
 * ĐÃ BỎ nút 'Menu' ở header theo yêu cầu Sếp — vuốt là cách DUY NHẤT để mở
 * ngăn kéo. Nên vùng nhận cử chỉ phải đủ rộng (40px) mới dùng được một tay.
 *
 * Đánh đổi: Stack ở ngoài cũng dùng cử chỉ mép trái để back. Ở màn con
 * (`/company`, `/year`), drawer KHÔNG hoạt động (chỉ có ở `(drawer)` group),
 * nên 40px không tranh chấp với back. Đó là lý do tăng được.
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
  /*
   * Drawer KHÔNG phải màn hình — nó phủ lên màn hình nên KHÔNG có SafeAreaView
   * tự động. Phải cộng `insets.top` thủ công, nếu không tiêu đề "Menu" và nút
   * "Đóng" bị tai thỏ (Dynamic Island) che mất.
   *
   * Dùng `useSafeAreaInsets` thay `SafeAreaView` vì panel cần nền trắng tràn
   * xuống đáy (SafeAreaView sẽ chừa viền trên và dưới, lộ nền màn hình).
   */
  const insets = useSafeAreaInsets();
  const { signOut } = useAuth();

  return (
    <View style={[styles.panel, { paddingTop: insets.top }]}>
      {/*
        BỐ CỤC: tiêu đề → ngữ cảnh (tên/email + công ty/năm) → menu (giữa)
        → đăng xuất (cuối).

        Menu là phần DUY NHẤT co giãn (`flex: 1`) nên chiếm hết khoảng trống
        giữa; ngữ cảnh và đăng xuất bám mép trên/dưới.
      */}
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

      <View style={styles.contextWrap}>
        <WorkContext />
      </View>

      <View style={styles.menuWrap}>
        <MenuTree variant="drawer" />
      </View>

      {/*
        Nút đăng xuất ở CUỐI ngăn kéo, cộng `insets.bottom` để home indicator
        không che.
      */}
      <View style={[styles.signOutWrap, { paddingBottom: insets.bottom + spacing.md }]}>
        <PrimaryButton label="Đăng xuất" onPress={signOut} />
      </View>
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
  contextWrap: {
    paddingHorizontal: spacing.md,
    paddingTop: spacing.md,
  },
  // Menu co giãn chiếm khoảng trống giữa → luôn nằm "ở giữa" ngăn kéo.
  menuWrap: { flex: 1, marginTop: spacing.sm },
  signOutWrap: {
    paddingHorizontal: spacing.md,
    paddingTop: spacing.md,
  },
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
