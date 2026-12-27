/**
 * Màn hình nghiệp vụ GENERIC — một renderer dùng chung cho mọi màn Portal API V1.
 *
 * Metadata màn hình (endpoint, cột, bộ lọc, nhãn tiếng Việt) được sinh từ
 * mã nguồn Portal bởi `scripts/gen_portal_meta.py` → `PortalScreens.generated.swift`.
 *
 * Hành vi theo đúng API Portal:
 * - `dict` (danh mục): `GET {endpoint}` trả `{ data: [...] }` — tải một lần,
 *   tìm LOCAL trên toàn bộ dòng (chạy được không cần gọi lại mạng).
 * - `vch` (chứng từ) / `rpt` (báo cáo) / `proc` (xử lý): `GET {endpoint}` trả
 *   `{ data, columns, meta }` — bảng cột động, phân trang server.
 * - `hasShow`: bấm dòng gọi `GET {endpoint}/{id}` lấy chi tiết đầy đủ.
 * - `hasDetails`: gọi thêm `GET {endpoint}/{id}/details` cho dòng chi tiết.
 *
 * KHÔNG tự đặt tên cột/nhãn: mọi nhãn lấy từ view/form Portal qua metadata;
 * cột nào Portal không có nhãn thì hiện tên cột thô.
 */

import SwiftUI

/// Đích điều hướng tới một màn sinh từ Portal API V1.
struct PortalScreenTarget: Hashable {
    let meta: PortalScreenMeta
    /// Tên màn — lấy từ tên menu SimbaERP (tiếng Việt, do Portal trả).
    let title: String
}

struct PortalScreenView: View {
    let target: PortalScreenTarget

    @EnvironmentObject private var session: SessionStore

    @State private var rows: [[String: Any]] = []
    @State private var columns: [String] = []
    @State private var total: Int?
    @State private var page = 1
    @State private var lastPage = 1
    @State private var loading = true
    @State private var loadingPage = false
    @State private var error: String?
    @State private var search = ""
    /// Từ khoá đã gửi lên server lần gần nhất — để `.task(id: search)` không
    /// gọi tải lại ngay khi màn vừa mở (lúc đó `search` vẫn rỗng).
    @State private var appliedSearch = ""
    @State private var filters: [String: String] = [:]
    @State private var showFilterSheet = false
    @State private var selected: PortalSelectedRow?

    /// Danh mục có phân trang server (vd `po.dict.podmgiamua` ~13.858 dòng).
    /// Mặc định danh mục tải hết một lần; chỉ bật khi API trả `meta.last_page`.
    @State private var dictPaginates = false

    private var meta: PortalScreenMeta { target.meta }
    private var isDict: Bool { meta.kind == "dict" }
    private var hasSearchParam: Bool { meta.filters.contains("search") }

    /// Đổi token / công ty / năm thì phải tải lại — dữ liệu kế toán theo
    /// công ty và năm, giữ dữ liệu cũ là hiển thị SAI số liệu.
    private var contextKey: String {
        "\(session.token ?? "")|\(session.companyId ?? "")|\(session.year)"
    }

    /// Khoá lọc đưa vào sheet — BỎ `search` vì đã có ô tìm riêng ở đầu màn,
    /// để lại thì người dùng thấy hai chỗ cùng một tham số.
    private var sheetFilterKeys: [String] {
        meta.filters.filter { $0 != "search" }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .background(Tokens.Color.neutral)
        .navigationBarBackButtonHidden(true)
        .task(id: contextKey) {
            await reload(reset: true)
        }
        .task(id: search) {
            // Chỉ màn tìm phía SERVER mới cần gọi lại khi gõ. Danh mục không
            // phân trang thì tìm LOCAL (filteredDictRows) — gõ tới đâu lọc tới đó.
            guard hasSearchParam else { return }
            if isDict, !dictPaginates { return }

            let keyword = search.trimmingCharacters(in: .whitespaces)
            // Màn vừa mở: `search` rỗng, `.task(id: contextKey)` đã tải rồi.
            guard keyword != appliedSearch else { return }

            try? await Task.sleep(nanoseconds: 400_000_000)
            guard !Task.isCancelled else { return }
            await reload(reset: true)
        }
        .sheet(item: $selected) { item in
            PortalDetailSheet(meta: meta, title: target.title, row: item.data)
        }
        .sheet(isPresented: $showFilterSheet) {
            PortalFilterSheet(
                title: target.title,
                meta: meta,
                filters: $filters,
                onApply: { Task { await reload(reset: true) } }
            )
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            BackButton()

            VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                Text(target.title)
                    .font(.system(size: Tokens.FontSize.xl, weight: .semibold))
                    .foregroundColor(Tokens.Color.onSurface)

                Text(summary)
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.secondary)
            }

