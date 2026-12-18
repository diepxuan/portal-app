/**
 * HTTP client cho Portal API.
 *
 * Bám đúng docs/api/ của Portal:
 * - Auth: Bearer token (Sanctum), KHÔNG dùng session cookie
 * - Context: header `X-Company-Id` + `X-Year` thay cho session
 * - Lỗi: HTTP status đúng nghĩa, body { message, errors? }
 *
 * Context (công ty + năm) do `SessionStore` đặt vào client mỗi khi đổi, nhờ vậy
 * KHÔNG nơi gọi nào phải nhớ truyền header — thiếu header Portal sẽ tự rơi về
 * công ty '001', tức là SAI DỮ LIỆU KẾ TOÁN mà không báo lỗi.
 */

import Foundation
// Linux tách URLSession sang FoundationNetworking; iOS thì Foundation là đủ.
// `canImport` giữ code dùng chung, không ảnh hưởng bản iOS.
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Lỗi có cấu trúc để UI phân biệt được loại thất bại.
struct APIError: Error, Equatable {
    let status: Int
    let message: String
    let fieldErrors: [String: [String]]

    /// Hết thời gian chờ / không kết nối được — status 0.
    static func network() -> APIError {
        APIError(
            status: 0,
            message: "Không kết nối được máy chủ Portal. Kiểm tra mạng hoặc địa chỉ API.",
            fieldErrors: [:]
        )
    }

    static func timeout() -> APIError {
        APIError(
            status: 0,
            message: "Hết thời gian chờ máy chủ. Kiểm tra kết nối mạng.",
            fieldErrors: [:]
        )
    }
}

/**
 * HTTP client dùng chung.
 *
 * `@MainActor`: mọi lời gọi đi qua đây thực tế đều từ UI (SwiftUI View là
 * MainActor) hoặc `SessionStore` (@MainActor). Chụm về MainActor để tránh
 * tranh chấp dữ liệu trên `companyId` / `year`, đúng kiểu Swift 6 yêu cầu.
 *
 * Chi phí không đáng kể: URLSession vẫn tự chạy I/O trên hàng đợi riêng của
 * nó — chỉ phần đọc/ghi thuộc tính của client nằm trên MainActor.
 */
@MainActor
final class APIClient {
    static let shared = APIClient()

    /// Header ngữ cảnh — đặt bởi `SessionStore`.
    var companyId: String?
    var year: Int = Calendar.current.component(.year, from: Date())

    private let baseURL: String
    private let session: URLSession
    private let decoder: JSONDecoder

    private init() {
        // URL lấy từ Info.plist (`APIBaseURL`), giá trị thật do project.yml đặt.
        // Fallback trỏ domain PRODUCTION — không trỏ `portal.diepxuan.corp`
        // (LAN nội bộ) để lọt vào bản phát hành thì app không kết nối được.
        let raw =
            (Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String)
            ?? "https://portal.diepxuan.io.vn/api/v1"
        self.baseURL = raw.hasSuffix("/") ? String(raw.dropLast()) : raw

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        config.timeoutIntervalForResource = 40
        self.session = URLSession(configuration: config)

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        self.decoder = decoder
    }

    // MARK: - Request

