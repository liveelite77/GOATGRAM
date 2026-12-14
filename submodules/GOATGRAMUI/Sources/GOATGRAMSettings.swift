import Foundation

public struct GOATGRAMStarsOperation: Codable, Equatable {
    public let kind: String
    public let amount: Int64
    public let timestamp: Int64

    public init(kind: String, amount: Int64, timestamp: Int64 = Int64(Date().timeIntervalSince1970)) {
        self.kind = kind
        self.amount = amount
        self.timestamp = timestamp
    }
}

public struct GOATGRAMSettings: Codable, Equatable {
    public var modificationsEnabled: Bool
    public var premiumEnabled: Bool
    public var premiumBadgeEnabled: Bool
    public var premiumDecorationsEnabled: Bool
    public var starsEnabled: Bool
    public var starsBalance: Int64
    public var starsHistory: [GOATGRAMStarsOperation]
    public var giftsEnabled: Bool
    public var nftEnabled: Bool
    public var giftProfileEnabled: Bool
    public var selectedGiftName: String
    public var giftLevel: Int
    public var giftDecorationsEnabled: Bool
    public var profilePremiumEnabled: Bool
    public var profileBadgesEnabled: Bool
    public var profilePhoneEnabled: Bool
    public var profileGiftsEnabled: Bool

    public static let defaultValue = GOATGRAMSettings(
        modificationsEnabled: true,
        premiumEnabled: false,
        premiumBadgeEnabled: false,
        premiumDecorationsEnabled: false,
        starsEnabled: false,
        starsBalance: 0,
        starsHistory: [],
        giftsEnabled: true,
        nftEnabled: true,
        giftProfileEnabled: true,
        selectedGiftName: "Demo Gift",
        giftLevel: 1,
        giftDecorationsEnabled: true,
        profilePremiumEnabled: false,
        profileBadgesEnabled: false,
        profilePhoneEnabled: false,
        profileGiftsEnabled: true
    )

    public var effectivePremiumEnabled: Bool {
        return self.modificationsEnabled && self.premiumEnabled
    }

    public var effectiveStarsEnabled: Bool {
        return self.modificationsEnabled && self.starsEnabled
    }

    public var effectiveGiftsEnabled: Bool {
        return self.modificationsEnabled && self.giftsEnabled
    }

    public var effectiveProfilePremiumEnabled: Bool {
        return self.modificationsEnabled && (self.profilePremiumEnabled || self.premiumEnabled)
    }

    public var effectiveProfileBadgeEnabled: Bool {
        return self.modificationsEnabled && (self.profileBadgesEnabled || self.premiumBadgeEnabled)
    }

    public var effectiveProfileGiftsEnabled: Bool {
        return self.modificationsEnabled && self.profileGiftsEnabled && self.giftProfileEnabled && self.giftsEnabled
    }
}

public final class GOATGRAMSettingsStore {
    public static let didUpdateNotification = Notification.Name("GOATGRAMSettingsStore.didUpdate")

    private let defaults: UserDefaults
    private let key: String
    private let accountId: Int64?

    public init(defaults: UserDefaults = .standard, accountId: Int64? = nil) {
        self.defaults = defaults
        self.accountId = accountId
        if let accountId {
            self.key = "GOATGRAM.settings.v1.\(accountId)"
        } else {
            self.key = "GOATGRAM.settings.v1"
        }
    }

    public var value: GOATGRAMSettings {
        guard let data = self.defaults.data(forKey: self.key) else {
            return .defaultValue
        }
        let settings: GOATGRAMSettings
        do {
            settings = try JSONDecoder().decode(GOATGRAMSettings.self, from: data)
        } catch {
            NSLog("GOATGRAM: failed to decode local settings: %@", String(describing: error))
            return .defaultValue
        }
        var normalized = settings
        normalized.starsBalance = max(0, normalized.starsBalance)
        normalized.giftLevel = min(100, max(1, normalized.giftLevel))
        normalized.starsHistory = Array(normalized.starsHistory.prefix(100))
        return normalized
    }

    public func update(_ update: (inout GOATGRAMSettings) -> Void) {
        var settings = self.value
        update(&settings)
        do {
            let data = try JSONEncoder().encode(settings)
            self.defaults.set(data, forKey: self.key)
            self.postUpdate()
        } catch {
            NSLog("GOATGRAM: failed to encode local settings: %@", String(describing: error))
        }
    }

    public func reset() {
        self.defaults.removeObject(forKey: self.key)
        self.postUpdate()
    }

    public func resetStarsBalance() {
        self.update { settings in
            let previousBalance = settings.starsBalance
            settings.starsBalance = 0
            if previousBalance > 0 {
                settings.starsHistory.insert(GOATGRAMStarsOperation(kind: "reset", amount: -previousBalance), at: 0)
                settings.starsHistory = Array(settings.starsHistory.prefix(100))
            }
        }
    }

    @discardableResult
    public func upgradeDemoGift(cost: Int64 = 10) -> Bool {
        guard cost > 0 else {
            return false
        }
        var didUpgrade = false
        self.update { settings in
            guard settings.modificationsEnabled,
                  settings.starsEnabled,
                  settings.giftsEnabled,
                  settings.starsBalance >= cost,
                  settings.giftLevel < 100 else {
                return
            }
            settings.starsBalance -= cost
            settings.giftLevel += 1
            settings.starsHistory.insert(GOATGRAMStarsOperation(kind: "gift upgrade", amount: -cost), at: 0)
            settings.starsHistory = Array(settings.starsHistory.prefix(100))
            didUpgrade = true
        }
        return didUpgrade
    }

    public func setStarsBalance(_ balance: Int64) {
        self.update { settings in
            let oldBalance = settings.starsBalance
            settings.starsBalance = max(0, balance)
            settings.starsHistory.insert(GOATGRAMStarsOperation(kind: "set", amount: settings.starsBalance - oldBalance), at: 0)
            settings.starsHistory = Array(settings.starsHistory.prefix(100))
        }
    }

    public func changeStarsBalance(by amount: Int64) {
        self.update { settings in
            let oldBalance = settings.starsBalance
            if amount >= 0 {
                let remaining = Int64.max - oldBalance
                settings.starsBalance = amount >= remaining ? Int64.max : oldBalance + amount
            } else if amount == Int64.min {
                settings.starsBalance = 0
            } else {
                settings.starsBalance = oldBalance >= -amount ? oldBalance + amount : 0
            }
            let appliedAmount = settings.starsBalance - oldBalance
            if appliedAmount != 0 {
                settings.starsHistory.insert(GOATGRAMStarsOperation(kind: amount >= 0 ? "add" : "spend", amount: appliedAmount), at: 0)
            }
            settings.starsHistory = Array(settings.starsHistory.prefix(100))
        }
    }

    private func postUpdate() {
        NotificationCenter.default.post(
            name: GOATGRAMSettingsStore.didUpdateNotification,
            object: nil,
            userInfo: self.accountId.map { ["accountId": $0] }
        )
    }
}
