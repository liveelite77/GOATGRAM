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

        store.update { settings in
            settings.starsEnabled = true
        }
        store.setStarsBalance(20)
        XCTAssertTrue(store.upgradeDemoGift())

        XCTAssertEqual(store.value.starsBalance, 10)
        XCTAssertEqual(store.value.giftLevel, 2)
        XCTAssertEqual(store.value.starsHistory.first?.kind, "gift upgrade")
    }

    func testDemoGiftUpgradeDoesNotSpendStarsWithoutEnoughBalance() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let store = GOATGRAMSettingsStore(defaults: defaults)

        store.update { settings in
            settings.starsEnabled = true
        }
        store.setStarsBalance(9)
        XCTAssertFalse(store.upgradeDemoGift())
        XCTAssertEqual(store.value.starsBalance, 9)
        XCTAssertEqual(store.value.giftLevel, 1)
    }

    func testSettingsAreScopedToLocalAccount() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let first = GOATGRAMSettingsStore(defaults: defaults, accountId: 10)
        let second = GOATGRAMSettingsStore(defaults: defaults, accountId: 20)

        first.setStarsBalance(123)

        XCTAssertEqual(first.value.starsBalance, 123)
        XCTAssertEqual(second.value.starsBalance, 0)
    }

    func testStarsResetKeepsLocalHistory() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let store = GOATGRAMSettingsStore(defaults: defaults)

        store.setStarsBalance(100)
        store.resetStarsBalance()

        XCTAssertEqual(store.value.starsBalance, 0)
        XCTAssertEqual(store.value.starsHistory.first?.kind, "reset")
        XCTAssertEqual(store.value.starsHistory.first?.amount, -100)
    }

    func testSettingsPersistBetweenStoreInstances() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let first = GOATGRAMSettingsStore(defaults: defaults, accountId: 7)
        first.update { settings in
            settings.profilePhoneEnabled = true
            settings.selectedGiftName = "Aurora"
            settings.giftLevel = 4
        }

        let second = GOATGRAMSettingsStore(defaults: defaults, accountId: 7)
        XCTAssertTrue(second.value.profilePhoneEnabled)
        XCTAssertEqual(second.value.selectedGiftName, "Aurora")
        XCTAssertEqual(second.value.giftLevel, 4)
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

    func testGiftProfileToggleControlsLocalProfileGiftVisibility() {
        let defaults = UserDefaults(suiteName: self.suiteName)!
        let store = GOATGRAMSettingsStore(defaults: defaults)

        XCTAssertTrue(store.value.effectiveProfileGiftsEnabled)

        store.update { settings in
            settings.giftProfileEnabled = false
        }
        XCTAssertFalse(store.value.effectiveProfileGiftsEnabled)
    }
}
