/**
 * Màn hình danh mục GENERIC — dùng chung cho 11 danh mục.
 *
 * Không viết 11 màn riêng: mọi danh mục có cùng thao tác (liệt kê, tìm, lọc
 * `ksd`, xem chi tiết). Khác nhau chỉ ở `DictConfig`.
 *
 * QUY ƯỚC `ksd` (Portal `docs/PROJECT_CONVENTIONS.md` §1):
 *   ksd = 0 → ĐANG SỬ DỤNG · ksd = 1 → BỊ KHOÁ
 */

import SwiftUI

struct DictListView: View {
    let config: DictConfig

    @EnvironmentObject private var session: SessionStore

    @State private var items: [DictRow] = []
    @State private var total = 0
    @State private var loading = true
    @State private var syncing = false
    @State private var error: String?
    @State private var search = ""
    @State private var selected: DictRow?

    /// Số dòng mỗi trang.
    private let pageSize = 50

    var body: some View {
        VStack(spacing: 0) {
            headerPanel
            content
        }
        .background(Tokens.Color.neutral)
        .navigationBarBackButtonHidden(true)
        .task(id: session.token) {
            await initialize()
        }
        .task(id: search) {
            let keyword = search.trimmingCharacters(in: .whitespaces)

            // Xoá từ khoá → phải quay lại danh sách đầy đủ.
            // Thiếu nhánh này thì danh sách kẹt ở kết quả tìm cuối cùng.
            if keyword.isEmpty {
                await reloadFirstPage()
                return
            }

            // Debounce 300ms: không query mỗi ký tự.
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            await searchLocal(keyword)
        }
        .sheet(item: $selected) { row in
            DictDetailSheet(config: config, row: row)
        }
    }

    // MARK: - Header

    private var headerPanel: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                Text(config.title)
                    .font(.system(size: Tokens.FontSize.xl, weight: .semibold))
                    .foregroundColor(Tokens.Color.onSurface)

