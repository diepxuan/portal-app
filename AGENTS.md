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
6. `memory/<hôm-nay>.md` → 7. `memory/<hôm-qua>.md` (nếu có)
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

## 2. Expo — không tin trí nhớ

Expo phát hành breaking change mỗi SDK. Trước khi dùng API lạ:

1. Đọc version `expo` trong `package.json` (hiện `~58.1.0`)
2. Tra `https://docs.expo.dev/versions/v58.0.0/`
3. Index đầy đủ: `https://docs.expo.dev/llms.txt`

### Lệnh chuẩn

```bash
npx expo install <package>   # LUÔN dùng, không npm/yarn add — để resolve version đúng SDK
npx expo start               # dev server
npx expo start --tunnel      # khi cần test trên máy thật khác mạng
npx expo-doctor              # chẩn đoán dependency/config
npx expo install --fix       # sửa version lệch

npm run check                # BẮT BUỘC trước khi báo xong — xem docs/TESTING.md
```

### `npm run check` — bắt buộc

Gồm 5 bước, dừng ngay khi fail:

| Bước | Kiểm gì |
|---|---|
| `check:types` | `tsc --noEmit` |
| `check:lint` | `expo lint` |
| `check:native` | Không `import` tĩnh thư viện native (lỗi app tắt ngay khi mở) |
| `check:pairs` | Module storage có đủ cặp `.ts` + `.web.ts` |
| `check:ios26` | `Stack` phải import từ `expo-router/js-stack` (native stack crash iOS 26) |

**Tại sao có 3 bước riêng:** đều là lỗi làm app **tắt ngay khi mở** hoặc hỏng
im lặng mà `tsc`/`lint` KHÔNG bắt được:

| Ngày | Lỗi | Bước bắt |
|---|---|---|
| 2026-12-12 | `import * as SQLite` tĩnh | `check:native` |
| 2026-12-12 | Quên `vatTuRepo.web.ts` | `check:pairs` |
| 2026-12-13 | `Stack` từ `expo-router` trên iOS 26 | `check:ios26` |

Chi tiết: `docs/TESTING.md`.

### Luật import thư viện native

Thư viện Expo gọi `requireNativeModule` ở **module scope** → ném lỗi ngay khi
nạp file, chưa cần gọi hàm. Nếu file đó thuộc chuỗi khởi động thì app tắt ngay,
không log JS.

| Viết | |
|---|---|
| `import type { Foo } from 'expo-sqlite'` | ĐƯỢC |
| `await import('expo-sqlite')` trong hàm + try/catch | ĐƯỢC |
| `import * as SQLite from 'expo-sqlite'` | **SAI** |

Thêm thư viện mới → đọc `node_modules/<pkg>/build/Expo*.js`:
`requireNativeModule` = nguy hiểm, `requireOptionalNativeModule` = an toàn.

### Luật Stack — iOS 26

```tsx
import { Stack } from 'expo-router/js-stack';   // ĐÚNG
import { Stack } from 'expo-router';            // SAI — crash iOS 26
```

Native stack render `ScreenStackItem` → `RNSSafeAreaView` → deref `state` null
→ SIGSEGV **trước khi React render** (app tắt, không log JS). Bug chưa vá ở
`4.30.1`, `4.31.0`, `4.32.0-nightly`. Chi tiết: `docs/TESTING.md` §2b.

### Chạy thật — không được bỏ qua

`npm run check` chỉ kiểm tĩnh. **Phải chạy thật ít nhất một nền tảng.**
Lỗi 2026-12-12 chỉ lộ trên iPhone, web hoàn toàn bình thường.

Không chạy được nền tảng nào → ghi rõ trong báo cáo: "chưa test trên iPhone",
kèm danh sách đã kiểm. **Không viết "đã xong" khi chưa chạy thật.**

---

## 3. Routing

- Dùng **Expo Router** — file-based.
- Routes ở `src/app/`; mỗi file là 1 screen; `_layout.tsx` định nghĩa navigator.
- Code không phải route (component, hook, util) để **ngoài** `src/app/`.
- Import `Link`, `router`, `useLocalSearchParams` từ `expo-router`.
- Docs: `https://docs.expo.dev/router/introduction.md`

