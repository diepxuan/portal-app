# UI-STYLE.md — Chuẩn giao diện mobile, để web làm theo

> **App là chuẩn, web theo app.** File này chép chính xác style đang chạy trong
> `portal-app` (React Native) để agent web dựng sidebar/màn hình trên Portal
> giống hệt khi nhìn trên mobile.
>
> Cập nhật: 2026-12-07 · Nguồn: `src/tokens/`, `src/app/menu.tsx`,
> `src/app/company.tsx`, `src/app/year.tsx`, `src/components/`
>
> Base CSS framework của Portal: **Tailwind**. Mọi giá trị dưới đây đều map
> 1-1 sang class Tailwind — cột "Tailwind" ghi class tương đương.

---

## 0. Quy tắc gốc

1. **Giá trị số của app là số thật** (`fontSize: 14` = 14px). Chép nguyên, không
   quy đổi sang rem.
2. **Grid 4px.** Cấm giá trị lẻ như 5px, 7px, 13px. App chỉ dùng 4/8/12/16/24/32.
3. **Tối đa 2 weight trong một màn hình:** 400 và 600. Không dùng 700.
4. **Không hover trên mobile** → app dùng `pressed`. Web phải có **cả hai**:
   `hover:` cho chuột và `active:` cho chạm.
5. **Bo góc 8px hoặc 12px.** Không dùng `rounded-full` cho khối, chỉ cho badge.
6. **Không đổ bóng nặng.** App không dùng shadow nào — chỉ dùng viền 1px
   `colors.border`.

---

## 1. Token màu

| Token app | Hex | Tailwind | Dùng cho |
|---|---|---|---|
| `primary` | `#2563EB` | `blue-600` | Action chính, link, focus ring |
| `primaryHover` | `#1D4ED8` | `blue-700` | Hover/pressed của primary |
| `tertiary` | `#0EA5E9` | `sky-500` | Nhấn nhẹ, breadcrumb |
| `neutral` | `#F9FAFB` | `gray-50` | **Nền trang** |
| `surface` | `#FFFFFF` | `white` | Nền card/hàng/bảng |
| `onSurface` | `#1F2937` | `gray-800` | **Chữ chính** |
| `secondary` | `#6B7280` | `gray-500` | Chữ phụ, metadata, placeholder |
| `border` | `#E5E7EB` | `gray-200` | **Viền 1px** mọi khối |
| `error` | `#DC2626` | `red-600` | Lỗi, chữ cảnh báo |
| `success` | `#16A34A` | `green-600` | Badge hoàn thành |
| `warning` | `#CA8A04` | `yellow-600` | Menu đang tắt, cảnh báo |
| `info` | `#4F46E5` | `indigo-600` | Banner success |
| `selectedBg` | `#EFF6FF` | `blue-50` | Nền hàng/mục **đang chọn** |
| `selectedBadgeBg` | `#DBEAFE` | `blue-100` | Nền badge "Đang chọn" |
| `selectedText` | `#1E40AF` | `blue-800` | Chữ badge / ô năm đang chọn |
| `selectedBorder` | `#3B82F6` | `blue-500` | Viền ô đang chọn |

Nền trang luôn `gray-50`, khối nội dung luôn `white`. **Không dùng `bg-gray-100`**
cho nền trang trong app — app dùng `gray-50`.

---

## 2. Typography

| Token app | Size | Tailwind | Weight | Dùng |
|---|---|---|---|---|
| `fontSize.xs` | **12px** | `text-xs` | 400 hoặc 500 | Caption, label nhỏ, badge, ghi chú |
| `fontSize.sm` | **14px** | `text-sm` | 400 hoặc 500 | Nội dung chính, tên menu, ô input |
| `fontSize.lg` | **18px** | `text-lg` | 600 | Tiêu đề modal |
| `fontSize.xl` | **20px** | `text-xl` | 600 | Tiêu đề màn hình con (Chọn đơn vị) |
| `fontSize['2xl']` | **24px** | `text-2xl` | 600 | Tiêu đề màn hình chính |

Weight: `normal` 400 · `medium` 500 · `semibold` 600. **Cấm 700.**

Mono (`font-mono`) cho: mã menu, mã công ty, route.

---

## 3. Spacing & radius

| Token app | px | Tailwind |
|---|---|---|
| `spacing.xs` | **4** | `p-1` / `gap-1` |
| `spacing.sm` | **8** | `p-2` / `gap-2` |
| `spacing.md` | **12** | `p-3` / `gap-3` |
| `spacing.lg` | **16** | `p-4` / `gap-4` |
| `spacing.xl` | **24** | `p-6` / `gap-6` |
| `spacing.xxl` | **32** | `p-8` / `gap-8` |
| `radius.md` | **8** | `rounded-lg` |
| `radius.lg` | **12** | `rounded-xl` |

---

## 3a. Status bar và chế độ sáng/tối

**App CHỈ hỗ trợ chế độ SÁNG (light).** Không có token cho dark mode.

| Cấu hình | Giá trị | Vì sao |
|---|---|---|
| `app.json` → `userInterfaceStyle` | `light` | App chỉ có token light; khai `automatic` là sai thực tế |
| `app.json` → `ios.userInterfaceStyle` | `light` | iOS ghi vào Info.plist `UIUserInterfaceStyle: Light` |
| `app.json` → `android.userInterfaceStyle` | `light` | Android không tự đảo màu |
| `<StatusBar style>` | `dark` | Chữ status bar **màu tối**, luôn đọc được trên nền sáng |

**Lỗi đã gặp:** để `StatusBar style="auto"` + `userInterfaceStyle: automatic`.
Khi máy ở **dark mode**, `auto` chọn chữ status bar **màu sáng** → trắng trên nền
trắng → mất hẳn giờ, sóng, pin, thông báo. Sếp báo *"biểu tượng thời gian sim
sóng mạng pin đều không thấy được"*.

**Quy tắc:** app nền sáng thì status bar phải `dark` **cố định**, không để `auto`.
Nếu sau này làm dark mode thật, phải có token dark trước rồi mới đổi sang `auto`.

### BẮT BUỘC: khai báo qua config plugin, không chỉ set runtime

`<StatusBar style="dark" />` **KHÔNG ĐỦ** trên iOS. App dùng scene-based life
cycle (`SceneDelegate`), nên `UIStatusBarStyle` phải có trong `Info.plist`.

**Phải thêm plugin vào `app.json`:**

```json
"plugins": [
  ["expo-status-bar", { "style": "dark" }]
]
```

Plugin này ghi `UIStatusBarStyle = UIStatusBarStyleDarkContent` vào Info.plist.

**Kiểm chứng bằng prebuild:**

