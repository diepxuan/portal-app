# API-STATUS.md — Endpoint đã có và màn hình có thể làm

> Kiểm tra **2026-12-11** bằng cách gọi API thật trên `portal.diepxuan.corp`,
> không đọc tài liệu suông. Mọi con số dưới đây là dữ liệu thật trả về.
>
> Nguồn đối chiếu: `php artisan route:list --path=api/v1` (60 route) +
> `curl` từng endpoint với token thật.

---

## 0. Tóm tắt

| Hạng mục | Số lượng |
|---|---:|
| Route API đã đăng ký | **60** |
| Endpoint nghiệp vụ (trừ CRUD con) | **13** |
| Endpoint hoạt động (HTTP 200) | **13/13** |
| Màn hình **đã có** trong app | **5** |
| Màn hình **có thể làm ngay** | **7** |
| Màn hình chờ Portal | **404** route shell chưa có component |

**Tin tốt:** Portal đã mở đủ 13 endpoint, tất cả trả 200. Không còn endpoint nào
"chờ mở". Từ giờ màn mới là việc của app.

---

## 1. Endpoint đã có — trạng thái thật

### 1.1. Xác thực

| Method | Endpoint | Trạng thái | Ghi chú |
|---|---|---|---|
| POST | `/api/v1/auth/token` | ✅ 422/200 | `throttle:5,1`; trả `two_factor_required` khi bật 2FA |
| POST | `/api/v1/auth/two-factor` | ✅ 200 | Bước 2 khi 2FA |
| POST | `/api/v1/auth/revoke` | ✅ | Thu hồi token |
| GET | `/api/v1/me` | ✅ 200 | `data.user`, `data.company`, `data.companies`, `data.year` |

### 1.2. Hệ thống

| Method | Endpoint | Trạng thái | Số dòng thật |
|---|---|---|---|
| GET | `/api/v1/system/menu` | ✅ 200 | 665 node (9 gốc → 44 → 308) |
| GET | `/api/v1/system/menu-stats` | ✅ 200 | `{total:661, active:357, disabled:304, mapped:495}` |
| GET | `/api/v1/system/menu/{menuid}` | ✅ 200 | 1 node |

### 1.3. Danh mục — dữ liệu thật

| Endpoint | Số dòng | Field chính | Màn hình |
|---|---:|---|---|
| `GET /in/dict/indmkho` | **19** | `ma_kho, ten_kho, dia_chi, dien_thoai, ksd` | Danh mục kho |
| `GET /in/dict/indmvt` | **3662** | `ma_vt, ten_vt, loai, part_no, dvt, quy_doi, ton_kho, tai_khoan, thue` | Danh mục vật tư |
| `GET /so/dict/ardmkh` | **665** | `ma_kh, ten_kh, dia_chi, tel, fax, email, ma_so_thue, nguoi_gd, ma_ngh` | Danh mục khách hàng |
| `GET /so/dict/ardmplkh` | **20** | `ma_plkh, ten_plkh, loai, key, ksd` | Phân loại khách hàng |
| `GET /po/dict/podmcp` | **3** | `ma_cp, ten_cp, tt_pb, ksd` | Danh mục chi phí (mua) |
| `GET /gl/dict/gldmtk` | **154** | `tk, ten_tk, ma_nt, tk_me, bac_tk, chi_tiet, ksd` | Hệ thống tài khoản |
| `GET /co/dict/codmbom` | **7** | `ma_spct, ten_spct, ngay1, ngay2, don_gia_luong` | Định mức nguyên vật liệu |
| `GET /ca/dict/ardmkh` | **27** | như `so/dict/ardmkh` nhưng module CA | KH **trả trước/sau** |
| `GET /po/dict/ardmkh` | (kế thừa `so`) | module `AP` | KH **nhà cung cấp** |
| `GET /ca/dict/cadmku` | **0** | `ma_ku, ten_ku` | Rỗng — công ty hiện tại chưa có dữ liệu |
| `GET /so/dict/ardmnhkh` | **0** | `ma_nhkh, ten_nhkh` | Rỗng — chưa phát sinh |

**Ghi chú `po/dict/ardmkh` và `ca/dict/ardmkh`:** hai controller **kế thừa**
`So\Dict\ArdmkhController`, chỉ đổi `module()` trả `'AP'` / `'CA'`. Nên cùng
shape dữ liệu, khác nguồn (khách hàng theo module).

### 1.4. CRUD đầy đủ

13 endpoint trên đều có `index` + `show`. Các màn sau có **thêm** `store`,
`update`, `destroy` (Portal đã sẵn sàng cho app ghi dữ liệu):

