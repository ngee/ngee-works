import XCTest
@testable import Works

final class CatalogTests: XCTestCase {
    func testAllSevenApps() {
        XCTAssertEqual(Catalog.all.map(\.name), ["SnapMark", "CrapNuke", "Gantty", "NoTypo", "yPlayr", "Flowquill", "Inforadio"])
    }

    func testSearch() {
        XCTAssertEqual(Catalog.matching("snap").map(\.name), ["SnapMark"])
        XCTAssertEqual(Catalog.matching("roadmap").map(\.name), ["Gantty"])
        XCTAssertEqual(Catalog.matching("  ").count, 7)
        XCTAssertTrue(Catalog.matching("zzz").isEmpty)
    }

    func testMissingAppHasNoLocation() {
        XCTAssertNil(Catalog.location(of: Catalog.all[0], in: [URL(fileURLWithPath: "/nowhere")]))
    }

    func testWhichAppsNeedAKey() {
        XCTAssertEqual(Catalog.all.filter { $0.apiKey != nil }.map(\.name), ["NoTypo", "yPlayr"])
    }

    func testVersionComparison() {
        XCTAssertTrue(Updates.isNewer("1.4.0", than: "1.0.1"))
        XCTAssertTrue(Updates.isNewer("0.10", than: "0.9"))
        XCTAssertFalse(Updates.isNewer("0.3.0", than: "0.3"))
    }

    func testPicksNewestMacReleaseAndSkipsWindows() throws {
        let json = """
        [{"tag_name":"v9.0.0","html_url":"https://e.x/w","draft":false,"assets":[{"name":"a.exe"}]},
         {"tag_name":"mac-v1.4.0","html_url":"https://e.x/m","draft":false,"assets":[{"name":"a.dmg"}]},
         {"tag_name":"mac-v1.3.0","html_url":"https://e.x/o","draft":false,"assets":[{"name":"b.dmg"}]},
         {"tag_name":"mac-v2.0.0","html_url":"https://e.x/d","draft":true,"assets":[{"name":"c.dmg"}]}]
        """
        let releases = try JSONDecoder().decode([Release].self, from: Data(json.utf8))
        XCTAssertEqual(Updates.newestForMac(releases)?.version, "1.4.0")
    }
}
