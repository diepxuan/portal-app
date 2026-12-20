# Quy trình kiểm tra trước khi báo xong

Dự án đã chuyển hẳn sang Swift + SwiftUI. Tài liệu cũ (Expo) đã bỏ — các bẫy
Expo không còn áp dụng.

## 1. Trên máy dev Linux — kiểm được gì

Máy dev **không có Xcode** nên không build được. Hai mức kiểm tĩnh:

| Lệnh | Kiểm gì | Phạm vi |
|---|---|---|
| `swiftc -parse <file.swift>` | **Cú pháp** | mọi file Swift (kể cả SwiftUI) |
| `swiftc -typecheck <file.swift>` | **Kiểu** | chỉ file không import SwiftUI |

Cài toolchain trên Linux: `swift-6.1-RELEASE-debian12` (đã có ở `/tmp/swift-6.1-RELEASE-debian12`).

```bash
export PATH=/tmp/swift-6.1-RELEASE-debian12/usr/bin:$PATH

# 1. Cú pháp toàn bộ file Swift
swiftc -parse $(find PortalApp -name '*.swift')

# 2. Kiểu phần Core (không dùng SwiftUI)
swiftc -typecheck \
  PortalApp/Core/Models.swift \
  PortalApp/Core/APIClient.swift \
  PortalApp/Core/Database.swift \
  PortalApp/Core/DatabaseStore.swift \
  PortalApp/Features/Dict/DictConfigs.swift
```

**Vì sao SwiftUI không type-check được trên Linux:** `import SwiftUI` lỗi
`no such module 'SwiftUI'` — framework của Apple, không có bản Linux. Chỉ parse
được cú pháp.

## 2. Trên Mac của Sếp — bắt buộc

```bash
./dev.sh run
```

Build → cài → chạy (máy thật nếu cắm, không thì giả lập). Log ghi vào `logs/`.

| Việc | Ai làm |
|---|---|
| Viết code | Agent (Linux) |
| Parse + typecheck Core | Agent (Linux) |
| Build + chạy | **Sếp (Mac)** |
| Đọc log | Agent đọc `logs/` |

Log nằm trong thư mục project → agent đọc được, không cần Sếp copy.

## 2b. Trên GitHub Actions — build không cần Mac

`.github/workflows/ios-build.yml` chạy mỗi push/PR vào `main` trên `macos-15`:

| Bước | Nội dung |
|---|---|
| Sinh project | `brew install xcodegen` → `xcodegen generate` |
| Build giả lập | `-destination 'generic/platform=iOS Simulator'`, Debug |
| Build thiết bị | `-destination 'generic/platform=iOS'`, Release, `CODE_SIGNING_ALLOWED=NO` |
| Log | artifact `ci-logs`, giữ 14 ngày |

Đây là bước **bắt buộc** sau khi sửa Swift — nó bắt lỗi biên dịch ngay trong PR.

**Giới hạn:** CI không ký code (không có chứng chỉ/Apple ID). CI xanh KHÔNG bảo
đảm cài được lên iPhone thật — cái đó vẫn cần `./dev.sh` trên Mac của Sếp.

## 2c. Đọc log build máy thật

| Dòng trong log | Nghĩa | Xử lý |
|---|---|---|
| `No profiles for 'com.diepxuan.portalapp' were found ... pass -allowProvisioningUpdates` | Thiếu cờ tạo profile, hoặc Apple ID chưa đăng nhập trong Xcode → Accounts | `dev.sh` đã truyền `-allowProvisioningUpdates -allowProvisioningDeviceRegistration`; còn lỗi thì đăng nhập Apple ID trong Xcode → Settings → Accounts |
| `Device <DVTiPhonePlaceholder ... Any iOS Device> is missing operatingSystemVersion` | Destination còn dạng `generic/platform=iOS,id=<UDID>` — `generic/` bỏ qua UDID | phải dùng `platform=iOS,id=<UDID>` (dev.sh đã sửa) |
| `Không đọc được Development Team` | Không tìm thấy team ở `IOS_TEAM_ID`, pbxproj, chứng chỉ | đặt `IOS_TEAM_ID=<team>` |

**Vì sao lọc `transportType` chứ không lọc `State`:** `devicectl list devices`
nhớ mọi máy từng ghép. Máy đã ghép và đang cùng mạng hiện
`available (paired)` + `transportType = localNetwork`; máy vắng hiện
`unavailable`. Cả hai **không** phải máy đang cắm cáp. Chỉ
`connectionProperties.transportType == "wired"` mới là máy cắm USB.
| `iPhone đã ghép nhưng chưa CẮM CÁP (không có transport wired)` | Máy đã ghép nhưng không cắm USB | cắm cáp, hoặc để chạy giả lập |
| `No Account for Team "XXX"` | Xcode chưa có Apple ID cho team đó | Xcode → Settings → Accounts → thêm Apple ID |
| `Timed out waiting for all destinations ... iPhone needs to be unlocked` | Màn hình iPhone đang khoá | mở khoá máy; `dev.sh` giờ tự chờ và báo trước |

## 3. Checklist runtime

| # | Kiểm |
|---|---|
| 1 | App **mở được**, không tắt ngay |
| 2 | Đăng nhập → vào dashboard |
| 3 | Vuốt mép trái (hoặc nút menu) → ngăn kéo mở |
| 4 | Ngăn kéo: tên/email → Công ty/Năm → danh mục → cây menu → Đăng xuất (cuối) |
| 5 | Chạm một danh mục → dữ liệu hiện |
| 6 | Tắt mạng → mở lại → vẫn hiện (SQLite cache) |
| 7 | Đăng nhập tài khoản có 2FA → màn nhập mã 6 số |

## 4. Khi không chạy được trên Mac

Ghi rõ trong báo cáo:

1. **"chưa build trên Mac"**
2. Liệt kê đã kiểm gì (parse, typecheck phần nào)
3. **Không viết "đã xong"**

## 5. Lỗi đã từng lọt qua (giai đoạn Expo — để không lặp lại tư duy)

| Lỗi | Vì sao lọt |
|---|---|
| Quên `.web.ts` | Chỉ test một nền tảng |
| Import tĩnh thư viện native | Chỉ test web |
| Hiểu ngược `ksd` | Không đọc `PROJECT_CONVENTIONS.md` |
| `RNSSafeAreaView` crash iOS 26 | Đoán 3 lần vì không build được |

**Bài học chung:** không chạy được thì phải nói rõ, không được đoán rồi báo xong.
Đây là lý do chuyển sang Swift — giảm số lớp bên thứ ba có thể hỏng.

## 6. Kết luận

```
swiftc -parse $(find PortalApp -name '*.swift')     ← cú pháp
swiftc -typecheck PortalApp/Core/...                 ← kiểu phần Core
./dev.sh run                                         ← Sếp chạy trên Mac
báo cáo: đã kiểm gì, CHƯA kiểm gì
```

**Không báo xong khi chưa chạy trên Mac.** Nếu chưa chạy được, ghi rõ thay vì
im lặng.
