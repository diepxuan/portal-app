/**
 * Cấu hình 11 danh mục đã có API — nguồn sự thật duy nhất.
 *
 * KHOÁ `key` KHỚP CHÍNH XÁC `portal.route` của menu SimbaERP:
 *   menu `portal.route = "in.dict.indmvt"` → key `in.dict.indmvt`
 *
 * Field lấy từ `Http/Resources/V1/<resources>` của Portal, KHÔNG tự đặt.
 *
 * QUY ƯỚC `ksd` (Portal `docs/PROJECT_CONVENTIONS.md` §1):
 *   ksd = 0  →  ĐANG SỬ DỤNG
 *   ksd = 1  →  BỊ KHOÁ
 * Nên bộ lọc "đang dùng" là `ksd = 0`.
 */

import Foundation

/// Một dòng trong bảng chi tiết — nhãn tiếng Việt + đường dẫn field.
struct DictDetailField: Identifiable, Hashable {
    let label: String
    /// Đường dẫn field trong object API, hỗ trợ lồng: `quy_doi.dvt_ban`
    let path: String
    /// Hiển thị bằng font monospace (mã, số tài khoản)
    var mono: Bool = false
    /// Định dạng số theo vi-VN
    var number: Bool = false
    /// true/false → "Có"/"Không"
    var bool: Bool = false

    var id: String { path }
}

struct DictConfig: Identifiable, Hashable {
    /// Khoá khớp `portal.route` — dùng làm `dict_key` trong SQLite.
    let key: String
    /// Endpoint API, không có tiền tố `/api/v1`
    let endpoint: String
    /// Tiêu đề màn hình — tiếng Việt, theo cách Portal gọi
    let title: String
    /// Field làm mã (khoá chính) trong object API
    let codeField: String
    /// Field làm tên hiển thị chính
    let nameField: String
    /// `false` (vd `codmbom`) thì không lọc theo `ksd`.
    let hasKsd: Bool
    /// Field phụ hiện bên phải mỗi dòng (ĐVT, loại…)
    var sideField: String?
    /// Các dòng chi tiết trong bottom sheet
    var details: [DictDetailField]

    var id: String { key }
}

/**
 * Chi tiết khách hàng — dùng CHUNG cho 3 module (`so`, `po`, `ca`).
 *
 * `Po\Dict\ArdmkhController` và `Ca\Dict\ArdmkhController` kế thừa
 * `So\Dict\ArdmkhController`, chỉ đổi `module()` → cùng shape 33 field.
 */
private let ardmkhDetails: [DictDetailField] = [
    DictDetailField(label: "Mã khách hàng", path: "ma_kh", mono: true),
    DictDetailField(label: "Tên khách hàng", path: "ten_kh"),
    DictDetailField(label: "Địa chỉ", path: "dia_chi"),
    DictDetailField(label: "Điện thoại", path: "tel"),
    DictDetailField(label: "Fax", path: "fax"),
    DictDetailField(label: "Email", path: "email"),
    DictDetailField(label: "Website", path: "home_page"),
    DictDetailField(label: "Mã số thuế", path: "ma_so_thue", mono: true),
    DictDetailField(label: "Người giao dịch", path: "nguoi_gd"),
    DictDetailField(label: "Mã ngành", path: "ma_ngh"),
    DictDetailField(label: "Tên ngân hàng", path: "ten_nh"),
    DictDetailField(label: "Chi nhánh NH", path: "cn_nh"),
    DictDetailField(label: "Số tài khoản NH", path: "so_tk_nh", mono: true),
    DictDetailField(label: "Tỉnh/TP ngân hàng", path: "tinh_tp_nh"),
    DictDetailField(label: "Tài khoản", path: "tk", mono: true),
    DictDetailField(label: "Mã thanh toán", path: "ma_tt"),
    DictDetailField(label: "Mã hình thức TT", path: "ma_httt"),
    DictDetailField(label: "Mã HTTT mua hàng", path: "ma_httt_po"),
    DictDetailField(label: "Giới hạn nợ", path: "gh_no", number: true),
    DictDetailField(label: "Hạn chiết khấu", path: "han_ck"),
    DictDetailField(label: "Tỉ lệ chiết khấu", path: "tl_ck"),
    DictDetailField(label: "Hạn thanh toán", path: "han_tt"),
    DictDetailField(label: "Lãi suất quá hạn", path: "ls_qh"),
    DictDetailField(label: "Phân loại 1", path: "ma_plkh1"),
    DictDetailField(label: "Phân loại 2", path: "ma_plkh2"),
    DictDetailField(label: "Phân loại 3", path: "ma_plkh3"),
    DictDetailField(label: "Nhóm khách hàng", path: "ma_nhkh"),
    DictDetailField(label: "Ghi chú", path: "ghi_chu"),
    DictDetailField(label: "Là khách hàng", path: "is_kh", bool: true),
    DictDetailField(label: "Là nhà cung cấp", path: "is_ncc", bool: true),
    DictDetailField(label: "Là nhân viên", path: "is_nv", bool: true),
    DictDetailField(label: "Tính doanh thu nội bộ", path: "tinh_dt_nb", bool: true),
    DictDetailField(label: "Trạng thái", path: "ksd", bool: true),
]

