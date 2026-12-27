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

    /**
     * Chạm một menu có màn native (khớp `portal.route` với `dictConfigs`).
     *
     * Do màn cha (`HomeView`) đẩy `DictConfig` vào `NavigationStack`. Truyền
     * callback thay vì tự điều hướng: `MenuTreeView` nằm trong ngăn kéo, không
     * sở hữu `NavigationStack` — tự push sẽ mở màn phía sau ngăn kéo.
     */
    var onSelectDict: ((DictConfig) -> Void)?

    /// Chạm menu chưa có config riêng nhưng có metadata API V1 (165 màn) →
    /// mở màn native generic `PortalScreenView`.
    var onSelectPortal: ((PortalScreenTarget) -> Void)?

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
                    Button("Thử lại") { Task { await load() } }
                        .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                }
            } else if filteredRoots.isEmpty {
                centered {
                    Text("Không có menu phù hợp.")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(filteredRoots) { node in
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

    // MARK: - Lọc theo từ khoá (LOCAL)

    /**
     * Cây menu sau khi lọc theo từ khoá.
     *
     * Lọc LOCAL trên cây đã tải, KHÔNG gọi API mỗi ký tự:
     * - API có `?search=` nhưng trả về cây ĐÃ CẮT (mất tổ tiên) → khó mở lại
     * - Lọc local chạy được khi OFFLINE, dùng dữ liệu SQLite
     *
     * Giữ tổ tiên của node khớp để cây còn đường dẫn mở tới nó.
     */
    private var filteredRoots: [MenuNode] {
        let keyword = search.trimmingCharacters(in: .whitespaces).lowercased()
        if keyword.isEmpty {
            return roots
        }

        func match(_ node: MenuNode) -> Bool {
            node.name.lowercased().contains(keyword)
                || node.menuid.lowercased().contains(keyword)
        }

        func filter(_ node: MenuNode) -> MenuNode? {
            let keptChildren = (node.children ?? []).compactMap(filter)

            if match(node) || !keptChildren.isEmpty {
                var copy = node
                copy.children = keptChildren.isEmpty ? nil : keptChildren
                copy.hasChildren = !keptChildren.isEmpty

                return copy
            }

            return nil
        }

        return roots.compactMap(filter)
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
            .onChange(of: search) { _, _ in
                // Lọc LOCAL trên cây đã có — không gọi API mỗi ký tự.
                // Nhờ vậy tìm kiếm vẫn chạy khi OFFLINE (dùng menu trong SQLite).
                expanded = []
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

    /// Tải lại toàn bộ menu từ API (nút "Thử lại").
    ///
    /// Không nhận từ khoá: tìm kiếm là lọc LOCAL trên cây đã tải
    /// (`filteredRoots`), nên vẫn chạy được khi offline.
    private func load() async {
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

                db.saveMenu(fetched.data, stats: fetchedStats)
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

    /**
     * Một dòng menu — ĐỆ QUY cho cây con.
     *
     * Trả `AnyView` chứ KHÔNG `some View`: hàm đệ quy gọi lại chính nó, mà
     * kiểu opaque (`some View`) không được định nghĩa thông qua chính nó —
     * compiler báo "opaque return type was inferred as ..., which defines the
     * opaque type in terms of itself". `AnyView` xoá kiểu để đệ quy hợp lệ.
     *
     * Chi phí không đáng kể: cây menu mở dần từng nhánh, không render cả 665
     * node một lúc.
     */
    private func nodeRow(_ node: MenuNode, depth: Int) -> AnyView {
        let hasChildren = !(node.children?.isEmpty ?? true)
        // Khi đang tìm kiếm: tự mở hết để thấy kết quả nằm sâu trong nhánh.
        let searching = !search.trimmingCharacters(in: .whitespaces).isEmpty
        let isOpen = searching || expanded.contains(node.menuid)

        return AnyView(VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: Tokens.Spacing.sm) {
                Button {
                    handleTap(node)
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
        )
    }

    /**
     * Chạm tên menu.
     *
     * - Có màn native (khớp `portal.route` với `dictConfigs`) → mở luôn
     * - Chưa có → mở modal chi tiết (KHÔNG mở Portal web)
     *
     * Chọn báo "chưa hỗ trợ" thay vì WebView: app là native, nhúng web làm
     * trải nghiệm lệch và không kiểm soát được. 495 màn còn chờ làm native.
     */
    private func handleTap(_ node: MenuNode) {
        // Có config VÀ có nơi nhận điều hướng mới mở màn — thiếu callback thì
        // dùng modal, không im lặng không làm gì.
        if let route = node.portal?.route {
            if let config = findDictConfig(route: route), let onSelectDict {
                onSelectDict(config)
                return
            }

            if let meta = PortalScreens.meta(route: route), let onSelectPortal {
                onSelectPortal(PortalScreenTarget(meta: meta, title: node.name))
                return
            }
        }

        selected = node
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
                    } else if node.portal?.route.flatMap({ findDictConfig(route: $0) }) == nil,
                        node.portal?.route.flatMap({ PortalScreens.meta(route: $0) }) == nil
                    {
                        // Có màn trên Portal web nhưng CHƯA port sang native —
                        // nói rõ để user không tưởng app bị lỗi.
                        Text("Menu này có màn trên Portal web nhưng chưa có màn native trong app.")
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