    /// Gọi một endpoint, trả object đã giải mã. Ném `APIError` khi thất bại.
    ///
    /// Không tự ý retry: retry mù có thể làm sai lệch nghiệp vụ (tạo trùng chứng từ).
    func request<T: Decodable>(
        _ path: String,
        method: String = "GET",
        token: String? = nil,
        body: [String: Any]? = nil
    ) async throws -> T {
        let data = try await perform(path, method: method, token: token, body: body)

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError(
                status: 0,
                message: "Máy chủ trả dữ liệu không đúng định dạng.",
                fieldErrors: [:]
            )
        }
    }

    /// Gọi endpoint không cần đọc body (vd `auth/revoke`).
    func requestVoid(
        _ path: String,
        method: String = "POST",
        token: String? = nil,
        body: [String: Any]? = nil
    ) async throws {
        _ = try await perform(path, method: method, token: token, body: body)
    }

    private func perform(
        _ path: String,
        method: String,
        token: String?,
        body: [String: Any]?
    ) async throws -> Data {
        let normalized = path.hasPrefix("/") ? path : "/" + path
        guard let url = URL(string: baseURL + normalized) else {
            throw APIError.network()
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let companyId {
            request.setValue(companyId, forHTTPHeaderField: "X-Company-Id")
            request.setValue(String(year), forHTTPHeaderField: "X-Year")
        }

        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            do {
                request.httpBody = try JSONSerialization.data(withJSONObject: body)
            } catch {
                throw APIError.network()
            }
        }

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch let urlError as URLError where urlError.code == .timedOut {
            throw APIError.timeout()
        } catch {
            throw APIError.network()
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.network()
        }

        if !(200..<300).contains(http.statusCode) {
            throw parseError(data: data, status: http.statusCode)
        }

        return data
    }

    /// Laravel trả `{ message, errors? }` — đọc ra để UI hiện nguyên văn tiếng Việt.
    private func parseError(data: Data, status: Int) -> APIError {
        var message = "Yêu cầu thất bại (HTTP \(status))"
        var fieldErrors: [String: [String]] = [:]

        if let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let serverMessage = object["message"] as? String, !serverMessage.isEmpty {
                message = serverMessage
            }
            if let errors = object["errors"] as? [String: [String]] {
                fieldErrors = errors
            }
        }

        return APIError(status: status, message: message, fieldErrors: fieldErrors)
    }

    // MARK: - Auth

    /**
     * POST /api/v1/auth/token
     *
     * Portal áp quy tắc **1 thiết bị = 1 token** — đăng nhập lại cùng
     * `device_name` sẽ thu hồi token cũ. Nên `deviceName` phải ỔN ĐỊNH.
     */
    func requestToken(email: String, password: String, deviceName: String) async throws
        -> SignInResponse
    {
        try await request(
            "/auth/token",
            method: "POST",
            body: [
                "email": email,
                "password": password,
                "device_name": deviceName,
            ]
        )
    }

    /**
     * POST /api/v1/auth/two-factor — bước 2 khi user đã bật 2FA.
     *
     * Gửi ĐÚNG MỘT trong `code` / `recovery_code`.
     */
    func verifyTwoFactor(challengeToken: String, code: String?, recoveryCode: String?)
        async throws -> SignInResponse
    {
        var body: [String: Any] = ["challenge_token": challengeToken]

        if let recoveryCode {
            body["recovery_code"] = recoveryCode
        } else {
            body["code"] = code ?? ""
        }

        return try await request("/auth/two-factor", method: "POST", body: body)
    }

    /// POST /api/v1/auth/revoke — thu hồi token hiện tại.
    func revokeToken(_ token: String) async throws {
        try await requestVoid("/auth/revoke", method: "POST", token: token)
    }

    /// GET /api/v1/me — nguồn duy nhất của context (công ty + năm).
    func fetchMe(token: String) async throws -> MeResponse.MeData {
        let response: MeResponse = try await request("/me", token: token)

        return response.data
    }

    // MARK: - Menu

    func fetchMenu(token: String) async throws -> MenuResponse {
        try await request("/system/menu", token: token)
    }

    func fetchMenuStats(token: String) async throws -> MenuStats {
        let response: MenuStatsResponse = try await request("/system/menu-stats", token: token)

        return response.data
    }

    // MARK: - Danh mục

    /**
     * Lấy toàn bộ danh mục theo endpoint trong config.
     *
     * Response bọc `{ data: [...] }` — giữ dạng `[String: Any]` để không phải
     * khai báo struct cho 11 danh mục khác nhau.
     */
    func fetchDict(token: String, endpoint: String) async throws -> [[String: Any]] {
        let data = try await perform(endpoint, method: "GET", token: token, body: nil)

        guard
            let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let items = root["data"] as? [[String: Any]]
        else {
            return []
        }

        return items
    }
}
