//
//  SkyPalette.swift
//  GoldenHour
//
//  每个相位的 6 色标（自地平线向上）。取自设计原型 sky.jsx 的 SKY_SKINS.classic 与 STATIC_PHASES。
//  v1 固定用 classic 皮肤；皮肤切换留待后续。
//
//  @author liucs17
//

import SwiftUI

enum SkyPalette {

    /// 相位 → 6 个渐变色标（索引 0 = 地平线最亮处，5 = 天顶最暗处）。
    static func stops(for phase: SkyPhase) -> [Color] {
        hex(for: phase).map { Color(hex: $0) }
    }

    private static func hex(for phase: SkyPhase) -> [UInt32] {
        switch phase {
        case .goldenEve:
            return [0xffd27a, 0xf59a52, 0xdd5a38, 0x9a3a55, 0x412a60, 0x191c42]
        case .goldenMorn:
            return [0xffe0a0, 0xf6ab63, 0xe07048, 0x8f4a6a, 0x3a3470, 0x161b40]
        case .blueEve:
            return [0xf0926b, 0x8a5a8c, 0x4a4a8e, 0x283a72, 0x141c46, 0x0c1234]
        case .blueMorn:
            return [0xe7b18c, 0x7d6aa0, 0x41538f, 0x243a74, 0x13204a, 0x0b1438]
        case .day:
            return [0x3f86cf, 0x62a4dd, 0x9ecdec, 0xc9e6f4, 0xdcf0f7, 0xe6f4fa]
        case .night:
            return [0x26345f, 0x1a2750, 0x121d44, 0x0c1538, 0x080f2a, 0x060a1f]
        case .overcast:
            return [0x5a626e, 0x697079, 0x7a818b, 0x8a919b, 0x99a0a9, 0xa6adb5]
        }
    }
}
