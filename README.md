# portal-app

Ứng dụng iOS cho hệ thống [Portal](https://github.com/diepxuan/portal) — viết bằng **Swift + SwiftUI**,
không dùng Expo / React Native.

## Trạng thái

| Hạng mục | Trạng thái |
|---|---|
| Chuyển sang SwiftUI | ✅ xong |
| Đăng nhập + 2FA | ✅ xong |
| Dashboard + ngăn kéo + cây menu | ✅ xong |
| Chạm menu → mở màn danh mục | ✅ xong |
| 11 màn danh mục | ✅ xong |
| SQLite offline | ✅ xong |
| Build Xcode | 🔶 chờ Sếp build trên Mac |

## Yêu cầu hệ thống

- macOS + Xcode (đã cài iOS SDK)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) — `brew install xcodegen`

## Bắt đầu

```bash
./dev.sh            # watch: tự pull → build → cài → chạy, lặp lại
```

`./dev.sh` **không cần tham số** = watch. Tự sinh `portalapp.xcodeproj` từ
`project.yml`, tự cài XcodeGen bằng Homebrew nếu thiếu (không cần làm tay).

Mỗi lần có commit mới trên `main`: tự `git pull` → build → cài máy thật (nếu cắm)
hoặc giả lập → mở app → ghi log vào `logs/`.

**Chỉ chọn máy thật khi máy ĐANG CẮM CÁP USB.** `xcrun devicectl list devices`
nhớ MỌI máy từng ghép: máy đã ghép đang cùng mạng hiện `available (paired)`
(`transportType = localNetwork`), máy vắng hiện `unavailable`. Script lọc theo
`connectionProperties.transportType == "wired"` (đọc bằng JSON output +
python3), không cắm máy thì báo rõ và chuyển sang giả lập.

Trước khi build máy thật, `dev.sh` hỏi trạng thái khoá bằng
`xcrun devicectl device info lockState`: máy đang khoá thì in "MỞ KHOÁ MÀN HÌNH
IPHONE" và chờ tối đa 300s. Thiếu bước này thì xcodebuild chờ 60s destination
rồi chết (exit 70, "iPhone needs to be unlocked").

`dev.sh` đọc Development Team theo thứ tự: `IOS_TEAM_ID` → `project.pbxproj` →
chứng chỉ ký đang có trên máy. Nếu vẫn không có → báo lỗi và ghi vào log.

Build máy thật truyền `-allowProvisioningUpdates -allowProvisioningDeviceRegistration`
để xcodebuild tự tạo/cập nhật profile, App ID và đăng ký UDID với team (cần Apple
ID đã đăng nhập trong Xcode → Accounts). Thiếu hai cờ này thì build dừng ở
`No profiles for 'com.diepxuan.portalapp' were found ... pass -allowProvisioningUpdates`.

Nếu `git pull` cập nhật chính `dev.sh` → script **tự chạy lại** với lời gọi gốc
và nguyên môi trường (`LOG_PUSH_HOST`, `WATCH_BRANCH`...), không cần Ctrl-C.
Mỗi lần tự chạy lại ghi vào `logs/restarts.log`.

## Lệnh thường dùng

```bash
./dev.sh            # watch (mặc định) — self-pull, build, cài, chạy
./dev.sh run        # build + cài + chạy MỘT lần
./dev.sh build      # chỉ build
./dev.sh start      # giống watch
./dev.sh status     # xem máy/giả lập đang có
./dev.sh logs       # theo dõi log lần chạy gần nhất
./dev.sh generate   # sinh lại portalapp.xcodeproj
```

Biến môi trường: `IOS_DEVICE`, `IOS_SIMULATOR`, `IOS_TEAM_ID`, `LOG_PUSH_HOST`, `WATCH_BRANCH` (mặc định `main`) — xem `./dev.sh`.

## CI — build tự động trên GitHub Actions

`.github/workflows/ios-build.yml` chạy trên `macos-15` mỗi push/PR vào `main`:

1. cài XcodeGen, sinh `portalapp.xcodeproj` từ `project.yml`
2. build giả lập (`generic/platform=iOS Simulator`, Debug)
3. build thiết bị (`generic/platform=iOS`, Release) với `CODE_SIGNING_ALLOWED=NO`
4. tải log về artifact (14 ngày)

**Không ký code** — CI không có chứng chỉ/Apple ID. Nên CI chỉ bắt lỗi biên dịch,
kiểu, thiếu file; cài lên iPhone thật vẫn làm trên Mac bằng `./dev.sh`.

## Cấu trúc

```
PortalApp/
├── App.swift                    điểm vào + rẽ nhánh đăng nhập
├── Core/
│   ├── APIClient.swift          HTTP client (Bearer + header context)
│   ├── Models.swift             kiểu dữ liệu theo API thật
│   ├── SessionStore.swift       trạng thái đăng nhập
│   ├── Keychain.swift           lưu token an toàn
│   ├── Database.swift           SQLite (menu + danh mục)
│   └── DatabaseStore.swift      kết nối DB theo công ty
├── Design/
│   ├── Tokens.swift             màu, cỡ chữ, spacing từ DESIGN.md
│   └── Components.swift         PrimaryButton, TextField, BackButton
└── Features/
    ├── Login/                   đăng nhập
    ├── TwoFactor/               2FA + ô nhập mã 6 số
    ├── Home/                    dashboard + ngăn kéo
    ├── Drawer/                  ngăn kéo + chọn công ty/năm
    ├── Menu/                    cây menu (SQLite cache-first)
    └── Dict/                    danh mục generic (11 danh mục)
project.yml                      cấu hình project (XcodeGen)
dev.sh                           build + chạy + log
docs/                            tài liệu dự án
```

## Tài liệu quan trọng

| File | Nội dung |
|---|---|
| `AGENTS.md` | Protocol vận hành cho agent, boot sequence |
| `docs/PORTAL-REFERENCE.md` | **Bắt buộc** — bản đồ tra cứu nghiệp vụ trong repo Portal |
| `docs/ARCHITECTURE.md` | Kiến trúc app + API + quan hệ với Portal |
| `docs/api/` | Tài liệu API của Portal — bind mount, đọc tại chỗ, KHÔNG commit |
| `docs/API-STATUS.md` | **Trạng thái API** — 13 endpoint đã mở, màn nào làm được ngay |
| `docs/UI-STYLE.md` | **Spec UI chuẩn** — app là chuẩn, web làm theo |
| `docs/DESIGN-TOKENS.md` | Đồng bộ giao diện với Portal |
| `docs/WORKFLOW.md` | Git flow, verify, quy trình task |
| `MEMORY.md` | Quyết định đã chốt, trạng thái, backlog |

## Nguyên tắc cốt lõi

**App này không chứa nghiệp vụ.** Toàn bộ tên bảng, stored procedure, field, nhãn tiếng Việt,
quy tắc validate đều nằm ở repo Portal (`/data/portal/`) và `/data/portal/simba-docs/`.

Trước khi dựng bất kỳ màn hình nào: đọc `docs/PORTAL-REFERENCE.md` → mở Livewire component gốc
trong Portal → dựng theo đúng hành vi đó.

## Ký code

Dùng **free provisioning** (Apple ID thường, không cần Apple Developer Program):

- App hết hạn sau **7 ngày**, phải build lại
- Không chia sẻ được `.ipa`
- Không dùng `associatedDomains` / Passwords autofill

## License

MIT — xem `LICENSE`.
