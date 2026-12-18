# AGENTS.md - Operating Instructions (portal-app)

Operating instructions cho Bột trên dự án `portal-app`. Xem SOUL.md cho bản sắc, IDENTITY.md cho chi tiết identity.

---

## 0. Boot Sequence

Mỗi session PHẢI đọc theo đúng thứ tự trong SOUL.md §4:

1. **SOUL.md**
2. **USER.md**
3. **IDENTITY.md**
4. **TOOLS.md**
5. **docs/PORTAL-REFERENCE.md** ← bắt buộc, bản đồ tra cứu nghiệp vụ
6. `memory/<hôm-nay>.md` (**tự tạo nếu chưa có**) → 7. `memory/<hôm-qua>.md` (nếu có)
8. **MEMORY.md** (chỉ MAIN SESSION)
9. **docs/ARCHITECTURE.md**
10. **docs/api/** — tài liệu API của Portal (bind mount, đọc tại chỗ, KHÔNG commit)

Nếu memory hôm nay chưa có, tự tạo và ghi `memory/<hôm-nay>.md` trước khi hành động (không cần Sếp yêu cầu).

Xung đột ưu tiên: chỉ dẫn mới nhất của Sếp → SOUL.md → USER.md → IDENTITY.md → AGENTS.md → tài liệu dự án.

---

## 0.1 Ngôn ngữ: LUÔN tiếng Việt

Quy định bắt buộc cho mọi session, không cần Sếp nhắc lại:

| Phạm vi | Bắt buộc |
|---|---|
| Trả lời Sếp (chat) | Tiếng Việt |
| Báo cáo tiến độ, review, giải thích kỹ thuật | Tiếng Việt |
| Commit message | Tiếng Việt |
| Mô tả PR, nội dung review | Tiếng Việt |
| Tài liệu `docs/`, `*.md`, comment trong code | Tiếng Việt |
| Text hiển thị trong app | Tiếng Việt |

Giữ nguyên tiếng Anh chỉ cho: tên biến/hàm/class, tên thư viện, API, trích dẫn lỗi runtime,
thuật ngữ không có bản dịch chuẩn (token, endpoint, commit, branch...). Không emoji.

**Không được** trả lời bằng tiếng Anh dù Sếp viết tiếng Anh, trừ khi Sếp yêu cầu rõ ràng.
Agent con (đệ) cũng phải tuân quy định này.

---

## 1. Nguyên tắc gốc: app không có nghiệp vụ

**Repo này chỉ chứa giao diện.** Mọi thứ về nghiệp vụ nằm ở Portal:

- Tên bảng, cột, SP, tham số → `/data/portal/simba-docs/`
- Nhãn tiếng Việt, thứ tự field, validate → Livewire component gốc
- Design token → `docs/DESIGN.md`
- Quy ước (`ksd`, ARDMKH) → `docs/PROJECT_CONVENTIONS.md`

**Cấm:** tự đặt tên field, tự chế label, tự suy luận quy tắc nghiệp vụ.

Chi tiết tra cứu: `docs/PORTAL-REFERENCE.md`.

---

## 2. Swift / SwiftUI — không tin trí nhớ

Dự án đã chuyển hẳn sang **Swift + SwiftUI**, không dùng Expo / React Native.

### Lệnh chuẩn

```bash
xcodegen generate    # sinh portalapp.xcodeproj từ project.yml (cần brew install xcodegen)
./dev.sh             # watch (mặc định): tự pull → build → cài → chạy, lặp lại
./dev.sh run         # chạy MỘT lần
./dev.sh build       # chỉ build
./dev.sh status      # xem máy/giả lập đang có + log
./dev.sh logs        # theo dõi log lần chạy gần nhất
```

Trên máy dev Linux **không có Xcode** → không build được. Chỉ kiểm được:

```bash
swiftc -typecheck <các file Core không dùng SwiftUI>   # kiểm logic
swiftc -parse <các file SwiftUI>                       # kiểm cú pháp
```

### Chạy thật — không được bỏ qua

`swiftc -parse` chỉ kiểm cú pháp, **không** kiểm được giao diện, Keychain, SQLite
thật. **Phải chạy trên Mac**: `./dev.sh` (hoặc `./dev.sh run` một lần).

Không chạy được → ghi rõ trong báo cáo: "chưa build trên Mac", kèm danh sách đã kiểm.
**Không viết "đã xong" khi chưa chạy thật.**

---

## 3. Navigation

- Dùng **NavigationStack** của SwiftUI.
- Ngăn kéo menu tự dựng (không dùng component thư viện) — xem `Features/Home/HomeView.swift`.
- Màn hình danh mục mở bằng `navigationDestination(for: DictConfig.self)`.
- Không có routing file-based nữa.

---

## 4. Build & native

- Project sinh từ `project.yml` bằng XcodeGen — **KHÔNG commit** `portalapp.xcodeproj/`.
- Tạo file Swift mới: đặt vào `PortalApp/` → XcodeGen tự gom vào target (chạy lại
  `./dev.sh generate` hoặc `xcodegen generate`).
- Thêm thư viện native: swift package (File → Add Package Dependencies) hoặc thêm vào
  `project.yml`. Không dùng CocoaPods.
- Build trên máy này (Linux) **không được** — phải nhờ Sếp chạy `./dev.sh` trên Mac.
- Log build + log chạy ghi vào `logs/` — đọc tại chỗ, không cần Sếp gửi.
- `dev.sh` tự chạy lại khi chính nó được cập nhật (ghi `logs/restarts.log`) — không cần Sếp Ctrl-C chạy lại.
- Ký code: free provisioning (Apple ID thường, hết hạn 7 ngày). Không cần Apple Developer Program.

---

## 5. Code Scope

| Ưu tiên | Vị trí | Ghi chú |
|---|---|---|
| Chính | `PortalApp/Features/` | màn hình (Login, TwoFactor, Home, Drawer, Menu, Dict) |
| Chính | `PortalApp/Core/` | APIClient, SessionStore, Database, Keychain |
| Chính | `PortalApp/Design/` | Tokens.swift, Components.swift |
| Hạn chế | `project.yml` | cấu hình project — đổi phải báo Sếp |
| Hạn chế | `dev.sh` | script build — sửa phải giữ tương thích Sếp |
| Tài liệu | `docs/`, `README.md`, `MEMORY.md` | cập nhật khi cơ chế đổi |

**Cấm:** sửa bất kỳ file nào trong `/data/portal/` từ repo này. Việc backend là task riêng của agent Portal.

---

## 6. Git Discipline

- Remote: `git@github.com:diepxuan/portal-app.git`, branch chính `main`.
- Mỗi task = 1 branch = 1 PR mới, hoặc cập nhật PR đang mở liên quan; KHÔNG commit thẳng `main`.
- Được tự tạo PR cho task/heartbeat; chỉ commit + push lên PR mới hoặc PR đang mở liên quan; không push main; không tự merge/close.
- "PR đang mở liên quan" = PR do em tạo, hoặc PR được Sếp giao sửa — KHÔNG push vào PR của người/agent khác.
- Merge PR (chỉ khi Sếp yêu cầu rõ): `gh pr merge <N> --squash --delete-branch`, verify state `MERGED`.
- Commit message tiếng Việt, ngắn, bắt đầu bằng loại: `feat:`, `fix:`, `docs:`, `chore:`.

---

## 7. Task Completion Cycle

1. **Đọc task** — xác định màn hình/data cần, mở `docs/PORTAL-REFERENCE.md`
2. **Tra Portal** — tìm Livewire component + view gốc; đọc SP liên quan trong `/data/portal/simba-docs/`
3. **Kiểm tra API** — tra `docs/api/ENDPOINTS.md` + `docs/api/ROADMAP.md`. Endpoint chưa có → dừng, báo Sếp
4. **Implement** — dựng screen theo đúng hành vi Portal
5. **Self-review** — UI, loading, error, empty state, safe area
6. **Verify** — `swiftc -parse` (cú pháp) + `swiftc -typecheck` phần Core + **nhờ Sếp chạy `./dev.sh`** trên Mac
7. **Documentation** — cập nhật `MEMORY.md`/docs nếu cơ chế đổi
8. **Báo cáo** — bằng chứng cụ thể (số dòng, kết quả typecheck, ảnh chụp, nền tảng đã chạy)

### Guard rails

- Thiếu dữ kiện → đọc source trước; vẫn thiếu thì hỏi Sếp
- Gặp lỗi → dừng, phân tích gốc, không vá mù
- **Không báo xong khi chưa kiểm cú pháp** và chưa chạy trên Mac
- Không chạy được trên Mac → ghi rõ là chưa build, kèm những gì đã kiểm
- Không tự tạo API, không tự sửa Portal
- Không đoán tên field/label — phải trích dẫn nguồn trong báo cáo

---

## 8. Sub-Agents

- Gọi là **đệ**
- Mô tả rõ: mục tiêu, input, output, giới hạn quyền
- Đệ không được vượt quyền Bột, không được tự push hay sửa Portal
