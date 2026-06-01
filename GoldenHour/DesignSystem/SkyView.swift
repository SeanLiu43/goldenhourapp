//
//  SkyView.swift
//  GoldenHour
//
//  天空是这款 app 的主角。径向渐变（自地平线升起）+ 日 / 月盘 + 夜间星点 + 地平线压暗。
//  对应设计原型 sky.jsx 的 SkyScene。
//
//  @author liucs17
//

import SwiftUI

struct SkyView: View {
    let phase: SkyPhase
    var showSun: Bool = true

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // 主渐变：CSS radial-gradient(... at 50% 112%) 的近似
                RadialGradient(
                    gradient: Gradient(stops: gradientStops),
                    center: UnitPoint(x: 0.5, y: 1.08),
                    startRadius: 0,
                    endRadius: max(w, h) * 1.15
                )

                // 日 / 月盘
                if showSun && phase != .overcast {
                    disc(width: w, height: h)
                }

                // 阴天薄雾
                if phase == .overcast {
                    Color.white.opacity(0.05).blendMode(.overlay)
                }

                // 夜 / 蓝调星点
                if phase.isDim {
                    stars(width: w, height: h)
                }

                // 地平线压暗
                LinearGradient(
                    colors: [.clear, .black.opacity(0.28)],
                    startPoint: .center, endPoint: .bottom
                )
            }
            .clipped()
        }
    }

    // MARK: 渐变色标

    private var gradientStops: [Gradient.Stop] {
        let colors = SkyPalette.stops(for: phase)
        let locations: [CGFloat] = [0, 0.16, 0.34, 0.56, 0.78, 1.0]
        return zip(colors, locations).map { Gradient.Stop(color: $0.0, location: $0.1) }
    }

    // MARK: 日 / 月盘

    private func disc(width w: CGFloat, height h: CGFloat) -> some View {
        let isNight = phase.isDim
        let size: CGFloat = isNight ? 56 : 96
        let bottomFraction: CGFloat = isNight ? 0.34 : 0.14
        let y = h * (1 - bottomFraction)
        return ZStack {
            // 外发光
            Circle()
                .fill(isNight ? Color(hex: 0xf0ecd2).opacity(0.35)
                              : Color(hex: 0xffd28c).opacity(0.55))
                .frame(width: size * (isNight ? 2.0 : 2.6))
                .blur(radius: isNight ? 22 : 46)
            // 盘体
            Circle()
                .fill(
                    RadialGradient(
                        colors: isNight
                            ? [Color(hex: 0xfdf6e0), Color(hex: 0xe8e0c4), Color(hex: 0xcfc7a8)]
                            : [Color(hex: 0xfff6df), Color(hex: 0xffe9b8), Color(hex: 0xffdc96).opacity(0)],
                        center: UnitPoint(x: 0.4, y: 0.38),
                        startRadius: 0, endRadius: size * 0.7
                    )
                )
                .frame(width: size, height: size)
        }
        .position(x: w / 2, y: y)
    }

    // MARK: 星点（固定布局，保证确定性）

    private func stars(width w: CGFloat, height h: CGFloat) -> some View {
        ZStack {
            ForEach(Array(SkyView.starField.enumerated()), id: \.offset) { _, s in
                Circle()
                    .fill(Color.white.opacity(s.o))
                    .frame(width: s.size, height: s.size)
                    .position(x: w * s.x, y: h * s.y)
            }
        }
        .opacity(0.7)
    }

    private struct StarDot { let x: CGFloat; let y: CGFloat; let size: CGFloat; let o: Double }

    /// 固定星图（避免每帧随机抖动）。y 限制在上半部分。
    private static let starField: [StarDot] = [
        .init(x: 0.08, y: 0.10, size: 1.6, o: 0.6), .init(x: 0.18, y: 0.22, size: 1.1, o: 0.4),
        .init(x: 0.27, y: 0.07, size: 1.8, o: 0.7), .init(x: 0.34, y: 0.30, size: 1.0, o: 0.35),
        .init(x: 0.42, y: 0.14, size: 1.4, o: 0.55), .init(x: 0.49, y: 0.05, size: 1.2, o: 0.5),
        .init(x: 0.56, y: 0.26, size: 1.7, o: 0.65), .init(x: 0.63, y: 0.12, size: 1.0, o: 0.4),
        .init(x: 0.71, y: 0.20, size: 1.5, o: 0.6), .init(x: 0.78, y: 0.08, size: 1.3, o: 0.5),
        .init(x: 0.85, y: 0.28, size: 1.1, o: 0.45), .init(x: 0.92, y: 0.15, size: 1.6, o: 0.6),
        .init(x: 0.12, y: 0.40, size: 0.9, o: 0.3), .init(x: 0.30, y: 0.45, size: 1.2, o: 0.4),
        .init(x: 0.47, y: 0.38, size: 1.0, o: 0.35), .init(x: 0.66, y: 0.42, size: 1.3, o: 0.5),
        .init(x: 0.81, y: 0.48, size: 0.9, o: 0.3), .init(x: 0.95, y: 0.36, size: 1.1, o: 0.4),
        .init(x: 0.05, y: 0.55, size: 1.0, o: 0.3), .init(x: 0.22, y: 0.58, size: 0.8, o: 0.28),
        .init(x: 0.40, y: 0.52, size: 1.1, o: 0.36), .init(x: 0.59, y: 0.56, size: 0.9, o: 0.3),
        .init(x: 0.74, y: 0.60, size: 1.0, o: 0.33), .init(x: 0.88, y: 0.54, size: 1.2, o: 0.42),
    ]
}

#Preview {
    VStack(spacing: 0) {
        SkyView(phase: .goldenEve)
        SkyView(phase: .blueEve)
    }
    .ignoresSafeArea()
}
