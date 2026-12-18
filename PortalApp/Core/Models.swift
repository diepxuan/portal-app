/**
 * Kiểu dữ liệu theo API THẬT của Portal.
 *
 * Nguồn sự thật (đã đọc code Portal, không suy đoán):
 * - `diepxuan/laravel-catalog/src/Http/Api/V1/AuthController.php`
 * - `diepxuan/laravel-catalog/src/Http/Api/V1/MeController.php`
 * - `diepxuan/laravel-catalog/src/Http/Api/V1/System/MenuController.php`
 * - `diepxuan/laravel-catalog/src/Http/Resources/V1/<resources>`
 *
 * Field name giữ ĐÚNG tên cột Simba (`ma_cty`, `ten_cty`...) — bộ giải mã dùng
 * `convertFromSnakeCase` nên tên trong Swift là dạng camelCase của cột.
 */

import Foundation

// MARK: - Auth

struct AuthUser: Codable, Equatable {
    let id: Int
    let name: String
    let email: String
}

/// Một công ty user được phép truy cập. Nguồn: `MeController::companies()`.
struct Company: Codable, Equatable, Identifiable {
    /// Cột `ma_cty` trong Simba
    let maCty: String
    /// Cột `ten_cty` trong Simba
    let tenCty: String

    var id: String { maCty }
}

struct MeResponse: Decodable {
    struct MeData: Decodable {
        let user: AuthUser
        /// Công ty hiện tại theo session Portal, nil nếu chưa bind Simba
        let company: Company?
        /// Toàn bộ công ty user được phép truy cập
        let companies: [Company]
        /// Năm làm việc hiện tại
        let year: Int
    }

    let data: MeData
}

/**
 * Response của `POST /api/v1/auth/token`.
 *
 * Cùng endpoint trả HAI loại response (đều HTTP 200):
 * - cấp token luôn  → có `token` + `user`
 * - tài khoản bật 2FA → `two_factor_required = true` + `challenge_token`, KHÔNG có token
 *
 * Phân biệt bằng `two_factor_required`, KHÔNG dựa vào token rỗng.
 */
struct SignInResponse: Decodable {
    let token: String?
    let abilities: [String]?
    let expiresAt: String?
    let user: AuthUser?

    let twoFactorRequired: Bool?
    let challengeToken: String?
    let ttl: Int?
    let methods: [String]?
    let message: String?

    var isTwoFactorChallenge: Bool { twoFactorRequired == true }
}

// MARK: - Menu

/// Link mở màn hình tương ứng trên Portal web — nil nếu menu chưa port.
struct MenuPortal: Codable, Equatable {
    /// Route name, vd `gl.vch.glvchgl1`
    let route: String?
    /// URL đầy đủ trên Portal web
    let url: String?
    /// Loại màn hình: voucher | report | dictionary | custom | utility
    let type: String?
    let label: String?
}

/// Một node menu (có thể có `children`).
struct MenuNode: Codable, Identifiable, Equatable {
    /// Mã menu SimbaERP, vd `02.10.02`
    let menuid: String
    /// Tên hiển thị — tiếng Việt, do Portal trả
    let name: String
    let dllName: String?
    let type: String
    let parentId: String
    /// 0 = nhóm chính, 1 = nhóm con, 2 = màn hình
    let depth: Int
    /// Menu đang bật trên SimbaERP
    let isActive: Bool
    var hasChildren: Bool
    let isGroup: Bool
    /// nil = menu chưa có màn hình tương ứng (shell metadata)
    let portal: MenuPortal?
    var children: [MenuNode]?

    var id: String { menuid }
}

struct MenuStats: Codable, Equatable {
    let total: Int
    let active: Int
    let disabled: Int
    let mapped: Int
}

struct MenuResponse: Decodable {
    let data: [MenuNode]
    let meta: MenuStats?
}

struct MenuStatsResponse: Decodable {
    let data: MenuStats
}

// MARK: - Danh mục

/**
 * Một dòng danh mục đã lưu trong SQLite.
 *
 * `detail` giữ nguyên object API để màn chi tiết hiển thị đủ field mà không
 * phải khai báo cột cho từng field của từng danh mục.
 */
struct DictRow: Identifiable {
    let code: String
    let name: String
    /// Khoá `ksd` đọc từ DB: true = ĐANG SỬ DỤNG (DB lưu 0), false = BỊ KHOÁ (DB lưu 1)
    let isActive: Bool
    let detail: [String: Any]

    var id: String { code }
}