| Endpoint | POST | PUT/PATCH | DELETE |
|---|:-:|:-:|:-:|
| `in/dict/indmvt` | ✅ | ✅ | ✅ |
| `so/dict/ardmkh` | ✅ | ✅ | ✅ |
| `so/dict/ardmplkh` | ✅ | ✅ | ✅ |
| `po/dict/podmcp` | ✅ | ✅ | ✅ |
| `gl/dict/gldmtk` | ✅ | ✅ | ✅ |
| `co/dict/codmbom` | ✅ | ✅ | ✅ |
| `ca/dict/cadmku` | ✅ | ✅ | ✅ |
| `po/dict/ardmkh` | ✅ | ✅ | ✅ |
| `ca/dict/ardmkh` | ✅ | ✅ | ✅ |

**Chỉ đọc (không có ghi):** `in/dict/indmkho`, `so/dict/ardmnhkh`.

---

## 2. Màn hình ĐÃ CÓ trong app — 5

| Route | Màn hình | Nguồn |
|---|---|---|
| `/login` | Đăng nhập | `POST /auth/token` |
| `/two-factor` | Xác thực 2FA | `POST /auth/two-factor` |
| `/` | Trang chủ + ngữ cảnh | `GET /me` |
| `/company` | Chọn đơn vị | `GET /me` → `companies` |
| `/year` | Chọn năm | `GET /me` → `year` |
| drawer | Menu SimbaERP | `GET /system/menu` |

---

## 3. Màn hình CÓ THỂ LÀM NGAY — 7

Tất cả endpoint đã 200, có dữ liệu thật. Không cần chờ Portal.

### 3.1. Nhóm danh mục (chỉ đọc là đủ dùng)

| # | Màn hình | Endpoint | Dòng | Độ khó | Ghi chú |
|---|---|---|---:|---|---|
| 1 | **Danh mục kho** | `in/dict/indmkho` | 19 | Dễ | ít dữ liệu, có `show` chi tiết |
| 2 | **Danh mục vật tư** | `in/dict/indmvt` | **3662** | Trung bình | cần search + phân trang, 3.6k dòng không đổ hết |
| 3 | **Danh mục khách hàng** | `so/dict/ardmkh` | **665** | Trung bình | cần search; có CRUD đầy đủ |
| 4 | **Hệ thống tài khoản** | `gl/dict/gldmtk` | 154 | Trung bình | cây tài khoản theo `tk_me`, `bac_tk` |
| 5 | **Phân loại khách hàng** | `so/dict/ardmplkh` | 20 | Dễ | |
| 6 | **Định mức NVL** | `co/dict/codmbom` | 7 | Dễ | master–detail (`ma_spct`) |
| 7 | **Danh mục chi phí** | `po/dict/podmcp` | 3 | Dễ | |

### 3.2. Ưu tiên đề xuất

| Thứ tự | Màn hình | Lý do |
|---|---|---|
| 1 | **Danh mục kho** | 19 dòng, đơn giản, kiểm chứng được toàn bộ luồng list→detail |
| 2 | **Hệ thống tài khoản** | 154 dòng, cấu trúc cây — tận dụng `MenuTree` đã có |
| 3 | **Danh mục khách hàng** | 665 dòng, cần search + CRUD — làm mẫu cho các màn lớn |
| 4 | **Danh mục vật tư** | 3662 dòng, bài toán phân trang thật |

---

## 4. Màn hình CHỜ Portal — 404 route shell

Portal có 89 component thật / 493 route. App hiện có API cho **11 danh mục**,
chưa có cho báo cáo/chứng từ.

| Module | Shell chưa có API | Ghi chú |
|---|---:|---|
| GL — Tổng hợp | 41 | 34 báo cáo |
| SO — Bán hàng | 76 | 9 báo cáo, 1 chứng từ |
| PO — Mua hàng | 66 | 5 báo cáo, 1 chứng từ |
| HR — Nhân sự | 38 | chưa có API nào |
| IN — Tồn kho | 37 | 8 báo cáo |
| CO — Giá thành | 37 | 3 báo cáo |
| FA — Tài sản | 34 | 7 báo cáo |
| SI — Hệ thống | 25 | 2 chứng từ |
| CA — Tiền mặt/NH | 18 | 4 báo cáo, 4 chứng từ |
| SA — Bán hàng khác | 18 | |

**Chưa làm được** cho tới khi Portal thêm controller. Báo cáo cần SP tổng hợp,
không thể tự dựng ở app.

---

## 5. Ngữ cảnh công ty/năm — ĐÃ HOẠT ĐỘNG

Em test thật để xác nhận, không suy luận:

```
X-Company-Id: 001  ->  19 dòng
X-Company-Id: 002  ->   2 dòng     ← DỮ LIỆU KHÁC NHAU
X-Company-Id: 999  ->  HTTP 403 {"error":"company_forbidden"}
không gửi header   ->  HTTP 200 (rơi về mặc định)
```

**Kết luận:** middleware `ResolveApiContext` đã đọc `X-Company-Id` + `X-Year`,
validate quyền, và trả lỗi đúng. Portal đã sửa xong phần này.

