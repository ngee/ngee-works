import SwiftUI

/// One app in the launcher. To add another, add an entry to `Catalog.all`.
struct Product: Identifiable {
    let first: String      // plain part of the name
    let second: String     // coloured part of the name
    let about: String
    let symbol: String
    let color: Color
    let bundleID: String
    let repo: String
    var apiKey: String? = nil   // which key the app needs, if any

    var name: String { first + second }
    var id: String { name }
    var page: URL { URL(string: "https://github.com/ngee/\(repo)")! }
}

enum Catalog {
    static let all = [
        Product(first: "Snap", second: "Mark", about: "Screenshots with arrows, numbers and redaction",
                symbol: "camera.viewfinder", color: Color(red: 0.42, green: 0.30, blue: 0.86),
                bundleID: "local.snapmark", repo: "SnapMark"),
        Product(first: "Crap", second: "Nuke", about: "A free, open-source cleaner for your Mac",
                symbol: "trash", color: Color(red: 0.83, green: 0.20, blue: 0.24),
                bundleID: "io.github.crapnuke.CrapNuke", repo: "CrapNuke"),
        Product(first: "Gan", second: "tty", about: "Quick, offline roadmaps for presentations",
                symbol: "chart.bar.xaxis", color: Color(red: 0.05, green: 0.56, blue: 0.62),
                bundleID: "com.gantty.app", repo: "Gantty"),
        Product(first: "No", second: "Typo", about: "Spelling, grammar and translation in DE, EN and FR",
                symbol: "textformat.abc", color: Color(red: 0.20, green: 0.55, blue: 0.23),
                bundleID: "com.notypo.app", repo: "NoTypo",
                apiKey: "Needs an API key: Groq (free) or Claude (paid)"),
        Product(first: "y", second: "Playr", about: "A small, quiet YouTube music player",
                symbol: "play.fill", color: Color(red: 0.86, green: 0.27, blue: 0.55),
                bundleID: "com.slubach.yplayrslu", repo: "yPlayr",
                apiKey: "Needs an API key: YouTube Data API"),
        Product(first: "Flow", second: "quill", about: "Process diagrams that look good on screen and in slides",
                symbol: "point.3.connected.trianglepath.dotted", color: Color(red: 0.18, green: 0.37, blue: 0.82),
                bundleID: "com.flowquill.app", repo: "flowquill"),
        Product(first: "Info", second: "radio", about: "A small menu bar player for the rbb Inforadio or Inforadio FR live stream",
                symbol: "radio", color: Color(red: 0.90, green: 0.36, blue: 0.10),
                bundleID: "local.inforadio.player", repo: "inforadio"),
    ]

    static func matching(_ query: String) -> [Product] {
        let text = query.trimmingCharacters(in: .whitespaces)
        if text.isEmpty { return all }
        return all.filter { $0.name.localizedCaseInsensitiveContains(text) || $0.about.localizedCaseInsensitiveContains(text) }
    }

    /// Installed copies only, so build folders in your projects are not picked up.
    static func location(of product: Product,
                         in folders: [URL] = [URL(fileURLWithPath: "/Applications"),
                                              FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications"),
                                              FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop")]) -> URL? {
        folders.map { $0.appendingPathComponent("\(product.name).app") }
            .first { FileManager.default.fileExists(atPath: $0.path) }
    }

    static func version(at url: URL) -> String? {
        let plist = url.appendingPathComponent("Contents/Info.plist")
        return (NSDictionary(contentsOf: plist))?["CFBundleShortVersionString"] as? String
    }
}
