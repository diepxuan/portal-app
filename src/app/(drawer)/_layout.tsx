import { Drawer } from 'expo-router/drawer';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { router } from 'expo-router';

import { DICT_CONFIGS, routeToPath } from '@/api/dictConfigs';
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
        BỐ CỤC: ngữ cảnh (tên/email + công ty/năm) → menu (giữa) → đăng xuất.

        KHÔNG có tiêu đề "Menu" và nút "Đóng" — Sếp yêu cầu bỏ. Đóng ngăn kéo
        bằng: vuốt sang trái, hoặc bấm ra ngoài (overlay).

        Menu là phần DUY NHẤT co giãn (`flex: 1`) nên chiếm hết khoảng trống
        giữa; ngữ cảnh và đăng xuất bám mép trên/dưới.
      */}
      <View style={styles.contextWrap}>
        <WorkContext />
      </View>

      {/*
        Lối vào 11 danh mục đã có API — SINH TỪ `DICT_CONFIGS`, không viết tay.
        Thêm danh mục mới = thêm 1 object vào config, danh sách này tự dài ra.
        Route khớp `portal.route`: `in.dict.indmvt` → `/in/dict/indmvt`.
      */}
      <View style={styles.shortcuts}>
        <ScrollView
          style={styles.shortcutScroll}
          contentContainerStyle={styles.shortcutList}
          showsVerticalScrollIndicator={false}
        >
          {DICT_CONFIGS.map((config) => (
            <Pressable
              key={config.key}
              accessibilityRole="button"
              accessibilityLabel={`Mở ${config.title}`}
              onPress={() => {
                onClose();
                router.push(routeToPath(config.key) as never);
              }}
              style={({ pressed }) => [styles.shortcut, pressed && styles.shortcutPressed]}
            >
              <Text style={styles.shortcutText} numberOfLines={1}>
                {config.title}
              </Text>
              <Text style={styles.shortcutChevron}>›</Text>
            </Pressable>
          ))}
        </ScrollView>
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
    paddingTop: spacing.lg,
  },
  shortcuts: {
    paddingHorizontal: spacing.md,
    paddingTop: spacing.sm,
  },
  // Danh sách 11 danh mục — giới hạn cao để menu bên dưới vẫn thấy.
  shortcutScroll: { maxHeight: 160 },
  shortcutList: { gap: spacing.xs },
  shortcut: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    borderWidth: 1,
    borderColor: colors.border,
    backgroundColor: colors.surface,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.md,
  },
  shortcutPressed: { backgroundColor: colors.neutral },
  shortcutText: {
    fontSize: fontSize.sm,
    fontWeight: fontWeight.medium,
    color: colors.onSurface,
  },
  shortcutChevron: { fontSize: fontSize.lg, color: colors.secondary },
  // Menu co giãn chiếm khoảng trống giữa → luôn nằm "ở giữa" ngăn kéo.
  menuWrap: { flex: 1, marginTop: spacing.sm },
  signOutWrap: {
    paddingHorizontal: spacing.md,
    paddingTop: spacing.md,
  },
});
