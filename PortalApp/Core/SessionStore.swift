/**
 * Trạng thái phiên đăng nhập — nguồn sự thật cho toàn app.
 *
 * Luồng thật của Portal (đọc từ code, không suy đoán):
 *   1. POST /api/v1/auth/token  → token + user (KHÔNG có companies)
 *   2. GET  /api/v1/me          → company + companies + year
 *   3. POST /api/v1/auth/revoke → thu hồi token
 *
 * Vì bước 1 không trả context, app BẮT BUỘC gọi /me sau khi đăng nhập. Nếu bỏ
 * bước này, mọi request nghiệp vụ sẽ chạy với context rỗng → Portal tự rơi về
 * công ty '001', sai dữ liệu mà không báo lỗi.
 */

import Foundation
import SwiftUI

/// Thông tin challenge 2FA đang chờ — đủ để hiện UI và biết khi nào hết hạn.
struct TwoFactorChallenge: Equatable {
    let challengeToken: String
    /// Hết hạn lúc nào — UI đếm ngược
    let expiresAt: Date
    /// Phương thức Portal chấp nhận: ['totp', 'recovery_code']
    let methods: [String]
}

@MainActor
final class SessionStore: ObservableObject {
    // MARK: - State

    /// nil = chưa đăng nhập
    @Published private(set) var user: AuthUser?
    @Published private(set) var token: String?
    /// Công ty đang chọn — header X-Company-Id
    @Published private(set) var companyId: String?
    /// Danh sách công ty user được phép — từ /me
    @Published private(set) var companies: [Company] = []
    /// Năm đang chọn — header X-Year
    @Published private(set) var year: Int = Calendar.current.component(.year, from: Date())
    /// true khi đang đọc Keychain lần đầu
    @Published private(set) var restoring = true
    /// true khi đang gọi API đăng nhập
    @Published private(set) var signingIn = false
    /// Lỗi gần nhất, đã là tiếng Việt
    @Published var error: String?
    /// Challenge 2FA đang chờ — nil = không ở bước 2FA
    @Published private(set) var twoFactorChallenge: TwoFactorChallenge?

    var isSignedIn: Bool { token != nil && user != nil }

    // MARK: - Hằng số

    private static let tokenKey = "portal_app_token"
    private static let companyKey = "portal_app_company_id"
    private static let yearKey = "portal_app_year"

    /**
     * Tên thiết bị gửi lên Portal.
     *
     * QUAN TRỌNG: Portal áp quy tắc "1 thiết bị = 1 token" và xoá token cũ cùng
     * `device_name`. Nên giá trị này phải ỔN ĐỊNH giữa các lần đăng nhập trên
     * cùng máy — nếu đổi mỗi lần, token cũ sẽ tích tụ.
     */
    private static let deviceName = "portal-app-mobile"

    // MARK: - Khởi động

    init() {
        Task { await restore() }
    }

    /// Khôi phục phiên khi mở app.
    func restore() async {
        defer {
            restoring = false
        }

        guard let savedToken = Keychain.get(Self.tokenKey) else {
            return
        }

        do {
            // /me là nguồn xác thực duy nhất, đồng thời trả context mới nhất
            // (công ty có thể đã đổi phía Portal).
            let me = try await APIClient.shared.fetchMe(token: savedToken)
            let companyList = me.companies

            let savedCompany = Keychain.get(Self.companyKey)
            let restoredCompany =
                savedCompany.flatMap { saved in
                    companyList.contains { $0.maCty == saved } ? saved : nil
                }
                ?? me.company?.maCty
                ?? companyList.first?.maCty

            let savedYear = Keychain.get(Self.yearKey).flatMap { Int($0) }

            token = savedToken
            user = me.user
            companies = companyList
            companyId = restoredCompany
            year = (savedYear != nil && savedYear! > 1900) ? savedYear! : me.year

            applyContext()
        } catch {
            // Token hết hạn / bị thu hồi / sai → xoá, về trạng thái chưa đăng nhập.
            clearLocal()

            if let apiError = error as? APIError, apiError.status == 401 {
                self.error = "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại."
            }
        }
    }

    // MARK: - Đăng nhập

    /// Trả true nếu vào được app. Trả false + có `twoFactorChallenge` nếu cần 2FA.
    @discardableResult
    func signIn(email: String, password: String) async -> Bool {
        signingIn = true
        error = nil
        twoFactorChallenge = nil

        defer {
            signingIn = false
        }

        do {
            let response = try await APIClient.shared.requestToken(
                email: email.trimmingCharacters(in: .whitespaces),
                password: password,
                deviceName: Self.deviceName
            )

            // Tài khoản bật 2FA: CHƯA có token, phải xác thực bước 2.
            if response.isTwoFactorChallenge {
                twoFactorChallenge = TwoFactorChallenge(
                    challengeToken: response.challengeToken ?? "",
                    // `ttl` là số giây còn lại; dùng nó thay vì parse `expires_at`
                    // để không lệch múi giờ giữa máy và server.
                    expiresAt: Date().addingTimeInterval(TimeInterval(response.ttl ?? 300)),
                    methods: response.methods ?? []
                )
                return false
            }

            guard let issuedToken = response.token else {
                error = "Máy chủ không trả token đăng nhập."

                return false
            }

            try? Keychain.set(Self.tokenKey, issuedToken)
            await loadSession(token: issuedToken)

            return true
        } catch {
            self.error = Self.vietnameseMessage(error)

            return false
        }
    }

