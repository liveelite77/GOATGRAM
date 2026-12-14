import Foundation
import UIKit
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import PresentationDataUtils
import ItemListUI
import AccountContext

private enum GOATGRAMMainSection: Int32 {
    case sections
    case global
}

private enum GOATGRAMMainEntry: ItemListNodeEntry {
    case premium(PresentationTheme)
    case stars(PresentationTheme, Int64)
    case gifts(PresentationTheme)
    case profile(PresentationTheme)
    case enabled(PresentationTheme, Bool)
    case reset(PresentationTheme)
    case version(PresentationTheme)

    var section: ItemListSectionId {
        switch self {
        case .premium, .stars, .gifts, .profile:
            return GOATGRAMMainSection.sections.rawValue
        case .enabled, .reset, .version:
            return GOATGRAMMainSection.global.rawValue
        }
    }

    var stableId: Int32 {
        switch self {
        case .premium: return 0
        case .stars: return 1
        case .gifts: return 2
        case .profile: return 3
        case .enabled: return 10
        case .reset: return 11
        case .version: return 12
        }
    }

    static func ==(lhs: GOATGRAMMainEntry, rhs: GOATGRAMMainEntry) -> Bool {
        switch lhs {
        case let .stars(_, lhsBalance):
            if case let .stars(_, rhsBalance) = rhs {
                return lhsBalance == rhsBalance
            }
        case let .enabled(_, lhsEnabled):
            if case let .enabled(_, rhsEnabled) = rhs {
                return lhsEnabled == rhsEnabled
            }
        case let .premium(lhsTheme):
            if case let .premium(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        case let .gifts(lhsTheme):
            if case let .gifts(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        case let .profile(lhsTheme):
            if case let .profile(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        case let .reset(lhsTheme):
            if case let .reset(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        case let .version(lhsTheme):
            if case let .version(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        }
        return false
    }

    static func <(lhs: GOATGRAMMainEntry, rhs: GOATGRAMMainEntry) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! GOATGRAMMainArguments
        switch self {
        case .premium:
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: "Premium", label: "", sectionId: self.section, style: .blocks, action: arguments.openPremium)
        case let .stars(_, balance):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: "Stars", label: "\(max(0, balance))", sectionId: self.section, style: .blocks, action: arguments.openStars)
        case .gifts:
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: "Gifts and NFT", label: "", sectionId: self.section, style: .blocks, action: arguments.openGifts)
        case .profile:
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: "Profile", label: "", sectionId: self.section, style: .blocks, action: arguments.openProfile)
        case let .enabled(_, enabled):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: "Enable GOATGRAM modifications", value: enabled, sectionId: self.section, style: .blocks, updated: arguments.setEnabled)
        case .reset:
            return ItemListActionItem(presentationData: presentationData, systemStyle: .glass, title: "Reset GOATGRAM", kind: .destructive, alignment: .center, sectionId: self.section, style: .blocks, action: arguments.reset)
        case .version:
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: "GOATGRAM version", label: "1.0", sectionId: self.section, style: .blocks, disclosureStyle: .none, action: nil)
        }
    }
}

private enum GOATGRAMSectionEntry: ItemListNodeEntry {
    case switchItem(PresentationTheme, String, Bool, Int32)
    case starsBalance(PresentationTheme, Int64)
    case starsInput(PresentationTheme, Int64)
    case starsAdd(PresentationTheme)
    case starsSpend(PresentationTheme)
    case starsReset(PresentationTheme)
    case giftLevel(PresentationTheme, Int)
    case giftName(PresentationTheme, String)
    case giftReset(PresentationTheme)
    case giftUpgrade(PresentationTheme)
    case text(PresentationTheme, String)

    var section: ItemListSectionId { return 0 }

    var stableId: Int32 {
        switch self {
        case let .switchItem(_, _, _, id): return id
        case .starsBalance: return 20
        case .starsInput: return 21
        case .starsAdd: return 22
        case .starsSpend: return 23
        case .starsReset: return 24
        case .giftLevel: return 30
        case .giftName: return 31
        case .giftReset: return 32
        case .giftUpgrade: return 33
        case let .text(_, text): return Int32(text.hashValue)
        }
    }