| Cơ chế | Trạng thái |
|---|---|
| `ResolveApiContext` đọc header | ✅ |
| Validate công ty user được quyền | ✅ trả 403 |
| Trả lại context trong response | ✅ (`meta` hoặc header) |
| `SModel::CTY` hardcode `'001'` | ✅ đã bỏ (commit `ecbb83d5a`) |

## 5b. Giới hạn còn lại

| Vấn đề | Ảnh hưởng | Bên sửa |
|---|---|---|
| `?flat=1` trả **500** (`array_filter(Collection)`) | App không dùng, chỉ dùng cây | Portal |
| Rate limit 60 req/phút | Màn 3.6k dòng phải phân trang | App |
| Màn hình báo cáo chưa có API | 404 route shell | Portal |

## 5c. Màn native tổng quát — 2026-12-26 (cập nhật 2027-01-01: 278 màn)

Đọc mã nguồn Portal API V1 (`src/Http/Api/V1/**/*Controller.php`) thấy **278 màn**
có controller (50 `Dict`, 65 `Vch`, 154 `Rpt`, 9 `Proc`). App đã dựng renderer
native tổng quát `PortalScreenView` + metadata tự sinh
`PortalApp/Core/PortalScreens.generated.swift` (chạy `python3 scripts/gen_portal_meta.py`).

| Nhóm | Số màn | Cách hiển thị |
|---|---:|---|
| `dict` danh mục | 50 | 11 danh mục cũ dùng `DictListView` + SQLite; còn lại qua `PortalScreenView` (tải toàn bộ, tìm local, sheet đủ field) |
| `vch` chứng từ | 65 | bảng cột động `{data, columns, meta}`, phân trang server; 34 màn có `show`, 22 có `details` |
| `rpt` báo cáo | 154 | bảng cột động + bộ lọc động theo tham số Query, phân trang server; 1 màn có `show` |
| `proc` xử lý | 9 | bảng cột động, phân trang server; 1 màn có `show` |

Tổng: 278 màn, 181 khoá lọc, 440 khoá field (360 field trên dòng SCREEN + nhãn toàn cục). 70 màn có cờ `writable`.

Lưu ý:
- Nhãn cột báo cáo lấy từ view/Livewire Portal qua metadata sinh sẵn; cột nào
  Portal không có nhãn tiếng Việt thì hiện tên cột SQL thô (`sysReportResx` chỉ
  có phía server Portal, API chưa trả `column_labels`).
- Không sửa Portal: các controller alias/kế thừa vẫn tự dùng route module của nó.
- Màn nào API yêu cầu tham số bắt buộc (vd `so/rpt/arrptbccn01sl` cần `ngay1, ngay2, tk, ma_kh`)
  thì app hiện thông báo validate tiếng Việt từ Portal cho tới khi nhập đủ bộ lọc.
- Bộ lọc trong metadata CHỈ lấy tham số mà `index()` (GET) thật sự nhận — không
  lấy tham số của `store()`/`update()` (dữ liệu ghi). Hiện có **181 khoá lọc**
  trên 278 màn, 255 màn có bộ lọc; 13 danh mục có bộ lọc GET thật (vd `san_pham`,
  `ma_nt`, `module_id`) nên mở được sheet lọc.
- `idField` lấy từ tham số `show()`; màn chỉ có `details()` (vd
  `ca.vch.cavchca1/2/4`) lấy từ tham số `details()` — route là
  `/{stt_rec}/details`, không phải field đầu Resource (`stt_rec0`).
- Danh mục `po.dict.podmgiamua` (~13.858 dòng) API BẮT BUỘC phân trang: app tự
  nhận `meta.last_page` rồi bật phân trang server (kèm `page`, `search`). Các
  danh mục khác tải hết một lần, tìm local.
- `proc` trả `data` dạng object đơn (vd `in.proc.intransferincdvt`): app bọc
  thành một dòng để vẫn hiển thị.
- Màn hình tải lại khi đổi token / công ty / năm (`contextKey`) — dữ liệu kế
  toán theo công ty và năm.

---

## 6. Cách tự kiểm lại

```bash
# 1. Danh sách route thật
cd /data/portal && php artisan route:list --path=api/v1

# 2. Tạo token test
php artisan tinker --execute="
  echo App\Models\User::find(9)->createToken('probe',['*'],now()->addMinutes(15))->plainTextToken;
"

# 3. Gọi thử
curl -s -H "Authorization: Bearer <token>" \
     -H "X-Company-Id: 001" -H "X-Year: 2026" \
     http://portal.diepxuan.corp/api/v1/in/dict/indmkho | head -c 300

# 4. Xoá token test — ĐỪNG để sót
php artisan tinker --execute="Laravel\Sanctum\PersonalAccessToken::find(<id>)->delete();"
```

---

## Liên quan

- `docs/api/AUTH.md` — luồng xác thực + 2FA
- `docs/api/ROADMAP.md` — mapping 89 màn hình có component thật
- `docs/api/ENDPOINTS.md` — danh sách endpoint gốc
- `docs/UI-STYLE.md` — spec giao diện để dựng màn mới
