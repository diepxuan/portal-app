/**
 * Config plugin: bật `UIViewControllerBasedStatusBarAppearance` trong Info.plist.
 *
 * VÌ SAO CẦN
 * ----------
 * `react-native-screens` log lỗi (và KHÔNG đổi được status bar) nếu thiếu key:
 *
 *   // node_modules/react-native-screens/ios/RNSScreenWindowTraits.mm:8-22
 *   + (void)assertViewControllerBasedStatusBarAppearenceSet {
 *     BOOL viewControllerBasedAppearence =
 *         [[[NSBundle mainBundle] objectForInfoDictionaryKey:
 *             @"UIViewControllerBasedStatusBarAppearance"] boolValue];
 *     if (!viewControllerBasedAppearence) {
 *       RCTLogError(@"If you want to change the appearance of status bar, you have to change
 *         UIViewControllerBasedStatusBarAppearance key in the Info.plist to YES");
 *     }
 *   }
 *
 * Lỗi này Sếp đã gặp trong log Xcode:
 *
 *   If you want to change the appearance of status bar, you have to change
 *   UIViewControllerBasedStatusBarAppearance key in the Info.plist to YES
 *
 * `expo-status-bar` plugin KHÔNG set key này (đã đọc
 * `node_modules/expo-status-bar/plugin/build/withStatusBar.js`).
 *
 * VÌ SAO PHẢI LÀ `true`
 * --------------------
 * - `true`: mỗi UIViewController tự quyết định style status bar. Đây là cách
 *   `<StatusBar style="dark" />` của expo-status-bar hoạt động.
 * - `false` (mặc định của iOS khi thiếu key): status bar do app quyết định qua
 *   `UIStatusBarStyle` — đổi runtime KHÔNG ăn.
 *
 * App dùng nền sáng cố định nên cần ép chữ tối ở runtime; nếu không, máy ở dark
 * mode sẽ cho chữ sáng trên nền trắng → mất giờ/sóng/pin.
 */

const { withInfoPlist } = require('expo/config-plugins');

/** @param {import('expo/config').ExpoConfig} config */
function withViewControllerStatusBar(config) {
  return withInfoPlist(config, (mod) => {
    // true = UIViewController quyết định style -> <StatusBar> đổi được runtime.
    mod.modResults.UIViewControllerBasedStatusBarAppearance = true;

    return mod;
  });
}

module.exports = withViewControllerStatusBar;