```bash
npx expo prebuild -p ios --clean
python3 -c "import plistlib; print(plistlib.load(open('ios/portalapp/Info.plist','rb'))['UIStatusBarStyle'])"
# Kỳ vọng: UIStatusBarStyleDarkContent
# Nếu là UIStatusBarStyleDefault → fix CHƯA ăn
```

Android: plugin ghi `android:windowLightStatusBar = true` (chữ tối).

### NGUYÊN NHÂN CUỐI CÙNG: phải đặt `statusBarStyle` trong `screenOptions`

Info.plist và `<StatusBar>` **vẫn chưa đủ**. `react-native-screens` có
`preferredStatusBarStyle` riêng, nằm TRÊN root view controller nên **ghi đè**
mọi cấu hình khác.

`RNSScreenWindowTraits.mm:44-47` — mặc định `Auto` đọc trait của **MÁY**:

```objc
case RNSStatusBarStyleAuto:
  return [UITraitCollection.currentTraitCollection userInterfaceStyle] == UIUserInterfaceStyleDark
      ? UIStatusBarStyleLightContent : UIStatusBarStyleDarkContent;
```

Máy ở dark mode → chữ SÁNG → trắng trên nền trắng.

**Cách đúng — đặt trong `screenOptions` của Stack:**

```tsx
<Stack screenOptions={{ statusBarStyle: 'dark' }}>
```

Ba lớp phải khớp nhau:

| Lớp | Cấu hình |
|---|---|
| Info.plist | plugin `expo-status-bar` → `UIStatusBarStyleDarkContent` |
| Navigation screen | `screenOptions.statusBarStyle: 'dark'` ← **quyết định** |
| Android | `android:windowLightStatusBar = true` |

---

## 3b. Ngăn kéo menu (drawer) — cử chỉ và kích thước

**Cử chỉ (mobile):**

| Thao tác | Kết quả |
|---|---|
| Vuốt từ **mép trái** sang phải | Mở ngăn kéo menu |
| Vuốt sang **trái** khi đang mở | Đóng, về màn hình chính |
| Bấm ra ngoài ngăn kéo | Đóng |
| Bấm nút **Menu** ở header | Mở (dự phòng cho người không quen vuốt) |

Vùng nhận cử chỉ: **40px** tính từ mép trái (`swipeEdgeWidth: 40`) — đủ rộng để
vuốt dễ, đủ hẹp để không cản cuộn danh sách.

**Kích thước ngăn kéo:**

| Thuộc tính | Giá trị |
|---|---|
| Chiều rộng | `86%` màn hình, tối đa **360px** |
| Nền | `white` (`colors.surface`) |
| Kiểu trượt | `front` — đè lên màn hình chính, không đẩy nội dung sang ngang |
| Backdrop | `rgba(17, 24, 39, 0.45)` → `bg-gray-900/45` |

**Header ngăn kéo:**

```html
<div class="flex items-center justify-between border-b border-gray-200 px-4 pt-4 pb-2">
  <h2 class="text-xl font-semibold text-gray-800">Menu</h2>
  <button class="rounded-lg bg-gray-50 px-3 py-1 text-sm font-medium text-blue-600">Đóng</button>
</div>
```

| Thành phần | Spec |
|---|---|
| Tiêu đề | 20px / 600 / `gray-800` |
| Nút Đóng | nền `gray-50`, bo 8px, chữ 14px/500 `blue-600` |
| Viền dưới | 1px `gray-200` |

**Nội dung:** cây menu dạng `drawer` — bỏ tiêu đề lớn "Menu" + dòng thống kê của
bản toàn màn hình, **giữ ô tìm kiếm** (665 menu, không cuộn tay tìm được). Dòng
thống kê chuyển xuống dưới ô tìm kiếm, cỡ 12px `gray-500`.

**Trên web:** ngăn kéo hoạt động bằng click, không có cử chỉ vuốt. Web phải có
nút mở menu ở header — không dựa vào vuốt.

### 3c. Điều hướng back — hai lớp

Kiến trúc: **Stack bọc ngoài, Drawer nằm trong** (`app/_layout.tsx` → `app/(drawer)/_layout.tsx`).

| Lớp | Cử chỉ mép trái | Dùng khi |
|---|---|---|
| **Stack** (ngoài) | Vuốt trái → **back** màn trước | Ở màn con: `/company`, `/year` |
| **Drawer** (trong) | `swipeEdgeWidth: 20` → mở menu | Ở màn gốc: `/`, `/menu` |

**Vì sao `swipeEdgeWidth` của Drawer chỉ 20px:** Stack và Drawer dùng cùng cử chỉ
mép trái. Để Drawer chiếm 20px, Stack giữ phần còn lại → ở màn con vuốt là back,
không mở nhầm menu.

**Mọi màn con phải có nút back hiển thị.** Cử chỉ vuốt là chuẩn iOS nhưng không
phải ai cũng biết, và trên máy to một tay khó vuốt hết mép màn hình.

```html
<button class="flex items-center gap-1 min-h-[44px] self-start rounded-lg
               border border-gray-200 bg-white px-3 py-2">
  <span class="text-xl leading-tight text-gray-800">‹</span>
  <span class="text-sm font-medium text-gray-800">Quay lại</span>
</button>
```

| Thuộc tính | Giá trị |
|---|---|
| Vùng chạm | tối thiểu **44px** |
| Viền | 1px `gray-200`, bo 8px, nền `white` |
| Icon | `‹` 20px `gray-800` |
| Chữ | 14px / 500 / `gray-800` |
| Hover/pressed | `gray-50` |

**Không có nút back ở** `/login` — chưa đăng nhập thì không có gì để quay về.

---

## 3d. Ngăn kéo menu — bố cục 4 phần

Ngăn kéo chứa **toàn bộ ngữ cảnh làm việc**, không chỉ cây menu.

```
┌─────────────────────────────────┐
│ Tran Ngoc Duc                   │  1. Ngữ cảnh
│ ductn@diepxuan.com              │
│ ┌─────────────────────────────┐ │
│ │ Công ty  Điệp Xuân (001) › │ │
│ │ Năm                     2026 › │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ [ Tìm theo mã hoặc tên menu  ]  │  3. Menu (flex: 1 → ở giữa)
│ 357/661 menu đang bật · 495 map │
│ ─────────────────────────────── │
│ Tổng hợp                   73 › │
│ Tiền mặt, Ngân hàng        25 › │
│ ...                             │
├─────────────────────────────────┤
│        [ Đăng xuất ]            │  4. Đăng xuất (cuối)
└─────────────────────────────────┘
```

