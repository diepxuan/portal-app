/**
 * Cấu hình 11 danh mục đã có API — nguồn sự thật duy nhất.
 *
 * KHOÁ `key` KHỚP CHÍNH XÁC `portal.route` của menu SimbaERP:
 *   menu `portal.route = "in.dict.indmvt"`  →  key `in.dict.indmvt`
 *   URL  `portal.url = /simba/in/dict/indmvt` → route app `/in/dict/indmvt`
 *
 * Nhờ vậy chạm một menu item là biết mở màn nào — không cần map tay, không
 * lệch tên. Thêm danh mục mới = thêm 1 object vào mảng này.
 *
 * Field lấy từ `Http/Resources/V1/**` của Portal, KHÔNG tự đặt.
 *
 * QUY ƯỚC `ksd` (Portal `docs/PROJECT_CONVENTIONS.md` §1):
 *   ksd = 0  →  ĐANG SỬ DỤNG
 *   ksd = 1  →  BỊ KHOÁ
 * Nên bộ lọc "đang dùng" là `ksd = 0`.
 */

/** Một dòng trong bảng chi tiết — nhãn tiếng Việt + giá trị. */
export interface DictDetailField {
  label: string;
  /** Đường dẫn field trong object API, hỗ trợ lồng: `quy_doi.dvt_ban` */
  path: string;
  /** Hiển thị bằng font monospace (mã, số tài khoản) */
  mono?: boolean;
  /** Định dạng số theo vi-VN */
  number?: boolean;
  /** true/false → "Có"/"Không" */
  bool?: boolean;
}

export interface DictConfig {
  /**
   * Khoá khớp `portal.route` — dùng làm `dict_key` trong SQLite và định tuyến.
   * Ví dụ: `in.dict.indmvt`
   */
  key: string;
  /** Endpoint API, không có tiền tố `/api/v1` */
  endpoint: string;
  /** Tiêu đề màn hình — tiếng Việt, theo cách Portal gọi */
  title: string;
  /** Field làm mã (khoá chính) trong object API */
  codeField: string;
  /** Field làm tên hiển thị chính */
  nameField: string;
  /**
   * `true` nếu danh mục CÓ trường `ksd`.
   * `false` (vd `codmbom`) thì không lọc theo `ksd`.
   */
  hasKsd: boolean;
  /** Field phụ hiện bên phải mỗi dòng danh sách (ĐVT, loại…) */
  sideField?: string;
  /** Các dòng chi tiết trong bottom sheet */
  details: DictDetailField[];
}

/**
 * Chi tiết khách hàng — dùng CHUNG cho 3 module (`so`, `po`, `ca`) vì
 * `Po\Dict\ArdmkhController` và `Ca\Dict\ArdmkhController` kế thừa
 * `So\Dict\ArdmkhController`, chỉ đổi `module()` → cùng shape 33 field.
 */
const ardmkhDetails: DictDetailField[] = [
  { label: 'Mã khách hàng', path: 'ma_kh', mono: true },
  { label: 'Tên khách hàng', path: 'ten_kh' },
  { label: 'Địa chỉ', path: 'dia_chi' },
  { label: 'Điện thoại', path: 'tel' },
  { label: 'Fax', path: 'fax' },
  { label: 'Email', path: 'email' },
  { label: 'Website', path: 'home_page' },
  { label: 'Mã số thuế', path: 'ma_so_thue', mono: true },
  { label: 'Người giao dịch', path: 'nguoi_gd' },
  { label: 'Mã ngành', path: 'ma_ngh' },
  { label: 'Tên ngân hàng', path: 'ten_nh' },
  { label: 'Chi nhánh NH', path: 'cn_nh' },
  { label: 'Số tài khoản NH', path: 'so_tk_nh', mono: true },
  { label: 'Tỉnh/TP ngân hàng', path: 'tinh_tp_nh' },
  { label: 'Tài khoản', path: 'tk', mono: true },
  { label: 'Mã thanh toán', path: 'ma_tt' },
  { label: 'Mã hình thức TT', path: 'ma_httt' },
  { label: 'Mã HTTT mua hàng', path: 'ma_httt_po' },
  { label: 'Giới hạn nợ', path: 'gh_no', number: true },
  { label: 'Hạn chiết khấu', path: 'han_ck' },
  { label: 'Tỉ lệ chiết khấu', path: 'tl_ck' },
  { label: 'Hạn thanh toán', path: 'han_tt' },
  { label: 'Lãi suất quá hạn', path: 'ls_qh' },
  { label: 'Phân loại 1', path: 'ma_plkh1' },
  { label: 'Phân loại 2', path: 'ma_plkh2' },
  { label: 'Phân loại 3', path: 'ma_plkh3' },
  { label: 'Nhóm khách hàng', path: 'ma_nhkh' },
  { label: 'Ghi chú', path: 'ghi_chu' },
  { label: 'Là khách hàng', path: 'is_kh', bool: true },
  { label: 'Là nhà cung cấp', path: 'is_ncc', bool: true },
  { label: 'Là nhân viên', path: 'is_nv', bool: true },
  { label: 'Tính doanh thu nội bộ', path: 'tinh_dt_nb', bool: true },
  { label: 'Trạng thái', path: 'ksd', bool: true },
];

