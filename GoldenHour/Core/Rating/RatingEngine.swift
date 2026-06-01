//
//  RatingEngine.swift
//  GoldenHour
//
//  光线质量评分引擎：分层云量 + 能见度 → ★1–5 + 一句话建议。
//
//  ⚠️ 这是基于产品简报规则的【启发式近似】（Alpenglow 等竞品的真实算法不公开）。
//     规则：高空卷云适量=加分（能被染红）、低空厚云=减分（遮挡地平线）、能见度高=加分。
//     首版先给透明可调版本，后续需用真实拍摄反馈调参。
//
//  @author liucs17
//

import Foundation

enum RatingEngine {

    /// 五档建议文案（取自设计原型 astro.jsx 的 ADVICE）。
    static let advice: [Int: String] = [
        5: "云层完美，极可能出火烧云，强烈建议出门",
        4: "高空有云、地平线干净，日落值得一拍",
        3: "云量一般，可碰碰运气",
        2: "低云偏厚遮地平线，光线一般",
        1: "阴天 / 能见度差，不建议专门跑",
    ]

    /// 根据天气快照算出评分。
    static func rate(_ w: WeatherSnapshot) -> LightRating {
        var score = 3.0
        let high = Double(w.highCloud)
        let mid = Double(w.midCloud)
        let low = Double(w.lowCloud)

        // 高空卷云：25–75% 是甜区（有云可被染红，又不至于糊成一片）
        if high >= 25, high <= 75 {
            let closeness = 1 - abs(high - 50) / 25   // 0...1，越接近 50 越好
            score += 0.6 + 0.8 * closeness            // +0.6 ... +1.4
        } else if high < 25 {
            score += high / 25 * 0.4 - 0.1            // 晴空：略微一点色彩
        } else {
            score -= 0.4                              // 高空云太满，发白
        }

        // 低空厚云：直接遮挡地平线，线性减分（满云 -2.2）
        score -= (low / 100) * 2.2

        // 中空云过厚会压平层次
        if mid > 65 { score -= 0.5 }

        // 能见度
        if w.visibilityKm >= 20 { score += 0.5 }
        else if w.visibilityKm < 8 { score -= 0.8 }

        let value = max(1, min(5, Int(score.rounded())))
        return LightRating(value: value, advice: advice[value] ?? advice[3]!)
    }
}