| Phần | Style | Vì sao |
|---|---|---|---|
| Ngữ cảnh | cố định, `flex: 0` | luôn ở trên |
| Lối vào danh mục | cố định | "Danh mục vật tư" |
| **Menu** | **`flex: 1`** | **co giãn chiếm khoảng trống → luôn "ở giữa"** |
| Đăng xuất | cố định, `flex: 0` + `insets.bottom` | luôn ở cuối |

**KHÔNG có tiêu đề "Menu" và nút "Đóng"** — đóng bằng vuốt trái hoặc bấm ra
ngoài overlay.

**Điểm kỹ thuật:** chỉ `menuWrap` có `flex: 1`. Nhờ vậy menu chiếm hết khoảng
trống giữa, còn ngữ cảnh và đăng xuất bám mép trên/dưới — không cần
`justifyContent: 'space-between'`.

```tsx
<View style={[styles.panel, { paddingTop: insets.top }]}>
  <View style={styles.contextWrap}><WorkContext /></View>
  <View style={styles.shortcuts}>…lối vào danh mục…</View>
  <View style={styles.menuWrap}><MenuTree variant="drawer" /></View>
  <View style={[styles.signOutWrap, { paddingBottom: insets.bottom + spacing.md }]}>
    <PrimaryButton label="Đăng xuất" onPress={signOut} />
  </View>
</View>
```

### Component `WorkContext`

Tên/email + 2 nút chọn Công ty/Năm — tách riêng để dùng được nhiều nơi:

```tsx
<WorkContext />                    // có tên/email
<WorkContext hideIdentity />       // chỉ Công ty/Năm
```

| Thành phần | Spec |
|---|---|
| Tên | 20px / 600 / `gray-800` |
| Email | 14px / `gray-500` |
| Card | nền `white`, viền 1px `gray-200`, bo 12px, padding 12px |
| Dòng Công ty/Năm | label 14px `gray-500` trái · giá trị 14px/500 `gray-800` phải · chevron `›` |

---

## 3e. Trang chủ — CHỈ một card dashboard

Trang chủ giờ **chỉ có một card**, không có tên/email, không có Công ty/Năm,
không có nút đăng xuất — tất cả đã chuyển vào ngăn kéo.

```
┌─────────────────────────────────────┐
│ BẢNG ĐIỀU KHIỂN                     │
│ Đây là trang dashboard — nơi hiển   │
│ thị thông báo và số liệu tổng hợp.  │
│                                     │
│ Hiện chưa có dữ liệu. Mở menu ở góc │
│ trái để vào các màn hình nghiệp vụ. │
└─────────────────────────────────────┘
```

**Khi nào điền nội dung:** khi Portal có API báo cáo/thông báo. Mỗi khối mới là
một card, chèn sau card này:

```tsx
<View style={styles.card}>
  <Text style={styles.cardTitle}>TIÊU ĐỀ KHỐI</Text>
  <Text style={styles.cardBody}>Nội dung…</Text>
</View>
```

---

## 3f. Màn danh mục — GENERIC theo `portal.route`

**Quy tắc gốc: route app KHỚP `portal.route` của menu SimbaERP.**

| Menu trả về | Route app | File |
|---|---|---|
| `portal.route = "in.dict.indmvt"` | `/in/dict/indmvt` | `src/app/in/dict/indmvt.tsx` |
| `portal.url = "/simba/in/dict/indmvt"` | (bỏ `/simba`) | |

Nhờ vậy: **chạm một menu item là biết mở màn nào** — không map tay, không lệch
tên. Menu có 495 màn / 12 module / 4 kind, đặt phẳng ở `src/app/` là không
maintain được.

### Cấu trúc

```
src/app/
  in/dict/indmkho.tsx      ← 5 dòng, chỉ khai báo config
  in/dict/indmvt.tsx
  so/dict/ardmkh.tsx
  gl/dict/gldmtk.tsx
  ...  (11 danh mục)

src/screens/DictListScreen.tsx   ← UI DÙNG CHUNG cho mọi danh mục
src/api/dictConfigs.ts           ← 11 config: endpoint, field mã/tên, chi tiết
src/storage/dictRepo.ts / .web.ts
src/storage/dictStore.ts         ← trừu tượng 2 backend
src/storage/dictSync.ts
```

**File route chỉ 5 dòng:**

```tsx
import { DictListScreen } from '@/screens/DictListScreen';
import { findDictConfig } from '@/api/dictConfigs';

const config = findDictConfig('in.dict.indmvt');

export default function Screen() {
  if (!config) return null;
  return <DictListScreen config={config} />;
}
```

### Thêm danh mục mới = 2 bước

1. Thêm 1 object vào `DICT_CONFIGS` (`src/api/dictConfigs.ts`)
2. Tạo file route `src/app/{module}/dict/{slug}.tsx` (copy 5 dòng trên)

**Không sửa `DictListScreen`.** Danh sách trong ngăn kéo cũng tự dài ra vì sinh
từ `DICT_CONFIGS`.

### Schema `dict_entry` — MỘT bảng cho mọi danh mục

```sql
dict_entry(
  dict_key TEXT,      -- = portal.route, vd 'in.dict.indmvt'
  code     TEXT,      -- mã: ma_kho, ma_vt, ma_kh, tk…
  name     TEXT,      -- tên hiển thị
  ksd      INTEGER,   -- 0 = đang dùng, 1 = bị khoá
  detail_json TEXT,   -- toàn bộ object API
  sort_order INTEGER,
  PRIMARY KEY (dict_key, code)
)
```

**Vì sao không mỗi danh mục một bảng:** 495 màn → schema phình theo số màn.
Chỉ 3 cột dùng để lọc/sắp xếp/tìm; phần còn lại giữ trong `detail_json` để
bottom sheet hiện đủ field mà không phải khai báo cột cho từng danh mục.

### ⚠️ `ksd` — quy ước DỄ HIỂU NGƯỢC

Nguồn: Portal `docs/PROJECT_CONVENTIONS.md` §1.

| Giá trị | Nghĩa |
|---|---|
| `ksd = 0` / `false` | **ĐANG SỬ DỤNG** (active) |
| `ksd = 1` / `true` | **BỊ KHOÁ** (disabled) |

Lọc đang dùng phải là `WHERE ksd = 0` — **KHÔNG phải** `ksd = 1`.
Nhãn: `ksd ? 'Đã khoá sử dụng' : 'Đang sử dụng'`.

Portal ghi rõ: *"Không hiểu `ksd = 1` là active, không hỏi lại."*

**Danh mục KHÔNG có `ksd`** (vd `co.dict.codmbom`): đặt `hasKsd: false` trong
config, nếu không lọc `ksd = 0` sẽ ra **rỗng** vì field không tồn tại.

### 11 danh mục hiện có — số liệu thật

