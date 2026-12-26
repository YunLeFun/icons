import XCTest
@testable import YunleIcons

final class YunleIconsTests: XCTestCase {
    func testAllBundledProductIconsLoadOffline() {
        XCTAssertFalse(YunleProductIcon.allCases.isEmpty)

        for icon in YunleProductIcon.allCases {
            XCTAssertNotNil(YunleIconsBundle.pngURL(for: icon), "Missing PNG resource for \(icon.rawValue)")
            #if canImport(UIKit)
            XCTAssertNotNil(YunleIconsBundle.uiImage(for: icon.rawValue), "Failed to decode UIImage for \(icon.rawValue)")
            #elseif canImport(AppKit)
            XCTAssertNotNil(YunleIconsBundle.nsImage(for: icon.rawValue), "Failed to decode NSImage for \(icon.rawValue)")
            #endif
        }
    }

    func testCoreEcosystemIconsExistAndSupportPrefixNormalization() {
        XCTAssertEqual(YunleProductIcon(iconKey: "ylf:todo-app-icon"), .todoAppIcon)
        XCTAssertEqual(YunleProductIcon(iconKey: "ylf:bot-app-icon"), .botAppIcon)
        XCTAssertEqual(YunleProductIcon.botAppIcon.titleZh, "小云 Bot")
        XCTAssertEqual(YunleProductIcon.botAppIcon.websiteURL?.absoluteString, "https://bot.yunle.fun/")
        XCTAssertEqual(YunleProductIcon(iconKey: " brand-app-icon "), .brandAppIcon)
        XCTAssertEqual(YunleProductIcon(iconKey: "LIFE-APP-ICON"), .lifeAppIcon)
        XCTAssertEqual(YunleProductIcon(iconKey: "cook-app-icon"), .cookAppIcon)
        XCTAssertEqual(YunleProductIcon(iconKey: "cms-app-icon"), .cmsAppIcon)
        XCTAssertEqual(YunleProductIcon(iconKey: "drive-app-icon"), .driveAppIcon)
        XCTAssertEqual(YunleProductIcon(iconKey: "home-app-icon"), .homeAppIcon)
        XCTAssertEqual(YunleProductIcon.homeAppIcon.websiteURL?.absoluteString, "https://home.yunle.fun/")
        XCTAssertNil(YunleProductIcon(iconKey: "unknown-app-icon"))
    }
}
