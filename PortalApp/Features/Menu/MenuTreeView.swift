/**
 * Cây menu SimbaERP — nguồn dữ liệu `GET /api/v1/system/menu`.
 *
 * Quy ước hiển thị lấy từ Portal: HIỆN CẢ menu `active = 0` (giống sidebar web).
 * Menu tắt hiển thị mờ + ghi 'Đang tắt'. `portal = nil` = shell metadata, chưa
 * port sang Portal → ghi rõ 'Chưa có màn hình'.
 */

import SwiftUI

struct MenuTreeView: View {
    /// `true` khi nhúng trong ngăn kéo — bỏ tiêu đề lớn, giữ ô tìm kiếm.
    var isDrawer: Bool = false

    @EnvironmentObject private var session: SessionStore

    @State private var roots: [MenuNode] = []
    @State private var stats: MenuStats?
    @State private var loading = true
    @State private var error: String?
    @State private var search = ""
    @State private var expanded: Set<String> = []
    @State private var selected: MenuNode?
    @State private var fromCache = false
    @State private var syncing = false
    @State private var statusNote: String?
    @State private var searchTask: Task<Void, Never>?

    var body: some View {
        VStack(spacing: 0) {
            if !isDrawer {
                VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                    Text("Menu")
                        .font(.system(size: Tokens.FontSize.xl, weight: .semibold))
                        .foregroundColor(Tokens.Color.onSurface)

                    if let stats {
                        Text("\(stats.active)/\(stats.total) menu đang bật · \(stats.mapped) đã map")
                            .font(.system(size: Tokens.FontSize.sm))
                            .foregroundColor(Tokens.Color.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Tokens.Spacing.lg)
                .padding(.bottom, Tokens.Spacing.sm)
            }

            searchBar

            if loading {
                centered {
                    ProgressView()
                    Text("Đang tải menu…")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                }
            } else if let error {
                centered {
                    Text(error)
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.error)
                        .multilineTextAlignment(.center)
                    Button("Thử lại") { Task { await load(search) } }
                        .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                }
            } else if roots.isEmpty {
                centered {
                    Text("Không có menu phù hợp.")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(roots) { node in
                            nodeRow(node, depth: 0)
                        }
                    }
                    .padding(.bottom, Tokens.Spacing.lg)
                }
            }
        }
        .task(id: session.token) {
            await loadFromCacheThenSync()
        }
        .sheet(item: $selected) { node in
            MenuDetailSheet(node: node)
        }
    }

    // MARK: - Thanh tìm kiếm

    private var searchBar: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            TextField(
                "Tìm theo mã hoặc tên menu",
                text: $search
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .padding(.horizontal, Tokens.Spacing.md)
            .padding(.vertical, Tokens.Spacing.sm)
            .background(Tokens.Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: Tokens.Radius.md)
                    .stroke(Tokens.Color.border, lineWidth: 1)
            )
            .onChange(of: search) { _, newValue in
                // Debounce nhẹ: chờ user gõ xong rồi mới gọi API.
                searchTask?.cancel()
                let trimmed = newValue.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty || trimmed.count >= 2 {
                    searchTask = Task {
                        try? await Task.sleep(nanoseconds: 300_000_000)
                        guard !Task.isCancelled else { return }
                        await load(newValue)
                    }
                }
            }

            if isDrawer, let stats {
                Text("\(stats.active)/\(stats.total) menu đang bật · \(stats.mapped) đã map")
                    .font(.system(size: Tokens.FontSize.xs))
                    .foregroundColor(Tokens.Color.secondary)
            }

            if let statusNote {
                Text(statusNote)
                    .font(.system(size: Tokens.FontSize.xs))
                    .foregroundColor(Tokens.Color.warning)
            }
        }
        .padding(.horizontal, Tokens.Spacing.lg)
        .padding(.bottom, Tokens.Spacing.sm)
    }

    // MARK: - Tải dữ liệu

    /// Tải menu theo từ khoá từ API.
    private func load(_ keyword: String) async {
        guard let token = session.token else { return }

        loading = true
        error = nil

        do {
            async let menu = APIClient.shared.fetchMenu(token: token)
            async let menuStats = APIClient.shared.fetchMenuStats(token: token)

            roots = try await menu.data
            stats = try? await menuStats
        } catch {
            self.error = (error as? APIError)?.message
                ?? "Không tải được menu. Kiểm tra kết nối."
        }

        loading = false
    }

    /// Tải lần đầu — CACHE FIRST.
    ///
    /// 1. Đọc SQLite → hiện NGAY (không chờ mạng)
    /// 2. Chưa có cache → chờ API
    /// 3. Cache cũ (quá 24h) → đồng bộ nền, cập nhật khi xong
    private func loadFromCacheThenSync() async {
        guard let token = session.token else { return }

        let db = DatabaseStore.shared.database(companyId: session.companyId)
        var hadCache = false

        if let db {
            let cachedRoots = db.readMenu()
            if !cachedRoots.isEmpty {
                hadCache = true
                roots = cachedRoots
                stats = db.readMenuStats()
                fromCache = true
                loading = false
            }
        }

        if hadCache {
            syncing = true
            updateStatusNote()
        }

        do {
            // Chưa cũ và không ép → không gọi mạng.
            if let db, !hadCache || db.isMenuStale() {
                async let menu = APIClient.shared.fetchMenu(token: token)
                async let menuStats = APIClient.shared.fetchMenuStats(token: token)

                let fetched = try await menu
                let fetchedStats = try? await menuStats

                roots = fetched.data
                stats = fetchedStats
                error = nil
                fromCache = false

                db?.saveMenu(fetched.data, stats: fetchedStats)
            } else if !hadCache {
                // Không có DB (lỗi mở) → gọi API trực tiếp, không crash.
                let fetched = try await APIClient.shared.fetchMenu(token: token)
                roots = fetched.data
                stats = try? await APIClient.shared.fetchMenuStats(token: token)
                error = nil
            }

            if hadCache {
                syncing = false
                fromCache = false
                updateStatusNote()
            }
        } catch {
            // Chưa có cache VÀ API lỗi → phải báo lỗi (không có gì để hiện).
            if !hadCache {
                self.error = (error as? APIError)?.message
                    ?? "Không tải được menu. Kiểm tra kết nối."
            }
            // Có cache rồi → giữ cache, badge "dữ liệu cũ" đã đủ thông tin.
            syncing = false
            updateStatusNote()
        }

        loading = false
    }

    private func updateStatusNote() {
        if syncing {
            statusNote = "Đang cập nhật menu…"
            return
        }

        guard fromCache else {
            statusNote = nil
            return
        }

        statusNote = "Đang dùng menu lưu sẵn trên máy"
    }

    // MARK: - Dòng menu

    @ViewBuilder
    private func nodeRow(_ node: MenuNode, depth: Int) -> some View {
        let hasChildren = !(node.children?.isEmpty ?? true)
        let isOpen = expanded.contains(node.menuid)

        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: Tokens.Spacing.sm) {
                Button {
                    selected = node
                } label: {
                    Text(node.name)
                        .font(.system(
                            size: Tokens.FontSize.sm,
                            weight: depth == 0 ? .semibold : .regular
                        ))
                        .foregroundColor(
                            node.isActive ? Tokens.Color.onSurface : Tokens.Color.secondary
                        )
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)

                if hasChildren {
                    Text("\(leafCount(node))")
                        .font(.system(size: Tokens.FontSize.xs))
                        .foregroundColor(Tokens.Color.secondary)

                    Button {
                        toggle(node.menuid)
                    } label: {
                        Text(isOpen ? "⌄" : "›")
                            .font(.system(size: Tokens.FontSize.lg))
                            .foregroundColor(Tokens.Color.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            if !node.isActive {
                Text("Đang tắt")
                    .font(.system(size: Tokens.FontSize.xs))
                    .foregroundColor(Tokens.Color.warning)
            }

            if !hasChildren && node.portal == nil {
                Text("Chưa có màn hình")
                    .font(.system(size: Tokens.FontSize.xs))
                    .foregroundColor(Tokens.Color.secondary)
            }

            if hasChildren && isOpen {
                ForEach(node.children ?? []) { child in
                    nodeRow(child, depth: depth + 1)
                }
            }
        }
        .padding(.leading, Tokens.Spacing.md + CGFloat(depth) * Tokens.Spacing.lg)
        .padding(.trailing, Tokens.Spacing.lg)
        .padding(.vertical, Tokens.Spacing.xs)
        .opacity(node.isActive ? 1 : 0.55)
    }

    private func toggle(_ menuid: String) {
        if expanded.contains(menuid) {
            expanded.remove(menuid)
        } else {
            expanded.insert(menuid)
        }
    }

    /// Đếm số màn hình (node có `portal`) trong một nhánh.
    private func leafCount(_ node: MenuNode) -> Int {
        if node.children?.isEmpty ?? true {
            return node.portal != nil ? 1 : 0
        }

        return (node.children ?? []).reduce(0) { $0 + leafCount($1) }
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

/// Modal chi tiết một node menu.
private struct MenuDetailSheet: View {
    let node: MenuNode
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tokens.Spacing.md) {
                    detailRow("Mã menu", node.menuid, mono: true)
                    detailRow("Tên", node.name)
                    detailRow("Loại", portalTypeLabel(node.portal?.type))
                    detailRow("Route", node.portal?.route ?? "—", mono: true)
                    detailRow("URL", node.portal?.url ?? "—")
                    detailRow("Trạng thái", node.isActive ? "Đang bật" : "Đang tắt")

                    if node.portal == nil {
                        Text("Menu này chưa có màn hình tương ứng trong Portal.")
                            .font(.system(size: Tokens.FontSize.sm))
                            .foregroundColor(Tokens.Color.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Tokens.Spacing.lg)
            }
            .navigationTitle(node.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { dismiss() }
                }
            }
        }
    }

    private func detailRow(_ label: String, _ value: String, mono: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text(label)
                .font(.system(size: Tokens.FontSize.xs))
                .foregroundColor(Tokens.Color.secondary)
            Text(value)
                .font(.system(
                    size: Tokens.FontSize.sm,
                    weight: .medium,
                    design: mono ? .monospaced : .default
                ))
                .foregroundColor(Tokens.Color.onSurface)
        }
    }

    /// Nhãn tiếng Việt cho `portal.type`.
    private func portalTypeLabel(_ type: String?) -> String {
        switch type {
        case "dictionary": return "Danh mục"
        case "voucher": return "Chứng từ"
        case "report": return "Báo cáo"
        case "custom": return "Xử lý"
        case "utility": return "Tiện ích"
        case .some(let other): return other
        case .none: return "—"
        }
    }
}