| `portal.route` | Tổng | Đang dùng |
|---|---:|---:|
| `in.dict.indmkho` | 19 | 16 |
| `in.dict.indmvt` | 3.662 | **3.492** |
| `so.dict.ardmkh` | 665 | 641 |
| `po.dict.ardmkh` | 96 | 73 |
| `ca.dict.ardmkh` | 27 | 22 |
| `so.dict.ardmplkh` | 20 | 20 |
| `po.dict.podmcp` | 3 | 3 |
| `gl.dict.gldmtk` | 154 | 154 |
| `co.dict.codmbom` | 7 | 7 (không có `ksd`) |
| `so.dict.ardmnhkh` | 0 | chưa phát sinh |
| `ca.dict.cadmku` | 0 | chưa phát sinh |

### Bố cục màn danh mục

Giống nhau cho mọi danh mục — chỉ khác tiêu đề và danh sách field chi tiết:

```
┌─────────────────────────────────────┐
│ ‹ Quay lại                          │
│ {config.title}                      │  24px/600
│ {N} đang sử dụng                    │  12px gray-500
├─────────────────────────────────────┤
│ [ Tìm theo mã hoặc tên            ] │
├─────────────────────────────────────┤
│ {code}                              │  12px mono gray-500
│ {name}                        {side} ›│  14px gray-800
└─────────────────────────────────────┘
```

`sideField` hiện bên phải (ĐVT với vật tư, trống với danh mục khác).

### Kỹ thuật

| Quyết định | Lý do |
|---|---|
| `FlatList` phân trang **50 dòng** | 3.662 dòng + 2.07 MB trong RAM sẽ giật |
| Debounce tìm kiếm **300ms** | Không query mỗi ký tự |
| `LIMIT 50` khi tìm kiếm | Tìm chữ "a" không trả 3.662 dòng |
| `detail_json` cho sheet | Cột chỉ để tìm/lọc |
| Đồng bộ theo từng danh mục | `indmvt` 2 MB không chặn `indmkho` 19 dòng |
| Chỉ sync khi cache cũ >24h | Tránh tốn data |

---

## 4. Màn hình Menu — spec chi tiết## 4. Màn hình Menu — spec chi tiết

Đây là màn hình quan trọng nhất, agent web dựng lại sidebar từ spec này.

### 4.1. Khung màn hình

```
Nền toàn màn hình : gray-50
Padding ngang      : 16px (p-4)
Padding trên       : 16px
```

### 4.2. Header

```html
<header class="px-4 pt-4">
  <h1 class="text-2xl font-semibold text-gray-800">Menu</h1>
  <p class="text-xs text-gray-500 mt-1">357/661 menu đang bật · 495 đã map</p>
</header>
```

| Thành phần | Spec |
|---|---|
| Tiêu đề | 24px / 600 / `gray-800` |
| Dòng phụ | 12px / 400 / `gray-500`, cách trên 4px |

Dòng phụ lấy từ `meta` của API: `{active}/{total} menu đang bật · {mapped} đã map`.

### 4.3. Ô tìm kiếm

```html
<div class="px-4 py-3">
  <input
    class="w-full rounded-lg border border-gray-200 bg-white px-3 py-3 text-sm
           text-gray-800 placeholder:text-gray-500
           focus:border-blue-500 focus:ring-1 focus:ring-blue-500"
    placeholder="Tìm theo mã hoặc tên menu"
  />
</div>
```

| Thuộc tính | Giá trị |
|---|---|
| Bo góc | 8px (`rounded-lg`) |
| Viền | 1px `gray-200` |
| Padding | 12px ngang, 12px dọc |
| Chữ | 14px `gray-800` |
| Placeholder | `gray-500` |
| Focus | viền `blue-500` + ring 1px |

### 4.4. Dòng menu (mỗi node)

Cấu trúc app: **một hàng** gồm tên (bấm được) + meta (số con, chevron).

```html
<div class="flex items-start justify-between gap-2 border-b border-gray-200
            bg-white px-3 py-3 pr-3 hover:bg-blue-50 active:bg-blue-50">
  <!-- vùng tên: bấm để xem chi tiết -->
  <button class="flex-1 text-left py-0.5">
    <span class="text-sm text-gray-800">Tổng hợp</span>
  </button>

  <!-- vùng meta -->
  <div class="flex items-center gap-2">
    <span class="text-xs text-gray-500">9</span>
    <button class="px-1 text-lg leading-none text-gray-500">›</button>
  </div>
</div>
```

| Thuộc tính | Giá trị |
|---|---|
| Viền dưới | **1px `gray-200`** (mỗi hàng, không có viền trên) |
| Nền | `white` |
| Padding | dọc 12px, phải 12px, trái = `12 + depth × 16` px |
| Khoảng cách tên↔meta | 8px |
| Hover / pressed | `bg-blue-50` |
| Tên node gốc (depth 0) | 600 weight, còn lại 400 |
| Số menu con | 12px `gray-500` |
| Chevron | 18px `gray-500`; node không có màn hình dùng `gray-200` |

**Thụt lề theo cấp:** app dùng `paddingLeft: 12 + depth * 16` px.

| depth | padding-left |
|---|---|
| 0 | 12px |
| 1 | 28px |
| 2 | 44px |

Dữ liệu thật: 9 node depth 0 → 44 node depth 1 → 308 node depth 2.

### 4.5. Trạng thái đặc biệt của dòng

| Trạng thái | Class thêm | Ghi chú |
|---|---|---|
| Menu đang tắt (`is_active=false`) | `opacity-55` | **Cả hàng** mờ 55%. Kèm dòng chữ "Đang tắt" 12px `yellow-600` |
| Lá chưa có màn hình (`portal=null`, không con) | — | Kèm dòng chữ "Chưa có màn hình" 12px `gray-500` |

```html
<!-- hàng menu đang tắt -->
<div class="... opacity-55">
  <span class="text-sm text-gray-800">Báo cáo cũ</span>
  <span class="block text-xs text-yellow-600">Đang tắt</span>
</div>
```

**Quan trọng:** app **hiện cả menu `active=0`**, không ẩn — giống web. Trước đây
app lọc `active=1` nên thiếu 304 menu so với web; đã sửa cho khớp.

### 4.6. Trạng thái màn hình

| Trạng thái | Hiển thị |
|---|---|
| Đang tải | Giữa màn hình, spinner `blue-600` + chữ "Đang tải menu…" 14px `gray-500` |
| Lỗi | Giữa màn hình, chữ 14px `red-600` căn giữa + nút "Thử lại" |
| Rỗng | Giữa màn hình, "Không có menu phù hợp." 14px `gray-500` |

Nút "Thử lại":
```html
<button class="rounded-lg border border-blue-600 px-4 py-2 text-sm font-medium text-blue-600">
  Thử lại
</button>
```