/**
 * 11 danh mục đã có API — cùng thứ tự với `docs/API-STATUS.md`.
 *
 * Thứ tự trong mảng là thứ tự hiện trong ngăn kéo.
 */
export const DICT_CONFIGS: DictConfig[] = [
  {
    key: 'in.dict.indmkho',
    endpoint: '/in/dict/indmkho',
    title: 'Danh mục kho',
    codeField: 'ma_kho',
    nameField: 'ten_kho',
    hasKsd: true,
    details: [
      { label: 'Mã kho', path: 'ma_kho', mono: true },
      { label: 'Tên kho', path: 'ten_kho' },
      { label: 'Địa chỉ', path: 'dia_chi' },
      { label: 'Điện thoại', path: 'dien_thoai' },
      { label: 'Trạng thái', path: 'ksd', bool: true },
    ],
  },
  {
    key: 'in.dict.indmvt',
    endpoint: '/in/dict/indmvt',
    title: 'Danh mục vật tư',
    codeField: 'ma_vt',
    nameField: 'ten_vt',
    hasKsd: true,
    sideField: 'dvt',
    details: [
      { label: 'Mã vật tư', path: 'ma_vt', mono: true },
      { label: 'Tên vật tư', path: 'ten_vt' },
      { label: 'Đơn vị tính', path: 'dvt' },
      { label: 'Loại', path: 'loai' },
      { label: 'Part number', path: 'part_no', mono: true },
      { label: 'Nhóm vật tư', path: 'phan_nhom.ma_nhvt' },
      { label: 'Kho mặc định', path: 'kho.ma_kho' },
      { label: 'Tồn kho', path: 'ton_kho.ton_kho', number: true },
      { label: 'Giá tồn', path: 'ton_kho.gia_ton', number: true },
      { label: 'SL tối thiểu', path: 'ton_kho.sl_min', number: true },
      { label: 'SL tối đa', path: 'ton_kho.sl_max', number: true },
      { label: 'ĐVT bán', path: 'quy_doi.dvt_ban' },
      { label: 'Hệ số bán', path: 'quy_doi.hs_dvtban' },
      { label: 'ĐVT mua', path: 'quy_doi.dvt_mua' },
      { label: 'Hệ số mua', path: 'quy_doi.hs_dvtmua' },
      { label: 'TK vật tư', path: 'tai_khoan.vt', mono: true },
      { label: 'TK doanh thu', path: 'tai_khoan.dt', mono: true },
      { label: 'TK giá vốn', path: 'tai_khoan.gv', mono: true },
      { label: 'Mã thuế', path: 'thue.ma_thue' },
      { label: 'Thuế GTGT (%)', path: 'thue.ts_gtgt' },
      { label: 'Nhà sản xuất', path: 'nha_sx' },
      { label: 'Nước sản xuất', path: 'nuoc_sx' },
      { label: 'Ghi chú', path: 'ghi_chu' },
      { label: 'Trạng thái', path: 'ksd', bool: true },
    ],
  },
  {
    key: 'so.dict.ardmkh',
    endpoint: '/so/dict/ardmkh',
    title: 'Khách hàng (bán hàng)',
    codeField: 'ma_kh',
    nameField: 'ten_kh',
    hasKsd: true,
    details: ardmkhDetails,
  },
  {
    key: 'po.dict.ardmkh',
    endpoint: '/po/dict/ardmkh',
    title: 'Nhà cung cấp (mua hàng)',
    codeField: 'ma_kh',
    nameField: 'ten_kh',
    hasKsd: true,
    details: ardmkhDetails,
  },
  {
    key: 'ca.dict.ardmkh',
    endpoint: '/ca/dict/ardmkh',
    title: 'Khách hàng (tiền mặt)',
    codeField: 'ma_kh',
    nameField: 'ten_kh',
    hasKsd: true,
    details: ardmkhDetails,
  },
  {
    key: 'so.dict.ardmplkh',
    endpoint: '/so/dict/ardmplkh',
    title: 'Phân loại khách hàng',
    codeField: 'ma_plkh',
    nameField: 'ten_plkh',
    hasKsd: true,
    details: [
      { label: 'Mã phân loại', path: 'ma_plkh', mono: true },
      { label: 'Tên phân loại', path: 'ten_plkh' },
      { label: 'Loại', path: 'loai' },
      { label: 'Key', path: 'key', mono: true },
      { label: 'Trạng thái', path: 'ksd', bool: true },
    ],
  },
  {
    key: 'po.dict.podmcp',
    endpoint: '/po/dict/podmcp',
    title: 'Danh mục chi phí',
    codeField: 'ma_cp',
    nameField: 'ten_cp',
    hasKsd: true,
    details: [
      { label: 'Mã chi phí', path: 'ma_cp', mono: true },
      { label: 'Tên chi phí', path: 'ten_cp' },
      { label: 'TT phân bổ', path: 'tt_pb' },
      { label: 'Trạng thái', path: 'ksd', bool: true },
    ],
  },
  {
    key: 'gl.dict.gldmtk',
    endpoint: '/gl/dict/gldmtk',
    title: 'Hệ thống tài khoản',
    codeField: 'tk',
    nameField: 'ten_tk',
    hasKsd: true,
    details: [
      { label: 'Số tài khoản', path: 'tk', mono: true },
      { label: 'Tên tài khoản', path: 'ten_tk' },
      { label: 'Loại tiền', path: 'ma_nt' },
      { label: 'Tài khoản mẹ', path: 'tk_me', mono: true },
      { label: 'Bậc tài khoản', path: 'bac_tk' },
      { label: 'Chi tiết', path: 'chi_tiet', bool: true },
      { label: 'TK số cái', path: 'tk_sc', mono: true },
      { label: 'TK công nợ', path: 'tk_cn', mono: true },
      { label: 'PP tính TGGT nợ', path: 'pp_tinh_tggs_no' },
      { label: 'PP tính TGGT có', path: 'pp_tinh_tggs_co' },
      { label: 'Kiểu sử dụng', path: 'kieu_sd' },
      { label: 'Mã ngành', path: 'ma_ngh' },
      { label: 'Tên ngành', path: 'ten_ngh' },
      { label: 'Tính thuế', path: 'tinh_tp' },
      { label: 'Trạng thái', path: 'ksd', bool: true },
    ],
  },
  {
    key: 'co.dict.codmbom',
    endpoint: '/co/dict/codmbom',
    title: 'Định mức nguyên vật liệu',
    codeField: 'ma_spct',
    nameField: 'ten_spct',
    // Bảng này KHÔNG có trường ksd — không lọc theo ksd.
    hasKsd: false,
    details: [
      { label: 'Mã sản phẩm', path: 'ma_spct', mono: true },
      { label: 'Tên sản phẩm', path: 'ten_spct' },
      { label: 'Ngày hiệu lực', path: 'ngay1' },
      { label: 'Ngày hết hiệu lực', path: 'ngay2' },
      { label: 'Đơn giá lương', path: 'don_gia_luong', number: true },
      { label: 'Ghi chú', path: 'ghi_chu' },
    ],
  },
  {
    key: 'so.dict.ardmnhkh',
    endpoint: '/so/dict/ardmnhkh',
    title: 'Nhóm khách hàng',
    codeField: 'ma_nhkh',
    nameField: 'ten_nhkh',
    hasKsd: true,
    details: [
      { label: 'Mã nhóm', path: 'ma_nhkh', mono: true },
      { label: 'Tên nhóm', path: 'ten_nhkh' },
      { label: 'Trạng thái', path: 'ksd', bool: true },
    ],
  },
  {
    key: 'ca.dict.cadmku',
    endpoint: '/ca/dict/cadmku',
    title: 'Danh mục khế ước',
    codeField: 'ma_ku',
    nameField: 'ten_ku',
    hasKsd: true,
    details: [
      { label: 'Mã khế ước', path: 'ma_ku', mono: true },
      { label: 'Tên khế ước', path: 'ten_ku' },
      { label: 'Trạng thái', path: 'ksd', bool: true },
    ],
  },
];

/** Tìm config theo `portal.route`. Trả `null` nếu chưa có màn. */
export function findDictConfig(route: string): DictConfig | null {
  return DICT_CONFIGS.find((config) => config.key === route) ?? null;
}

/**
 * Đổi `portal.route` thành đường dẫn route của app.
 *
 *   `in.dict.indmvt`  →  `/in/dict/indmvt`
 *
 * Khớp `portal.url` của Portal (`/simba/in/dict/indmvt` bỏ tiền tố `/simba`).
 */
export function routeToPath(route: string): string {
  return `/${route.split('.').join('/')}`;
}
