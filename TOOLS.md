# TOOLS.md - Local Notes (portal-app)

File này ghi chú các chi tiết riêng của môi trường `portal-app`.

## Nguyên tắc

- Không lưu bí mật, token, mật khẩu hoặc dữ liệu nhạy cảm.
- Không ghi lại hướng dẫn chung có thể sống trong skill/plugin.
- Khi thêm tool mới, ghi rõ phạm vi và cách nhận diện.

## Môi trường

| Thành phần | Giá trị |
|---|---|
| Ngôn ngữ | Swift 6.0 · SwiftUI |
| iOS tối thiểu | 17.0 |
| Toolchain Linux | Swift 6.1 (`/tmp/swift-6.1-RELEASE-debian12/usr/bin`) |
| Project | XcodeGen (`project.yml`) — `brew install xcodegen` trên Mac |
| OS | Debian 12 (Linux) — **không có Xcode** |
| Máy build | Mac của Sếp (Xcode + xcodegen) |

## Lệnh theo nhóm quyền

**Read-only (chạy luôn):**

- `cat`, `head`, `tail`, `grep`, `rg`, `diff`, `ls`, `stat`
- `swiftc -parse <file.swift>` — kiểm cú pháp (mọi file Swift)
- `swiftc -typecheck <file.swift>` — kiểm kiểu (chỉ file KHÔNG dùng SwiftUI)
- `bash -n dev.sh` — kiểm cú pháp script
- `git status/log/diff/show`
- Đọc `/data/portal/` và `/data/portal/simba-docs/` để tra nghiệp vụ (read-only)

**Ghi local (chạy luôn):**

- Sửa file trong `PortalApp/`, `docs/`
- `git checkout -b`, `git add`, `git commit`
- `git push` lên nhánh PR mới hoặc PR đang mở liên quan; `gh pr create/edit` cho PR mới/PR liên quan — được phép tự động theo `AGENTS.md` §6 (quy tắc Git)

Quy tắc tuyệt đối: không push trực tiếp lên `main`; commit + push chỉ lên nhánh PR mới hoặc PR đang mở liên quan.

**Cần Sếp duyệt:**

- `gh pr merge/close`
- `git reset --hard`, `git clean -fd`, force push
- Sửa `project.yml` (bundle id, signing, Info.plist, deployment target)
- Bất kỳ thao tác ghi vào `/data/portal/` (đó là repo khác — phải là task riêng)
- Network ngoài: gọi API production, publish

## Lưu ý môi trường

- **Không có Xcode** trên máy này → không build/chạy được app. Chỉ `swiftc -parse` + `-typecheck` phần Core.
- Build + chạy thật phải nhờ Sếp: `./dev.sh` (watch) hoặc `./dev.sh run` (một lần) trên Mac.
- Log build/chạy ghi vào `logs/` — đọc tại chỗ, hoặc Sếp đặt `LOG_PUSH_HOST` để đẩy về máy này.
- **Không commit `portalapp.xcodeproj/`** — sinh từ `project.yml` bằng XcodeGen.
- Không dùng CocoaPods — chỉ Swift Package Manager (nếu cần thư viện).
- Ký code: free provisioning (Apple ID thường), hết hạn 7 ngày.
- SwiftUI **không có trên Linux** → chỉ parse được, không typecheck được phần giao diện.

## Đường dẫn tra cứu Portal

| Cần gì | Đường dẫn |
|---|---|
| Nghiệp vụ, bảng, SP | `/data/portal/simba-docs/` |
| Component gốc | `/data/portal/diepxuan/laravel-catalog/src/Http/Livewire/` |
| View gốc | `/data/portal/diepxuan/laravel-catalog/resources/views/` |
| Design token | `/data/portal/docs/DESIGN.md` |
| Quy ước dự án | `/data/portal/docs/PROJECT_CONVENTIONS.md` |
| Cách tư duy/verify | `/data/portal/docs/AGENT-THINKING-PROTOCOL.md` |
| API hiện có | `/data/portal/diepxuan/laravel-catalog/routes/api.php` |

Chi tiết đầy đủ: `docs/PORTAL-REFERENCE.md`.

## Sandbox & Escalation

- Workspace ở `/data/portal-app/`, ngoài session workspace mặc định của một số runtime → thao tác ghi có thể bị từ chối; khi đó dừng, xin escalation đúng một lần kèm justification tiếng Việt 1 dòng.
- Không né sandbox bằng flag.