### 4.7. Modal chi tiết menu

App mở **bottom sheet** khi bấm tên menu.

```html
<div class="fixed inset-0 bg-gray-900/45 flex items-end">
  <div class="w-full max-h-[80%] rounded-t-xl bg-white pb-8">
    <header class="flex items-start gap-3 border-b border-gray-200 px-4 pt-4 pb-3">
      <h2 class="flex-1 text-lg font-semibold text-gray-800">Kho hàng</h2>
      <button class="rounded-lg bg-gray-50 px-3 py-1 text-sm font-medium text-blue-600">
        Đóng
      </button>
    </header>
    <div class="px-4 pt-3 space-y-3">
      <!-- mỗi dòng: label trên, giá trị dưới -->
      <div>
        <p class="text-xs text-gray-500">Mã menu</p>
        <p class="text-sm text-gray-800 font-mono">14.90.14</p>
      </div>
      ...
    </div>
  </div>
</div>
```

| Thuộc tính | Giá trị |
|---|---|
| Backdrop | `rgba(17,24,39,0.45)` → `bg-gray-900/45` |
| Sheet | Nền `white`, bo trên 12px, cao tối đa **80%**, padding đáy 32px |
| Tiêu đề | 18px / 600 / `gray-800` |
| Nút Đóng | Nền `gray-50`, bo 8px, chữ 14px/500 `blue-600` |
| Mỗi dòng | label 12px `gray-500` phía trên, giá trị 14px `gray-800` phía dưới, cách 2px |
| Dòng mono | `font-mono` cho mã menu, route |
| Giá trị mờ | 14px `gray-500` (khi "Chưa có") |

Các dòng trong modal:

| Label | Lấy từ API | Mono? |
|---|---|---|
| Mã menu | `menuid` | ✅ |
| Trạng thái | `is_active` → "Đang bật"/"Đang tắt" | — |
| Loại | `portal.type` → nhãn tiếng Việt | — |
| Nhóm | `is_group` → "Có"/"Không" | — |
| Màn hình Portal | `portal` có/không → "Đã có"/"Chưa có" | — |
| Route | `portal.route` | ✅ |
| Nhãn Portal | `portal.label` | — |
| Số menu con | `children.length` | — |

Nhãn `portal.type`:

| Giá trị | Nhãn |
|---|---|
| `dictionary` | Danh mục |
| `voucher` | Chứng từ |
| `report` | Báo cáo |
| `custom` | Xử lý |
| `utility` | Tiện ích |

Ghi chú cuối modal khi `portal=null`:

```html
<div class="mt-2 rounded-lg border border-gray-200 bg-gray-50 p-3">
  <p class="text-xs text-gray-500 leading-relaxed">
    Menu này chưa có màn hình trên Portal — chỉ là metadata từ SimbaERP,
    chưa được port sang giao diện web.
  </p>
</div>
```

---

## 5. Màn hình chọn đơn vị — spec

Bảng 3 cột, hàng đang chọn có badge.

```html
<div class="rounded-xl border border-gray-200 bg-white overflow-hidden">
  <!-- header bảng -->
  <div class="flex gap-2 border-b border-gray-200 bg-gray-50 px-3 py-3">
    <span class="w-16 text-xs font-medium uppercase tracking-wide text-gray-500">Mã</span>
    <span class="flex-1 text-xs font-medium uppercase tracking-wide text-gray-500">Tên đơn vị</span>
    <span class="w-[92px] text-right text-xs font-medium uppercase tracking-wide text-gray-500">Trạng thái</span>
  </div>

  <!-- hàng đang chọn -->
  <div class="flex items-center gap-2 border-b border-gray-200 bg-blue-50 px-3 py-3">
    <span class="w-16 font-mono text-sm text-gray-800">001</span>
    <span class="flex-1 text-sm text-gray-800">Công ty A</span>
    <span class="w-[92px] text-right">
      <span class="inline-block rounded-lg bg-blue-100 px-2 py-[3px] text-xs font-medium text-blue-800">
        Đang chọn
      </span>
    </span>
  </div>

  <!-- hàng chưa chọn -->
  <div class="flex items-center gap-2 border-b border-gray-200 bg-white px-3 py-3 hover:bg-gray-50">
    <span class="w-16 font-mono text-sm text-gray-800">002</span>
    <span class="flex-1 text-sm text-gray-800">Công ty B</span>
    <span class="w-[92px] text-right text-xs font-medium text-blue-600">Chọn</span>
  </div>
</div>
```

| Thành phần | Spec |
|---|---|
| Header bảng | nền `gray-50`, padding 12px, chữ 12px/500 **uppercase**, `tracking-wide` 0.5, `gray-500` |
| Cột Mã | rộng **64px**, `font-mono` 14px |
| Cột Tên | `flex-1`, 14px |
| Cột Trạng thái | rộng **92px**, căn phải |
| Hàng đang chọn | nền `blue-50` |
| Hàng hover | `gray-50` |
| Badge "Đang chọn" | nền `blue-100`, chữ `blue-800` 12px/500, bo 8px, padding 8px ngang × 3px dọc |
| Chữ "Chọn" | 12px/500 `blue-600` |
| Khung bảng | bo 12px, viền 1px `gray-200`, `overflow-hidden` |

Trạng thái rỗng: khung `white`, viền `gray-200`, bo 12px, padding 24px, chữ
"Không có đơn vị được phân quyền." 14px `gray-500` căn giữa.

---

## 6. Màn hình chọn năm — spec

Lưới 2 cột, mỗi ô là chip.

```html
<div class="flex flex-wrap gap-3">
  <!-- ô đang chọn -->
  <button class="basis-[47%] grow rounded-lg border border-blue-500 bg-blue-50 py-3
                 text-center text-sm font-medium text-blue-800">2026</button>

  <!-- ô thường -->
  <button class="basis-[47%] grow rounded-lg border border-gray-200 bg-white py-3
                 text-center text-sm font-medium text-gray-800 hover:bg-gray-50">2025</button>
</div>
```

| Thuộc tính | Giá trị |
|---|---|
| Lưới | `flex-wrap`, gap **12px**, mỗi ô `flex-basis: 47%` + `flex-grow: 1` |
| Ô thường | viền 1px `gray-200`, nền `white`, bo 8px, padding dọc 12px |
| Ô đang chọn | viền **1px `blue-500`**, nền `blue-50`, chữ `blue-800` |
| Chữ | 14px / 500 |
| Hover | `gray-50` |

Banner lỗi: nền `#FEE2E2` (`red-100`), viền 1px `red-600`, bo 8px, padding 12px,
chữ 14px `red-600`.

---

