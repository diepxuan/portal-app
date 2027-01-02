# ARCHITECTURE.md — Kiến trúc portal-app

## 1. Tổng quan

`portal-app` là app **iOS native** viết bằng Swift + SwiftUI, giao diện di động cho hệ thống
Portal. Backend và toàn bộ nghiệp vụ nằm ở repo Portal (Laravel + Livewire + SQL Server Simba).

```
┌──────────────────────────────────────────────────────────┐
│  portal-app (repo này)                                   │
│  Swift 6 · SwiftUI · iOS 17+                             │
│                                                          │
│  PortalApp/Features/   màn hình                          │
│  PortalApp/Core/       API client, session, SQLite       │
│  PortalApp/Design/     design token từ Portal            │
│                                                          │
│  project.yml           cấu hình project (XcodeGen)       │
└────────────────────────┬─────────────────────────────────┘
                         │ HTTPS + Bearer token (Sanctum)
                         ▼
┌──────────────────────────────────────────────────────────┐
│  Portal (repo /data/portal)                              │
│                                                          │
│  routes/api.php           /api/v1/*                      │
│  Livewire 156 component   giao diện web Desktop          │
│  laravel-simba            2.052 SP wrapper               │
│                                                          │
│  ├── MySQL      → users, sessions, jobs, tokens          │
│  └── SQL Server → dữ liệu SimbaERP (business)            │
└──────────────────────────────────────────────────────────┘
```

## 2. Phân chia trách nhiệm

| Tầng | Thuộc repo nào | Ghi chú |
|---|---|---|
| UI web desktop | Portal (Livewire + Blade) | 302 route, giữ nguyên |
| UI mobile | **portal-app** (repo này) | Dựng mới |
| API | Portal | Auth xong (`auth/token`, `auth/revoke`, `me`); nghiệp vụ chưa có — xem `docs/api/` |
| Nghiệp vụ (tên bảng, SP, validate) | Portal + simba-docs | App chỉ tra, không tự đặt |
| Design token | Portal `docs/DESIGN.md` | App port sang `PortalApp/Design/Tokens.swift` |

**Nguyên tắc:** app là lớp trình bày. Không có business rule nào được định nghĩa trong app.

## 3. Cấu trúc thư mục

```
portal-app/
├── PortalApp/
│   ├── App.swift              # điểm vào + rẽ nhánh đăng nhập
│   ├── Core/                  # APIClient, Models, SessionStore, Keychain, Database
│   ├── Design/                # Tokens.swift, Components.swift
│   └── Features/              # Login, TwoFactor, Home, Drawer, Menu, Dict, Portal
├── scripts/
│   └── gen_portal_meta.py     # sinh PortalScreens.generated.swift từ mã nguồn Portal
├── project.yml                # cấu hình project (XcodeGen) — KHÔNG commit .xcodeproj
├── dev.sh                     # build + chạy + log
├── docs/                      # tài liệu dự án (file này)
└── logs/                      # log build/chạy (gitignore)
```

## 3b. Màn native tổng quát cho Portal API V1

Portal tự đăng ký route API theo quy ước `/{module}/{kind}/{slug}`
(`kind` = `dict | vch | rpt | proc`). App không viết tay 278 màn mà:

1. `scripts/gen_portal_meta.py` đọc controller / resource / query / view / Livewire
   của Portal (chỉ đọc, không sửa) → sinh `PortalApp/Core/PortalScreens.generated.swift`
   gồm: endpoint, `idField`, `hasShow`, `hasDetails`, `writable`, thứ tự field,
   danh sách tham số lọc, nhãn tiếng Việt của field/filter và lựa chọn `<select>`.
2. `PortalScreenView` (`PortalApp/Features/Portal/PortalScreenView.swift`) render
   chung theo `kind`:
   - `dict`: tải toàn bộ, tìm LOCAL trên dữ liệu đã tải, sheet chi tiết đủ field.
   - `vch` / `rpt` / `proc`: bảng cột động từ `{data, columns, meta}`, bộ lọc
     động, phân trang server, chi tiết `{id}` + dòng con `{id}/details` nếu có.
3. `MenuTreeView` chạm menu: 11 danh mục đã tối ưu SQLite dùng `DictListView`;
   mọi route còn lại có metadata → `PortalScreenView`. Chưa khớp metadata →
   mở modal chi tiết menu (không mở web).

Sinh lại metadata khi Portal đổi API:

```bash
python3 scripts/gen_portal_meta.py            # mặc định đọc ../portal
python3 scripts/gen_portal_meta.py <đường-dẫn-portal>
```

**Quy tắc:** không commit `portalapp.xcodeproj/` — sinh lại từ `project.yml`.

## 4. Luồng dữ liệu (sau khi có API)

```
View (PortalApp/Features/...)
   ↓ gọi
Core/APIClient.swift       (URLSession + Bearer token + X-Company-Id + X-Year)
   ↓ HTTPS
Portal /api/v1/*           (Laravel Sanctum + Service layer)
   ↓ gọi
Stored procedure SQL Server
   ↓ trả
JSON → screen render
```

## 5. Ràng buộc kỹ thuật

| Ràng buộc | Hệ quả |
|---|---|
| Máy dev (Linux) không có Xcode | Không build được; chỉ `swiftc -parse` + `swiftc -typecheck` phần Core. Build phải nhờ Sếp chạy `./dev.sh run` trên Mac |
| Không có Apple Developer Program | Free provisioning — app hết hạn sau 7 ngày, không chia sẻ `.ipa` |
| `portalapp.xcodeproj/` không commit | Sinh từ `project.yml` bằng XcodeGen |
| Không dùng CocoaPods | Chỉ Swift Package Manager |
| iOS 17+ | Cần cho `@Observable` / `NavigationStack` API hiện đại |
| Log ở `logs/` | Ghi bởi `dev.sh`, đọc tại chỗ để chẩn đoán |

## 6. Điều KHÔNG làm

- Không gọi SQL Server trực tiếp từ app (không có driver, không an toàn).
- Không nhúng session cookie Portal vào app — dùng Bearer token.
- Không viết lại toàn bộ 156 Livewire component sang React trong repo này.
- Không tạo endpoint API mới trong repo này — đó là việc của Portal.
