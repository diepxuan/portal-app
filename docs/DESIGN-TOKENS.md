# DESIGN-TOKENS.md — Đồng bộ giao diện với Portal

## 1. Nguyên tắc

App và web Portal phải **nhìn như một sản phẩm**. Nhưng không dùng chung CSS — app là SwiftUI.
Cách đồng bộ duy nhất: **port token** từ `/data/portal/docs/DESIGN.md`.

```
Portal docs/DESIGN.md  (nguồn sự thật)
        ↓ port tay, một lần
PortalApp/Design/Tokens.swift   (dùng trong app)
```

## 2. Token Portal hiện có (đọc từ DESIGN.md)

Portal dùng Tailwind. Các nhóm token:

| Nhóm | Ví dụ | Ghi chú |
|---|---|---|
| Color | primary, success, danger, warning, info, surface, border | dùng class `bg-*`, `text-*` |
| Typography | scale cỡ chữ, weight | `text-sm`, `font-medium` |
| Radius | `rounded-lg`, `rounded-full` | |
| Shadow | `shadow-sm`, `shadow` | |
| Spacing | grid 4px (Tailwind scale) | |

**Trước khi dựng UI**, mở `/data/portal/docs/DESIGN.md` và lấy giá trị thật — không dùng bảng này thay thế.

## 3. Cách port

Token nằm trong `PortalApp/Design/Tokens.swift`:

```swift
enum Tokens {
    enum Color {
        static let primary = Color(hex: 0x2563EB)   // lấy từ DESIGN.md
        static let neutral = Color(hex: 0xF9FAFB)
        static let border = Color(hex: 0xE5E7EB)
        static let onSurface = Color(hex: 0x1F2937)
        static let secondary = Color(hex: 0x6B7280)
    }

    enum FontSize {
        static let xs: CGFloat = 12
        static let sm: CGFloat = 14
        static let lg: CGFloat = 18
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }
}
```

KHÔNG tự thêm màu mới — cần màu chưa có thì báo Sếp và bổ sung vào DESIGN.md trước.

## 4. Khác biệt bắt buộc chấp nhận

| Web (Tailwind) | App (SwiftUI) | Ghi chú |
|---|---|---|
| `bg-blue-600` | `.background(Tokens.Color.primary)` | |
| `text-sm` | `.font(.system(size: Tokens.FontSize.sm))` | |
| `shadow-sm` | `.shadow(color:radius:x:y:)` | |
| `hover:` | **không có** | Mobile không có hover — dùng trạng thái `pressed` |
| `<table>` | `List` / `ScrollView` | SwiftUI không có table |
| Đơn vị `px` | `CGFloat` | Không cần đơn vị |

## 5. Quy tắc UI

1. **Không hardcode màu/cỡ chữ** trong component — luôn dùng `Tokens.*`.
2. **Không dựng bảng 20 cột trên app** — SwiftUI trên điện thoại không phù hợp; bảng lớn để web Portal.
3. **Form**: theo màn hình gốc Portal — cùng thứ tự field, cùng label tiếng Việt.
4. **Số tiền**: căn phải, format theo Portal (`laravel-currency`). Đọc `diepxuan/laravel-currency/` để biết format.
5. **Tiếng Việt** là ngôn ngữ hiển thị duy nhất.
6. **Safe area**: dùng `safeAreaInset` / `ignoresSafeArea` của SwiftUI cho mọi màn hình.

> **Spec UI chi tiết cho agent web:** xem `docs/UI-STYLE.md` — chép chính xác
> style đang chạy trên app (kích thước, màu, khoảng cách, trạng thái) kèm class
> Tailwind tương đương. App là chuẩn, web làm theo để hai bên nhìn giống nhau.

---

## 6. Màn hình nào thuộc app, màn nào để web

| Loại | App | Web |
|---|---|---|
| Tra cứu danh mục | ✅ | ✅ |
| Đơn hàng / chứng từ (nhập liệu) | ✅ (form đơn giản) | ✅ |
| Báo cáo 20+ cột | ❌ | ✅ |
| In A4 | ❌ | ✅ |
| Dashboard | ✅ (mobile) | ✅ (desktop) |

Nguyên tắc: mobile lo **tra cứu nhanh + nhập liệu ngắn**. Bảng lớn, in ấn, phân tích nhiều cột → web.