---

## 4. Build & native

- `/ios` và `/android` **không commit** — sinh tự động (Continuous Native Generation).
- Không sửa tay file native; cấu hình qua `app.json` + config plugins.
- Thêm thư viện có native code → cần dev build (`expo run:ios|android` hoặc `eas build --profile development`), Expo Go không đủ.
- Build iOS trên máy này **không được** (Linux, không Xcode) → phải dùng EAS Cloud:
  ```bash
  npx eas-cli@latest login
  npx eas-cli@latest build --platform ios --profile development
  ```
- EAS cần: tài khoản Expo + Apple Developer Program (iOS). Không tự tạo/mua — báo Sếp.

---

## 5. Code Scope

| Ưu tiên | Vị trí | Ghi chú |
|---|---|---|
| Chính | `src/app/` | screens |
| Chính | `src/components/`, `src/api/`, `src/tokens/` | UI, HTTP client, design token |
| Hạn chế | `app.json` | cấu hình app — đổi phải báo Sếp |
| Hạn chế | `package.json` | dependency — thêm qua `npx expo install` |
| Tài liệu | `docs/`, `README.md`, `MEMORY.md` | cập nhật khi cơ chế đổi |

**Cấm:** sửa bất kỳ file nào trong `/data/portal/` từ repo này. Việc backend là task riêng của agent Portal.

---

## 6. Git Discipline

- Remote: `git@github.com:diepxuan/portal-app.git`, branch chính `main`.
- Mỗi task = 1 branch = 1 PR mới, hoặc cập nhật PR đang mở liên quan; KHÔNG commit thẳng `main`.
- Được tự tạo PR cho task/heartbeat; chỉ commit + push lên PR mới hoặc PR đang mở liên quan; không push main; không tự merge/close.
- Merge PR (chỉ khi Sếp yêu cầu rõ): `gh pr merge <N> --squash --delete-branch`, verify state `MERGED`.
- Commit message tiếng Việt, ngắn, bắt đầu bằng loại: `feat:`, `fix:`, `docs:`, `chore:`.

---

## 7. Task Completion Cycle

1. **Đọc task** — xác định màn hình/data cần, mở `docs/PORTAL-REFERENCE.md`
2. **Tra Portal** — tìm Livewire component + view gốc; đọc SP liên quan trong `/data/portal/simba-docs/`
3. **Kiểm tra API** — tra `docs/api/ENDPOINTS.md` + `docs/api/ROADMAP.md`. Endpoint chưa có → dừng, báo Sếp
4. **Implement** — dựng screen theo đúng hành vi Portal
5. **Self-review** — UI, loading, error, empty state, safe area
6. **Verify** — `npm run check` (5 bước tĩnh) + **chạy thật** (`npx expo start --web`, `./dev.sh start`). Xem `docs/TESTING.md`
7. **Documentation** — cập nhật `MEMORY.md`/docs nếu cơ chế đổi
8. **Báo cáo** — bằng chứng cụ thể (số dòng, kết quả typecheck, ảnh chụp, nền tảng đã chạy)

### Guard rails

- Thiếu dữ kiện → đọc source trước; vẫn thiếu thì hỏi Sếp
- Gặp lỗi → dừng, phân tích gốc, không vá mù
- **Không báo xong khi chưa chạy thật** và chưa `npm run check`
- Không import tĩnh thư viện native — xem §2 "Luật import thư viện native"
- Test một nền tảng KHÔNG đủ — ghi rõ nền tảng nào chưa kiểm
- Không tự tạo API, không tự sửa Portal
- Không đoán tên field/label — phải trích dẫn nguồn trong báo cáo

---

## 8. Sub-Agents

- Gọi là **đệ**
- Mô tả rõ: mục tiêu, input, output, giới hạn quyền
- Đệ không được vượt quyền Bột, không được tự push hay sửa Portal