            if isDict || hasSearchParam {
                searchField
            }

            // Danh mục cũng có bộ lọc GET thật (vd `san_pham`, `ma_nt`,
            // `module_id`) — có thì vẫn phải mở được, không chỉ chứng từ/báo cáo.
            if !sheetFilterKeys.isEmpty {
                filterButton
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Tokens.Spacing.lg)
        .padding(.top, Tokens.Spacing.sm)
        .padding(.bottom, Tokens.Spacing.md)
    }

    private var searchField: some View {
        HStack(spacing: Tokens.Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Tokens.Color.secondary)
            TextField("Tìm theo mã hoặc tên", text: $search)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .onSubmit {
                    guard !isDict, hasSearchParam else { return }
                    Task { await reload(reset: true) }
                }
        }
        .padding(.horizontal, Tokens.Spacing.md)
        .padding(.vertical, Tokens.Spacing.sm)
        .background(Tokens.Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: Tokens.Radius.md)
                .stroke(Tokens.Color.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
    }

    private var filterButton: some View {
        Button {
            showFilterSheet = true
        } label: {
            HStack(spacing: Tokens.Spacing.sm) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                Text(filterButtonTitle)
                    .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                Spacer()
                Text("›")
                    .font(.system(size: Tokens.FontSize.lg))
            }
            .foregroundColor(Tokens.Color.primary)
            .padding(.horizontal, Tokens.Spacing.md)
            .padding(.vertical, Tokens.Spacing.sm)
            .background(Tokens.Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: Tokens.Radius.md)
                    .stroke(Tokens.Color.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
        }
        .buttonStyle(.plain)
    }

    private var filterButtonTitle: String {
        let count = filters.values.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count
        return count == 0 ? "Bộ lọc" : "Bộ lọc (\(count))"
    }

    private var summary: String {
        let keyword = search.trimmingCharacters(in: .whitespaces)
        let formatted = NumberFormatter.localizedString(
            from: NSNumber(value: total ?? rows.count),
            number: .decimal
        )

        // Danh mục tải hết một lần → tìm LOCAL, đếm đúng số dòng khớp.
        // Danh mục phân trang server → kết quả tìm nằm ở server, phải dùng
        // `total` của server chứ không đếm trang hiện tại.
        if !keyword.isEmpty, isDict, !dictPaginates {
            return "\(filteredDictRows.count) kết quả cho \"\(keyword)\""
        }

        if lastPage > 1 {
            return "\(formatted) bản ghi · trang \(page)/\(lastPage)"
        }

        return "\(formatted) bản ghi"
    }

    // MARK: - Nội dung

    @ViewBuilder
    private var content: some View {
        if loading {
            centered {
                ProgressView()
                Text("Đang tải dữ liệu…")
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
                    Task { await reload(reset: true) }
                }
                .font(.system(size: Tokens.FontSize.sm, weight: .medium))
            }
        } else if isDict {
            dictContent
        } else {
            tableContent
        }
    }

    @ViewBuilder
    private var dictContent: some View {
        let visible = filteredDictRows

        if visible.isEmpty {
            centered {
                Text("Không có dữ liệu phù hợp.")
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.secondary)
            }
        } else {
            VStack(spacing: 0) {
                List {
                    ForEach(Array(visible.enumerated()), id: \.offset) { _, row in
                        Button {
                            selected = PortalSelectedRow(data: row)
                        } label: {
                            dictRowView(row)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.plain)
                .background(Tokens.Color.neutral)

                // Danh mục phân trang server (vd `po.dict.podmgiamua`) — thiếu
                // thanh này thì chỉ xem được trang 1 mà không biết còn trang.
                if dictPaginates {
                    paginationBar
                }
            }
        }
    }

    private var filteredDictRows: [[String: Any]] {
        // Danh mục phân trang server: kết quả đã được server lọc theo `search`,
        // lọc lại trên trang hiện tại sẽ làm mất dòng của trang khác.
        if dictPaginates { return rows }

        let keyword = search.trimmingCharacters(in: .whitespaces).lowercased()
        guard !keyword.isEmpty else { return rows }

        return rows.filter { row in
            row.values.contains { value in
                PortalValueFormat.text(value).lowercased().contains(keyword)
            }
        }
    }

    private func dictRowView(_ row: [String: Any]) -> some View {
        let idKey = dictIdKey(row)
        let code = PortalValueFormat.display(idKey, row[idKey])
        let nameKey = dictNameKey(row, idKey: idKey)
        let name = nameKey.map { PortalValueFormat.text(row[$0]) } ?? ""
        let sideKey = meta.fields.first { $0 != idKey && $0 != nameKey }
        let side = sideKey.map { PortalValueFormat.text(row[$0]) } ?? ""

        return HStack(spacing: Tokens.Spacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(code)
                    .font(.system(size: Tokens.FontSize.sm, weight: .medium, design: .monospaced))
                    .foregroundColor(Tokens.Color.onSurface)
                    .lineLimit(1)

                if !name.isEmpty, name != "—" {
                    Text(name)
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            if !side.isEmpty, side != "—" {
                Text(side)
                    .font(.system(size: Tokens.FontSize.xs))
                    .foregroundColor(Tokens.Color.secondary)
                    .lineLimit(1)
            }

            Text("›")
                .font(.system(size: Tokens.FontSize.lg))
                .foregroundColor(Tokens.Color.secondary)
        }
        .padding(.vertical, Tokens.Spacing.xs)
    }

    private func dictIdKey(_ row: [String: Any]) -> String {
        if let idField = meta.idField, row[idField] != nil {
            return idField
        }

        return meta.fields.first { row[$0] != nil } ?? row.keys.sorted().first ?? ""
    }

    private func dictNameKey(_ row: [String: Any], idKey: String) -> String? {
        if let nameKey = meta.fields.first(where: {
            $0 != idKey && $0.lowercased().hasPrefix("ten_") && row[$0] != nil
        }) {
            return nameKey
        }

        return meta.fields.first { $0 != idKey && row[$0] != nil }
            ?? row.keys.sorted().first { $0 != idKey }
    }

    // MARK: - Bảng cột động (chứng từ / báo cáo / xử lý)

    private var tableColumns: [String] {
        if !columns.isEmpty { return columns }
        if let first = rows.first {
            return PortalValueFormat.orderedKeys(of: first, preferred: meta.fields)
        }
        return meta.fields
    }

    @ViewBuilder
    private var tableContent: some View {
        if rows.isEmpty {
            centered {
                Text("Không có dữ liệu.")
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.secondary)
            }
        } else {
            let cols = tableColumns

            VStack(spacing: 0) {
                ScrollView([.horizontal, .vertical]) {
                    VStack(alignment: .leading, spacing: 0) {
                        tableHeader(cols)
                        Divider()

                        LazyVStack(alignment: .leading, spacing: 0) {
                            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                                Button {
                                    selected = PortalSelectedRow(data: row)
                                } label: {
                                    tableRow(cols, row: row)
                                }
                                .buttonStyle(.plain)
                                Divider()
                            }
                        }
                    }
                }

                paginationBar
            }
        }
    }

    private func tableHeader(_ cols: [String]) -> some View {
        HStack(spacing: 0) {
            ForEach(cols, id: \.self) { column in
                Text(PortalScreens.fieldLabel(column, module: meta.module))
                    .font(.system(size: Tokens.FontSize.xs, weight: .semibold))
                    .foregroundColor(Tokens.Color.secondary)
                    .lineLimit(1)
                    .padding(.horizontal, Tokens.Spacing.sm)
                    .padding(.vertical, Tokens.Spacing.sm)
                    .frame(width: columnWidth(column, cols: cols), alignment: .leading)
            }
        }
        .background(Tokens.Color.surface)
    }

    private func tableRow(_ cols: [String], row: [String: Any]) -> some View {
        HStack(spacing: 0) {
            ForEach(cols, id: \.self) { column in
                Text(PortalValueFormat.display(column, row[column]))
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.onSurface)
                    .lineLimit(1)
                    .padding(.horizontal, Tokens.Spacing.sm)
                    .padding(.vertical, Tokens.Spacing.sm)
                    .frame(width: columnWidth(column, cols: cols), alignment: .leading)
            }
        }
        .contentShape(Rectangle())
    }

    /// Độ rộng cột: theo nhãn + vài giá trị mẫu, kẹp trong khoảng đọc được.
    private func columnWidth(_ column: String, cols: [String]) -> CGFloat {
        let label = PortalScreens.fieldLabel(column, module: meta.module)
        var chars = label.count

        for row in rows.prefix(20) {
            chars = max(chars, PortalValueFormat.text(row[column]).count)
        }

        let width = CGFloat(min(chars, 32)) * 7.5 + 24
        return min(max(width, 88), 260)
    }

    @ViewBuilder
    private var paginationBar: some View {
        if lastPage > 1 || loadingPage {
            HStack(spacing: Tokens.Spacing.md) {
                Button("Trang trước") {
                    goToPage(page - 1)
                }
                .disabled(page <= 1 || loadingPage)
                .font(.system(size: Tokens.FontSize.sm, weight: .medium))

                if loadingPage {
                    ProgressView()
                } else {
                    Text("Trang \(page)/\(lastPage)")
                        .font(.system(size: Tokens.FontSize.xs))
                        .foregroundColor(Tokens.Color.secondary)
                }

                Button("Trang sau") {
                    goToPage(page + 1)
                }
                .disabled(page >= lastPage || loadingPage)
                .font(.system(size: Tokens.FontSize.sm, weight: .medium))
            }
            .padding(.horizontal, Tokens.Spacing.lg)
            .padding(.vertical, Tokens.Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(Tokens.Color.surface)
        }
    }

    // MARK: - Tải dữ liệu

    private func reload(reset: Bool) async {
        guard let token = session.token else { return }

        if reset {
            loading = true
            page = 1
            columns = []
        } else {
            loadingPage = true
        }

        error = nil

        var query: [String: String] = [:]

        // Bộ lọc dùng chung cho cả danh mục (13 danh mục có tham số lọc GET
        // thật, vd `san_pham`) lẫn chứng từ / báo cáo / xử lý.
        for (key, value) in filters {
            let trimmed = value.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty {
                query[key] = trimmed
            }
        }

        if isDict {
            // Danh mục: mặc định tải hết một lần, tìm LOCAL. CHỈ khi API trả
            // `meta` (vd `po.dict.podmgiamua` ~13.858 dòng, BẮT BUỘC phân
            // trang) mới gửi `page` + `search` lên server.
            if dictPaginates {
                query["page"] = String(page)
                if hasSearchParam {
                    let keyword = search.trimmingCharacters(in: .whitespaces)
                    if !keyword.isEmpty {
                        query["search"] = keyword
                    }
                }
            }
        } else {
            if hasSearchParam {
                let keyword = search.trimmingCharacters(in: .whitespaces)
                if !keyword.isEmpty {
                    query["search"] = keyword
                }
            }

            query["page"] = String(page)
        }

        do {
            let result = try await APIClient.shared.fetchPortalList(
                token: token,
                endpoint: meta.endpoint,
                query: query
            )

            rows = result.rows
            columns = result.columns
            total = result.total ?? result.rows.count
            lastPage = result.lastPage ?? 1
            if let current = result.currentPage {
                page = current
            }

            // API trả `meta` → danh mục này phân trang phía server.
            if isDict, result.lastPage != nil {
                dictPaginates = true
            }

            appliedSearch = search.trimmingCharacters(in: .whitespaces)
        } catch {
            self.error = (error as? APIError)?.message
                ?? "Không tải được dữ liệu. Kiểm tra kết nối."
        }

        loading = false
        loadingPage = false
    }

    private func goToPage(_ next: Int) {
        guard next >= 1, next <= lastPage, !loadingPage else { return }
        page = next
        Task { await reload(reset: false) }
    }

    @ViewBuilder
    private func centered<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(spacing: Tokens.Spacing.md) {
            content()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Tokens.Spacing.lg)
    }
}

