import XCTest
@testable import GOATGRAMUI

final class GOATGRAMSettingsTests: XCTestCase {
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        self.suiteName = "GOATGRAMSettingsTests.\(UUID().uuidString)"
    }

    override func tearDown() {
        if let suiteName = self.suiteName {
            UserDefaults.standard.removePersistentDomain(forName: suiteName)
        }
        super.tearDown()
    }

    func testDefaultSettingsAreLocalOnly() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let store = GOATGRAMSettingsStore(defaults: defaults)

        XCTAssertTrue(store.value.modificationsEnabled)
        XCTAssertFalse(store.value.premiumEnabled)
        XCTAssertEqual(store.value.starsBalance, 0)
        XCTAssertTrue(store.value.giftsEnabled)
    }

    func testStarsBalancePersistsAndCannotBeNegative() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let store = GOATGRAMSettingsStore(defaults: defaults)

        store.setStarsBalance(10000)
        XCTAssertEqual(store.value.starsBalance, 10000)

        store.changeStarsBalance(by: -15000)
        XCTAssertEqual(store.value.starsBalance, 0)

        store.changeStarsBalance(by: 250)
        XCTAssertEqual(store.value.starsBalance, 250)
    }

    func testResetRestoresDefaults() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let store = GOATGRAMSettingsStore(defaults: defaults)

        store.update { settings in
            settings.premiumEnabled = true
            settings.starsBalance = 500
            settings.giftLevel = 12
        }
        store.reset()

        XCTAssertEqual(store.value, .defaultValue)
    }

    func testGiftUpgradeAndHistory() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let store = GOATGRAMSettingsStore(defaults: defaults)

        store.setStarsBalance(20)
        store.update { settings in
            settings.starsBalance -= 10
            settings.giftLevel += 1
            settings.starsHistory.insert(GOATGRAMStarsOperation(kind: "gift upgrade", amount: -10), at: 0)
        }

        XCTAssertEqual(store.value.starsBalance, 10)
        XCTAssertEqual(store.value.giftLevel, 2)
        XCTAssertEqual(store.value.starsHistory.first?.kind, "gift upgrade")
    }

    func testEffectiveVisualFlagsRespectGlobalDisable() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let store = GOATGRAMSettingsStore(defaults: defaults)

        store.update { settings in
            settings.modificationsEnabled = true
            settings.profilePremiumEnabled = true
            settings.profileBadgesEnabled = true
            settings.starsEnabled = true
            settings.giftsEnabled = true
        }
        XCTAssertTrue(store.value.effectiveProfilePremiumEnabled)
        XCTAssertTrue(store.value.effectiveProfileBadgeEnabled)
        XCTAssertTrue(store.value.effectiveStarsEnabled)
        XCTAssertTrue(store.value.effectiveGiftsEnabled)

        store.update { settings in
            settings.modificationsEnabled = false
        }
        XCTAssertFalse(store.value.effectiveProfilePremiumEnabled)
        XCTAssertFalse(store.value.effectiveProfileBadgeEnabled)
        XCTAssertFalse(store.value.effectiveStarsEnabled)
        XCTAssertFalse(store.value.effectiveGiftsEnabled)
    }
}
