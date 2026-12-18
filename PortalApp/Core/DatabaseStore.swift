/**
 * Giữ kết nối SQLite theo công ty — mỗi công ty một file `portal_001.db`.
 *
 * Đổi công ty = đóng DB cũ, mở DB mới. Không lẫn dữ liệu, không cần điều kiện
 * `WHERE ma_cty` trong mọi query.
 */

import Foundation

@MainActor
final class DatabaseStore {
    static let shared = DatabaseStore()

    private var databases: [String: Database] = [:]

    private init() {}

    /// DB của công ty hiện tại (mở nếu chưa có).
    func database(companyId: String?) -> Database? {
        let name = Database.databaseName(companyId)

        if let existing = databases[name] {
            return existing
        }

        guard let db = Database.open(companyId: companyId) else {
            return nil
        }

        databases[name] = db

        return db
    }

    /// Đóng DB của một công ty (khi đổi công ty).
    func close(_ companyId: String?) {
        let name = Database.databaseName(companyId)
        databases.removeValue(forKey: name)
    }

    /// Đóng toàn bộ (khi đăng xuất).
    func closeAll() {
        databases.removeAll()
    }
}