/// Dòng được chọn để mở sheet chi tiết — bọc để dùng `.sheet(item:)`.
private struct PortalSelectedRow: Identifiable {
    let id = UUID()
    let data: [String: Any]
}

// MARK: - Sheet bộ lọc

/**
 * Bộ lọc động theo tham số API của màn (sinh từ Query Portal).
 *
 * Tham số nào Portal có `<select>` cố định thì hiện lựa chọn; còn lại nhập
 * text. KHÔNG tự điền giá trị mặc định — Portal API tự quyết mặc định.
 */
private struct PortalFilterSheet: View {
    let title: String
    let meta: PortalScreenMeta
    @Binding var filters: [String: String]
    let onApply: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: [String: String] = [:]

    var body: some View {
        NavigationStack {
            List {
                // BỎ `search` — đã có ô tìm riêng ở đầu màn; để lại thì có hai
                // chỗ cùng điều khiển một tham số.
                ForEach(meta.filters.filter { $0 != "search" }, id: \.self) { key in
                    filterRow(key)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Bộ lọc — \(title)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Áp dụng") { apply() }
                }
            }
            .onAppear {
                if draft.isEmpty {
                    draft = filters
                }
            }
        }
    }

    private var labelFor: (String) -> String {
        { key in PortalScreens.filterLabel(key, module: meta.module) }
    }

