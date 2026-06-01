//
//  RatingView.swift
//  GoldenHour
//
//  星级评分显示（金=优、灰=平）。对应设计原型 sky.jsx 的 Rating / Star。
//
//  @author liucs17
//

import SwiftUI

/// 五角星形状（自定义路径，贴合设计稿的星形）。
struct StarShape: Shape {
    var points = 5
    var innerRatio: CGFloat = 0.42

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * innerRatio
        let step = .pi / CGFloat(points)
        var angle = -CGFloat.pi / 2   // 从正上方开始

        for i in 0..<(points * 2) {
            let r = i.isMultiple(of: 2) ? outer : inner
            let pt = CGPoint(x: center.x + cos(angle) * r, y: center.y + sin(angle) * r)
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
            angle += step
        }
        path.closeSubpath()
        return path
    }
}

/// ★1–5 星级。`value` 为实心星数。
struct RatingView: View {
    let value: Int
    var max: Int = 5
    var size: CGFloat = 16
    var color: Color? = nil

    var body: some View {
        let col = color ?? .ghRating(value)
        HStack(spacing: 3) {
            ForEach(0..<max, id: \.self) { i in
                let filled = i < value
                StarShape()
                    .fill(filled ? col : .clear)
                    .overlay(
                        StarShape()
                            .stroke(filled ? col : Color.white.opacity(0.28), lineWidth: 1.4)
                    )
                    .frame(width: size, height: size)
            }
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        RatingView(value: 5)
        RatingView(value: 4)
        RatingView(value: 3)
        RatingView(value: 2, size: 22)
        RatingView(value: 1)
    }
    .padding()
    .background(Color.ghBackground)
}
