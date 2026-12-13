# Quy trình kiểm tra trước khi báo xong

Tài liệu này ra đời sau hai lỗi nghiêm trọng **cùng một nguyên nhân gốc**: chỉ
kiểm tra một nền tảng rồi báo xong.

| Ngày | Lỗi | Hậu quả |
|---|---|---|
| 2026-12-12 | Tạo `vatTuRepo.ts` mà quên `.web.ts` | Web hiện "0 vật tư", spinner quay mãi |
| 2026-12-12 | `import * as SQLite from 'expo-sqlite'` tĩnh | **App tắt ngay khi mở** trên iPhone |

Cả hai đều **không bị** `tsc` và `expo lint` bắt. Phải có bước kiểm riêng.

---

## 1. Một lệnh duy nhất

```bash
npm run check
```

Chạy 4 bước, dừng ngay khi một bước fail:

| Bước | Kiểm gì |
|---|---|
| `check:types` | `tsc --noEmit` — kiểu TypeScript |
| `check:lint` | `expo lint` — quy ước code |
| `check:native` | Không `import` tĩnh thư viện native (§2) |
| `check:pairs` | Module storage có đủ cặp `.ts` + `.web.ts` (§3) |

**`npm run check` là điều kiện tối thiểu, KHÔNG phải điều kiện đủ.** Vẫn phải
chạy thật (§4).

---

## 2. Cấm import tĩnh thư viện native

### Vì sao

Nhiều thư viện Expo gọi `requireNativeModule` ở **module scope** — ném lỗi ngay
khi file được nạp, chưa cần gọi hàm nào:

```js
// node_modules/expo-sqlite/build/ExpoSQLite.js
import { requireNativeModule } from 'expo';
export default requireNativeModule('ExpoSQLite');   // throw nếu thiếu
```

```js
// node_modules/expo-modules-core/build/requireNativeModule.js
export function requireNativeModule(moduleName) {
  const nativeModule = requireOptionalNativeModule(moduleName);
  if (!nativeModule) {
    throw new Error(`Cannot find native module '${moduleName}'`);
  }
  return nativeModule;
}
```

Nếu bản build thiếu native code (chưa `pod install`, build cũ, Expo Go), lỗi xảy
ra **trước khi React render** → app tắt ngay, **không có log JS**.

### Luật

| Viết | Đánh giá |
|---|---|
| `import type { Foo } from 'expo-sqlite'` | ĐƯỢC — TypeScript xoá khi biên dịch |
| `const mod = await import('expo-sqlite')` trong hàm | ĐƯỢC — nạp động, có try/catch |
| `import * as SQLite from 'expo-sqlite'` | **SAI** |
| `import { openDatabaseAsync } from 'expo-sqlite'` | **SAI** |

### Khuôn mẫu đúng

```ts
// Chỉ lấy KIỂU — không kéo module vào bundle
import type { SQLiteDatabase } from 'expo-sqlite';

type SqliteModule = typeof import('expo-sqlite');

let sqliteModule: SqliteModule | null = null;
let failed = false;

async function loadSqlite(): Promise<SqliteModule | null> {
  if (sqliteModule) return sqliteModule;
  if (failed) return null;

  try {
    sqliteModule = await import('expo-sqlite');
    return sqliteModule;
  } catch {
    failed = true;      // Thiếu native module — coi như không có cache
    return null;
  }
}
```

Nơi gọi **phải** xử lý trường hợp `null`: dùng API trực tiếp thay vì crash.

### Thư viện nào nguy hiểm

Sinh từ `expo-module.config.json` (khai báo `apple`/`android`) —
`scripts/check-native-imports.js` giữ danh sách:

```
expo-asset        expo-file-system   expo-modules-core   expo-sqlite
expo-constants    expo-font          expo-modules-jsi    expo-status-bar
expo-device       expo-glass-effect  expo-router         expo-symbols
expo-image        expo-keep-awake    expo-secure-store   expo-system-ui
expo-linking      expo-splash-screen expo-web-browser
react-native-gesture-handler  react-native-reanimated
react-native-screens          react-native-safe-area-context
```

