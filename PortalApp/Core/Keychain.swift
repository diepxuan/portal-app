/**
 * Lưu token trong Keychain — đúng chuẩn cho Bearer token.
 *
 * Vì sao Keychain chứ không UserDefaults: UserDefaults lưu dạng file plain text
 * trong container app, ai đọc được bản backup hoặc máy jailbreak là lấy được
 * token. Keychain được mã hoá và bảo vệ bởi Secure Enclave.
 *
 * `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`: token dùng được sau lần
 * mở khoá đầu tiên, KHÔNG rời sang máy khác qua iCloud Keychain.
 */

import Foundation
import Security

enum KeychainError: Error {
    case unexpectedStatus(OSStatus)
}

enum Keychain {
    private static let service = Bundle.main.bundleIdentifier ?? "com.diepxuan.portalapp"

    /// Đọc giá trị theo key. Trả nil nếu chưa có.
    static func get(_ key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }

        return String(data: data, encoding: .utf8)
    }

    /// Lưu giá trị — tạo mới nếu chưa có, cập nhật nếu đã có.
    static func set(_ key: String, _ value: String) throws {
        guard let data = value.data(using: .utf8) else {
            return
        }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]

        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]

        let status = SecItemAdd((query.merging(attributes) { _, new in new }) as CFDictionary, nil)

        if status == errSecDuplicateItem {
            let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)

            if updateStatus != errSecSuccess {
                throw KeychainError.unexpectedStatus(updateStatus)
            }

            return
        }

        if status != errSecSuccess {
            throw KeychainError.unexpectedStatus(status)
        }
    }

    /// Xoá — không báo lỗi nếu chưa có.
    static func delete(_ key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]

        SecItemDelete(query as CFDictionary)
    }
}
