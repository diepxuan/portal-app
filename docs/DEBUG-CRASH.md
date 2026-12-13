# Hướng dẫn test và lấy log từ xa

Máy dev của Bột là Linux, **không có Xcode** — không xây, không chạy, không xem
log iPhone được. Mọi thứ dưới đây Sếp làm trên Mac, Bột đọc kết quả.

---

## 1. Test một bản sửa mới (3 lệnh)

```bash
cd ~/Developer/portalapp
git pull && rm -rf ios && npm install
./dev.sh start
```

`rm -rf ios` **bắt buộc** khi PR có đổi dependency native (thêm/bớt thư viện có
native code) — để prebuild lại và `pod install` cài đúng pod.

### Sau khi build xong, kiểm 5 bước

| # | Làm gì | Đạt khi |
|---|---|---|
| 1 | Mở app từ màn hình chính | App **mở được**, không tắt |
| 2 | Đăng nhập | Vào được dashboard |
| 3 | Vuốt từ mép trái sang phải | Ngăn kéo mở |
| 4 | Chạm "Danh mục kho" | 16 kho hiện ra |
| 5 | Tắt wifi/máy bay, mở lại app | Vẫn hiện dữ liệu (cache SQLite) |

Bước nào fail, ghi lại số bước rồi làm mục 2.

---

## 2. App tắt ngay khi mở — lấy log

**Metro console KHÔNG có log này.** App tắt trước khi React render, lỗi nằm ở
tầng native.

### Cách A — script (nhanh nhất)

```bash
cd ~/Developer/portalapp
./scripts/collect-ios-log.sh
```

Script tự: kiểm môi trường → tìm iPhone đang cắm → mở app → **bắt log 20 giây**
→ lưu `.dev-logs/crash-<thời-gian>.log` → in 60 dòng cuối + dòng nghi lỗi.

Xong thì gửi Bột file đó:

```bash
open .dev-logs/          # mở thư mục, kéo file vào chat
```

Máy có nhiều iPhone: `./scripts/collect-ios-log.sh <UDID>`
Xem UDID: `xcrun devicectl list devices`

### Cách B — Xcode (khi script không ra log)

Đây là cách chắc chắn nhất vì Xcode giữ log cả lúc app chết.

**B1. Mở project**

```bash
cd ~/Developer/portalapp
open ios/*.xcworkspace
```

**B2. Chọn scheme và máy**

| Bước | Ở đâu |
|---|---|
| Chọn scheme `portalapp` | thanh trên cùng, cạnh nút Play |
| Chọn iPhone của Sếp | dropdown cạnh scheme (không chọn simulator) |

**B3. Bật Console**

`View` → `Debug Area` → `Show Debug Area` (hoặc `⌘⇧Y`).
Nếu chưa thấy log, đổi dropdown dưới cùng sang **All Output**.

**B4. Chạy**

Bấm `▶` (hoặc `⌘R`). Đợi build + cài + mở app.

**B5. Sao chép log**

App tắt → trong Debug Area sẽ có chữ đỏ. Bôi đen toàn bộ → `⌘C` → dán vào chat.

Nếu không thấy gì, bấm `⌘⇧2` (Devices) → chọn iPhone → **View Device Logs** →
tìm dòng `portalapp` gần nhất → chuột phải → **Export**.

### Cách C — Console.app (khi app đã cài, chỉ muốn xem log)

```bash
open -a Console
```

Chọn iPhone ở sidebar trái → bấm **Start** → mở app trên iPhone → lọc ô tìm
kiếm bằng `portalapp`.

---

## 3. Bột cần gì trong log

Tìm và gửi nguyên dòng:

```
Cannot find native module '...'
No such module '...'
Undefined symbol: ...
Fatal error: ...
RCTFatal
NSException
SIGABRT
JavaScriptCore: ...
invariant violation
```

Kèm **10 dòng ngay trước** dòng lỗi — stack trace nằm ở đó.

---

## 4. Test cache offline (sau khi app đã mở được)

| Bước | Kỳ vọng |
|---|---|---|
| 1. Mở "Danh mục kho" lần đầu | Chờ ~1s (gọi API) |
| 2. Vuốt đóng app hoàn toàn (đừng chỉ bấm Home) | |
| 3. Mở lại, vào "Danh mục kho" | Hiện **ngay**, không chờ |
| 4. Bật máy bay, mở lại app, vào danh mục | Vẫn hiện |
| 5. Tắt máy bay | Badge "lưu sẵn N phút trước" mất sau lần sync |

Bước 3 mà vẫn chờ → SQLite chưa ghi. Bước 4 mà trắng → SQLite không đọc được.

---

## 5. Gửi Bột những gì

| Tình huống | Gửi |
|---|---|
| App tắt ngay khi mở | file `.dev-logs/crash-*.log` hoặc log Xcode |
| App mở nhưng màn trắng | ảnh chụp màn hình + log Metro (terminal `./dev.sh start`) |
| Dữ liệu sai | ảnh chụp + tên màn hình |
| Build fail | 30 dòng cuối `.dev-logs/watch.log` |

---

## 6. Vì sao Bột không tự test được

| Thiếu | Hệ quả |
|---|---|
| macOS + Xcode | Không build iOS |
| iPhone cắm vào máy Bột | Không cài, không mở app |
| Quyền truy cập máy Sếp | Không xem log thiết bị |

Bột **chỉ** chạy được: `tsc`, `lint`, `npm run check`, `expo start --web`.

Đó là lý do `docs/TESTING.md` ghi rõ: **`npm run check` là điều kiện tối thiểu,
không phải điều kiện đủ**. Lỗi native chỉ lộ khi chạy thật trên máy thật.