**Đã xác nhận từ source là AN TOÀN** (dùng `requireOptionalNativeModule`, trả
`null` thay vì throw):

```
expo-status-bar   expo-constants   expo-font
```

Vẫn nằm trong danh sách ngoại lệ của script, kèm lý do.

### Khi thêm thư viện mới

```bash
npm run check:native     # phải sạch
```

Nếu báo vi phạm, **đọc source trước khi sửa**:

```bash
cat node_modules/<pkg>/build/Expo<Name>.js
```

- `requireNativeModule(...)` → **nguy hiểm**, phải nạp động
- `requireOptionalNativeModule(...)` → an toàn, thêm vào `ALLOWED_STATIC` kèm lý do

**Không thêm vào `ALLOWED_STATIC` chỉ để cho qua.**

---

## 2b. iOS 26 — cấm `Stack` từ `expo-router`

### Vì sao

Ngày 2026-12-13, iPhone chạy **iOS 26** mở app là tắt, không log JS. Chuỗi nhân quả:

| # | Bước | Nguồn |
|---|---|---|
| 1 | `Stack` của `expo-router` dùng `@react-navigation/native-stack` | `expo-router/build/layouts/Stack.js` |
| 2 | Native-stack render `ScreenStackItem` cho **mọi** route | `react-navigation/native-stack` |
| 3 | `ScreenStackItem.tsx:157`: `shouldUseSafeAreaView = isIOS26OrHigher` | |
| 4 | `PlatformUtils.ts:3`: `parseInt(Platform.Version, 10) >= 26` | |
| 5 | iOS 26+ → bọc MỌI screen trong `<RNSSafeAreaView>` | |
| 6 | `RNSSafeAreaViewShadowNode.cpp:39-42` deref `state->getData()` **không kiểm null** | |
| 7 | `state` null → **SIGSEGV** → app tắt trước khi React render | |

```cpp
// RNSSafeAreaViewShadowNode.cpp:38-42
auto state = std::static_pointer_cast<...>(getState());
auto stateData = state->getData();     // ← không có `if (!state) return;`
```

**Bug chưa vá ở bất kỳ bản nào** — đã đọc source `4.30.1`, `4.31.0`,
`4.32.0-nightly`: cả ba cùng dòng `state->getData()`.

### Luật

| Viết | |
|---|---|
| `import { Stack } from 'expo-router/js-stack'` | **ĐÚNG** — JS stack, render `Screens.Screen` |
| `import { Stack } from 'expo-router'` | **SAI** — native stack → `ScreenStackItem` → crash |

`js-stack` dùng `react-navigation/stack` (JS thuần) → render `Screens.Screen`
(xem `react-navigation/stack/views/Screens.js`), **không** có
`ScreenStackItem` → không có `RNSSafeAreaView` → không crash.

### Đánh đổi

| Mất | Ảnh hưởng |
|---|---|
| Native header | Không — app đặt `headerShown: false` mọi screen |
| Native animation | Nhỏ — chuyển màn JS mượt trên iPhone hiện đại |
| `statusBarStyle` trong `screenOptions` | **Có** — `js-stack` không hỗ trợ option này |

**Status bar:** dùng `<StatusBar style="dark" />` của `expo-status-bar`, kèm
`UIViewControllerBasedStatusBarAppearance = true` trong Info.plist
(plugin `plugins/withViewControllerStatusBar.js`). Thiếu key đó thì
`react-native-screens` log lỗi và style không đổi được.

### Guard

`scripts/check-ios26-stack.js` — chạy trong `npm run check`. Bắt mọi
`import { Stack } from 'expo-router'` trong `src/app/`.

Đã chứng minh guard bắt lỗi: tái tạo import cũ → `exit 1`; khôi phục → `exit 0`.

---

## 3. Module storage phải có cặp `.ts` + `.web.ts`

### Vì sao

Metro tự chọn file theo nền tảng. Nếu chỉ có `foo.ts` mà quên `foo.web.ts`:

- Web nạp `foo.ts` → chạm `expo-sqlite` → **vỡ bundle** (wasm không resolve)
- Hoặc nếu bọc try/catch: web **hỏng im lặng** — hiện 0 dòng, spinner quay mãi

### Cặp hiện có

| Module | Bản mobile | Bản web |
|---|---|---|
| `db` | SQLite (expo-sqlite) | stub, ném lỗi có kiểm soát |
| `menuRepo` | SQLite | localStorage |
| `dictRepo` | SQLite | localStorage |

### Thêm module storage mới

1. Viết `src/storage/foo.ts` (mobile)
2. Viết `src/storage/foo.web.ts` (web) — **cùng interface**
3. Thêm `'foo'` vào `REQUIRED_PAIRS` trong `scripts/check-platform-pairs.js`
4. `npm run check:pairs`

---

## 4. Chạy thật — KHÔNG được bỏ qua

`npm run check` chỉ kiểm tĩnh. Lỗi runtime chỉ lộ khi chạy.

### Bắt buộc trước khi báo xong

| Nền tảng | Cách | Kiểm gì |
|---|---|---|
| **Web** | `npx expo start --web` | route render, không lỗi console |
| **iPhone** | `./dev.sh start` | **mở được app, không tắt** |

**Lỗi 2026-12-12 chỉ lộ trên iPhone** — web hoàn toàn bình thường vì Metro chọn
`db.web.ts`. Test web một mình là **không đủ**.

### Khi không có máy thật

Máy dev là Linux, không có Xcode. Nếu không test được iPhone:

1. Nói rõ trong báo cáo: **"chưa test trên iPhone"**
2. Liệt kê chính xác đã kiểm gì
3. **Không viết "đã xong"** khi chưa chạy thật

### Checklist runtime tối thiểu

| # | Kiểm |
|---|---|
| 1 | App **mở được**, không tắt ngay |
| 2 | Đăng nhập → vào dashboard |
| 3 | Vuốt mép trái → ngăn kéo mở |
| 4 | Chạm một mục danh mục → dữ liệu hiện |
| 5 | Tắt mạng → mở lại → vẫn hiện (cache) |

---

## 5. Trước khi tạo PR

```bash
npm run check          # 4 bước tĩnh
npx expo start --web    # chạy thật trên web
```

Rồi tự hỏi:

| Câu hỏi | Nếu "có" |
|---|---|
| Có thêm thư viện native? | Đọc source, xem có throw ở module scope không |
| Có thêm module storage? | Đã có cặp `.web.ts` chưa |
| Đã test nền tảng nào? | Ghi rõ trong PR — đừng nói chung chung |
| Có chỗ nào "chắc là chạy được"? | Test chỗ đó |

---

## 6. Lỗi đã từng lọt qua

| Lỗi | Vì sao lọt | Bước nào bắt được giờ |
|---|---|---|
| Quên `.web.ts` | `tsc`/`lint` không thấy; chỉ test web nên web hỏng im lặng | `check:pairs` |
| `import * as SQLite` tĩnh | Chỉ test web (Metro chọn `db.web.ts`) | `check:native` |
| `Stack` từ `expo-router` (iOS 26 crash) | Máy dev Linux không có iOS 26 | `check:ios26` |
| `openDictStore` thiếu try/catch | Không có lỗi khi test vì DB luôn mở được trên web | Review + `kind: 'none'` |
| Hiểu ngược `ksd` | Không đọc `PROJECT_CONVENTIONS.md` | Review tài liệu Portal |

**Bài học chung:** ba lỗi đầu đều lọt vì **chỉ kiểm một nền tảng**. Guard chỉ
bắt được lỗi đã biết — vẫn phải chạy thật (§4).

---

## 7. Kết luận

```
npm run check                    ← điều kiện tối thiểu
npx expo start --web             ← chạy thật web
./dev.sh start                   ← chạy thật iPhone (nếu có)
báo cáo: đã kiểm gì, CHƯA kiểm gì
```

**Không báo xong khi chưa chạy thật.** Nếu không chạy được nền tảng nào, ghi rõ
trong báo cáo thay vì im lặng.
