//
//  GlassCard.swift
//  GoldenHour
//
//  可复用的卡片 / 毛玻璃修饰器。对应设计原型的 card（white@5.2% + 0.5px 描边）
//  与毛玻璃条（backdrop-filter: blur + 半透明黑底 scrim）。
//
//  @author liucs17
//

import SwiftUI

extension View {
    /// 标准卡片：半透明白底 + 0.5px 描边 + 圆角。
    func ghCard(radius: CGFloat = Theme.Radius.card) -> some View {
        self
            .background(Color.ghCard, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color.ghCardBorder, lineWidth: Theme.Line.border)
            )
    }

    /// 浅色毛玻璃胶囊 / 卡片（如顶部"下一刻"胶囊）。
    func ghGlass(radius: CGFloat = Theme.Radius.capsule) -> some View {
        self
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.14), lineWidth: Theme.Line.border)
            )
    }

    /// 深色毛玻璃条（英雄卡底部的评分 / 建议条）：暗底 scrim + 毛玻璃。
    func ghDarkGlass(radius: CGFloat = 18) -> some View {
        self
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(Color.black.opacity(0.30))
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.10), lineWidth: Theme.Line.border)
            )
    }
}
