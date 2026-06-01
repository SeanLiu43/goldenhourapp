//
//  Theme.swift
//  GoldenHour
//
//  设计令牌：颜色、间距、圆角、字号，以及线性图标 → SF Symbols 映射。
//  对应设计原型 README 的 Design Tokens 段（深色基调）。
//
//  @author liucs17
//

import SwiftUI

// MARK: - 颜色

extension Color {
    /// 从 16 进制创建颜色，如 0x080b15。
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255,
            opacity: alpha
        )
    }

    static let ghBackground = Color(hex: 0x080b15)
    static let ghText = Color(hex: 0xf4f1ea)
    static let ghMuted = Color(hex: 0xf4f1ea, alpha: 0.56)
    static let ghFaint = Color(hex: 0xf4f1ea, alpha: 0.34)
    static let ghAccent = Color(hex: 0xf5b860)
    static let ghAccentSoft = Color(hex: 0xf5b860, alpha: 0.16)
    static let ghGold = Color(hex: 0xf5b860)
    static let ghStarGold = Color(hex: 0xffd27a)
    static let ghCard = Color.white.opacity(0.052)
    static let ghCardBorder = Color.white.opacity(0.09)

    /// 评分语义色（金=优、灰=平）——对应 sky.jsx 的 ratingColor。
    static func ghRating(_ value: Int) -> Color {
        switch value {
        case 5...: return Color(hex: 0xffcf6b)
        case 4: return Color(hex: 0xf5b860)
        case 3: return Color(hex: 0xd7a86a)
        case 2: return Color(hex: 0x9aa0ab)
        default: return Color(hex: 0x7c828d)
        }
    }
}

/// 让自定义颜色支持 `.foregroundStyle(.ghText)` 等前导点写法（ShapeStyle 上下文）。
extension ShapeStyle where Self == Color {
    static var ghBackground: Color { Color.ghBackground }
    static var ghText: Color { Color.ghText }
    static var ghMuted: Color { Color.ghMuted }
    static var ghFaint: Color { Color.ghFaint }
    static var ghAccent: Color { Color.ghAccent }
    static var ghAccentSoft: Color { Color.ghAccentSoft }
    static var ghGold: Color { Color.ghGold }
    static var ghStarGold: Color { Color.ghStarGold }
    static var ghCard: Color { Color.ghCard }
    static var ghCardBorder: Color { Color.ghCardBorder }
}

// MARK: - 间距 / 圆角

enum Theme {
    enum Radius {
        static let card: CGFloat = 18
        static let hero: CGFloat = 26
        static let weatherCard: CGFloat = 20
        static let iconSquare: CGFloat = 12
        static let capsule: CGFloat = 100
    }
    enum Space {
        static let content: CGFloat = 16   // 卡片左右边距
        static let page: CGFloat = 22      // 页头 / 正文边距
        static let padTop: CGFloat = 56    // 顶部留白（regular 密度）
    }
    enum Line {
        static let border: CGFloat = 0.5
    }
}

// MARK: - 字体

extension Font {
    /// 显示字体（标题 / 数字），SF Pro Display 风格。
    static func ghDisplay(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
    static let ghLargeTitle = Font.system(size: 34, weight: .bold)
    static let ghKicker = Font.system(size: 12.5, weight: .semibold)
    static let ghBody = Font.system(size: 15, weight: .regular)
    static let ghCaption = Font.system(size: 12.5, weight: .regular)
}

// MARK: - 图标（线性图标名 → SF Symbols）

enum Icon {
    /// 设计原型 GIcon 名 → SF Symbol 名。
    static func symbol(_ name: String) -> String {
        switch name {
        case "sun": return "sun.max"
        case "sunrise": return "sunrise"
        case "sunset": return "sunset"
        case "moon": return "moon.stars"
        case "horizon": return "sun.horizon"
        case "cloud": return "cloud"
        case "eye": return "eye"
        case "pin": return "mappin"
        case "calendar": return "calendar"
        case "gear": return "gearshape"
        case "bell": return "bell"
        case "chevron": return "chevron.right"
        case "back": return "chevron.left"
        case "search": return "magnifyingglass"
        case "plus": return "plus"
        case "crosshair": return "location"
        case "wind": return "wind"
        case "info": return "info.circle"
        case "warn": return "exclamationmark.triangle"
        case "check": return "checkmark"
        case "spark": return "sparkles"
        case "feedback": return "bubble.left"
        default: return "circle"
        }
    }
}
