import Foundation

struct Release: Decodable {
    struct Asset: Decodable { let name: String }
    let tag_name: String
    let html_url: URL
    let draft: Bool
    let assets: [Asset]

    /// "mac-v1.4.0" and "v1.4.0" both mean 1.4.0.
    var version: String { String(tag_name.drop { !$0.isNumber }) }
    var isForMac: Bool { assets.contains { $0.name.hasSuffix(".dmg") || $0.name.hasSuffix(".pkg") } }
}

/// What GitHub says about one repository.
enum RepoState {
    case release(version: String, page: URL)
    case noRelease(lastChange: Date?)
    case unreachable
}

enum Updates {
    static func isNewer(_ a: String, than b: String) -> Bool {
        func parts(_ s: String) -> [Int] { s.split(separator: ".").map { Int($0.prefix { $0.isNumber }) ?? 0 } }
        let x = parts(a), y = parts(b)
        for i in 0..<max(x.count, y.count) {
            let l = i < x.count ? x[i] : 0, r = i < y.count ? y[i] : 0
            if l != r { return l > r }
        }
        return false
    }

    /// Highest Mac version; Windows-only releases and drafts are ignored.
    static func newestForMac(_ releases: [Release]) -> Release? {
        releases.filter { !$0.draft && $0.isForMac }.max { isNewer($1.version, than: $0.version) }
    }

    static func check(_ repo: String) async -> RepoState {
        guard let data = await get("repos/ngee/\(repo)/releases?per_page=30"),
              let releases = try? JSONDecoder().decode([Release].self, from: data) else { return .unreachable }
        if let newest = newestForMac(releases) { return .release(version: newest.version, page: newest.html_url) }
        struct Info: Decodable { let pushed_at: String }
        let info = await get("repos/ngee/\(repo)").flatMap { try? JSONDecoder().decode(Info.self, from: $0) }
        return .noRelease(lastChange: info.flatMap { ISO8601DateFormatter().date(from: $0.pushed_at) })
    }

    /// Uses the GitHub command line tool's login if there is one (needed for private
    /// repositories), otherwise asks anonymously, which only sees public ones.
    private static func get(_ path: String) async -> Data? {
        if let data = await viaCommandLine(path) { return data }
        var request = URLRequest(url: URL(string: "https://api.github.com/\(path)")!, timeoutInterval: 15)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return data
    }

    private static func viaCommandLine(_ path: String) async -> Data? {
        guard let tool = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh"]
            .first(where: { FileManager.default.isExecutableFile(atPath: $0) }) else { return nil }
        return await Task.detached { () -> Data? in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: tool)
            process.arguments = ["api", path]
            let output = Pipe()
            process.standardOutput = output
            process.standardError = FileHandle.nullDevice
            guard (try? process.run()) != nil else { return nil }
            DispatchQueue.global().asyncAfter(deadline: .now() + 20) { if process.isRunning { process.terminate() } }
            let data = output.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            return process.terminationStatus == 0 ? data : nil
        }.value
    }
}

@MainActor
final class UpdateStore: ObservableObject {
    @Published var states: [String: RepoState] = [:]
    @Published var checking = false
    @Published var checked: Date?

    func refresh() async {
        guard !checking else { return }
        checking = true
        await withTaskGroup(of: (String, RepoState).self) { group in
            for product in Catalog.all {
                group.addTask { (product.name, await Updates.check(product.repo)) }
            }
            for await (name, state) in group { states[name] = state }
        }
        checking = false
        checked = Date()
    }

    /// The newer version for an installed app, if GitHub has one.
    func update(for product: Product) -> (from: String, to: String, page: URL)? {
        guard case let .release(version, page) = states[product.name],
              let location = Catalog.location(of: product),
              let installed = Catalog.version(at: location),
              Updates.isNewer(version, than: installed) else { return nil }
        return (installed, version, page)
    }
}