## 6b. Màn hình xác thực hai yếu tố (2FA)

Chỉ hiện khi `POST /api/v1/auth/token` trả `two_factor_required`. Mật khẩu đã
đúng nhưng **chưa có token** — phải gửi mã 6 số (TOTP) hoặc recovery code.

Nguồn: `docs/api/AUTH.md` §2.2b, `TwoFactorController.php`.

**Quy tắc lấy từ Portal, không tự chế:**

| Thông số | Giá trị |
|---|---|
| Challenge sống | **5 phút** (`TwoFactorChallenge::TTL_MINUTES`) |
| Sai tối đa | **5 lần** → 429 |
| Recovery code | dùng **1 lần** |
| Mã TOTP | **6 số**, đổi mỗi 30 giây |

**Bố cục:**

```html
<!-- Đồng hồ đếm ngược — challenge chỉ sống 5 phút -->
<div class="rounded-lg border border-gray-200 bg-white px-3 py-2">
  <p class="text-center text-sm text-gray-500">Còn 4:32 để nhập mã</p>
</div>

<!-- Hết hạn: đổi sang đỏ -->
<div class="rounded-lg border border-red-600 bg-red-100 px-3 py-2">
  <p class="text-center text-sm font-medium text-red-600">
    Phiên xác thực đã hết hạn — đăng nhập lại.
  </p>
</div>
```

| Thành phần | Spec |
|---|---|
| Tiêu đề | 24px / 600 / `gray-800` — "Xác thực hai yếu tố" |
| Mô tả | 14px / `gray-500`, line-height 20 |
| Đồng hồ | nền `white`, viền 1px `gray-200`, chữ 14px `gray-500`, căn giữa |
| Đồng hồ khi hết hạn | nền `red-100`, viền `red-600`, chữ `red-600` / 500 |
| Banner lỗi | nền `red-100`, viền 1px `red-600`, bo 8px, padding 12px, chữ 14px `red-600` |
| Ô nhập mã | như §7.1, `keyboardType: number-pad`, `maxLength: 7` |
| Nút chính | "Xác thực", như §7.2, **disabled khi hết hạn** |
| Link đổi phương thức | 14px / 500 / `blue-600`, căn giữa |
| Link quay lại | 14px / `gray-500`, căn giữa |

**Ô nhập mã: 6 ô vuông căn giữa, MỘT input ẩn phía sau**

```
┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐
│ 5 │ │ 6 │ │ 8 │ │ 1 │ │ 9 │ │ 8 │
└───┘ └───┘ └───┘ └───┘ └───┘ └───┘
```

| Thuộc tính | Giá trị |
|---|---|
| Ô | **46×54px**, bo 8px, viền 1px `gray-200`, nền `white` |
| Khoảng cách giữa ô | **8px** |
| Số trong ô | 20px / **600** / `gray-800` |
| Ô đã có số | nền `gray-50` |
| Ô đang chờ nhập | viền **2px `blue-500`** |
| Ô lỗi | viền `red-600` |
| Cả cụm | `justify-content: center` — căn giữa ngang |

**Vì sao 46px chứ không 48px:** 6 ô × 48 + 5 gap × 8 = 328px. iPhone SE rộng
375px, trừ padding 24px hai bên còn 327px → **tràn 1px**. Với 46px: 6×46 + 5×8
= 316px, vừa mọi máy. Đã đo bằng pixel thật.

**Wrapper PHẢI có `width: '100%'`** — thiếu nó, `Pressable` co theo nội dung,
cụm ô không có tham chiếu để căn giữa và sẽ tràn phải.

**KIẾN TRÚC: 1 `TextInput` trong suốt phủ lên 6 ô hiển thị.**

```tsx
<View style={row}>  {/* 6 ô chỉ để HIỂN THỊ */}
  {cells.map(...)}
</View>
<TextInput
  style={{ position: 'absolute', opacity: 0, fontSize: 1 }}
  keyboardType="number-pad"
  textContentType="oneTimeCode"
  autoComplete="one-time-code"
  maxLength={6}
  caretHidden
/>
```

**Vì sao KHÔNG dùng 6 `TextInput` riêng:**

| Vấn đề | Hệ quả |
|---|---|
| Autofill gõ cả 6 số trong một lần vào **một** field | Tách 6 field → chỉ ô đầu được điền, 5 ô sau rỗng |
| `oneTimeCode` chỉ hoạt động đúng trên 1 field | Tách → iOS không nhận diện được là mã OTP |
| Xoá lùi, dán mã, chọn tất cả | 6 field phải tự viết logic chuyển ô, dễ lỗi |

Đây là cách Google, Facebook, Shopee… làm trên iOS.

**Ô nhập mã KHÔNG dùng `secureTextEntry`** — người dùng cần đối chiếu số với app
authenticator. TOTP có thể bắt đầu bằng số 0.

**Tự xác thực khi đủ 6 số** — iOS autofill gõ cả 6 số trong một lần nên không
cần bấm thêm. Lưu ý: `onChangeText` và `onComplete` chạy trong cùng một tick,
state chưa cập nhật → phải **truyền mã trực tiếp** vào hàm xử lý, không đọc state.

### Giới hạn của iOS với autofill TOTP

`textContentType="oneTimeCode"` cho iOS gợi ý mã từ **SMS** và từ **Passwords**
(khi user đã lưu mã 2FA trong app Passwords).

Để Passwords hiện gợi ý, iOS cần biết app liên kết với domain nào — cần
`associatedDomains` + file `apple-app-site-association` trên server:

```json
"ios": { "associatedDomains": ["webcredentials:portal.diepxuan.io.vn"] }
```

**Hiện app CHƯA có** (xem `app.json`). Vì vậy:

| Nguồn gợi ý | Trạng thái hiện tại |
|---|---|
| SMS có mã OTP | ✅ hoạt động (`oneTimeCode`) |
| Passwords lưu mã 2FA cho domain | ❌ cần `associatedDomains` + AASA |
| App authenticator (Google Authenticator…) | ❌ iOS **không** đọc được — đây là giới hạn của Apple, mọi app đều vậy |

**Quan trọng:** TOTP từ app authenticator **không thể** autofill trên bất kỳ app
iOS nào. Apple không mở API đó. Chỉ SMS và Passwords (đã lưu) mới gợi ý được.

Muốn có gợi ý từ Passwords, cần làm thêm trên Portal:

1. Thêm `associatedDomains` vào `app.json`
2. Portal host `/.well-known/apple-app-site-association` với `webcredentials`
3. Entitlement `com.apple.developer.associated-domains` — cần Apple Developer Program

**Thông báo lỗi lấy NGUYÊN VĂN từ Portal** (đã là tiếng Việt đúng ngữ cảnh):