    @ViewBuilder
    private func filterRow(_ key: String) -> some View {
        let label = labelFor(key)
        let options = PortalScreens.filterOptions(key, module: meta.module)

        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text(label)
                .font(.system(size: Tokens.FontSize.xs, weight: .medium))
                .foregroundColor(Tokens.Color.secondary)

            if options.isEmpty {
                TextField("Nhập \(label.lowercased())", text: binding(key))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .font(.system(size: Tokens.FontSize.sm))
                    .padding(.horizontal, Tokens.Spacing.md)
                    .padding(.vertical, Tokens.Spacing.sm)
                    .background(Tokens.Color.neutral)
                    .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
            } else {
                Menu {
                    Button("— Tất cả —") { draft[key] = "" }
                    ForEach(options, id: \.value) { option in
                        Button(option.label) { draft[key] = option.value }
                    }
                } label: {
                    HStack {
                        Text(selectedOptionTitle(key: key, options: options))
                            .font(.system(size: Tokens.FontSize.sm))
                            .foregroundColor(Tokens.Color.onSurface)
                            .lineLimit(1)
                        Spacer()
                        Text("⌄")
                            .font(.system(size: Tokens.FontSize.sm))
                            .foregroundColor(Tokens.Color.secondary)
                    }
                    .padding(.horizontal, Tokens.Spacing.md)
                    .padding(.vertical, Tokens.Spacing.sm)
                    .background(Tokens.Color.neutral)
                    .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
                }
            }
        }
        .padding(.vertical, 2)
    }

    private func selectedOptionTitle(key: String, options: [PortalFilterOption]) -> String {
        let value = draft[key] ?? ""
        if value.isEmpty { return "— Tất cả —" }
        return options.first { $0.value == value }?.label ?? value
    }

    private func binding(_ key: String) -> Binding<String> {
        Binding(
            get: { draft[key] ?? "" },
            set: { draft[key] = $0 }
        )
    }

    private func apply() {
        filters = draft.filter { !$0.value.trimmingCharacters(in: .whitespaces).isEmpty }
        dismiss()
        onApply()
    }
}

