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
import { Stack } from 'expo-router';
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
                QUAN TRỌNG: statusBarStyle phải đặt Ở ĐÂY, không chỉ ở
                <StatusBar> hay Info.plist.

                Lý do (đọc source react-native-screens):
                - RNSScreen.mm:1969 `preferredStatusBarStyle` trả về
                  `statusBarStyleForRNSStatusBarStyle(self.screenView.statusBarStyle)`
                - Mặc định là RNSStatusBarStyleAuto (RNSEnums.h:50)
                - `Auto` đọc UITraitCollection.currentTraitCollection — tức
                  TRAIT CỦA MÁY, không phải Info.plist
                - Màn hình của react-native-screens nằm TRÊN root view controller
                  nên nó THẮNG mọi cấu hình khác

                Hệ quả: máy ở dark mode + Auto -> chữ SÁNG -> trắng trên nền
                trắng, mất giờ/sóng/pin. Đây là lỗi Sếp gặp mà hai lần sửa
                trước (Info.plist, <StatusBar>) đều không giải quyết được.
              */
              statusBarStyle: 'dark',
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