/// 11 danh mục đã có API — cùng thứ tự với `docs/API-STATUS.md`.
let dictConfigs: [DictConfig] = [
    DictConfig(
        key: "in.dict.indmkho",
        endpoint: "/in/dict/indmkho",
        title: "Danh mục kho",
        codeField: "ma_kho",
        nameField: "ten_kho",
        hasKsd: true,
        details: [
            DictDetailField(label: "Mã kho", path: "ma_kho", mono: true),
            DictDetailField(label: "Tên kho", path: "ten_kho"),
            DictDetailField(label: "Địa chỉ", path: "dia_chi"),
            DictDetailField(label: "Điện thoại", path: "dien_thoai"),
            DictDetailField(label: "Trạng thái", path: "ksd", bool: true),
        ]
    ),
    DictConfig(
        key: "in.dict.indmvt",
        endpoint: "/in/dict/indmvt",
        title: "Danh mục vật tư",
        codeField: "ma_vt",
        nameField: "ten_vt",
        hasKsd: true,
        sideField: "dvt",
        details: [
            DictDetailField(label: "Mã vật tư", path: "ma_vt", mono: true),
            DictDetailField(label: "Tên vật tư", path: "ten_vt"),
            DictDetailField(label: "Đơn vị tính", path: "dvt"),
            DictDetailField(label: "Loại", path: "loai"),
            DictDetailField(label: "Part number", path: "part_no", mono: true),
            DictDetailField(label: "Nhóm vật tư", path: "phan_nhom.ma_nhvt"),
            DictDetailField(label: "Kho mặc định", path: "kho.ma_kho"),
            DictDetailField(label: "Tồn kho", path: "ton_kho.ton_kho", number: true),
            DictDetailField(label: "Giá tồn", path: "ton_kho.gia_ton", number: true),
            DictDetailField(label: "SL tối thiểu", path: "ton_kho.sl_min", number: true),
            DictDetailField(label: "SL tối đa", path: "ton_kho.sl_max", number: true),
            DictDetailField(label: "ĐVT bán", path: "quy_doi.dvt_ban"),
            DictDetailField(label: "Hệ số bán", path: "quy_doi.hs_dvtban"),
            DictDetailField(label: "ĐVT mua", path: "quy_doi.dvt_mua"),
            DictDetailField(label: "Hệ số mua", path: "quy_doi.hs_dvtmua"),
            DictDetailField(label: "TK vật tư", path: "tai_khoan.vt", mono: true),
            DictDetailField(label: "TK doanh thu", path: "tai_khoan.dt", mono: true),
            DictDetailField(label: "TK giá vốn", path: "tai_khoan.gv", mono: true),
            DictDetailField(label: "Mã thuế", path: "thue.ma_thue"),
            DictDetailField(label: "Thuế GTGT (%)", path: "thue.ts_gtgt"),
            DictDetailField(label: "Nhà sản xuất", path: "nha_sx"),
            DictDetailField(label: "Nước sản xuất", path: "nuoc_sx"),
            DictDetailField(label: "Ghi chú", path: "ghi_chu"),
            DictDetailField(label: "Trạng thái", path: "ksd", bool: true),
        ]
    ),
    DictConfig(
        key: "so.dict.ardmkh",
        endpoint: "/so/dict/ardmkh",
        title: "Khách hàng (bán hàng)",
        codeField: "ma_kh",
        nameField: "ten_kh",
        hasKsd: true,
        details: ardmkhDetails
    ),
    DictConfig(
        key: "po.dict.ardmkh",
        endpoint: "/po/dict/ardmkh",
        title: "Nhà cung cấp (mua hàng)",
        codeField: "ma_kh",
        nameField: "ten_kh",
        hasKsd: true,
        details: ardmkhDetails
    ),
    DictConfig(
        key: "ca.dict.ardmkh",
        endpoint: "/ca/dict/ardmkh",
        title: "Khách hàng (tiền mặt)",
        codeField: "ma_kh",
        nameField: "ten_kh",
        hasKsd: true,
        details: ardmkhDetails
    ),
    DictConfig(
        key: "so.dict.ardmplkh",
        endpoint: "/so/dict/ardmplkh",
        title: "Phân loại khách hàng",
        codeField: "ma_plkh",
        nameField: "ten_plkh",
        hasKsd: true,
        details: [
            DictDetailField(label: "Mã phân loại", path: "ma_plkh", mono: true),
            DictDetailField(label: "Tên phân loại", path: "ten_plkh"),
            DictDetailField(label: "Loại", path: "loai"),
            DictDetailField(label: "Key", path: "key", mono: true),
            DictDetailField(label: "Trạng thái", path: "ksd", bool: true),
        ]
    ),
    DictConfig(
        key: "po.dict.podmcp",
        endpoint: "/po/dict/podmcp",
        title: "Danh mục chi phí",
        codeField: "ma_cp",
        nameField: "ten_cp",
        hasKsd: true,
        details: [
            DictDetailField(label: "Mã chi phí", path: "ma_cp", mono: true),
            DictDetailField(label: "Tên chi phí", path: "ten_cp"),
            DictDetailField(label: "TT phân bổ", path: "tt_pb"),
            DictDetailField(label: "Trạng thái", path: "ksd", bool: true),
        ]
    ),
    DictConfig(
        key: "gl.dict.gldmtk",
        endpoint: "/gl/dict/gldmtk",
        title: "Hệ thống tài khoản",
        codeField: "tk",
        nameField: "ten_tk",
        hasKsd: true,
        details: [
            DictDetailField(label: "Số tài khoản", path: "tk", mono: true),
            DictDetailField(label: "Tên tài khoản", path: "ten_tk"),
            DictDetailField(label: "Loại tiền", path: "ma_nt"),
            DictDetailField(label: "Tài khoản mẹ", path: "tk_me", mono: true),
            DictDetailField(label: "Bậc tài khoản", path: "bac_tk"),
            DictDetailField(label: "Chi tiết", path: "chi_tiet", bool: true),
            DictDetailField(label: "TK số cái", path: "tk_sc", mono: true),
            DictDetailField(label: "TK công nợ", path: "tk_cn", mono: true),
            DictDetailField(label: "PP tính TGGT nợ", path: "pp_tinh_tggs_no"),
            DictDetailField(label: "PP tính TGGT có", path: "pp_tinh_tggs_co"),
            DictDetailField(label: "Kiểu sử dụng", path: "kieu_sd"),
            DictDetailField(label: "Mã ngành", path: "ma_ngh"),
            DictDetailField(label: "Tên ngành", path: "ten_ngh"),
            DictDetailField(label: "Tính thuế", path: "tinh_tp"),
            DictDetailField(label: "Trạng thái", path: "ksd", bool: true),
        ]
    ),
    DictConfig(
        key: "co.dict.codmbom",
        endpoint: "/co/dict/codmbom",
        title: "Định mức nguyên vật liệu",
        codeField: "ma_spct",
        nameField: "ten_spct",
        // Bảng này KHÔNG có trường ksd — không lọc theo ksd.
        hasKsd: false,
        details: [
            DictDetailField(label: "Mã sản phẩm", path: "ma_spct", mono: true),
            DictDetailField(label: "Tên sản phẩm", path: "ten_spct"),
            DictDetailField(label: "Ngày hiệu lực", path: "ngay1"),
            DictDetailField(label: "Ngày hết hiệu lực", path: "ngay2"),
            DictDetailField(label: "Đơn giá lương", path: "don_gia_luong", number: true),
            DictDetailField(label: "Ghi chú", path: "ghi_chu"),
        ]
    ),
    DictConfig(
        key: "so.dict.ardmnhkh",
        endpoint: "/so/dict/ardmnhkh",
        title: "Nhóm khách hàng",
        codeField: "ma_nhkh",
        nameField: "ten_nhkh",
        hasKsd: true,
        details: [
            DictDetailField(label: "Mã nhóm", path: "ma_nhkh", mono: true),
            DictDetailField(label: "Tên nhóm", path: "ten_nhkh"),
            DictDetailField(label: "Trạng thái", path: "ksd", bool: true),
        ]
    ),
    DictConfig(
        key: "ca.dict.cadmku",
        endpoint: "/ca/dict/cadmku",
        title: "Danh mục khế ước",
        codeField: "ma_ku",
        nameField: "ten_ku",
        hasKsd: true,
        details: [
            DictDetailField(label: "Mã khế ước", path: "ma_ku", mono: true),
            DictDetailField(label: "Tên khế ước", path: "ten_ku"),
            DictDetailField(label: "Trạng thái", path: "ksd", bool: true),
        ]
    ),
]

/// Tìm config theo `portal.route`. Trả nil nếu chưa có màn.
func findDictConfig(route: String) -> DictConfig? {
    dictConfigs.first { $0.key == route }
}