// MARK: - Sheet chi tiết

/**
 * Chi tiết một bản ghi: hiển thị đủ field (nhãn từ Portal), tải bản đầy đủ
 * qua `show` nếu màn có, và bảng dòng con qua `details` nếu có.
 */
private struct PortalDetailSheet: View {
    let meta: PortalScreenMeta
    let title: String
    let row: [String: Any]

    @EnvironmentObject private var session: SessionStore
    @Environment(\.dismiss) private var dismiss

    @State private var detail: [String: Any]?
    @State private var details: [[String: Any]] = []
    @State private var loading = false
    @State private var loadingDetails = false
    @State private var error: String?
    @State private var detailsError: String?

    private var idValue: String {
        guard let idField = meta.idField, let raw = row[idField] else { return "" }
        // Dùng rawText: id số (stt_rec, id) phải giữ nguyên "1234", không được
        // thêm dấu phân cách nghìn thành "1.234" → đường dẫn API sai → 404.
        return PortalValueFormat.rawText(raw)
    }

    private var object: [String: Any] {
        detail ?? row
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tokens.Spacing.md) {
                    if loading {
                        HStack(spacing: Tokens.Spacing.sm) {
                            ProgressView()
                            Text("Đang tải chi tiết…")
                                .font(.system(size: Tokens.FontSize.sm))
                                .foregroundColor(Tokens.Color.secondary)
                        }
                    }

                    if let error {
                        Text(error)
                            .font(.system(size: Tokens.FontSize.sm))
                            .foregroundColor(Tokens.Color.error)
                    }

                    fieldList

                    if meta.hasDetails {
                        Divider()
                        detailSection
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Tokens.Spacing.lg)
            }
            .background(Tokens.Color.neutral)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { dismiss() }
                }
            }
            .task {
                await load()
            }
        }
    }

    private var fieldList: some View {
        let keys = PortalValueFormat.orderedKeys(of: object, preferred: meta.fields)

        return VStack(alignment: .leading, spacing: Tokens.Spacing.md) {
            ForEach(keys, id: \.self) { key in
                VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                    Text(PortalScreens.fieldLabel(key, module: meta.module))
                        .font(.system(size: Tokens.FontSize.xs))
                        .foregroundColor(Tokens.Color.secondary)

                    Text(PortalValueFormat.display(key, object[key]))
                        .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                        .foregroundColor(Tokens.Color.onSurface)
                        .textSelection(.enabled)
                }
            }
        }
    }

    @ViewBuilder
    private var detailSection: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
            Text("Chi tiết")
                .font(.system(size: Tokens.FontSize.sm, weight: .semibold))
                .foregroundColor(Tokens.Color.onSurface)

            if loadingDetails {
                HStack(spacing: Tokens.Spacing.sm) {
                    ProgressView()
                    Text("Đang tải dòng chi tiết…")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                }
            } else if let detailsError {
                Text(detailsError)
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.error)
            } else if details.isEmpty {
                Text("Không có dòng chi tiết.")
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.secondary)
            } else {
                ForEach(Array(details.enumerated()), id: \.offset) { index, item in
                    detailCard(index: index, item: item)
                }
            }
        }
    }

    private func detailCard(index: Int, item: [String: Any]) -> some View {
        let keys = PortalValueFormat.orderedKeys(of: item, preferred: meta.fields)

        return VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text("Dòng \(index + 1)")
                .font(.system(size: Tokens.FontSize.xs, weight: .semibold))
                .foregroundColor(Tokens.Color.secondary)

            ForEach(keys, id: \.self) { key in
                HStack(alignment: .top, spacing: Tokens.Spacing.sm) {
                    Text(PortalScreens.fieldLabel(key, module: meta.module))
                        .font(.system(size: Tokens.FontSize.xs))
                        .foregroundColor(Tokens.Color.secondary)
                        .frame(maxWidth: 130, alignment: .leading)

                    Text(PortalValueFormat.display(key, item[key]))
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.onSurface)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(Tokens.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tokens.Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: Tokens.Radius.md)
                .stroke(Tokens.Color.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
    }

    private func load() async {
        guard let token = session.token else { return }

        let id = idValue
        guard !id.isEmpty else { return }

        if meta.hasShow {
            loading = true
            do {
                detail = try await APIClient.shared.fetchPortalDetail(
                    token: token,
                    endpoint: meta.endpoint,
                    id: id
                )
                error = nil
            } catch {
                self.error = (error as? APIError)?.message
                    ?? "Không tải được chi tiết."
            }
            loading = false
        }

        if meta.hasDetails {
            loadingDetails = true
            do {
                details = try await APIClient.shared.fetchPortalDetails(
                    token: token,
                    endpoint: meta.endpoint,
                    id: id
                )
                detailsError = nil
            } catch {
                detailsError = (error as? APIError)?.message
                    ?? "Không tải được dòng chi tiết."
            }
            loadingDetails = false
        }
    }
}