| HTTP | Thông báo |
|---|---|
| 422 | "Mã xác thực không đúng. Còn N lần thử." |
| 422 | "Phiên xác thực đã hết hạn. Vui lòng đăng nhập lại." |
| 429 | "Quá nhiều lần thử. Vui lòng đăng nhập lại." |

**KHÔNG có nút back của Stack** ở màn này (`gestureEnabled: false`) — tránh
thoát giữa chừng làm mất challenge. Chỉ có link "Quay lại đăng nhập" tường minh.

**Bảo mật:** mã và recovery code KHÔNG lưu xuống thiết bị, KHÔNG log.

---

## 7. Component dùng chung

### 7.1. Ô nhập liệu (`TextField`)

```html
<label class="block">
  <span class="text-sm font-medium text-gray-800">Email</span>
  <input class="mt-1 w-full min-h-[44px] rounded-lg border border-gray-200 bg-white
                px-3 py-3 text-sm text-gray-800 placeholder:text-gray-500
                focus:border-blue-500 focus:ring-1 focus:ring-blue-500" />
  <!-- khi lỗi: viền red-600 + dòng chữ lỗi -->
  <span class="mt-1 block text-xs text-red-600">Vui lòng nhập email.</span>
</label>
```

| Thuộc tính | Giá trị |
|---|---|
| Label | 14px / **500** / `gray-800`, cách input 4px |
| Input | viền 1px `gray-200`, bo 8px, padding 12px, chữ 14px, **cao tối thiểu 44px** |
| Lỗi | viền `red-600`; chữ lỗi 12px `red-600` cách 4px |

**Chiều cao 44px là bắt buộc** — vùng chạm tối thiểu trên mobile.

### 7.2. Nút chính (`PrimaryButton`)

```html
<button class="min-h-[48px] rounded-lg bg-blue-600 px-4 py-3
               text-sm font-semibold text-white
               hover:bg-blue-700 active:bg-blue-700 disabled:opacity-50">
  Đăng nhập
</button>
```

| Thuộc tính | Giá trị |
|---|---|
| Nền | `blue-600`, hover/pressed `blue-700` |
| Chữ | 14px / **600** / trắng |
| Bo góc | 8px |
| Cao tối thiểu | **48px** |
| Disabled | `opacity-50` |

---

## 8. Bảng đối chiếu Tailwind ↔ app

Khi agent web cần dựng lại một khối của app:

| App (RN) | Tailwind |
|---|---|
| `backgroundColor: colors.neutral` | `bg-gray-50` |
| `backgroundColor: colors.surface` | `bg-white` |
| `borderWidth: 1, borderColor: colors.border` | `border border-gray-200` |
| `borderBottomWidth: 1` | `border-b border-gray-200` |
| `borderRadius: 8` | `rounded-lg` |
| `borderRadius: 12` | `rounded-xl` |
| `paddingHorizontal: 16` | `px-4` |
| `paddingVertical: 12` | `py-3` |
| `gap: 8` | `gap-2` |
| `flexDirection: 'row'` | `flex` |
| `fontSize: 14, fontWeight: '500'` | `text-sm font-medium` |
| `fontSize: 24, fontWeight: '600'` | `text-2xl font-semibold` |
| `fontFamily: 'monospace'` | `font-mono` |
| `opacity: 0.55` | `opacity-55` |
| `pressed && { backgroundColor: selectedBg }` | `active:bg-blue-50` |
| — (mobile không có hover) | `hover:bg-blue-50` |

---

## 8a. Safe area — tai thỏ, Dynamic Island, home indicator

**Đây là lỗi đã gặp thật:** tiêu đề "Menu" và nút "Đóng" trong ngăn kéo bị **tai
thỏ che mất**. Nguyên nhân: `<View>` không tự chừa vùng an toàn.

### Quy tắc bắt buộc

| Loại | Dùng gì | Vì sao |
|---|---|---|
| **Màn hình đầy đủ** (route) | `SafeAreaView` | Màn chiếm toàn bộ, không thanh nào che |
| **Lớp phủ** (drawer, bottom sheet) | `useSafeAreaInsets()` | Cần nền tràn viền, chỉ cộng padding |
| **Nội dung trong ScrollView** | không cần | ScrollView + contentInset tự xử lý |

### Màn hình đầy đủ — luôn dùng `SafeAreaView`

```tsx
import { SafeAreaView } from 'react-native-safe-area-context';

export default function MenuScreen() {
  return (
    <SafeAreaView style={styles.safe}>
      <MenuTree variant="screen" />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.neutral },
});
```

**KHÔNG dùng `View` cho root của màn hình.** Đây chính là lỗi ở route `/menu`:
`<View style={styles.safe}>` → tiêu đề bị tai thỏ che.

### Lớp phủ (drawer) — dùng `useSafeAreaInsets`

Ngăn kéo phủ lên màn hình nên **không** có `SafeAreaView` tự động. Phải cộng
`insets.top` thủ công:

```tsx
import { useSafeAreaInsets } from 'react-native-safe-area-context';

function DrawerPanel({ onClose }: { onClose: () => void }) {
  const insets = useSafeAreaInsets();

  return (
    <View
      style={[
        styles.panel,
        { paddingTop: insets.top, paddingBottom: insets.bottom },
      ]}
    >
      <View style={styles.panelHeader}>
        <Text style={styles.panelTitle}>Menu</Text>
        <Pressable onPress={onClose}><Text>Đóng</Text></Pressable>
      </View>
      ...
    </View>
  );
}
```

**Vì sao không dùng `SafeAreaView` cho drawer:** `SafeAreaView` chừa viền trên
VÀ dưới theo nền của màn hình cha → lộ nền, không tràn viền. Drawer cần nền
trắng liền mạch nên dùng insets + padding.

**Phải cộng cả `insets.bottom`** — nếu không, item cuối trong danh sách bị home
indicator che.

### Giá trị insets trên iPhone

| Máy | `insets.top` | `insets.bottom` |
|---|---:|---:|
| iPhone có Dynamic Island (15/16) | 59 | 34 |
| iPhone có tai thỏ (X–14) | 47 | 34 |
| iPhone SE (không tai thỏ) | 20 | 0 |
| iPad | 24 | 20 |

**Không hardcode các số này.** Luôn dùng `useSafeAreaInsets()` — giá trị khác
nhau theo máy, xoay màn hình, và chế độ multitasking trên iPad.

### Checklist tự kiểm trước khi báo xong

| Kiểm tra | Cách |
|---|---|
| Màn hình mới dùng `SafeAreaView`? | grep `SafeAreaView` trong file route |
| Lớp phủ có `insets.top`? | grep `insets` trong file layout |
| Lớp phủ có `insets.bottom`? | như trên |
| Có `<View style={styles.safe}>` ở root route? | **SAI** — phải là `SafeAreaView` |

