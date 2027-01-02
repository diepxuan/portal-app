# portal-app — Long-term Memory

> Chuẩn hoá 2026-12-17: runtime hiện tại DSH; workspace `/data/portal-app/`; Git: task/heartbeat tự tạo PR, chỉ commit + push lên PR mới hoặc PR đang mở liên quan, không push `main`, không tự merge/close. Ghi chú lịch sử giữ nguyên bối cảnh.

Memory dài hạn cho Bột trên dự án `portal-app`. Ghi lại quyết định, bài học, trạng thái thật.
Đọc trước mọi task lớn để không lặp lại lỗi cũ.

Cập nhật lần cuối: 2027-01-01 — nạp metadata Portal mới: **278 màn** (50 dict, 65 vch, 154 rpt, 9 proc), 181 khoá lọc, 440 field; 2026-12-26 màn native tổng quát `PortalScreenView` + metadata sinh từ Portal (lúc đầu 165 màn API V1); 2026-12-18 chuyển sang Swift + SwiftUI (PR #42), `dev.sh` watch tự chạy lại (PR #43), quy tắc DSH (PR #41), chạm menu mở màn danh mục.

---

## 0. Quy tắc cố định

- **Dự án đã chuyển hẳn sang Swift + SwiftUI** (2026-12-18, yêu cầu Sếp) — không còn Expo / React Native. Xem §1g.
- **Luôn tiếng Việt.** Chat, báo cáo, commit message, mô tả PR, tài liệu, comment code, text trong app — không cần Sếp nhắc lại. Chi tiết: `AGENTS.md` §0.1.
- **App không chứa nghiệp vụ.** Mọi tên bảng/SP/field/label lấy từ Portal (`/data/portal/`). Xem `docs/PORTAL-REFERENCE.md`.
- **Không tự tạo API.** Endpoint là việc của repo Portal; app chỉ gọi.
- **Không commit `portalapp.xcodeproj/`** — sinh từ `project.yml` bằng XcodeGen.
- **Không tin trí nhớ về SwiftUI API** — tra docs Apple / thử bằng `swiftc`.
- Không đổi `project.yml` mà không báo Sếp.
- Verify: `swiftc -parse` + `swiftc -typecheck` Core + nhờ Sếp `./dev.sh run` trên Mac.
- Không báo "đã xong" khi chưa chạy trên Mac.

---

## 1. Nhật ký

> Các mục dưới đây là **lịch sử** — viết lúc dự án còn dùng Expo. Từ §1g
> (2026-12-18) app là Swift + SwiftUI; nhắc `src/app/*.tsx`, `expo`, `EAS`,
> `npx expo install` trong các mục cũ chỉ để tra lại bối cảnh, KHÔNG áp dụng nữa.

### 1h. Sửa logic chọn thiết bị + thêm CI (2026-12-18)

**Lỗi Sếp gặp:** build thất bại "Không đọc được Development Team" dù không cắm
máy thật. Hai nguyên nhân, đều đã sửa:

| Nguyên nhân | Sửa |
|---|---|
| `devicectl list devices` liệt kê CẢ máy đã ghép nhưng chưa cắm (`State = unavailable`) → script chọn máy thật, đòi ký code | `detect_iphone_udid` lọc bỏ dòng `unavailable`; thêm `has_offline_iphone` để báo rõ rồi chuyển sang giả lập |
| `project.yml` đặt `DEVELOPMENT_TEAM: ""` và `ensure_project` sinh lại pbxproj khi project.yml đổi → team Sếp chọn trong Xcode bị ghi đè | `detect_team_id` ưu tiên `IOS_TEAM_ID` → pbxproj → chứng chỉ ký có trên máy (`security find-identity`) |

**Hai lỗi tiềm ẩn phát hiện thêm trong lúc điều tra:**

1. **`project.yml` không khai báo scheme nào** → XcodeGen sinh project KHÔNG có
   `.xcscheme` → `xcodebuild -scheme portalapp` sẽ báo "does not contain a scheme
   named portalapp". Lỗi này chưa từng lộ vì các lần build trước dừng sớm ở bước
   ký code. Đã thêm `schemes:` vào project.yml — kiểm chứng bằng XcodeGen build
   trên Linux (sinh ra `xcshareddata/xcschemes/portalapp.xcscheme`).
2. **`project.yml` thiếu `CFBundleShortVersionString`/`CFBundleVersion`** →
   XcodeGen ghi số cứng `1.0`/`1` thay cho `$(MARKETING_VERSION)` và làm bẩn
   working tree mỗi lần sinh project. Đã thêm cả hai key dạng `$(...)`.

**Lỗi thứ ba đã sửa:** thông báo lỗi do script tự phát hiện chỉ ra stderr, không
vào log → log `logs/build-*.log` rỗng 0 byte. Giờ `err()` ghi cả vào `$BUILD_LOG`.

**Sau PR #45 (log đã có nội dung — 2.980 byte thay vì 0 byte):** hai lỗi mới lộ ra,
đều đã sửa:

| Dòng log | Nghĩa | Sửa |
|---|---|---|
| `No profiles for 'com.diepxuan.portalapp' were found ... pass -allowProvisioningUpdates` | Team đã đọc được (`RM6GMM2MQA`), nhưng xcodebuild không được phép tạo profile | thêm `-allowProvisioningUpdates -allowProvisioningDeviceRegistration` vào lệnh build máy thật |
| `Device <DVTiPhonePlaceholder ... Any iOS Device> is missing operatingSystemVersion` | destination `generic/platform=iOS,id=<UDID>` bị Xcode bỏ qua `id` (generic = "Any iOS Device") | đổi thành `platform=iOS,id=<UDID>` — bỏ `generic/` khi có `id` |

Team ID của Sếp: `RM6GMM2MQA` (đọc từ pbxproj — tức là phần `detect_team_id` đã
chạy đúng).

**Lần chạy 19:41 (sau PR #46) — Sếp còn phát hiện đúng một lỗi nữa:**
"anh có cắm máy thật đâu? iphone thật này đâu ra?" — Sếp KHÔNG cắm máy mà
script vẫn chọn máy thật `00008030-001004DE2212202E`.

Nguyên nhân: `devicectl list devices` nhớ MỌI máy từng ghép. Máy đã ghép và
đang cùng mạng hiện State **`available (paired)`**, `transportType =
localNetwork` — KHÔNG có chữ `unavailable`, nên bộ lọc `grep -vi unavailable`
vẫn khớp. Phải lọc theo **`connectionProperties.transportType == "wired"`**
(máy cắm USB). Cách này các dự án khác cũng dùng (apollo-run coi
`transportType !== 'wired'` là chưa cắm cáp).

Đã viết lại `detect_iphone_udid` dùng `--json-output` + python3 đọc
`hardwareProperties.udid` (UDID phần cứng — `identifier` là UUID nội bộ của
CoreDevice, không phải UDID cho `-destination id=`). Không cắm máy → chuyển
sang giả lập, kèm cảnh báo.

Log cũng có lỗi mới: `No Account for Team "RM6GMM2MQA"` → Xcode chưa thêm
Apple ID trong Settings → Accounts. `dev.sh` giờ in gợi ý cách sửa khi log
có hai lỗi ký code thường gặp (`No Account for Team`, `No profiles for`).

**Lần chạy 2026-12-19/20 — giả lập THÀNH CÔNG, máy thật vẫn lỗi:**

| Log | Kết quả |
|---|---|
| `build-20261219-175011.log` (79 KB) | **BUILD SUCCEEDED** trên giả lập (Release, `CODE_SIGNING_ALLOWED=NO`), kèm `runtime-20261219-175011.log` (23 KB) — app chạy, không crash |
| `build-20261220-100156.log` (1,3 KB) | máy thật thất bại `exit=70`: `Timed out waiting for all destinations ... iPhone needs to be unlocked to enable development services Please unlock the device.` |

Nguyên nhân máy thật: **màn hình iPhone đang khoá**. `xcodebuild` chờ 60s
destination không sẵn sàng rồi chết — không phải lỗi code, không phải lỗi ký.

Đã thêm `device_lock_state` (gọi `xcrun devicectl device info lockState
--json-output`, đọc `result.passcodeRequired`) + `wait_device_unlocked`: máy
đang khoá → in "MỞ KHOÁ MÀN HÌNH IPHONE" và chờ tối đa 300s trước khi build.
Không hỏi được trạng thái (thiếu python3/xcrun) → cứ thử build như trước,
không treo.

**CI:** `.github/workflows/ios-build.yml` (runner `macos-15`) — sinh project,
build giả lập, build thiết bị không ký, tải log về artifact. Repo public nên
phút runner macOS miễn phí; Actions đang bật nhưng là "selected actions" (chỉ
cho phép danh sách pattern — cần xem lại nếu action không chạy). CI KHÔNG ký
được code → không thay được `./dev.sh` trên Mac.

### 1g. Chuyển sang Swift + SwiftUI (2026-12-18)

**Lý do Sếp yêu cầu:** bug `RNSSafeAreaView` crash iOS 26 kéo dài nhiều vòng vì
phải đi qua nhiều lớp bên thứ ba; agent không build được (Linux) nên mù mỗi lần sửa.

**Đã làm:**

| Hạng mục | Kết quả |
|---|---|
| Code Swift | 16 file, **3.655 dòng** (thay 6.538 dòng TSX) |
| Xoá Expo | `package.json`, `app.json`, `eas.json`, `tsconfig.json`, `eslint.config.js`, `node_modules/`, `src/`, `assets/` |
| Project | `project.yml` (XcodeGen) — không commit `.xcodeproj` |
| `dev.sh` | viết lại cho Swift: `run`, `build`, `watch`, `status`, `logs`, `generate` |

**Kiến trúc Swift:**

```
PortalApp/
  App.swift              điểm vào + rẽ nhánh đăng nhập
  Core/                  APIClient, Models, SessionStore, Keychain, Database, DatabaseStore
  Design/                Tokens, Components
  Features/              Login, TwoFactor, Home, Drawer, Menu, Dict
project.yml
dev.sh                   log vào logs/
```

**Bỏ luôn bảng `vat_tu` trong schema** — nó không còn được dùng từ khi chuyển sang
`dict_entry` generic. Schema Swift giờ chỉ còn 2 version: `menu` + `dict_entry`.

**Kiểm tra được trên Linux (đã cài Swift 6.1):**

```bash
swiftc -parse $(find PortalApp -name '*.swift')        # cú pháp — OK
swiftc -typecheck PortalApp/Core/*.swift                # kiểu Core — OK
```

**Không typecheck được SwiftUI trên Linux** (`no such module 'SwiftUI'`). Đó là
giới hạn, ghi rõ trong `docs/TESTING.md`.

**Bẫy đã gặp khi viết Swift:**

| Bẫy | Sửa |
|---|---|
| `/**` trong comment mở comment lồng nhau (Swift hỗ trợ lồng!) → `unterminated '/*' comment` | Đổi `V1/**` thành `V1/<resources>` |
| `URLSession` trên Linux ở `FoundationNetworking` | `#if canImport(FoundationNetworking)` |
| `MenuPortal` không conform `Equatable` → `MenuNode` không synthesize được | thêm `Equatable` |
| `hasChildren` khai báo `let` nhưng gán lại khi dựng cây | đổi thành `var` |
| `xcodegen` build được trên Linux nhưng **crash khi generate** (XcodeProj) | Chỉ Sếp chạy được trên Mac |

**XcodeGen:** compile được trên Linux (Swift 6.1, 225s) nhưng chạy `generate` thì
crash `Signal 11` — lỗi `XcodeProj` trên Linux. Không sửa được → Sếp chạy `brew
install xcodegen` trên Mac.

---


### Khởi tạo repo (session đầu)

- Sếp chốt **phương án B**: repo riêng `/data/portal-app/` thay vì nhúng vào Portal.
  - Lý do đã phân tích: Laravel đã chiếm `app/`, `package.json`, `node_modules`, `public/`; thêm nữa Docker build context và CI của Portal sẽ bị ảnh hưởng.
- Dựng bằng `create-expo-app@latest --template default` → Expo SDK **58.1.0**, RN 0.88.1, React 19.3.0, Expo Router 58.0.33, TypeScript 6.0.3.
- Template default đã có sẵn `expo-router` + `react-dom` + `react-native-web` → web chạy ngay, không cần cài thêm.
- Cấu trúc: `src/app/` (routes), `src/components/`, `src/hooks/`, `src/constants/` (SDK 55+ dùng `src/`).
- Giữ lịch sử remote `diepxuan/portal-app` (clone → thêm code, không force push).
- Bộ tài liệu 8 file + `docs/` (ARCHITECTURE, PORTAL-REFERENCE, DESIGN-TOKENS, WORKFLOW, EXPO-OFFICIAL-RULES). Tài liệu API nằm ở `docs/api/` — bind mount từ repo Portal, không commit.
- Đã xoá code demo của template (explore/tabs/themed-*) và ảnh demo; `src/app/` chỉ còn `_layout.tsx` + `index.tsx` khung.
- `src/api/`, `src/tokens/`, `src/components/`, `src/constants/`, `src/hooks/` đang có `.gitkeep` — tạo file thật khi làm task.
- `eslint.config.js` do `npx expo lint` sinh (eslint 9 + eslint-config-expo 58).
- `app.json` giữ `web.output: "server"` → export web cần `npx expo serve dist`. Nếu sau này host tĩnh (GitHub Pages) phải đổi sang `"single"`.
- Verify lần đầu: `tsc --noEmit` 0 lỗi, `expo lint` pass, `expo-doctor` 20/20, `expo export --platform web` OK, `expo serve dist` trả HTML 200.
- Commit đầu: `98ec9c9` (remote `main`).

---

## 2. Trạng thái API Portal (kiểm chứng 2026-11-28, sau bypass Cloudflare)

### 2.1. Hạ tầng — đã thông

Sếp đã Bypass `/api/v1` trên Cloudflare Access cho **cả hai** domain:

| Domain | Môi trường | `/api/v1` | `/` (web) |
|---|---|---|---|
| `portaldev.diepxuan.io.vn` | dev | ✅ 404/401 (vào Laravel) | 🔒 302 Access login |
| `portal.diepxuan.io.vn` | production | ✅ 404/401 (vào Laravel) | 🔒 302 Access login |

Bằng chứng: `GET /api/v1/SoPh3` → **401** `Unauthenticated.` với `server: cloudflare`
và `cf-ray` có mặt. Response 404 có trace `/var/www/html/vendor/laravel/...` —
đường dẫn container Portal thật, không phải Cloudflare trả về.

### 2.2. Endpoint

| Endpoint | Trạng thái |
|---|---|
| `GET /api/user` | ✅ có (ngoài prefix v1, vẫn bị Access chặn) |
| `GET /api/v1/SoPh3` | ⚠️ 401 — route có, cần token; logic vẫn hỏng |
| `/api/v1/products`, `/categories` | ❌ 501 chưa implement |
| **`POST /api/v1/auth/login`** | ❌ **404 — BLOCKER CHÍNH** |
| **`POST /api/v1/auth/logout`** | ❌ 404 |
| **`GET /api/v1/auth/me`** | ❌ 404 |

### 2.3. Đã chốt

| Quyết định | Nội dung |
|---|---|
| Base URL | `project.yml` → `info.properties.APIBaseURL` = **dev** (production chưa deploy API); fallback trong code trỏ production |
| Fallback code | trỏ **production**, KHÔNG trỏ `portal.diepxuan.corp` (LAN) |
| Context công ty/năm | app lưu local, gửi header `X-Company-Id` + `X-Year`, web session KHÔNG đổi |
| Build app (macOS) | `./dev.sh` (watch) hoặc `./dev.sh run` — pull → build → cài máy thật (nếu cắm) hoặc giả lập → mở app. Log ở `logs/` |
| Log về máy Bột | `LOG_PUSH_HOST=root@openclaw ./dev.sh` — scp log sang `/data/portal-app/logs/` |
| Tự chạy lại | `git pull` sửa `dev.sh` → re-exec với tham số + env gốc; ghi `logs/restarts.log` |
| Mạng | Sếp KHÔNG có LAN — không đề xuất `--lan`. App native không cần tunnel |

---

## 3. Số liệu Portal (để ước lượng)

| Hạng mục | Số lượng |
|---|---|
| Route anchor | 302 |
| Livewire component | 156 (117 gọi SP thật, 39 shell) |
| LOC Livewire PHP | 21.294 |
| LOC Blade | 13.323 |
| SP wrapper | 2.052 |
| SModel | 443 |

→ Ưu tiên port **117 component nghiệp vụ thật**, bỏ qua shell.

---

## 4. Quyết định kiến trúc đã chốt

| Quyết định | Nội dung |
|---|---|
| Web giữ Livewire | Không chuyển web sang React — 31k LOC đang chạy tốt, rủi ro cao |
| App dùng Swift + SwiftUI | iOS native (đổi 2026-12-18). Expo bị bỏ vì bug RNSSafeAreaView crash iOS 26 + nhiều lớp bên thứ ba |
| Repo riêng | `portal-app` tách khỏi `portal` |
| Build iOS | Sếp chạy `./dev.sh` trên Mac (Xcode + XcodeGen). Máy dev Linux không build được |
| Auth | Sanctum Bearer token (không dùng session cookie) |
| Context | Header `X-Company-Id` / `X-Year` thay cho session |

---

## 5. Bài học

> Các mục §5.0 – §5.0a21 viết thời Expo: bài học vẫn đúng về TƯ DUY (không đoán,
> không tin trí nhớ, kiểm bằng nguồn thật), nhưng chi tiết kỹ thuật (src/app,
> expo-*, npm) là lịch sử — không áp dụng cho bản Swift.

### 5.0. Không biến trí nhớ thành validate cứng (2026-11-28)

Ba lần liên tiếp trong một ngày, em tự đặt giả định rồi viết validate theo nó, và cả
ba lần đều chặn đúng thứ hợp lệ:

| Giả định sai | Sự thật | Nguồn đúng |
|---|---|---|
| Token Expo phải bắt đầu bằng `expo-` | base64url 40 ký tự, không prefix | `@expo/cli` không hề validate prefix |
| `user_type` của tài khoản người là `user` | là `person` | `/v2/auth/userinfo` |
| `expo whoami` in đúng loại tài khoản | chỉ in tên; robot và người trùng dạng | GraphQL `meActor.__typename` |

**Quy tắc:** khi cần validate, phải kiểm chứng bằng API/source thật trước, không suy
từ kinh nghiệm. Với danh tính thì kiểm `__typename`/`user_type`, không tin tên hiển thị.

### 5.0a. Tunnel Expo không bền cho service dài ngày (2026-12-06)

Service chạy 6 ngày, `systemctl is-active` vẫn **active**, Metro vẫn phục vụ
localhost, nhưng tunnel đã chết → iPhone không vào được. Log:

```
Tunnel connection has been closed. This is often related to intermittent
connection problems with the tunnel service.
```

`expo run:ios --device` **KHÔNG có giá trị sẽ hiện prompt chọn thiết bị** → treo
vòng lặp watch vì không ai bấm. Phải truyền cụ thể `--device "<UDID>"`.
`dev.sh watch` tự phát hiện qua `xcrun xctrace list devices`, hoặc dùng biến
`IOS_DEVICE` để chỉ định tay.

`Restart=on-failure` KHÔNG cứu được vì process không chết — tunnel đứt bên
trong process. Đã thêm healthcheck systemd timer (`dev.sh healthcheck`) kiểm
tra tunnel mỗi 60s và restart khi không trả 2xx.

**Lưu ý khi viết healthcheck:** KHÔNG dùng `current_tunnel_url()` để phát hiện
chết — hàm đó chỉ trả URL đang sống, nên khi MỌI URL đều chết nó trả rỗng và
healthcheck tưởng "chưa kịp lấy tunnel". Phải dùng `latest_tunnel_url()`
(URL cuối trong log, không verify) rồi tự kiểm tra HTTP status.

### 5.0a2. Watch theo GitHub, không theo file local (2026-12-06)

Sếp yêu cầu rõ: watch **code mới nhất trên GitHub**, không phải sửa file local.

| Máy | Hành vi `./dev.sh watch` |
|---|---|
| macOS | pull → `expo run:ios --device --configuration Release --no-bundler` → cài iPhone |
| Linux | pull → `systemctl restart portal-app-expo` → Expo Go dùng tunnel mới |

Phát hiện bằng `git ls-remote origin refs/heads/<branch>` — so commit remote, KHÔNG
dùng `git status` (file local có thể dirty mà không phải code mới).

**Ba lỗi tự phát hiện khi viết:**
1. Chữ ký `clean/dirty` không phát hiện được thay đổi khi repo đã dirty sẵn
2. `git pull` trần fail nếu branch không có upstream → phải `fetch` + `merge --ff-only origin/<branch>`
3. `${local_head:0:8}` là biến shell, không phải gọi hàm → `unbound variable` với `set -u`

### 5.0a3. macOS = build app, KHÔNG phải Expo Go server (2026-12-07)

**Em đã hiểu sai yêu cầu và làm lại.** Ban đầu em dựng launchd để chạy
`expo start --tunnel` trên macOS — tức biến Mac thành Metro server cho Expo Go.
Sai hoàn toàn: Sếp cần một **app thật cài trên iPhone**, không phải mở qua Expo Go.

| Máy | `./dev.sh start` |
|---|---|
| Linux | systemd service Metro + tunnel → mở qua **Expo Go** |
| macOS | **build Release → cài iPhone → xong mới watch** GitHub. Build fail thì KHÔNG vào watch |

Hệ quả: macOS không cần service manager nào (không systemd, không launchd).
`start` chạy watch ở foreground, Ctrl-C để dừng. `restart` = build lại app.

**Bài học:** macOS không có systemd — đúng. Nhưng cách sửa KHÔNG phải "dựng
launchd thay systemd". Phải hỏi lại: trên máy này người dùng muốn **chạy app
như thế nào**. Hai máy có mục đích khác nhau, không phải cùng một service.

### 5.0a4. macOS `stop` KHÔNG được kill process theo port (2026-12-07)

Lúc test, nhánh macOS của `stop` kill process giữ port 8081 — và giết luôn
service Linux thật đang chạy trong cùng máy. Đã bỏ hẳn hành vi này: macOS chỉ
báo "không có service nền", dừng watch bằng Ctrl-C.

`./dev.sh start` trên Mac báo `Máy không có systemctl — script này cần systemd`.
Ba thứ phải sửa, không chỉ thay systemctl:

| Vấn đề | Sửa |
|---|---|
| Không có systemd | Thêm nhánh launchd: `~/Library/LaunchAgents/*.plist` + `launchctl bootstrap gui/$UID` |
| `PROJECT_DIR` hardcode `/data/portal-app` | Lấy theo `dirname $BASH_SOURCE` — đúng cả `/data/portal-app` và `~/portalapp` |
| `LOG_DIR=/var/log` cần root trên Mac | Tự lùi về `<project>/.dev-logs` khi `/var/log` không ghi được |
| `sudo` làm mất PATH của nvm | `find_node_bin_dir()` dò `SUDO_USER`, nvm, homebrew |
| `systemctl show` trong `current_tunnel_url` | Bỏ qua trên macOS, dùng URL cuối trong log |

`KeepAlive` của launchd thay `Restart=on-failure`; `launchctl kickstart -k` thay
`systemctl restart`. Healthcheck (systemd timer) chưa hỗ trợ macOS — báo rõ thay
vì lỗi khó hiểu.

### 5.0a5. App là chuẩn style, web theo app (2026-12-07)

Sếp yêu cầu: **hai bên giống nhau, kể cả style**. App là chuẩn vì đang chạy thật
trên iPhone. Đã viết `docs/UI-STYLE.md` để agent web dựng lại y hệt.

Phát hiện khi đối chiếu: app lọc `active=1` nên **thiếu 304 menu** so với web
(web hiện cả 665 node, menu tắt có chấm đỏ). Đã bỏ lọc — giờ cả hai bên hiện đủ.

**Quy tắc ghi vào docs:** mọi giá trị ghi theo số thật trong code RN (14 = 14px),
kèm cột Tailwind tương đương. Không quy đổi rem, không ước lượng.

### 5.0a6. Logo Diepxuan — nguồn và bẫy (2026-12-07)

Logo thật nằm ở `diepxuan/laravel-catalog/resources/views/components/images/`:

| File | viewBox | Dùng |
|---|---|---|
| `logo.blade.php` | 1920×1989 (gần vuông) | icon app, favicon, splash |
| `brand.blade.php` | 1867×268 (chữ Diepxuan) | wordmark |

Màu brand **`#A83C12`** — không phải `blue-600` của Portal UI.

**Bẫy đã gặp:** em tạo `splash-icon.png` có nền trắng **đục** → splash thành
hình vuông trắng trên nền trắng, logo vô hình. Splash phải **trong suốt**;
icon app mới cần nền đục.

`public/favicon.ico` của Portal là **file rỗng 0 byte** — cần agent web sinh lại.

**`ios.icon` (Icon Composer `.icon`) — KHÔNG dùng.** Định dạng `.icon` chỉ
Xcode 26+ đọc được. Với Xcode cũ hơn, prebuild **bỏ qua `icon.png` hoàn toàn**,
sinh `ASSETCATALOG_COMPILER_APPICON_NAME = expo` nhưng không có
`AppIcon.appiconset` → iOS **không đổi icon**, app vẫn hiện icon Expo cũ dù
build thành công. Đã xoá `assets/expo.icon/` + `ios.icon`, dùng `icon` cấp cao
nhất → Expo sinh `AppIcon.appiconset` chuẩn, tương thích mọi Xcode.

Đây là lỗi thật Sếp gặp: "logo trên app vẫn là logo cũ".

### 5.0a7. `expo run:ios` fail ở bước MỞ app, không phải build (2026-12-07)

Log thật của Sếp:

```
› Build Succeeded          ← build OK
✔ Complete 100%            ← cài xong
✖ Complete 100%
CommandError: Cannot launch portalapp on iPhone because the device is locked.
[watch] macOS: build THẤT BẠI   ← BÁO SAI
```

`expo run:ios` làm 3 bước: **build → cài → mở app**. Bước thứ 3 fail vì iPhone
khoá màn hình, nhưng app **đã cài xong**. Watch báo thất bại là sai.

CLI chỉ hỏi "Unlock to continue" khi có TTY (`devicectl.js:387`); watch không có
TTY nên throw ngay.

**Cách sửa:** đọc phần log của lần build hiện tại (mốc `log_mark`), nếu có
`Build Succeeded` mà exit code khác 0 → build + cài đã xong, chỉ không tự mở
app. Báo "THÀNH CÔNG, chỉ không tự mở app (<lý do>)" và trả 0.

Nhận diện 2 lý do hay gặp: `device is locked`, `not been trusted`.

**Nối tiếp:** sau khi build + cài xong mà chưa mở được app, `wait_unlock_and_launch`
hiện thông báo "MỞ KHOÁ MÀN HÌNH IPHONE" rồi poll `xcrun devicectl device process
launch --terminate-existing --device <UDID> <bundle>` mỗi 3s, tối đa 5 phút.
Sếp mở khoá là app tự mở — KHÔNG phải build lại.

Bundle ID đọc từ `app.json` qua `app_bundle_id()`, không hardcode.

### 5.0a8. Drawer: hai bẫy khi dựng (2026-12-08)

**Bẫy 1: `Drawer` KHÔNG export từ `expo-router`.** Import đúng là
`from 'expo-router/drawer'`. Import sai → TypeScript báo
`Module '"expo-router"' has no exported member 'Drawer'`.

**Bẫy 2: phải bọc `GestureHandlerRootView`.** Thiếu nó drawer vẫn hiển thị,
nút "Menu" vẫn mở được, nhưng **vuốt KHÔNG ăn trên native** — web không cần
nên test trên web không phát hiện được.

`drawerType: 'front'` (đè lên màn hình, không đẩy nội dung), `swipeEdgeWidth: 40`.

### 5.0a9. Prettier làm hỏng convention nháy (2026-12-08)

Repo dùng **nháy đơn** cho code, **nháy kép** cho JSX attribute. Không có
`.prettierrc` nên `npx prettier` mặc định đổi TẤT CẢ sang nháy kép → diff loạn
cả file, và tệ hơn: JSX attribute thành `name='index'` (sai cú pháp JSX thông
thường). Đừng chạy prettier trần; nếu chạy phải có config trước.

### 5.0a10. Drawer ở root làm mất back — phải Stack bọc ngoài (2026-12-09)

Sếp báo: vào "Chọn đơn vị" **không back lại được**.

Nguyên nhân: PR #22 em đặt `Drawer` làm **root navigator**, thay cho `Stack`.
Drawer không giữ stack history → `router.back()` không có chỗ quay về, và
không có nút back nào hiển thị.

**Kiến trúc đúng:**

```
app/_layout.tsx          -> Stack (gestureEnabled: true, vuốt trái = back)
app/(drawer)/_layout.tsx -> Drawer (swipeEdgeWidth: 20, vuốt trái = mở menu)
app/(drawer)/index.tsx   -> màn chính
app/(drawer)/menu.tsx    -> menu toàn màn hình
app/company.tsx          -> màn con (có stack history)
app/year.tsx             -> màn con
```

`(drawer)` là **group** — không xuất hiện trong URL. `/`, `/menu`, `/company`
vẫn như cũ, đã verify bằng render thật.

Hai lớp cùng dùng cử chỉ mép trái → Drawer để `swipeEdgeWidth: 20` nhường ưu
tiên cho Stack. Ngoài ra **mọi màn con phải có nút back hiển thị**
(`components/BackButton.tsx`) vì không phải ai cũng biết vuốt.

### 5.0a11. StatusBar 'auto' làm mất giờ/pin trên nền trắng (2026-12-10)

Sếp báo: *"nền trắng và thông tin noti cũng trắng, biểu tượng thời gian sim
sóng mạng pin đều không thấy được"*.

Nguyên nhân: `StatusBar style="auto"` + `app.json userInterfaceStyle: automatic`.
`auto` chọn màu chữ status bar **theo chế độ máy** (`types.d.ts:5-8`): máy dark
mode → chữ SÁNG. App lại dùng nền sáng cố định → trắng trên trắng.

**Sửa hai lớp:**
1. `<StatusBar style="dark" />` — cố định, không phụ thuộc máy
2. `app.json`: `userInterfaceStyle: light` (+ `ios`, `android`) vì app KHÔNG có
   token dark mode. Trước đó để `automatic` là khai sai thực tế.

Verify: `expo prebuild` → Info.plist có `UIUserInterfaceStyle: Light`. Đã xoá
`ios/` sau khi kiểm.

**BỔ SUNG (cùng ngày): fix trên KHÔNG ĐỦ.** Sếp báo "vẫn chưa được". Nguyên
nhân: app dùng **scene-based life cycle** (`SceneDelegate`), nên
`<StatusBar style>` set runtime KHÔNG ghi vào Info.plist.

Phải thêm config plugin:

```json
"plugins": [["expo-status-bar", { "style": "dark" }]]
```

Kết quả prebuild — bằng chứng khác biệt rõ:

| Cấu hình | `UIStatusBarStyle` trong Info.plist |
|---|---|
| Chỉ `<StatusBar style="dark">` | `UIStatusBarStyleDefault` ← KHÔNG ĂN |
| Thêm plugin `expo-status-bar` | `UIStatusBarStyleDarkContent` ← ĐÚNG |

Android: plugin ghi `android:windowLightStatusBar = true`.

**Bài học:** với scene-based iOS, mọi thứ liên quan status bar / interface
style phải đi qua config plugin, không tin vào component runtime.

### 5.0a12. NGUYÊN NHÂN CUỐI CÙNG: react-native-screens ghi đè status bar

Sau 2 lần sửa (Info.plist + config plugin) Sếp vẫn báo "vẫn chưa được".
Em đọc source `react-native-screens` mới ra thủ phạm thật:

| File | Dòng | Nội dung |
|---|---|---|
| `RNSScreen.mm` | 1969 | `preferredStatusBarStyle` trả `statusBarStyleForRNSStatusBarStyle(self.screenView.statusBarStyle)` |
| `RNSScreenWindowTraits.mm` | 44-47 | `RNSStatusBarStyleAuto` đọc `UITraitCollection.currentTraitCollection` — **trait của MÁY**, không phải Info.plist |
| `RNSEnums.h` | 50 | `RNSStatusBarStyleAuto` là giá trị MẶC ĐỊNH |

Màn hình của `react-native-screens` nằm **TRÊN** root view controller, nên
`preferredStatusBarStyle` của nó **THẮNG** mọi cấu hình khác (cả Info.plist và
`<StatusBar>`).

**Cách sửa ĐÚNG — đặt trong `screenOptions` của Stack:**

```tsx
<Stack screenOptions={{ statusBarStyle: 'dark' }}>
```

Chuỗi truyền (đã kiểm từng mắt xích):
`screenOptions` → `NativeStackView.native.js:280` → `ScreenStackItem` →
`Screen` (spread props) → `RNSScreen.mm:1315` → native.

**Bài học lớn:** khi một prop không ăn, phải đọc source thư viện native để biết
AI đang ghi đè AI — không đoán theo tài liệu. Em mất 3 lần sửa vì đoán.

### 5.0a13. 2FA: token cũ không chết, app cũ phải cập nhật (2026-12-10)

Sếp bật 2FA nhưng app KHÔNG bị logout. Nguyên nhân: 2FA chỉ chặn lúc CẤP TOKEN
(`AuthController::token()`), không kiểm tra lại ở `auth:sanctum`. Token cấp
trước đó vẫn sống tới 30 ngày.

**Hệ quả:** đăng xuất rồi vào lại → `POST /auth/token` trả `two_factor_required`
(không có token) → app cũ lưu `undefined` → hỏng.

**Đã làm màn 2FA:**
- `src/api/types.ts`: `TwoFactorChallengeResponse`, `SignInResponse` (union có
  discriminant `two_factor_required`), type guard `isTwoFactorChallenge()`
- `src/api/auth.ts`: `verifyTwoFactor()`
- `src/hooks/useAuth.tsx`: `signIn` xử lý 2 nhánh, `submitTwoFactor`,
  `cancelTwoFactor`, `loadSession()` dùng chung cho cả 2 luồng
- `src/app/two-factor.tsx`: màn nhập mã, đếm ngược 5 phút, đổi sang recovery code

**Kiểm chứng bằng API THẬT (không chỉ đọc docs):**

| Case | Kết quả thật |
|---|---|
| Mã sai | 422 `"Mã xác thực không đúng. Còn 3 lần thử."` |
| Mã đúng (TOTP sinh từ `two_factor_secret`) | 200 + token + `two_factor_confirmed: true` |
| Challenge không tồn tại | 422 `"Phiên xác thực đã hết hạn..."` |

**Bài học:** `Date.now()` trong thân render bị lint `react-hooks/purity` chặn —
phải đưa vào `useEffect`/callback.

**ĐỪNG chạy `php artisan api:revoke-tokens`** cho tới khi Sếp xác nhận màn 2FA
chạy được trên iPhone — thu hồi trước sẽ khoá Sếp ra ngoài.

### 5.0a14. OTP 6 ô: 1 input ẩn, KHÔNG phải 6 input (2026-12-10)

Sếp yêu cầu 6 ô vuông liên tục, căn giữa, và hỏi vì sao iOS không autofill mã.

**Kiến trúc đúng:** 1 `TextInput` trong suốt (`opacity: 0`, `fontSize: 1`,
`caretHidden`) phủ lên 6 ô chỉ-để-hiển-thị (`components/OtpInput.tsx`).

Vì sao không 6 `TextInput`: autofill gõ **cả 6 số một lần vào một field**; tách
6 field thì chỉ ô đầu được điền. `oneTimeCode` cũng chỉ đúng trên 1 field.

**Bẫy đã sửa:** `onComplete` chạy cùng tick với `onChangeText` → state `code`
chưa cập nhật → đọc state ra chuỗi cũ thiếu số. Phải **truyền mã trực tiếp**
vào `handleSubmit(codeOverride)`, không đọc state.

**Bẫy thứ hai — căn giữa:** `Pressable` không có `width` sẽ co theo nội dung,
cụm ô không có tham chiếu để căn giữa → tràn phải. Phải thêm `width: '100%'`.

**Bẫy thứ ba — tràn trên iPhone SE:** 6 ô × 48 + 5 gap × 8 = 328px, SE rộng
375px trừ padding 24×2 còn 327px → **tràn 1px**. Giảm ô xuống **46px**
(6×46 + 5×8 = 316px) là vừa mọi máy.

**Bẫy đo lường:** headless Chromium trong môi trường này **khoá viewport
500px** bất kể `--window-size` (`innerWidth` luôn = 500). Ảnh chỉ bị cắt, không
phải app lệch. Muốn đo đúng phải đọc pixel và tính tâm, hoặc kiểm `innerWidth`
trước khi kết luận.

### 5.0a15. iOS autofill TOTP — giới hạn Apple, không phải lỗi app

| Nguồn | Autofill được? |
|---|---|
| SMS có mã OTP | ✅ qua `textContentType="oneTimeCode"` |
| Passwords lưu mã 2FA cho domain | ❌ cần `associatedDomains` + AASA + Apple Dev |
| App authenticator (Google Auth, Authy) | ❌ **Apple không mở API** — mọi app đều vậy |

Hiện `app.json` KHÔNG có `ios.associatedDomains`, Portal KHÔNG host
`.well-known/apple-app-site-association` → Passwords không gợi ý.

**Đừng hứa với Sếp là "sửa được"** cho app authenticator — đó là giới hạn nền
tảng, không phải bug.

### 5.0a16. API Portal đã mở đủ 13 endpoint (2026-12-11)

Kiểm tra bằng gọi thật, không đọc docs suông. Xem `docs/API-STATUS.md`.

| Hạng mục | Số |
|---|---|
| Route API | 60 |
| Endpoint nghiệp vụ | 13 — **tất cả HTTP 200** |
| Màn đã có trong app | 5 |
| Màn có thể làm ngay | 7 |

**`X-Company-Id` ĐÃ HOẠT ĐỘNG** — đây là điều em từng ghi sai trong MEMORY
(§6.1 cũ). Test thật:

```
001 -> 19 dòng | 002 -> 2 dòng | 999 -> HTTP 403 company_forbidden
```

`ResolveApiContext` đọc + validate + trả 403. `SModel::CTY` hardcode đã bỏ
(commit `ecbb83d5a`). **Đừng báo Sếp "Portal chưa đọc header" nữa.**

**Danh mục có dữ liệu thật:** kho 19 · vật tư 3662 · khách hàng 665 ·
tài khoản 154 · phân loại KH 20 · định mức NVL 7 · chi phí 3 · KH trả trước 27.
Rỗng: `ca/dict/cadmku` (0), `so/dict/ardmnhkh` (0) — chưa phát sinh dữ liệu.

### 5.0a17. SQLite offline — và bẫy wasm trên web (2026-12-12)

Sếp chọn SQLite (không phải file JSON) để offline nhiều danh mục. Số liệu quyết
định: `in/dict/indmvt` = **2.07 MB, 3.662 dòng**; `JSON.parse` ~220ms trên
iPhone, gõ 1 ký tự tìm kiếm ~250ms → giật. SQLite có index: ~5ms.

**BẪY LỚN: `expo-sqlite` KHÔNG build được trên web (Expo SDK 58).**

```
Unable to resolve module ./wa-sqlite/wa-sqlite.wasm
  node_modules/expo-sqlite/web/worker.ts:23
```

**Import động KHÔNG cứu được** — Metro vẫn phân tích tĩnh, gom module vào
bundle web. Đã thử cả `await import('./db')` và vẫn lỗi.

**Cách đúng: file platform-specific** — `db.web.ts`, `menuRepo.web.ts` để
Metro chọn khi build web, bundle web không bao giờ thấy `expo-sqlite`.

Kiến trúc: `db.ts` · `menuRepo.ts` · `menuStore.ts` (trừu tượng) · `menuSync.ts`.
Mobile dùng SQLite, web dùng localStorage, cùng một interface.

Đã kiểm chứng end-to-end trên web: sync API thật → 665 node → lưu localStorage
→ đọc lại đúng.

**BẪY THỨ HAI: KHÔNG thêm `"expo-sqlite"` vào `plugins` của app.json.**

`npx expo install expo-sqlite` tự thêm plugin vào `app.json`. Nhưng plugin đó
CHỈ dùng để bật tuỳ chọn nâng cao (FTS, SQLCipher, vector extension) — không
bật gì thì không cần.

Nếu để plugin mà máy chưa `npm install` sau khi pull:

```
PluginError: Failed to resolve plugin for module "expo-sqlite"
  relative to "/Users/ductn/Developer/portalapp".
  Do you have node modules installed?
```

Build macOS thất bại ngay, không tới bước compile.

**Kiểm chứng:** sau khi bỏ plugin, `expo prebuild -p ios` chạy sạch, và
`npx expo-modules-autolinking search` vẫn tìm thấy `expo-sqlite` → module vẫn
được autolink bình thường, không cần plugin.

### 5.0a18. Safe area: drawer và /menu bị tai thỏ che (2026-12-12)

Sếp báo: trong ngăn kéo, chữ "Menu" và nút "Đóng" bị tai thỏ chặn.

**Hai lỗi cùng lúc:**
1. `DrawerPanel` dùng `<View>` — drawer KHÔNG có `SafeAreaView` tự động vì nó
   là lớp phủ, không phải màn hình → phải cộng `insets.top` thủ công.
2. Route `/menu` cũng dùng `<View style={styles.safe}>` thay `SafeAreaView`.

**Quy tắc:**
| Loại | Dùng |
|---|---|
| Màn hình đầy đủ (route) | `SafeAreaView` |
| Lớp phủ (drawer, sheet) | `useSafeAreaInsets()` + padding |

Lớp phủ phải cộng CẢ `insets.top` và `insets.bottom` (home indicator che item
cuối). Không hardcode 59/47/20 — khác nhau theo máy.

Đã ghi `docs/UI-STYLE.md` §8a + §9 mục 8,9. Checklist rà:
`for f in $(find src/app -name "*.tsx"); do echo "$f: $(grep -c 'SafeAreaView\|useSafeAreaInsets' "$f")"; done`
File trả 0 mà là màn hình → thiếu safe area.

### 5.0a19. Ngữ cảnh chuyển từ dashboard sang drawer (2026-12-12)

Sếp đổi bố cục: mọi thứ về ngữ cảnh dồn vào ngăn kéo, dashboard chỉ còn 1 card.

| Trước | Sau |
|---|---|
| Dashboard: tên/email + Công ty/Năm + Đăng xuất | Dashboard: **chỉ card "Bảng điều khiển"** |
| Drawer: tiêu đề + menu | Drawer: tiêu đề → **ngữ cảnh** → **menu (giữa)** → **Đăng xuất (cuối)** |

**Mẹo bố cục:** chỉ `menuWrap` đặt `flex: 1` → menu tự chiếm khoảng trống giữa,
ngữ cảnh và đăng xuất bám mép. Không cần `justifyContent: 'space-between'`.

Tách `components/WorkContext.tsx` (tên/email + Công ty/Năm) để dùng lại được
nhiều nơi: `<WorkContext />` hoặc `<WorkContext hideIdentity />`.

### 5.0a20. Màn vật tư + bẫy thiếu bản `.web.ts` (2026-12-12)

Làm màn danh mục vật tư (PR 2 của SQLite). Dữ liệu thật: **3.662 dòng**.

**EM ĐÃ HIỂU NGƯỢC `ksd` — Sếp phát hiện.** Em lọc `ksd = 1` và gọi đó là
"đang dùng", thực ra là **BỊ KHOÁ**. Phải là `ksd = 0` mới đang dùng.

Nguồn: Portal `docs/PROJECT_CONVENTIONS.md` §1:

| Giá trị | Nghĩa |
|---|---|
| `ksd = 0` / `false` | **ĐANG SỬ DỤNG** (active) |
| `ksd = 1` / `true` | **BỊ KHOÁ** (disabled) |

Portal ghi rõ: *"Không hiểu `ksd = 1` là active, không hỏi lại."* Form Portal
đặt label checkbox là **"Khóa sử dụng"**.

Số liệu đúng: **3.492 đang sử dụng**, 170 bị khoá.

**Bài học:** đọc `docs/PROJECT_CONVENTIONS.md` của Portal TRƯỚC khi viết điều
kiện lọc. Em đã thấy file này trong danh sách tra cứu nhưng không mở.

**BẪY: tạo `vatTuRepo.ts` mà QUÊN `vatTuRepo.web.ts`.**

Triệu chứng: web hiện "0 vật tư đang dùng", spinner quay mãi. Nguyên nhân:
`openDatabase` ở web ném lỗi (wasm), không có dữ liệu. Phải có bản web dùng
localStorage — CÙNG interface, Metro tự chọn theo nền tảng.

**Quy tắc:** mỗi module storage mới phải có CẶP `.ts` + `.web.ts`.
Đã có: `db`, `menuRepo`, `vatTuRepo`. Thiếu một nửa = web hỏng im lặng.

Thêm `vatTuStore.ts` trừu tượng 2 backend (giống `menuStore`), và
`vatTuSync.ts` cho API → storage.

Kiến trúc cuối:
```
api/vatTu.ts            goi API
api/types.ts            VatTu + 6 nhóm lồng
storage/vatTuRepo.ts    SQLite (mobile) — index ten_vt/ma_nhvt/ma_kho/ksd
storage/vatTuRepo.web.ts localStorage (web)
storage/vatTuStore.ts   trưu tuong 2 backend
storage/vatTuSync.ts    API -> storage
app/vat-tu.tsx          man hinh: FlatList phan trang 50, debounce 300ms
```

### 5.0a21. Route app PHẢI khớp `portal.route` — không đặt phẳng (2026-12-12)

Sếp phê bình đúng: em đặt `src/app/vat-tu.tsx` phẳng, trong khi menu trả
`portal.route = "in.dict.indmvt"` và `portal.url = "/simba/in/dict/indmvt"`.

Menu có **495 màn / 12 module / 4 kind** (so 89, gl 76, po 74, in 48…). Đặt
phẳng 495 file là không maintain được.

**Quy tắc từ nay:** route app KHỚP `portal.route` với dấu `.` → `/`:
```
portal.route = in.dict.indmvt  ->  src/app/in/dict/indmvt.tsx
                                   route /in/dict/indmvt
```

**Kiến trúc generic** (11 danh mục):
- `api/dictConfigs.ts` — 11 config: key (= portal.route), endpoint, codeField,
  nameField, hasKsd, sideField, details[]
- `screens/DictListScreen.tsx` — UI DÙNG CHUNG, không viết 11 màn riêng
- `storage/dictRepo.ts` + `.web.ts` — MỘT bảng `dict_entry` cho mọi danh mục
- 11 file route, mỗi file 5 dòng

Thêm danh mục mới = thêm 1 config + 1 file route 5 dòng. KHÔNG sửa screen.

**Schema `dict_entry`:** `(dict_key, code)` PK, `name`, `ksd`, `detail_json`,
`sort_order`. Một bảng thay vì mỗi danh mục một bảng — vì schema sẽ phình theo
số màn (495).

**`hasKsd: false`** cho danh mục không có trường `ksd` (vd `co.dict.codmbom`)
— nếu lọc `ksd = 0` sẽ ra RỖNG.

Đã verify cả 11: 10 danh mục có dữ liệu, 2 chưa phát sinh (`ardmnhkh`,
`cadmku`). Drawer hiện đủ 11/11 mục, sinh từ config.

### 5.0a22. LỖI NGHIÊM TRỌNG: app tắt ngay khi mở vì expo-sqlite (2026-12-12)

Sếp báo: "app hiện tại mở lên là tắt luôn, không dùng được".

**GỐC:** `expo-sqlite` ném lỗi NGAY KHI NẠP MODULE, không phải khi dùng:

```js
// node_modules/expo-sqlite/build/ExpoSQLite.js
import { requireNativeModule } from 'expo';
export default requireNativeModule('ExpoSQLite');   // throw nếu thiếu
```

`requireNativeModule` ném `Cannot find native module 'ExpoSQLite'` khi bản build
chưa có native module (build cũ, chưa `pod install`, hoặc Expo Go).

Em lại import TĨNH trong `storage/db.ts` → chuỗi nạp lúc khởi động:

```
app/(drawer)/_layout.tsx
  -> components/menu/MenuTree.tsx
    -> storage/menuSync.ts -> storage/menuStore.ts -> storage/db.ts -> THROW
```

Lỗi xảy ra lúc NẠP FILE, trước khi React render → app TẮT NGAY, không log JS.
Web không thấy vì Metro chọn `db.web.ts`.

**SỬA:** `import type` (bị xoá khi biên dịch) + `await import('expo-sqlite')`
trong hàm, có try/catch. Thiếu SQLite → `openDatabase` ném lỗi có kiểm soát,
nơi gọi bắt và dùng API trực tiếp. Thêm `kind: 'none'` cho `DictStore`.

**QUY TẮC:** thư viện native ném lỗi ở module scope (expo-sqlite,
expo-secure-store, expo-notifications…) TUYỆT ĐỐI không import tĩnh trong file
mà màn hình khởi động kéo vào. Dùng `import type` + nạp động.

**Bài học:** em chỉ test trên web, nơi `db.web.ts` được chọn — nên không bao giờ
thấy lỗi. Phải kiểm cả đường mobile, hoặc ít nhất rà mọi `import` native.

### 5.0a23. Quy trình test bắt lỗi "app tắt khi mở" (2026-12-12)

Sau lỗi app tắt ngay khi mở, Sếp yêu cầu xây quy trình. Đã làm:

**`npm run check`** — 4 bước tĩnh, chạy trước mọi PR:
| Bước | Kiểm |
|---|---|
| `check:types` | tsc --noEmit |
| `check:lint` | expo lint |
| `check:native` | `scripts/check-native-imports.js` — cấm import tĩnh thư viện native |
| `check:pairs` | `scripts/check-platform-pairs.js` — module storage phải có cặp .ts + .web.ts |

**Phát hiện thêm nhờ guard:** `expo-secure-store` CŨNG throw ngay khi nạp
(`requireNativeModule('ExpoSecureStore')`), và `src/api/tokenStorage.ts` import
tĩnh — cùng lớp lỗi với expo-sqlite, sẽ gây tắt app. Đã sửa.

**Phân biệt an toàn/nguy hiểm bằng source, không đoán:**
- `requireNativeModule` → throw khi thiếu → NGUY HIỂM
- `requireOptionalNativeModule` → trả null → an toàn (expo-status-bar,
  expo-constants, expo-font)

**Đã chứng minh guard thật sự bắt lỗi:** tái tạo `import * as SQLite from
'expo-sqlite'` → exit 1 đúng chỗ; khôi phục → exit 0. Xoá tạm
`dictRepo.web.ts` → exit 1. Không phải guard chạy không.

Tài liệu: `docs/TESTING.md` (7 mục, có bảng lỗi đã lọt qua + bước nào bắt được
giờ). AGENTS.md §2 + §7 đã gắn quy trình vào luật.

### 5.0a25. GỐC THẬT: iOS 26 + react-native-screens crash (2026-12-13)

App vẫn tắt sau khi sửa expo-sqlite. Sếp gửi log Xcode, GỐC LÀ KHÁC:

```
facebook::react::RNSSafeAreaViewShadowNode::adjustLayoutWithState()
```

**Chuỗi nhân quả (đọc source từng bước):**

1. `Stack` của `expo-router` → `@react-navigation/native-stack`
2. Native-stack render `ScreenStackItem` cho MỌI route
3. `ScreenStackItem.tsx:157`: `shouldUseSafeAreaView = isIOS26OrHigher`
4. `PlatformUtils.ts:3`: `parseInt(Platform.Version, 10) >= 26` → iPhone Sếp iOS 26
5. → bọc mọi screen trong `<RNSSafeAreaView>`
6. `RNSSafeAreaViewShadowNode.cpp:39-42`: `state->getData()` KHÔNG kiểm null
7. → SIGSEGV → app tắt TRƯỚC khi React render, không log JS

**Bug CHƯA vá:** đã tải và đọc source 4.30.1, 4.31.0, 4.32.0-nightly — cả ba
cùng dòng `state->getData()`. Nâng version KHÔNG giải quyết.

**SỬA:** `import { Stack } from 'expo-router/js-stack'` thay `'expo-router'`.
JS stack render `Screens.Screen` (xem `react-navigation/stack/views/Screens.js`),
KHÔNG dùng `ScreenStackItem` → không có `RNSSafeAreaView`.

**Mất:** `statusBarStyle` trong screenOptions (js-stack không hỗ trợ). Bù bằng
`<StatusBar style="dark" />` + `UIViewControllerBasedStatusBarAppearance=true`
trong Info.plist — thêm plugin `plugins/withViewControllerStatusBar.js` vì
`expo-status-bar` KHÔNG set key này (chính là cảnh báo RCTLogError trong log).

**Guard mới:** `scripts/check-ios26-stack.js` — bắt `import { Stack } from
'expo-router'`. Đã chứng minh bắt đúng (tái tạo → exit 1).

**Bằng chứng em tự kiểm được:** build bundle iOS qua Metro, đếm module:
- `expo-sqlite` 0 module (bản sửa trước có tác dụng)
- `_layout` require `expo-router/js-stack: True`, `expo-router: False`
- `MaybeScreenContainer` (JS stack) có mặt 15 lần

**Bài học:** em đổ công sai hướng suốt 2 lần (bảo là expo-sqlite) vì chỉ đọc
JS, không đọc NATIVE source. Stack trace native là bằng chứng duy nhất đáng
tin cho lỗi crash.

### 5.0b. `.bashrc` vô dụng với shell non-interactive

Môi trường này chạy `bash -c` (`$-` = `hBc`, không có `i`), nên `~/.bashrc` KHÔNG được
nạp. Ghi `export EXPO_TOKEN=...` vào `.bashrc` không có tác dụng. Đã kiểm chứng thực
nghiệm: ghi biến vào `.bashrc` rồi gọi shell mới → biến không xuất hiện.
→ Lưu token vào file (`~/.expo/token`) và đọc bằng `$(cat ...)` mỗi lệnh.

### 5.0c. `expo-secure-store` crash trên web

Web export của package là object rỗng:
```js
// node_modules/expo-secure-store/build/ExpoSecureStore.web.js
export default {};
```
Nên `setItemAsync` gọi hàm không tồn tại → crash. Phải rẽ nhánh `Platform.OS === 'web'`
và dùng `localStorage` (xem `src/api/tokenStorage.ts`).

### 5.0d. Tunnel dùng scheme `exps://`, không phải `exp://`

`MetroBundlerDevServer.js:1012` chọn scheme theo protocol: tunnel là HTTPS nên dùng
`exps`. Comment trong source: *"Expo Go maps the `exps` scheme to HTTPS, which `exp`
can't express."* Đưa `exp://` cho user sẽ không kết nối được.

### 5.0e. Expo Go trên iPhone cần cùng account NGƯỜI với CLI

Lỗi thật đã gặp trong log Metro:
```
iOS ERROR You're signed in to Expo CLI as "claw (robot)" and to Expo Go as
          "caothu159" — these accounts need to match to open this project.
```
Expo CLI **không cảnh báo** trong terminal; lỗi chỉ hiện trên máy. Token robot qua được
`expo whoami` nhưng không dùng được cho Expo Go.

### 5.1 Expo web không tự bật

Template `blank-typescript` **không** có `react-dom` / `react-native-web` → `expo export --platform web` fail.
Template `default` (dùng trong repo này) đã có sẵn. Nếu gặp lỗi "trying to use web support", cài:
`npx expo install react-dom react-native-web`.

### 5.2 Ghi file đã tồn tại phải đọc trước

Tool write yêu cầu đọc file trong cùng turn trước khi overwrite.

---

## 6. Backlog

### 6.0 API đã có (kiểm chứng 2026-11-29)

| Endpoint | Trạng thái |
|---|---|
| `POST /api/v1/auth/token` | ✅ |
| `POST /api/v1/auth/revoke` | ✅ |
| `GET /api/v1/me` | ✅ |
| `GET /api/v1/system/menu` | ✅ cây menu (661 menu, 357 active, 261 có portal) |
| `GET /api/v1/system/menu-stats` | ✅ |
| `GET /api/v1/in/dict/indmkho` | ✅ endpoint nghiệp vụ đầu tiên |

**Bug Portal — TRẠNG THÁI CẬP NHẬT 2026-12-11 (đã kiểm chứng lại):**

1. `GET /api/v1/system/menu?flat=1` → **500** `array_filter(): Argument #1 must be of
   type array, Collection given` tại `MenuController.php:58`. **CÒN LỖI.** App không
   dùng `flat` nên chưa ảnh hưởng — nhưng endpoint vẫn hỏng.
2. ~~`KhoQuery::list()` dùng `SModel::CTY = '001'`~~ → **ĐÃ SỬA** (commit
   `ecbb83d5a` "bỏ hoàn toàn fallback SModel::CTY — fail-fast khi thiếu mã công ty").
3. ~~`MeController` đọc `session()` → luôn `001`~~ → **ĐÃ SỬA** (commit `da37e2c14`
   "nhận công ty/năm qua header X-Company-Id + X-Year"). Test thật:
   `001` → 19 dòng, `002` → 2 dòng, `999` → HTTP 403 `company_forbidden`.

### 6.1 Chờ Portal

- **Deploy production**: 3 endpoint auth đã có trong repo (`91b9ee8d9`) nhưng server
  `portal.diepxuan.io.vn` / `portaldev.diepxuan.io.vn` vẫn trả 404. LAN
  `portal.diepxuan.corp` đã có (trả 422/401) → code mới chưa deploy lên 2 domain public.
- ~~**Context công ty/năm**~~ → **ĐÃ XONG**. `ResolveApiContext` đọc
  `X-Company-Id`/`X-Year`, validate quyền, trả 403 khi sai công ty.
- Sanctum: `expiration => null` (`config/sanctum.php:49`) — token vĩnh viễn, nên đặt 30 ngày.
- API danh mục P0 (xem `docs/api/ROADMAP.md`).

### 6.2 Chờ Sếp

- Apple Developer Program ($99/năm) + App Store Connect API Key → mới build iOS thật
- ~~Chốt 2FA cho app~~ → **ĐÃ LÀM** PR #27 + #28 (màn 2FA + 6 ô OTP)
- Có mua Apple Developer Program không (để bật OTA + Passwords autofill)
- Chốt user chưa bind Simba có được vào app không
- Chốt quên mật khẩu: thêm endpoint API hay dùng web Portal
- Chốt danh sách màn hình ưu tiên cho MVP

### 6.3 Trong repo (đã xong)

- ✅ `PortalApp/Core/APIClient.swift` — HTTP client + context header tự động
- ✅ `PortalApp/Core/SessionStore.swift` — auth + 2FA + khôi phục phiên
- ✅ `PortalApp/Core/Keychain.swift` — token lưu Keychain
- ✅ `PortalApp/Core/Database.swift` — SQLite (menu + danh mục), cache-first
- ✅ `PortalApp/Design/Tokens.swift` — design token port từ Portal
- ✅ `PortalApp/Features/` — Login, TwoFactor, Home, Drawer, Menu, Dict
- ✅ `project.yml` — XcodeGen; `dev.sh` — watch/pull/build/cài/log
- ✅ Bundle id `com.diepxuan.portalapp`
- ✅ Chạm menu có màn danh mục → mở màn (2026-12-18)

### 6.4 Còn thiếu trong repo

- Thao tác GHI (thêm/sửa/xoá) danh mục/chứng từ: metadata đã có cờ `writable`
  (13 dict + 2 proc) nhưng UI mới chỉ đọc (list + chi tiết + lọc).
- Một số báo cáo yêu cầu tham số bắt buộc: app hiện lỗi validate từ Portal,
  chưa có form gợi ý giá trị mặc định như web.
- Nhãn cột báo cáo động: API Portal chưa trả `column_labels` từ `sysReportResx`;
  nhãn lấy từ view/Livewire qua metadata sinh sẵn, thiếu thì hiện tên cột thô.

### 6.4c Màn native tổng quát (2026-12-26)

- `scripts/gen_portal_meta.py` đọc `../portal/diepxuan/laravel-catalog` → sinh
  `PortalApp/Core/PortalScreens.generated.swift`: **165 màn** (44 dict, 41 vch, 73 rpt, 7 proc),
  **92 khoá lọc**, 374 khoá field.
- `PortalApp/Features/Portal/PortalScreenView.swift`: renderer chung dict/vch/rpt/proc
  (tìm local cho dict; bảng cột động + bộ lọc + phân trang server + chi tiết + details).
- `PortalApp/Core/APIClient.swift`: thêm `fetchPortalList`, `fetchPortalDetail`, `fetchPortalDetails`.
- `PortalApp/Core/PortalValueFormat.swift`: định dạng giá trị động + quy ước `ksd`.

Đã sửa sau review PR #50:
- **NSNumber vs Bool**: `JSONSerialization` trả số 0/1 là `NSNumber` mà `as? Bool`
  của Swift nhận nhầm → mọi cột số 0/1 hiện "Không"/"Có". Đã xét `NSNumber` +
  `CFBooleanGetTypeID` trước; thêm `rawText()` cho id (không chèn dấu nghìn).
- **Bộ lọc**: generator chỉ lấy tham số `index()` (GET), bỏ tham số của
  `store()`/`update()`. 200 → **92 khoá lọc**; bỏ hẳn `details`. (2027-01-01: 92 → 181 khoá lọc khi nạp API mới.)
- **Dict phân trang**: `po.dict.podmgiamua` (~13.858 dòng) API bắt buộc phân trang
  → app tự bật khi API trả `meta.last_page` (trước kia chỉ thấy 50 dòng đầu).
- **`proc` object đơn**: `in.proc.intransferincdvt`, `gl.proc.gltransferglcdtk`
  trả `data` là object → bọc thành 1 dòng thay vì bảng rỗng.
- **Đổi context**: màn tải lại theo `contextKey` (token|công ty|năm).
- **Generator tái lập**: `sorted(glob)` + tie-break theo chữ cái trong `best()`.
- **Tìm kiếm**: `search` nằm ở `.task(id: search)` cho màn tìm server (debounce
  400ms), dict không phân trang thì tìm local; bỏ `search` khỏi sheet bộ lọc.

### 6.4d Nạp lại API Portal (2027-01-01)

Portal lên tới 278 controller nghiệp vụ (`Http/Api/V1/*/*/*Controller.php`).
Chạy `python3 scripts/gen_portal_meta.py` nạp lại **165 → 278 màn**
(50 dict, 65 vch, 154 rpt, 9 proc), **181 khoá lọc** (+89), **440 khoá field** (+66; trong đó 360 field nằm trên dòng SCREEN, phần còn lại là nhãn field toàn cục).
Không mất màn nào; 113 màn mới (gl 42, so 18, in 15, fa 14, po 13, co 7, ca 4);
47 màn cũ đổi metadata (chủ yếu thêm `writable` + `fields`).

Sửa generator kèm theo:
- **idField cho màn chỉ có `details()`**: `ca.vch.cavchca1/2/4` không có `show()`,
  code cũ lấy field đầu Resource (`stt_rec0`) — SAI; route là
  `/{stt_rec}/details`. Đã lấy id từ tham số `details()` → đúng `stt_rec`.
- Kiểm lại: `hasShow`/`hasDetails` không màn nào thiếu `idField`; không trùng
  route/endpoint; metadata chạy 2 lần cho ra file giống hệt.

Trạng thái hiện tại (2027-01-01): 70 màn `writable` (46 dict, 21 vch, 2 proc,
1 rpt), 86 màn `hasShow`, 23 màn `hasDetails`, 23 màn không có bộ lọc.

### 6.4b Bundle ID — ĐÃ CHỐT

| Hạng mục | Giá trị |
|---|---|
| iOS | `com.diepxuan.portalapp` |

**Không đổi được sau khi phát hành App Store.** Sếp đã có lúc tự đổi thành
`com.caothu159.portal-app` (commit `5bc80e1 xcode`) nhưng merge giữ bản
`com.diepxuan.portalapp`. Sếp chốt giữ giá trị này (2026-12-06).

### 6.5 Màn hình đã có

| Màn hình | File | Nguồn hành vi |
|---|---|---|
| Đăng nhập | `PortalApp/Features/Login/LoginView.swift` | `resources/views/auth/login.blade.php` |
| 2FA | `PortalApp/Features/TwoFactor/TwoFactorView.swift` | `POST /auth/two-factor` |
| Dashboard | `PortalApp/Features/Home/HomeView.swift` | dashboard khung |
| Chọn công ty | `PortalApp/Features/Drawer/DrawerView.swift` (`CompanyView`) | `Livewire/System/CompanySelector.php` + view |
| Chọn năm | `PortalApp/Features/Drawer/DrawerView.swift` (`YearView`) | `Livewire/Si/Vch/YearSelector.php` + `InputYearWorked` |
| Cây menu | `PortalApp/Features/Menu/MenuTreeView.swift` | `GET /api/v1/system/menu` (hiện cả node tắt). Chạm tên → mở màn danh mục nếu có, không thì modal |
| 11 danh mục | `PortalApp/Features/Dict/DictListView.swift` + `DictConfigs.swift` | `GET /{module}/dict/{slug}` |
| 278 màn Portal API V1 | `PortalApp/Features/Portal/PortalScreenView.swift` + `Core/PortalScreens.generated.swift` | controller/resource/query/view Portal qua `scripts/gen_portal_meta.py` |

Nhãn tiếng Việt chép nguyên từ view gốc. Quy tắc năm: `InputYearWorked::FIRST_YEAR = 2016`,
`availableYears()` = 2016 → năm hiện tại + 1.

---

## Phụ lục: nguồn tài liệu tham chiếu

- Portal repo: `/data/portal/`
- Simba docs: `/data/portal/simba-docs/`
