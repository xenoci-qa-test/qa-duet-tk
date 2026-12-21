import SwiftUI

/// 습관 색. 저장은 이름(rawValue)으로, 모르는 이름은 초록
public enum HabitColor: String, CaseIterable, Identifiable {
    case green, blue, orange, pink, purple

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .green: return "초록"
        case .blue: return "파랑"
        case .orange: return "주황"
        case .pink: return "분홍"
        case .purple: return "보라"
        }
    }

    public static func resolve(_ name: String?) -> HabitColor {
        name.flatMap(HabitColor.init(rawValue:)) ?? .green
    }

    public var color: Color {
        switch self {
        case .green: return .green
        case .blue: return .blue
        case .orange: return .orange
        case .pink: return .pink
        case .purple: return .purple
        }
    }
}