    static func ==(lhs: GOATGRAMSectionEntry, rhs: GOATGRAMSectionEntry) -> Bool {
        switch lhs {
        case let .switchItem(_, lhsTitle, lhsValue, lhsId):
            if case let .switchItem(_, rhsTitle, rhsValue, rhsId) = rhs {
                return lhsTitle == rhsTitle && lhsValue == rhsValue && lhsId == rhsId
            }
        case let .starsBalance(_, lhsBalance):
            if case let .starsBalance(_, rhsBalance) = rhs {
                return lhsBalance == rhsBalance
            }
        case let .starsInput(_, lhsBalance):
            if case let .starsInput(_, rhsBalance) = rhs {
                return lhsBalance == rhsBalance
            }
        case let .giftLevel(_, lhsLevel):
            if case let .giftLevel(_, rhsLevel) = rhs {
                return lhsLevel == rhsLevel
            }
        case let .giftName(_, lhsName):
            if case let .giftName(_, rhsName) = rhs {
                return lhsName == rhsName
            }
        case let .text(_, lhsText):
            if case let .text(_, rhsText) = rhs {
                return lhsText == rhsText
            }
        case let .starsAdd(lhsTheme):
            if case let .starsAdd(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        case let .starsSpend(lhsTheme):
            if case let .starsSpend(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        case let .starsReset(lhsTheme):
            if case let .starsReset(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        case let .giftReset(lhsTheme):
            if case let .giftReset(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        case let .giftUpgrade(lhsTheme):
            if case let .giftUpgrade(rhsTheme) = rhs {
                return lhsTheme === rhsTheme
            }
        }
        return false
    }

    static func <(lhs: GOATGRAMSectionEntry, rhs: GOATGRAMSectionEntry) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! GOATGRAMSectionArguments
        switch self {
        case let .switchItem(_, title, value, id):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { updated in arguments.toggle(id, updated) })
        case let .starsBalance(_, balance):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: "Current local balance", label: "\(max(0, balance)) Stars", sectionId: self.section, style: .blocks, disclosureStyle: .none, action: nil)
        case let .starsInput(_, balance):
            return ItemListSingleLineInputItem(presentationData: presentationData, systemStyle: .glass, title: NSAttributedString(string: "Local balance"), text: "\(max(0, balance))", placeholder: "Stars", type: .number, spacing: 0.0, sectionId: self.section, textUpdated: arguments.setStarsText, action: {})
        case .starsAdd:
            return ItemListActionItem(presentationData: presentationData, systemStyle: .glass, title: "Add 100 Stars", kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: arguments.addStars)
        case .starsSpend:
            return ItemListActionItem(presentationData: presentationData, systemStyle: .glass, title: "Spend 100 Stars", kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: arguments.spendStars)
        case .starsReset:
            return ItemListActionItem(presentationData: presentationData, systemStyle: .glass, title: "Reset Stars", kind: .destructive, alignment: .center, sectionId: self.section, style: .blocks, action: arguments.resetStars)
        case let .giftLevel(_, level):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: "Demo gift level", label: "\(level)", sectionId: self.section, style: .blocks, disclosureStyle: .none, action: nil)
        case let .giftName(_, name):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: "Demo gift", label: name, sectionId: self.section, style: .blocks, action: arguments.cycleGift)
        case .giftReset:
            return ItemListActionItem(presentationData: presentationData, systemStyle: .glass, title: "Reset local gifts", kind: .destructive, alignment: .center, sectionId: self.section, style: .blocks, action: arguments.resetGifts)
        case .giftUpgrade:
            return ItemListActionItem(presentationData: presentationData, systemStyle: .glass, title: "Demo upgrade gift (10 Stars)", kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: arguments.upgradeGift)
        case let .text(_, text):
            return ItemListTextItem(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private final class GOATGRAMMainArguments {
    let openPremium: () -> Void
    let openStars: () -> Void
    let openGifts: () -> Void
    let openProfile: () -> Void
    let setEnabled: (Bool) -> Void
    let reset: () -> Void

    init(openPremium: @escaping () -> Void, openStars: @escaping () -> Void, openGifts: @escaping () -> Void, openProfile: @escaping () -> Void, setEnabled: @escaping (Bool) -> Void, reset: @escaping () -> Void) {
        self.openPremium = openPremium
        self.openStars = openStars
        self.openGifts = openGifts
        self.openProfile = openProfile
        self.setEnabled = setEnabled
        self.reset = reset
    }
}

private final class GOATGRAMSectionArguments {
    let toggle: (Int32, Bool) -> Void
    let setStarsText: (String) -> Void
    let addStars: () -> Void
    let spendStars: () -> Void
    let resetStars: () -> Void
    let resetGifts: () -> Void
    let upgradeGift: () -> Void
    let cycleGift: () -> Void

    init(toggle: @escaping (Int32, Bool) -> Void, setStarsText: @escaping (String) -> Void, addStars: @escaping () -> Void, spendStars: @escaping () -> Void, resetStars: @escaping () -> Void, resetGifts: @escaping () -> Void, upgradeGift: @escaping () -> Void, cycleGift: @escaping () -> Void) {
        self.toggle = toggle
        self.setStarsText = setStarsText
        self.addStars = addStars
        self.spendStars = spendStars
        self.resetStars = resetStars
        self.resetGifts = resetGifts
        self.upgradeGift = upgradeGift
        self.cycleGift = cycleGift
    }
}

private func goatgramSectionController(context: AccountContext, title: String, entries: @escaping (PresentationData, GOATGRAMSettings) -> [GOATGRAMSectionEntry], store: GOATGRAMSettingsStore, promise: Promise<GOATGRAMSettings>) -> ViewController {
    let arguments = GOATGRAMSectionArguments(
        toggle: { id, value in
            store.update { settings in
                switch id {
                case 100:
                    settings.premiumEnabled = value
                case 101:
                    settings.premiumBadgeEnabled = value
                case 102:
                    settings.premiumDecorationsEnabled = value
                case 200:
                    settings.starsEnabled = value
                case 300:
                    settings.giftsEnabled = value
                case 301:
                    settings.nftEnabled = value
                case 302:
                    settings.giftProfileEnabled = value
                case 303:
                    settings.giftDecorationsEnabled = value
                case 400:
                    settings.profilePremiumEnabled = value
                case 401:
                    settings.profileBadgesEnabled = value
                case 402:
                    settings.profilePhoneEnabled = value
                case 403:
                    settings.profileGiftsEnabled = value
                default:
                    break
                }
            }
            promise.set(.single(store.value))
        },
        setStarsText: { text in
            if let value = Int64(text.trimmingCharacters(in: .whitespacesAndNewlines)) {
                store.setStarsBalance(value)
                promise.set(.single(store.value))
            }
        },
        addStars: {
            store.changeStarsBalance(by: 100)
            promise.set(.single(store.value))
        },
        spendStars: {
            store.changeStarsBalance(by: -100)
            promise.set(.single(store.value))
        },
        resetStars: {
            store.update { settings in
                settings.starsBalance = 0
                settings.starsHistory = []
            }
            promise.set(.single(store.value))
        },
        resetGifts: {
            store.update { settings in
                settings.selectedGiftName = "Demo Gift"
                settings.giftLevel = 1
                settings.giftDecorationsEnabled = true
            }
            promise.set(.single(store.value))
        },
        upgradeGift: {
            store.update { settings in
                if settings.starsBalance >= 10 {
                    settings.starsBalance -= 10
                    settings.giftLevel = min(100, settings.giftLevel + 1)
                    settings.starsHistory.insert(GOATGRAMStarsOperation(kind: "gift upgrade", amount: -10), at: 0)
                    settings.starsHistory = Array(settings.starsHistory.prefix(100))
                }
            }
            promise.set(.single(store.value))
        },
        cycleGift: {
            store.update { settings in
                let gifts = ["Demo Gift", "Pluto", "Aurora", "Crystal"]
                if let index = gifts.firstIndex(of: settings.selectedGiftName) {
                    settings.selectedGiftName = gifts[(index + 1) % gifts.count]
                } else {
                    settings.selectedGiftName = gifts[0]
                }
            }
            promise.set(.single(store.value))
        }
    )

    let signal = combineLatest(context.sharedContext.presentationData, promise.get())
    |> deliverOnMainQueue
    |> map { presentationData, settings -> (ItemListControllerState, (ItemListNodeState, Any)) in
        let controllerState = ItemListControllerState(presentationData: ItemListPresentationData(presentationData), title: .text(title), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back))
        let listState = ItemListNodeState(presentationData: ItemListPresentationData(presentationData), entries: entries(presentationData, settings), style: .blocks, animateChanges: true)
        return (controllerState, (listState, arguments))
    }

    return ItemListController(context: context, state: signal)
}

public func goatgramSettingsController(context: AccountContext) -> ViewController {
    let store = GOATGRAMSettingsStore()
    let promise = Promise<GOATGRAMSettings>(store.value)
    var mainController: ViewController?
    var premiumController: ViewController?
    var starsController: ViewController?
    var giftsController: ViewController?
    var profileController: ViewController?

    let arguments = GOATGRAMMainArguments(
        openPremium: {
            if premiumController == nil {
                premiumController = goatgramSectionController(context: context, title: "Premium", entries: { presentationData, settings in
                    [
                        .switchItem(presentationData.theme, "Visual Premium", settings.premiumEnabled, 100),
                        .switchItem(presentationData.theme, "Premium badge", settings.premiumBadgeEnabled, 101),
                        .switchItem(presentationData.theme, "Decorative premium effects", settings.premiumDecorationsEnabled, 102),
                        .text(presentationData.theme, "Local visual simulation only. No real Telegram Premium rights are changed.")
                    ]
                }, store: store, promise: promise)
            }
            if let premiumController {
                mainController?.push(premiumController)
            }
        },
        openStars: {
            if starsController == nil {
                starsController = goatgramSectionController(context: context, title: "Stars", entries: { presentationData, settings in
                    var entries: [GOATGRAMSectionEntry] = [
                        .switchItem(presentationData.theme, "Local demo balance", settings.starsEnabled, 200),
                        .starsBalance(presentationData.theme, settings.starsBalance),
                        .starsInput(presentationData.theme, settings.starsBalance),
                        .starsAdd(presentationData.theme),
                        .starsSpend(presentationData.theme),
                        .starsReset(presentationData.theme),
                        .text(presentationData.theme, "No real Stars are purchased, spent or sent to the server.")
                    ]
                    if settings.starsHistory.isEmpty {
                        entries.append(.text(presentationData.theme, "Local operation history is empty"))
                    } else {
                        entries.append(.text(presentationData.theme, "Recent local operations"))
                        for operation in settings.starsHistory.prefix(10) {
                            let sign = operation.amount >= 0 ? "+" : ""
                            entries.append(.text(presentationData.theme, "\(operation.kind): \(sign)\(operation.amount) Stars"))
                        }
                    }
                    return entries
                }, store: store, promise: promise)
            }
            if let starsController {
                mainController?.push(starsController)
            }
        },
        openGifts: {
            if giftsController == nil {
                giftsController = goatgramSectionController(context: context, title: "Gifts and NFT", entries: { presentationData, settings in
                    [
                        .switchItem(presentationData.theme, "Show gifts", settings.giftsEnabled, 300),
                        .switchItem(presentationData.theme, "Show NFT collections", settings.nftEnabled, 301),
                        .switchItem(presentationData.theme, "Show gifts in profile", settings.giftProfileEnabled, 302),
                        .switchItem(presentationData.theme, "Gift decorations", settings.giftDecorationsEnabled, 303),
                        .giftName(presentationData.theme, settings.selectedGiftName),
                        .giftLevel(presentationData.theme, settings.giftLevel),
                        .giftUpgrade(presentationData.theme),
                        .giftReset(presentationData.theme),
                        .text(presentationData.theme, "Demonstration only. No NFT ownership or blockchain transaction is created.")
                    ]
                }, store: store, promise: promise)
            }
            if let giftsController {
                mainController?.push(giftsController)
            }
        },
        openProfile: {
            if profileController == nil {
                profileController = goatgramSectionController(context: context, title: "Profile", entries: { presentationData, settings in
                    [
                        .switchItem(presentationData.theme, "Visual Premium in profile", settings.profilePremiumEnabled, 400),
                        .switchItem(presentationData.theme, "Decorative badges", settings.profileBadgesEnabled, 401),
                        .switchItem(presentationData.theme, "Local phone number display", settings.profilePhoneEnabled, 402),
                        .switchItem(presentationData.theme, "Show gifts", settings.profileGiftsEnabled, 403),
                        .text(presentationData.theme, "All profile changes are local and reversible.")
                    ]
                }, store: store, promise: promise)
            }
            if let profileController {
                mainController?.push(profileController)
            }
        },
        setEnabled: { enabled in
            store.update { settings in
                settings.modificationsEnabled = enabled
            }
            promise.set(.single(store.value))
        },
        reset: {
            store.reset()
            promise.set(.single(store.value))
        }
    )

    let signal = combineLatest(context.sharedContext.presentationData, promise.get())
    |> deliverOnMainQueue
    |> map { presentationData, settings -> (ItemListControllerState, (ItemListNodeState, Any)) in
        let controllerState = ItemListControllerState(presentationData: ItemListPresentationData(presentationData), title: .text("GOATGRAM"), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back))
        let entries: [GOATGRAMMainEntry] = [
            .premium(presentationData.theme),
            .stars(presentationData.theme, settings.starsBalance),
            .gifts(presentationData.theme),
            .profile(presentationData.theme),
            .enabled(presentationData.theme, settings.modificationsEnabled),
            .reset(presentationData.theme),
            .version(presentationData.theme)
        ]
        let listState = ItemListNodeState(presentationData: ItemListPresentationData(presentationData), entries: entries, style: .blocks, animateChanges: true)
        return (controllerState, (listState, arguments))
    }

    let controller = ItemListController(context: context, state: signal)
    mainController = controller
    return controller
}
