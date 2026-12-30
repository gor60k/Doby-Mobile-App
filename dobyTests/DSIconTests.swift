import Testing
import UIKit
@testable import Doby

@Suite("DSIcon asset catalog integrity")
struct DSIconTests {
    @Test func allIconAssetsLoadAsTemplateImages() {
        #expect(DSIcon.allCases.count == 35)

        for icon in DSIcon.allCases {
            let image = UIImage(named: icon.assetName)
            #expect(image != nil, "Missing asset for DSIcon.\(icon) (\(icon.assetName))")
            #expect(
                image?.renderingMode == .alwaysTemplate,
                "Expected template rendering mode for \(icon.assetName)"
            )
        }
    }

    @Test func rootTabIconsMapToDistinctPebbleLineAssets() {
        let icons: [DSIcon] = [
            RootTab.pet.icon,
            RootTab.orders.icon,
            RootTab.chat.icon,
            RootTab.profile.icon
        ]
        #expect(Set(icons).count == 4)
        #expect(RootTab.pet.icon == .tabPets)
        #expect(RootTab.orders.icon == .tabOrders)
        #expect(RootTab.chat.icon == .tabChat)
        #expect(RootTab.profile.icon == .tabProfile)
    }
}