Lệnh rà toàn bộ:

```bash
for f in $(find src/app -name "*.tsx"); do
  echo "$f: $(grep -c 'SafeAreaView\|useSafeAreaInsets' "$f")"
done
```

File nào trả `0` mà là màn hình/lớp phủ → **thiếu safe area**.

### Những chỗ KHÔNG cần

| Chỗ | Vì sao |
|---|---|
| Nội dung trong `ScrollView` | ScrollView tự thêm `contentInset` |
| `Modal` có `animationType="slide"` | Modal tự chừa safe area |
| Màn đã bọc `SafeAreaView` ở layout cha | Không lồng 2 lớp |

---

## 8b. Logo & nhận diện thương hiệu

Nguồn sự thật: **Portal** — hai SVG trong
`diepxuan/laravel-catalog/resources/views/components/images/`:

| File | viewBox | Dùng cho |
|---|---|---|
| `logo.blade.php` | `1920×1989` (gần vuông) | **Icon app**, favicon, splash |
| `brand.blade.php` | `1867×268` (dài, chữ "Diepxuan") | Wordmark trên header web |

**Màu brand: `#A83C12`** (nâu đỏ). Đây là màu duy nhất trong hai SVG — không
phải `blue-600` của Portal UI. Không tự đổi màu logo.

### Ánh xạ sang app

| Asset app | Kích thước | Nền | Nguồn |
|---|---|---|---|
| `assets/images/icon.png` | 1024×1024 | **trắng đục** | logo, rộng 700/1024 |
| `assets/images/splash-icon.png` | 1024×1024 | **trong suốt** | logo, rộng 640/1024 |
| `assets/images/favicon.png` | 48×48 | trắng đục | logo, rộng 40/48 |
| `assets/images/android-icon-foreground.png` | 1024×1024 | trong suốt | logo, rộng 620/1024 |
| `assets/images/android-icon-monochrome.png` | 1024×1024 | trong suốt, logo **trắng** | logo `#FFFFFF` |
| `assets/images/android-icon-background.png` | 512×512 | trắng đục | — |

### Quy tắc bắt buộc khi dựng lại asset

1. **Icon app phải có nền đục.** iOS/Android không nhận icon trong suốt.
2. **Splash phải trong suốt.** Nếu để nền trắng đục, splash thành hình vuông
   trắng trên nền trắng → logo vô hình. Đây là lỗi đã gặp và đã sửa.
3. **Logo chiếm ~68% khung hình** trên icon (700/1024) — vùng an toàn của iOS.
4. **Monochrome Android dùng logo trắng** `#FFFFFF`, không dùng `#A83C12`.
5. **Nền splash và adaptive icon: `#FFFFFF`**, không phải `#208AEF` (màu Expo
   mặc định) — đã đổi cho khớp nhận diện Diepxuan.
6. **KHÔNG dùng `ios.icon` (Icon Composer `.icon`).** Định dạng đó chỉ Xcode 26+
   đọc được. Nếu Sếp dùng Xcode cũ hơn, iOS **không đổi icon** dù build thành
   công — app vẫn hiện icon cũ. Dùng `icon` ở cấp cao nhất (`icon.png`) để Expo
   sinh `AppIcon.appiconset` chuẩn, tương thích mọi Xcode. Đây là lỗi đã gặp.

### Web cần làm gì

Hiện `public/favicon.ico` của Portal là **file rỗng 0 byte**. Agent web nên:

```bash
# 1. Dùng logo Diepxuan làm favicon
#    Nguồn: diepxuan/laravel-catalog/resources/views/components/images/logo.blade.php
# 2. Sinh favicon.ico + favicon-32.png + apple-touch-icon.png (180×180)
# 3. Khai báo trong <head>:
```

```html
<link rel="icon" href="/favicon.ico" sizes="any">
<link rel="icon" href="/favicon-32.png" type="image/png" sizes="32x32">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">
```

**Lưu ý:** favicon và apple-touch-icon phải **nền đục** (trắng), không trong suốt
— cùng lý do với icon app.

Tham chiếu cách app đã làm: xem PR thêm logo, hoặc đọc `assets/images/` trong
repo `portal-app`.

---

## 9. Những gì KHÔNG được làm

1. **Không dùng `bg-gray-100` cho nền trang** — app dùng `gray-50`.
2. **Không dùng `font-bold` (700)** — tối đa 600.
3. **Không dùng `shadow-md` / `shadow-lg`** — app chỉ dùng viền 1px.
4. **Không dùng `rounded-full`** cho khối lớn — chỉ badge nhỏ.
5. **Không đặt giá trị lẻ** (5px, 7px, 13px) — grid 4px.
6. **Không ẩn menu `active=0`** — web hiện, app hiện, phải giống nhau.
7. **Không tự đổi nhãn tiếng Việt** — chép từ view gốc.
8. **Không dùng `<View>` làm root của màn hình** — phải là `SafeAreaView`, nếu
   không tiêu đề bị tai thỏ che (lỗi đã gặp ở `/menu` và drawer).
9. **Không hardcode `paddingTop: 59`** cho tai thỏ — máy khác nhau, phải dùng
   `useSafeAreaInsets()`. Xem §8a.

---

## 10. Nguồn dữ liệu — hai bên dùng chung

App và web **phải cùng một API**, không tự dựng dữ liệu riêng.

| Màn hình | API | Query class |
|---|---|---|
| Menu | `GET /api/v1/system/menu` | `Queries\System\MenuQuery` |
| Thống kê menu | `GET /api/v1/system/menu-stats` | `MenuQuery::stats()` |
| Chọn đơn vị | `GET /api/v1/me` → `data.companies` | `MeController` |
| Chọn năm | `GET /api/v1/me` → `data.year` | `MeController` |

Web hiện dùng `SimbaErpMenus::getTreeProperty()` → `MenuQuery::flat()`.
API dùng `MenuController::index()` → `MenuQuery::tree()`.
**Cùng một `MenuQuery`**, chỉ khác shape (phẳng vs cây).

---

## Liên quan

- `docs/DESIGN-TOKENS.md` — cách port token từ Portal `docs/DESIGN.md`
- `src/tokens/colors.ts` — nguồn màu
- `src/tokens/typography.ts` — nguồn cỡ chữ, spacing, radius
- `src/app/menu.tsx` — màn hình menu (spec §4)
- `src/app/company.tsx` — màn hình chọn đơn vị (spec §5)
- `src/app/year.tsx` — màn hình chọn năm (spec §6)
- `src/components/TextField.tsx`, `PrimaryButton.tsx` — component dùng chung (§7)