                Text(summary)
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.secondary)
            }

            HStack(spacing: Tokens.Spacing.sm) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Tokens.Color.secondary)
                TextField("Tìm theo mã hoặc tên", text: $search)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            .padding(.horizontal, Tokens.Spacing.md)
            .padding(.vertical, Tokens.Spacing.sm)
            .background(Tokens.Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: Tokens.Radius.md)
                    .stroke(Tokens.Color.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))

            if syncing {
                HStack(spacing: Tokens.Spacing.sm) {
                    ProgressView()
                    Text("Đang tải danh mục…")
                        .font(.system(size: Tokens.FontSize.xs))
                        .foregroundColor(Tokens.Color.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Tokens.Spacing.lg)
        .padding(.top, Tokens.Spacing.sm)
        .padding(.bottom, Tokens.Spacing.md)
    }

    private var summary: String {
        let keyword = search.trimmingCharacters(in: .whitespaces)
        if !keyword.isEmpty {
            return "\(items.count) kết quả cho \"\(keyword)\""
        }

        let formatted = NumberFormatter.localizedString(from: NSNumber(value: total), number: .decimal)

        return config.hasKsd ? "\(formatted) đang sử dụng" : "\(formatted) bản ghi"
    }

    // MARK: - Nội dung

    @ViewBuilder
    private var content: some View {
        if loading {
            centered {
                ProgressView()
                Text("Đang đọc dữ liệu…")
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.secondary)
            }
        } else if let error {
            centered {
                Text(error)
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.error)
                    .multilineTextAlignment(.center)
                Button("Thử lại") {
                    Task { await initialize() }
                }
                .font(.system(size: Tokens.FontSize.sm, weight: .medium))
            }
        } else if items.isEmpty {
            centered {
                Text("Không có dữ liệu phù hợp.")
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.secondary)
            }
        } else {
            List {
                ForEach(items) { row in
                    Button {
                        selected = row
                    } label: {
                        rowView(row)
                    }
                    .buttonStyle(.plain)
                    .listRowSeparator(.visible)
                    .onAppear {
                        if row.id == items.last?.id, search.trimmingCharacters(in: .whitespaces).isEmpty {
                            Task { await loadPage(offset: items.count) }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .background(Tokens.Color.neutral)
        }
    }

    private func rowView(_ row: DictRow) -> some View {
        let side = config.sideField.flatMap { row.detail[$0] }.map { stringValue($0) } ?? ""

        return HStack(spacing: Tokens.Spacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.code)
                    .font(.system(size: Tokens.FontSize.sm, weight: .medium, design: .monospaced))
                    .foregroundColor(Tokens.Color.onSurface)
                    .lineLimit(1)

                Text(row.name.isEmpty ? "—" : row.name)
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.secondary)
                    .lineLimit(2)
            }

            Spacer()

            if !side.isEmpty {
                Text(side)
                    .font(.system(size: Tokens.FontSize.xs))
                    .foregroundColor(Tokens.Color.secondary)
            }

            Text("›")
                .font(.system(size: Tokens.FontSize.lg))
                .foregroundColor(Tokens.Color.secondary)
        }
        .padding(.vertical, Tokens.Spacing.xs)
    }

    @ViewBuilder
    private func centered<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(spacing: Tokens.Spacing.md) {
            content()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Tokens.Spacing.lg)
    }

    // MARK: - Dữ liệu

    /// Khởi tạo: mở DB, đọc trang đầu, đồng bộ nếu cũ.
    private func initialize() async {
        guard let token = session.token else { return }

        guard let db = DatabaseStore.shared.database(companyId: session.companyId) else {
            // Không có DB → dùng API trực tiếp, không crash.
            await loadFromAPI(token: token)
            return
        }

        total = db.countDict(key: config.key, hasKsd: config.hasKsd)
        items = db.readDict(key: config.key, hasKsd: config.hasKsd, pageSize: pageSize)
        loading = false

        // Chưa có cache → phải tải (lần đầu). Có cache → đồng bộ nền.
        let empty = total == 0
        if empty {
            syncing = true
        }

        if empty || db.isDictStale(key: config.key) {
            do {
                let fetched = try await APIClient.shared.fetchDict(
                    token: token,
                    endpoint: config.endpoint
                )

                db.saveDict(
                    key: config.key,
                    hasKsd: config.hasKsd,
                    codeField: config.codeField,
                    nameField: config.nameField,
                    items: fetched
                )

                total = db.countDict(key: config.key, hasKsd: config.hasKsd)
                items = db.readDict(key: config.key, hasKsd: config.hasKsd, pageSize: pageSize)
                error = nil
            } catch {
                // Có cache rồi → giữ cache, không báo lỗi gay gắt.
                if empty {
                    self.error = (error as? APIError)?.message
                        ?? "Không tải được danh mục. Kiểm tra kết nối."
                }
            }
        }

        syncing = false
    }

    private func loadFromAPI(token: String) async {
        syncing = true

        do {
            let fetched = try await APIClient.shared.fetchDict(token: token, endpoint: config.endpoint)
            items = fetched.map { item in
                DictRow(
                    code: stringValue(item[config.codeField]),
                    name: stringValue(item[config.nameField]),
                    isActive: item["ksd"] as? Bool != true,
                    detail: item
                )
            }
            total = items.count
            error = nil
        } catch {
            self.error = (error as? APIError)?.message
                ?? "Không tải được danh mục. Kiểm tra kết nối."
        }

        loading = false
        syncing = false
    }

    /// Đọc thêm một trang khi cuộn tới đáy.
    private func loadPage(offset: Int) async {
        guard let db = DatabaseStore.shared.database(companyId: session.companyId) else {
            return
        }

        let next = db.readDict(
            key: config.key,
            hasKsd: config.hasKsd,
            offset: offset,
            pageSize: pageSize
        )

        guard !next.isEmpty else { return }

        items.append(contentsOf: next)
    }

    /// Nạp lại trang đầu (khi xoá từ khoá tìm kiếm).
    private func reloadFirstPage() async {
        guard let db = DatabaseStore.shared.database(companyId: session.companyId) else {
            return
        }

        items = db.readDict(key: config.key, hasKsd: config.hasKsd, pageSize: pageSize)
    }

    /// Tìm trong SQLite — index + LIKE, ~5ms cho 3.662 dòng.
    private func searchLocal(_ keyword: String) async {
        guard let db = DatabaseStore.shared.database(companyId: session.companyId) else {
            return
        }

        items = db.searchDict(
            key: config.key,
            hasKsd: config.hasKsd,
            keyword: keyword,
            limit: pageSize
        )
        loading = false
    }

    private func stringValue(_ value: Any?) -> String {
        switch value {
        case let text as String:
            return text
        case let number as NSNumber:
            return number.stringValue
        case .some(let other):
            return String(describing: other)
        case .none:
            return ""
        }
    }
}

/// Bottom sheet chi tiết — dựng dòng từ `config.details`.
private struct DictDetailSheet: View {
    let config: DictConfig
    let row: DictRow
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(config.details) { field in
                    VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                        Text(field.label)
                            .font(.system(size: Tokens.FontSize.xs))
                            .foregroundColor(Tokens.Color.secondary)

                        Text(format(field))
                            .font(.system(
                                size: Tokens.FontSize.sm,
                                weight: .medium,
                                design: field.mono ? .monospaced : .default
                            ))
                            .foregroundColor(Tokens.Color.onSurface)
                    }
                    .padding(.vertical, 2)
                }
            }
            .listStyle(.plain)
            .navigationTitle(row.name.isEmpty ? row.code : row.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { dismiss() }
                }
            }
        }
    }

    /// Đọc giá trị theo `path` (lồng `a.b`), định dạng theo `field`.
    private func format(_ field: DictDetailField) -> String {
        var current: Any? = row.detail

        for key in field.path.split(separator: ".") {
            if let object = current as? [String: Any] {
                current = object[String(key)]
            } else {
                current = nil
                break
            }
        }

        switch current {
        case .none:
            return "—"
        case .some(let value) where value is NSNull:
            return "—"
        case let value as Bool where field.bool:
            return value ? "Có" : "Không"
        case let value as Double where field.number:
            return NumberFormatter.localizedString(from: NSNumber(value: value), number: .decimal)
        case let value as Int where field.number:
            return NumberFormatter.localizedString(from: NSNumber(value: value), number: .decimal)
        case let value as String:
            return value.isEmpty ? "—" : value
        case .some(let value):
            return String(describing: value)
        }
    }
}