    /// Bước 2 — xác thực 2FA.
    ///
    /// Gửi ĐÚNG MỘT trong `code` / `recoveryCode`. Portal trả 422 khi mã sai
    /// (kèm số lượt còn lại), 429 khi hết lượt, 422 khi challenge hết hạn.
    @discardableResult
    func submitTwoFactor(code: String? = nil, recoveryCode: String? = nil) async -> Bool {
        guard let challenge = twoFactorChallenge else {
            error = "Phiên xác thực không còn. Vui lòng đăng nhập lại."

            return false
        }

        // Chặn trước khi gọi API nếu đã quá hạn — đỡ 1 request chắc chắn 422.
        if Date() > challenge.expiresAt {
            twoFactorChallenge = nil
            error = "Phiên xác thực đã hết hạn. Vui lòng đăng nhập lại."

            return false
        }

        signingIn = true
        error = nil

        defer {
            signingIn = false
        }

        do {
            let verified = try await APIClient.shared.verifyTwoFactor(
                challengeToken: challenge.challengeToken,
                code: code,
                recoveryCode: recoveryCode
            )

            guard let issuedToken = verified.token else {
                error = "Máy chủ không trả token đăng nhập."

                return false
            }

            try? Keychain.set(Self.tokenKey, issuedToken)
            await loadSession(token: issuedToken)
            twoFactorChallenge = nil

            return true
        } catch {
            // Portal đã trả message tiếng Việt đúng ngữ cảnh — dùng nguyên văn.
            if let apiError = error as? APIError {
                self.error = apiError.message

                // 429 hoặc challenge hết hạn → không thể thử tiếp.
                if apiError.status == 429 {
                    twoFactorChallenge = nil
                }
            } else {
                self.error = "Không xác thực được. Kiểm tra kết nối và thử lại."
            }

            return false
        }
    }

    func cancelTwoFactor() {
        twoFactorChallenge = nil
        error = nil
    }

    /// Nạp context sau khi có token: /me → company + companies + year.
    ///
    /// Dùng chung cho HAI luồng: đăng nhập thường và qua 2FA.
    private func loadSession(token issuedToken: String) async {
        // auth/token KHÔNG trả companies — bắt buộc gọi /me.
        do {
            let me = try await APIClient.shared.fetchMe(token: issuedToken)

            let companyList = me.companies
            let activeCompany = me.company?.maCty ?? companyList.first?.maCty

            if let activeCompany {
                try? Keychain.set(Self.companyKey, activeCompany)
            }
            try? Keychain.set(Self.yearKey, String(me.year))

            token = issuedToken
            user = me.user
            companies = companyList
            companyId = activeCompany
            year = me.year

            applyContext()
        } catch {
            self.error = Self.vietnameseMessage(error)
        }
    }

    // MARK: - Đăng xuất / đổi context

    func signOut() async {
        if let token {
            // Thu hồi phía server; lỗi mạng vẫn phải xoá local.
            try? await APIClient.shared.revokeToken(token)
        }

        clearLocal()
    }

    /// Đăng xuất cục bộ — xoá Keychain + state, không gọi API.
    private func clearLocal() {
        Keychain.delete(Self.tokenKey)
        Keychain.delete(Self.companyKey)
        Keychain.delete(Self.yearKey)

        token = nil
        user = nil
        companies = []
        companyId = nil
        error = nil
        twoFactorChallenge = nil

        DatabaseStore.shared.closeAll()
        applyContext()
    }

    func selectCompany(_ company: Company) async {
        guard companies.contains(where: { $0.maCty == company.maCty }) else {
            return
        }

        // Đóng DB của công ty CŨ trước khi đổi — tránh đọc dữ liệu công ty trước.
        DatabaseStore.shared.close(companyId)

        try? Keychain.set(Self.companyKey, company.maCty)
        companyId = company.maCty
        applyContext()
    }

    func setYear(_ nextYear: Int) async {
        guard nextYear >= 1900 else {
            return
        }

        try? Keychain.set(Self.yearKey, String(nextYear))
        year = nextYear
        applyContext()
    }

    /// Đồng bộ context xuống tầng API để mọi request tự có header.
    ///
    /// Thiếu bước này thì Portal rơi về công ty '001' — SAI DỮ LIỆU KẾ TOÁN.
    private func applyContext() {
        APIClient.shared.companyId = companyId
        APIClient.shared.year = year
    }

    // MARK: - Thông báo lỗi

    /// Chuyển lỗi kỹ thuật sang câu tiếng Việt.
    ///
    /// Portal ném ValidationException khi sai mật khẩu → Laravel trả **422**,
    /// không phải 401. Nên phải xử lý cả 422.
    static func vietnameseMessage(_ error: Error) -> String {
        guard let apiError = error as? APIError else {
            return "Đăng nhập thất bại. Vui lòng thử lại."
        }

        switch apiError.status {
        case 401:
            return "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại."
        case 422:
            return apiError.fieldErrors["email"]?.first
                ?? "Email hoặc mật khẩu không đúng."
        case 423:
            return "Tài khoản đang bị tạm khoá. Liên hệ quản trị viên."
        case 429:
            return "Bạn đã thử quá nhiều lần. Vui lòng chờ một phút rồi thử lại."
        case 404:
            return "Máy chủ Portal chưa mở API đăng nhập. Vui lòng báo quản trị viên."
        default:
            return apiError.message
        }
    }
}
