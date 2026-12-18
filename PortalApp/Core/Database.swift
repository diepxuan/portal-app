/**
 * Lớp SQLite cho app — hạ tầng offline.
 *
 * Vì sao SQLite (không phải file JSON):
 * - `in/dict/indmvt` thật: **2.07 MB, 3.662 dòng x 16 field**
 * - `JSON.parse` 2MB tốn ~220ms trên iPhone; gõ 1 ký tự tìm kiếm = 250ms → giật
 * - SQLite có index: tìm kiếm ~5ms, sửa 1 dòng là UPDATE 1 dòng
 *
 * Mỗi công ty MỘT file database riêng (`portal_001.db`) — đổi công ty là đổi
 * file, không lẫn dữ liệu và không phải thêm `WHERE ma_cty` vào mọi query.
 *
 * Dùng SQLite3 C API có sẵn trong iOS (`import SQLite3`) — không thư viện ngoài,
 * không pod, không expo-sqlite.
 */

import Foundation
import SQLite3

/// Một kết nối SQLite tới file của một công ty.
final class Database {
    /// Mở DB của công ty (tạo file nếu chưa có) và chạy migration.
    ///
    /// Trả nil nếu không mở được — nơi gọi coi như "không có cache", KHÔNG crash.
    static func open(companyId: String?) -> Database? {
        let name = databaseName(companyId)
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(name).path

        var handle: OpaquePointer?
        if sqlite3_open_v2(path, &handle, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil)
            != SQLITE_OK
        {
            if handle != nil {
                sqlite3_close(handle)
            }
            return nil
        }

        let db = Database(handle: handle!)
        db.execute("PRAGMA journal_mode = WAL;")
        db.migrate()

        return db
    }

    private let handle: OpaquePointer
    private let queue = DispatchQueue(label: "portalapp.database")

    /// Schema version — TĂNG khi đổi cấu trúc bảng.
    static let schemaVersion = 2

    private init(handle: OpaquePointer) {
        self.handle = handle
    }

    deinit {
        sqlite3_close(handle)
    }

    // MARK: - Tên file

    /// Tên file database của một công ty. nil = chưa chọn công ty → DB mặc định.
    static func databaseName(_ companyId: String?) -> String {
        let safe = (companyId ?? "default").replacingOccurrences(
            of: "[^a-zA-Z0-9_-]",
            with: "_",
            options: .regularExpression
        )

        return "portal_\(safe).db"
    }

    // MARK: - Thực thi

    /// Chạy câu lệnh không trả dữ liệu (CREATE, DELETE, INSERT...).
    @discardableResult
    func execute(_ sql: String, _ params: [Any?] = []) -> Bool {
        queue.sync {
            var statement: OpaquePointer?
            guard sqlite3_prepare_v2(handle, sql, -1, &statement, nil) == SQLITE_OK else {
                return false
            }
            defer { sqlite3_finalize(statement) }

            bind(params, to: statement)

            return sqlite3_step(statement) == SQLITE_DONE
        }
    }

    /// Đọc nhiều dòng — mỗi dòng là mảng giá trị theo thứ tự cột.
    func rows(_ sql: String, _ params: [Any?] = []) -> [[Any?]] {
        queue.sync {
            var statement: OpaquePointer?
            guard sqlite3_prepare_v2(handle, sql, -1, &statement, nil) == SQLITE_OK else {
                return []
            }
            defer { sqlite3_finalize(statement) }

            bind(params, to: statement)

            var result: [[Any?]] = []
            let columnCount = sqlite3_column_count(statement)

            while sqlite3_step(statement) == SQLITE_ROW {
                var row: [Any?] = []
                row.reserveCapacity(Int(columnCount))

                for index in 0..<columnCount {
                    row.append(readColumn(statement, Int32(index)))
                }
                result.append(row)
            }

            return result
        }
    }

    /// Chạy một khối trong transaction — hoặc tất cả, hoặc không gì.
    ///
    /// Cần cho việc ghi 3.662 dòng danh mục: tắt app giữa lúc ghi sẽ không để
    /// lại bảng nửa vời.
    func transaction(_ body: () -> Void) {
        execute("BEGIN TRANSACTION;")
        body()
        execute("COMMIT;")
    }

    // MARK: - Bind / đọc

