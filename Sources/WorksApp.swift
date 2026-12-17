import SwiftUI

@main
struct WorksApp: App {
    var body: some Scene {
        Window("ngee Works", id: "main") {
            LauncherView().frame(minWidth: 860, minHeight: 560)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1040, height: 860)
    }
}

private let line = Color.primary.opacity(0.14)

struct LauncherView: View {
    @State private var query = ""
    @State private var refresh = 0
    @StateObject private var updates = UpdateStore()
    @FocusState private var searching: Bool
    @Environment(\.scenePhase) private var phase

    var body: some View {
        VStack(spacing: 0) {
            header
            line.frame(height: 1)
            ScrollView {
                let found = Catalog.matching(query)
                if found.isEmpty {
                    Text("No app matches “\(query)”.").foregroundStyle(.secondary).padding(60)
                }
                updateList
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 390), spacing: 20)], spacing: 20) {
                    ForEach(found) { Card(product: $0, updates: updates) }
                }
                .padding(32)
                .id(refresh) // re-reads versions after you come back to the window
            }
            .background(Color(nsColor: .underPageBackgroundColor).opacity(0.35))
            line.frame(height: 1)
            HStack {
                Text("\(Catalog.all.count) APPS · MADE BY NGEE")
                Spacer()
                if let checked = updates.checked {
                    Text("Checked GitHub at \(checked.formatted(date: .omitted, time: .shortened))")
                }
                Link("github.com/ngee", destination: URL(string: "https://github.com/ngee")!)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 20).padding(.vertical, 10)
        }
        .background(Color(nsColor: .textBackgroundColor))
        .ignoresSafeArea()
        .task { await updates.refresh() }
        .onChange(of: phase) { _, new in if new == .active { refresh += 1 } }
    }

    /// Every available update in one place, above the cards.
    @ViewBuilder private var updateList: some View {
        let waiting = Catalog.all.compactMap { product in
            updates.update(for: product).map { (product, $0) }
        }
        if !waiting.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(waiting.count == 1 ? "1 update available" : "\(waiting.count) updates available").font(.headline)
                ForEach(waiting, id: \.0.id) { product, update in
                    HStack {
                        Circle().fill(.orange).frame(width: 8, height: 8)
                        Text(product.name).bold()
                        Text("\(update.from) → \(update.to)").foregroundStyle(.secondary)
                        Spacer()
                        Button("Get update") { NSWorkspace.shared.open(update.page) }
                    }
                }
            }
            .padding(18)
            .background(Color(nsColor: .textBackgroundColor))
            .overlay(Rectangle().stroke(Color.orange.opacity(0.6)))
            .padding(.horizontal, 32).padding(.top, 24)
        }
    }

    private var header: some View {
        HStack(spacing: 24) {
            (Text("NGEE ").foregroundColor(Color(red: 0.30, green: 0.34, blue: 0.90)) + Text("WORKS"))
                .font(.system(size: 22, weight: .heavy))
                .kerning(1)
            HStack {
                Image(systemName: "magnifyingglass")
                TextField("Search apps", text: $query).textFieldStyle(.plain).focused($searching)
                Text("⌘K").font(.caption)
            }
            .foregroundStyle(.secondary)
            .padding(.horizontal, 12).padding(.vertical, 9)
            .overlay(Rectangle().stroke(line))
            .background(
                Button("Search") { searching = true }.keyboardShortcut("k").opacity(0)
            )
            Button {
                Task { await updates.refresh() }
            } label: {
                Label(updates.checking ? "Checking…" : "Check for updates", systemImage: "arrow.clockwise")
                    .padding(.horizontal, 12).padding(.vertical, 9).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .overlay(Rectangle().stroke(line))
            .disabled(updates.checking)
        }
        .padding(.leading, 92).padding(.trailing, 32).padding(.vertical, 14)
    }
}

/// The matching picture for every app: white symbol on a flat coloured tile.
struct Tile: View {
    let product: Product
    var body: some View {
        RoundedRectangle(cornerRadius: 17, style: .continuous)
            .fill(LinearGradient(colors: [product.color.opacity(0.82), product.color],
                                 startPoint: .top, endPoint: .bottom))
            .frame(width: 76, height: 76)
            .overlay(Image(systemName: product.symbol).font(.system(size: 34, weight: .semibold)).foregroundStyle(.white))
    }
}

struct Card: View {
    let product: Product
    @ObservedObject var updates: UpdateStore
    @State private var failure: String?

    var body: some View {
        let installed = Catalog.location(of: product)
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 16) {
                Tile(product: product)
                VStack(alignment: .leading, spacing: 7) {
                    (Text(product.first) + Text(product.second).foregroundColor(product.color))
                        .font(.title3.weight(.bold))
                    Text(product.about).foregroundStyle(.secondary).lineLimit(2, reservesSpace: true)
                    HStack {
                        (Text("By ") + Text("ngee").bold())
                        Spacer()
                        if let installed, let version = Catalog.version(at: installed) {
                            Text("Version · ") + Text(version).foregroundColor(product.color)
                        } else {
                            Text("Not installed")
                        }
                    }
                    .font(.callout)
                    Label(product.apiKey ?? "No API key needed",
                          systemImage: product.apiKey == nil ? "checkmark.circle" : "key.fill")
                        .font(.callout.weight(product.apiKey == nil ? .regular : .semibold))
                        .foregroundStyle(product.apiKey == nil ? Color.secondary : Color.orange)
                    Text(status(installed)).font(.callout).foregroundStyle(.secondary)
                }
                Menu {
                    if let installed {
                        Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([installed]) }
                    }
                    Button("Open GitHub page") { NSWorkspace.shared.open(product.page) }
                } label: {
                    Image(systemName: "ellipsis")
                }
                .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                .accessibilityLabel("More for \(product.name)")
            }
            Button {
                if let installed { launch(installed) } else { NSWorkspace.shared.open(product.page) }
            } label: {
                Text(installed == nil ? "Get from GitHub" : "Open")
                    .fontWeight(.semibold).frame(maxWidth: .infinity).padding(.vertical, 9)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .overlay(Rectangle().stroke(line))
        }
        .padding(22)
        .background(Color(nsColor: .textBackgroundColor))
        .overlay(Rectangle().stroke(line))
        .alert("Could not open \(product.name)", isPresented: .constant(failure != nil)) {
            Button("OK") { failure = nil }
        } message: {
            Text(failure ?? "")
        }
    }

    private func status(_ installed: URL?) -> String {
        if let update = updates.update(for: product) { return "Update available: \(update.to)" }
        switch updates.states[product.name] {
        case let .release(version, _): return installed == nil ? "Latest release: \(version)" : "Up to date"
        case let .noRelease(date):
            return "No releases yet" + (date.map { " · code changed \($0.formatted(date: .abbreviated, time: .omitted))" } ?? "")
        case .unreachable: return "Could not check GitHub"
        case nil: return "Checking…"
        }
    }

    private func launch(_ url: URL) {
        NSWorkspace.shared.openApplication(at: url, configuration: .init()) { _, error in
            if let error { DispatchQueue.main.async { failure = error.localizedDescription } }
        }
    }
}
