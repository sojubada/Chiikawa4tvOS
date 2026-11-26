import Foundation
import SwiftUI

enum PetCharacter: String, CaseIterable, Identifiable, Codable {
    case chiikawa = "chiikawa"
    case hachiware = "hachiware"
    case usagi = "usagi"
    case momonga = "momonga"

    var id: String { rawValue }

    var koreanName: String {
        switch self {
        case .chiikawa: return "치이카와"
        case .hachiware: return "하치와레"
        case .usagi: return "우사기"
        case .momonga: return "모몽가"
        }
    }

    var englishName: String {
        switch self {
        case .chiikawa: return "Chiikawa"
        case .hachiware: return "Hachiware"
        case .usagi: return "Usagi"
        case .momonga: return "Momonga"
        }
    }

    var koreanCatchphrase: String {
        switch self {
        case .chiikawa: return "와...!"
        case .hachiware: return "어떻게든 될 거야!"
        case .usagi: return "야하! 우라라!"
        case .momonga: return "귀엽다고 해줘!"
        }
    }

    var englishCatchphrase: String {
        switch self {
        case .chiikawa: return "Wah...! Yay!"
        case .hachiware: return "Everything will be okay!"
        case .usagi: return "Yaha! Ura-ra!"
        case .momonga: return "Tell me I am cute!"
        }
    }

    var accentColor: Color {
        switch self {
        case .chiikawa: return Color(red: 1.0, green: 0.72, blue: 0.78)
        case .hachiware: return Color(red: 0.45, green: 0.74, blue: 0.96)
        case .usagi: return Color(red: 1.0, green: 0.85, blue: 0.40)
        case .momonga: return Color(red: 0.74, green: 0.65, blue: 0.95)
        }
    }
}

enum SnackType: String, CaseIterable, Identifiable, Codable {
    case pudding = "pudding"
    case ramen = "ramen"
    case cookie = "cookie"
    case strawberry = "strawberry"

    var id: String { rawValue }

    var koreanName: String {
        switch self {
        case .pudding: return "푸딩"
        case .ramen: return "라멘"
        case .cookie: return "쿠키"
        case .strawberry: return "딸기"
        }
    }

    var englishName: String {
        switch self {
        case .pudding: return "Pudding"
        case .ramen: return "Ramen"
        case .cookie: return "Cookie"
        case .strawberry: return "Strawberry"
        }
    }

    var emoji: String {
        switch self {
        case .pudding: return "🍮"
        case .ramen: return "🍜"
        case .cookie: return "🍪"
        case .strawberry: return "🍓"
        }
    }

    var hungerBoost: Int {
        switch self {
        case .pudding: return 25
        case .ramen: return 35
        case .cookie: return 15
        case .strawberry: return 20
        }
    }
}
