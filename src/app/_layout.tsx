/**
 * Layout gốc — Stack ngoài cùng.
 *
 * KIẾN TRÚC: Stack bọc ngoài, Drawer nằm trong `(drawer)/_layout.tsx`.
 *
 * Vì sao phải Stack ở ngoài:
 * - Màn con như `/company`, `/year` cần lịch sử điều hướng để `router.back()`
 *   quay về được.
 * - Cần cử chỉ VUỐT TỪ MÉP TRÁI để back — đó là `gestureEnabled` của Stack.
 *
 * Trước đây đặt `Drawer` ở root: `router.back()` không có chỗ quay về (drawer
 * không giữ stack history) nên Sếp vào "Chọn đơn vị" bị kẹt, không back được.
 *
 * `gestureEnabled: true` — vuốt từ mép trái để back. Nhưng Stack và Drawer
 * DÙNG CÙNG cử chỉ mép trái, nên `(drawer)/_layout.tsx` đặt `swipeEdgeWidth`
 * hẹp hơn để không tranh chấp: màn con (Stack) được ưu tiên back, màn gốc
 * (Drawer) mới mở menu.
 */
/*
 * `Stack` từ `expo-router/js-stack`, KHÔNG phải `expo-router`.
 *
 * LÝ DO (lỗi app tắt ngay khi mở trên iOS 26, 2026-12-13):
 *
 * Stack mặc định dùng `@react-navigation/native-stack` → render
 * `ScreenStackItem` của `react-native-screens` cho MỌI route. Trong
 * `ScreenStackItem.tsx:157`:
 *
 *   const shouldUseSafeAreaView = isIOS26OrHigher;
 *
 * với `PlatformUtils.ts:3`:
 *
 *   parseInt(Platform.Version, 10) >= 26
 *
 * Nên trên iOS 26+ mọi screen bị bọc `<RNSSafeAreaView>`, và
 * `RNSSafeAreaViewShadowNode::adjustLayoutWithState()`
 * (RNSSafeAreaViewShadowNode.cpp:39-42) deref `state->getData()` KHÔNG kiểm
 * null → SIGSEGV → app tắt, không có log JS.
 *
 * Bug CHƯA được vá ở bất kỳ bản nào: đã đọc source 4.30.1, 4.31.0 và
 * 4.32.0-nightly — cả ba cùng một dòng `state->getData()`.
 *
 * `js-stack` dùng `react-navigation/stack` (JS thuần) → render
 * `Screens.Screen`, KHÔNG dùng `ScreenStackItem`
 * (xem react-navigation/stack/views/Screens.js) → không có
 * `RNSSafeAreaView` → không crash.
 *
 * Đánh đổi: mất native header + một phần animation của iOS. App đã đặt
 * `headerShown: false` ở mọi Stack.Screen nên ảnh hưởng nhỏ.
 *
 * Xem docs/TESTING.md §2b và docs/DECISIONS.md.
 */
import { Stack } from 'expo-router/js-stack';
import { StatusBar } from 'expo-status-bar';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import { SafeAreaProvider } from 'react-native-safe-area-context';

import { AuthProvider } from '@/hooks/useAuth';

export default function RootLayout() {
  return (
    // GestureHandlerRootView BẮT BUỘC bọc ngoài để cử chỉ vuốt hoạt động.
    // Thiếu nó, cử chỉ vuốt KHÔNG ăn trên native — web không phát hiện được.
    <GestureHandlerRootView style={{ flex: 1 }}>
      <SafeAreaProvider>
        <AuthProvider>
          <Stack
            screenOptions={{
              headerShown: false,
              // Vuốt từ mép trái để back — chuẩn iOS.
              gestureEnabled: true,
              /*
                KHÔNG còn `statusBarStyle` — `js-stack` không hỗ trợ option này
                (không đi qua react-native-screens nên không có
                `preferredStatusBarStyle`).

                Trước đây khi dùng native stack, `RNSScreen.mm:1969` trả
                `RNSStatusBarStyleAuto` → đọc trait của MÁY → dark mode làm chữ
                status bar thành trắng trên nền trắng, mất giờ/sóng/pin. Phải
                đặt `statusBarStyle: 'dark'` ở đây mới thắng.

                Giờ dùng js-stack nên `<StatusBar style="dark" />` bên dưới là
                đủ. Cần kèm `UIViewControllerBasedStatusBarAppearance = true`
                trong Info.plist (xem app.json) — thiếu key đó thì
                react-native-screens log lỗi và status bar không đổi được.
              */
            }}
          >
            <Stack.Screen name="(drawer)" />
            <Stack.Screen name="company" />
            <Stack.Screen name="year" />
            <Stack.Screen name="login" />
            {/*
              Bước 2 đăng nhập khi tài khoản bật 2FA. Màn này KHÔNG có nút back
              của Stack — người dùng phải chọn "Quay lại đăng nhập" hoặc xác
              thực xong, tránh thoát giữa chừng làm mất challenge.
            */}
            <Stack.Screen name="two-factor" options={{ gestureEnabled: false }} />
            {/*
              Các màn danh mục: `in/dict/indmvt`, `so/dict/ardmkh`…
              KHÔNG khai báo từng màn ở đây — Expo Router tự sinh route từ cấu
              trúc thư mục, khớp `portal.route` của menu SimbaERP. Khai báo tay
              495 màn là không maintain được.
            */}
          </Stack>
          {/*
            LUÔN 'dark' — chữ status bar màu tối, không phụ thuộc chế độ máy.

            Vì sao không dùng 'auto': app dùng nền SÁNG cố định (header trắng,
            nền gray-50). Nếu máy đang DARK MODE, 'auto' chọn chữ màu SÁNG →
            trắng trên trắng, mất hẳn giờ/sóng/pin. Đây là lỗi Sếp gặp.

            App không hỗ trợ dark mode (chưa có token cho dark), nên cố định
            'dark' là đúng và nhất quán.
          */}
          <StatusBar style="dark" />
        </AuthProvider>
      </SafeAreaProvider>
    </GestureHandlerRootView>
  );
}