    private func bind(_ params: [Any?], to statement: OpaquePointer?) {
        for (offset, value) in params.enumerated() {
            let index = Int32(offset + 1)

            switch value {
            case let text as String:
                // SQLITE_TRANSIENT: SQLite phải sao chép chuỗi, vì Swift có thể
                // giải phóng bộ nhớ trước khi câu lệnh chạy xong.
                sqlite3_bind_text(statement, index, text, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
            case let number as Int:
                sqlite3_bind_int64(statement, index, Int64(number))
            case let number as Int64:
                sqlite3_bind_int64(statement, index, number)
            case let number as Double:
                sqlite3_bind_double(statement, index, number)
            case let flag as Bool:
                sqlite3_bind_int(statement, index, flag ? 1 : 0)
            default:
                sqlite3_bind_null(statement, index)
            }
        }
    }

    private func readColumn(_ statement: OpaquePointer?, _ index: Int32) -> Any? {
        switch sqlite3_column_type(statement, index) {
        case SQLITE_TEXT:
            return sqlite3_column_text(statement, index).map { String(cString: $0) }
        case SQLITE_INTEGER:
            return Int(sqlite3_column_int64(statement, index))
        case SQLITE_FLOAT:
            return sqlite3_column_double(statement, index)
        default:
            return nil
        }
    }

    // MARK: - Migration

    /// Tạo bảng nếu chưa có + chạy migration khi schema đổi.
    ///
    /// Mọi thay đổi phải idempotent (`IF NOT EXISTS`) để chạy lại không lỗi.
    private func migrate() {
        execute(
            """
            CREATE TABLE IF NOT EXISTS meta (
              key   TEXT PRIMARY KEY NOT NULL,
              value TEXT NOT NULL
            );
            """
        )

        let current =
            rows("SELECT value FROM meta WHERE key = ?", ["schema_version"])
            .first?
            .first as? String

        let version = current.flatMap { Int($0) } ?? 0

        if version >= Database.schemaVersion {
            return
        }

        transaction {
            // v1: menu + metadata đồng bộ
            if version < 1 {
                execute(
                    """
                    CREATE TABLE IF NOT EXISTS menu (
                      menuid      TEXT PRIMARY KEY NOT NULL,
                      name        TEXT NOT NULL,
                      parent_id   TEXT NOT NULL DEFAULT '',
                      depth       INTEGER NOT NULL DEFAULT 0,
                      is_active   INTEGER NOT NULL DEFAULT 1,
                      is_group    INTEGER NOT NULL DEFAULT 0,
                      dll_name    TEXT,
                      type        TEXT,
                      portal_json TEXT,
                      sort_order  INTEGER NOT NULL DEFAULT 0
                    );
                    """
                )
                execute("CREATE INDEX IF NOT EXISTS idx_menu_parent ON menu(parent_id);")
                execute("CREATE INDEX IF NOT EXISTS idx_menu_active ON menu(is_active);")
            }

            // v2: bảng generic cho MỌI danh mục
            if version < 2 {
                execute(
                    """
                    CREATE TABLE IF NOT EXISTS dict_entry (
                      dict_key    TEXT NOT NULL,
                      code        TEXT NOT NULL,
                      name        TEXT NOT NULL DEFAULT '',
                      ksd         INTEGER NOT NULL DEFAULT 0,
                      detail_json TEXT,
                      sort_order  INTEGER NOT NULL DEFAULT 0,
                      PRIMARY KEY (dict_key, code)
                    );
                    """
                )
                execute(
                    "CREATE INDEX IF NOT EXISTS idx_dict_list ON dict_entry(dict_key, ksd, sort_order);"
                )
                execute("CREATE INDEX IF NOT EXISTS idx_dict_name ON dict_entry(dict_key, name);")
            }

            execute(
                "INSERT INTO meta(key, value) VALUES(?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value",
                ["schema_version", String(Database.schemaVersion)]
            )
        }
    }

    // MARK: - Meta

    func getMeta(_ key: String) -> String? {
        rows("SELECT value FROM meta WHERE key = ?", [key]).first?.first as? String
    }

    func setMeta(_ key: String, _ value: String) {
        execute(
            "INSERT INTO meta(key, value) VALUES(?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value",
            [key, value]
        )
    }

    // MARK: - Đọc/ghi menu

    private struct MenuRow {
        let menuid: String
        let name: String
        let parentId: String
        let depth: Int
        let isActive: Bool
        let isGroup: Bool
        let dllName: String?
        let type: String?
        let portalJson: String?
    }

    /// Đọc toàn bộ menu và dựng lại cây.
    ///
    /// Cây dựng trong Swift sau khi đọc phẳng — đọc 665 dòng 1 lần nhanh hơn
    /// 665 query đệ quy.
    func readMenu() -> [MenuNode] {
        let data = rows(
            "SELECT menuid, name, parent_id, depth, is_active, is_group, dll_name, type, portal_json FROM menu ORDER BY sort_order ASC"
        )

        if data.isEmpty {
            return []
        }

        let decoder = JSONDecoder()

        // Đọc phẳng → map theo menuid, giữ nguyên thứ tự đã lưu.
        struct FlatNode {
            let parentId: String
            var node: MenuNode
        }

        var order: [String] = []
        var byId: [String: FlatNode] = [:]

        for row in data {
            let menuid = row[0] as? String ?? ""
            let portalJson = row[8] as? String

            var portal: MenuPortal?
            if let portalJson, let jsonData = portalJson.data(using: .utf8) {
                portal = try? decoder.decode(MenuPortal.self, from: jsonData)
            }

            order.append(menuid)
            byId[menuid] = FlatNode(
                parentId: row[2] as? String ?? "",
                node: MenuNode(
                    menuid: menuid,
                    name: row[1] as? String ?? "",
                    dllName: row[6] as? String,
                    type: row[7] as? String ?? "",
                    parentId: row[2] as? String ?? "",
                    depth: row[3] as? Int ?? 0,
                    isActive: (row[4] as? Int ?? 1) == 1,
                    hasChildren: false,
                    isGroup: (row[5] as? Int ?? 0) == 1,
                    portal: portal,
                    children: nil
                )
            )
        }

        // Gắn con vào cha. Cha không tồn tại (dữ liệu mồ côi) → coi là gốc,
        // KHÔNG bỏ mất node đó.
        var childrenOf: [String: [String]] = [:]
        var rootIds: [String] = []

        for id in order {
            guard let flat = byId[id] else { continue }

            if !flat.parentId.isEmpty, byId[flat.parentId] != nil {
                childrenOf[flat.parentId, default: []].append(id)
            } else {
                rootIds.append(id)
            }
        }

        // Dựng đệ quy: children lồng nhau đúng thứ tự hiển thị.
        func build(_ id: String) -> MenuNode {
            guard var node = byId[id]?.node else {
                return MenuNode(
                    menuid: id, name: "", dllName: nil, type: "", parentId: "",
                    depth: 0, isActive: true, hasChildren: false, isGroup: false,
                    portal: nil, children: nil
                )
            }

            if let children = childrenOf[id], !children.isEmpty {
                node.children = children.map { build($0) }
                node.hasChildren = true
            } else {
                node.children = nil
                node.hasChildren = false
            }

            return node
        }

        return rootIds.map { build($0) }
    }

    /// Lưu menu + thống kê — GHI ĐÈ toàn bộ trong 1 transaction.
    ///
    /// Ghi đè chứ không upsert: API trả toàn bộ cây mỗi lần, menu bị xoá ở Portal
    /// cũng phải mất ở app.
    func saveMenu(_ roots: [MenuNode], stats: MenuStats?) {
        var flat: [MenuNode] = []

        func flatten(_ node: MenuNode) {
            flat.append(node)
            node.children?.forEach { flatten($0) }
        }
        roots.forEach { flatten($0) }

        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase

        transaction {
            execute("DELETE FROM menu;")

            for (index, node) in flat.enumerated() {
                var portalJson: String?
                if let portal = node.portal, let data = try? encoder.encode(portal) {
                    portalJson = String(data: data, encoding: .utf8)
                }

                execute(
                    """
                    INSERT INTO menu (menuid, name, parent_id, depth, is_active, is_group, dll_name, type, portal_json, sort_order)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    [
                        node.menuid,
                        node.name,
                        node.parentId,
                        node.depth,
                        node.isActive ? 1 : 0,
                        node.isGroup ? 1 : 0,
                        node.dllName,
                        node.type,
                        portalJson,
                        index,
                    ]
                )
            }

            if let stats, let data = try? encoder.encode(stats),
                let json = String(data: data, encoding: .utf8)
            {
                setMeta("menu_stats", json)
            }

            setMeta("menu_last_sync", String(Date().timeIntervalSince1970 * 1000))
        }
    }

    /// Thống kê menu đã lưu. nil nếu chưa có.
    func readMenuStats() -> MenuStats? {
        guard let raw = getMeta("menu_stats"), let data = raw.data(using: .utf8) else {
            return nil
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        return try? decoder.decode(MenuStats.self, from: data)
    }

    /// Menu đã cũ chưa (quá 24 giờ) hoặc chưa đồng bộ.
    func isMenuStale() -> Bool {
        guard let raw = getMeta("menu_last_sync"), let last = Double(raw) else {
            return true
        }

        let elapsed = Date().timeIntervalSince1970 * 1000 - last

        return elapsed > 24 * 60 * 60 * 1000
    }

    // MARK: - Đọc/ghi danh mục

    /// Đọc một trang danh mục.
    func readDict(
        key: String,
        hasKsd: Bool,
        offset: Int = 0,
        onlyActive: Bool = true,
        pageSize: Int = 50
    ) -> [DictRow] {
        var sql = "SELECT code, name, ksd, detail_json FROM dict_entry WHERE dict_key = ?"
        if onlyActive && hasKsd {
            sql += " AND ksd = 0"
        }
        sql += " ORDER BY sort_order ASC LIMIT ? OFFSET ?"

        return dictRows(rows(sql, [key, pageSize, offset]))
    }

    /// Tìm theo mã HOẶC tên.
    func searchDict(
        key: String,
        hasKsd: Bool,
        keyword: String,
        onlyActive: Bool = true,
        limit: Int = 50
    ) -> [DictRow] {
        let term = "%\(keyword.trimmingCharacters(in: .whitespaces))%"

        var sql = "SELECT code, name, ksd, detail_json FROM dict_entry WHERE dict_key = ?"
        if onlyActive && hasKsd {
            sql += " AND ksd = 0"
        }
        sql += " AND (code LIKE ? OR name LIKE ?) ORDER BY sort_order ASC LIMIT ?"

        return dictRows(rows(sql, [key, term, term, limit]))
    }

    /// Đếm số dòng đang dùng của một danh mục.
    func countDict(key: String, hasKsd: Bool, onlyActive: Bool = true) -> Int {
        var sql = "SELECT COUNT(*) FROM dict_entry WHERE dict_key = ?"
        if onlyActive && hasKsd {
            sql += " AND ksd = 0"
        }

        return (rows(sql, [key]).first?.first as? Int) ?? 0
    }

    /// Lưu toàn bộ danh mục — GHI ĐÈ phần của `key` trong 1 transaction.
    func saveDict(
        key: String,
        hasKsd: Bool,
        codeField: String,
        nameField: String,
        items: [[String: Any]]
    ) {
        transaction {
            execute("DELETE FROM dict_entry WHERE dict_key = ?;", [key])

            for (index, item) in items.enumerated() {
                let code = stringValue(item[codeField])

                // Dòng không có mã thì bỏ — không thể là khoá chính.
                if code.isEmpty {
                    continue
                }

                let name = stringValue(item[nameField])

                // Quy ước Portal: ksd = true nghĩa là BỊ KHOÁ → lưu 1.
                let locked = hasKsd && (item["ksd"] as? Bool ?? false)

                var detailJson: String?
                if let data = try? JSONSerialization.data(withJSONObject: item) {
                    detailJson = String(data: data, encoding: .utf8)
                }

                execute(
                    """
                    INSERT INTO dict_entry (dict_key, code, name, ksd, detail_json, sort_order)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """,
                    [key, code, name, locked ? 1 : 0, detailJson, index]
                )
            }

            setMeta("dict_last_sync:\(key)", String(Date().timeIntervalSince1970 * 1000))
        }
    }

    /// Danh mục đã cũ chưa (quá 24 giờ) hoặc chưa đồng bộ.
    func isDictStale(key: String) -> Bool {
        guard let raw = getMeta("dict_last_sync:\(key)"), let last = Double(raw) else {
            return true
        }

        let elapsed = Date().timeIntervalSince1970 * 1000 - last

        return elapsed > 24 * 60 * 60 * 1000
    }

    func lastSyncedAt(key: String) -> Date? {
        guard let raw = getMeta("dict_last_sync:\(key)"), let last = Double(raw) else {
            return nil
        }

        return Date(timeIntervalSince1970: last / 1000)
    }

    private func dictRows(_ data: [[Any?]]) -> [DictRow] {
        data.map { row in
            let code = row[0] as? String ?? ""
            let name = row[1] as? String ?? ""
            let ksd = row[2] as? Int ?? 0
            let json = row[3] as? String

            var detail: [String: Any] = [:]
            if let json, let data = json.data(using: .utf8),
                let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            {
                detail = object
            }

            return DictRow(
                code: code,
                name: name,
                // ksd = 0 là đang sử dụng.
                isActive: ksd == 0,
                detail: detail
            )
        }
    }

    private func stringValue(_ value: Any?) -> String {
        switch value {
        case let text as String:
            return text
        case let number as NSNumber:
            return number.stringValue
        default:
            return ""
        }
    }
}
