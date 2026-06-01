//
//  LightRating.swift
//  GoldenHour
//
//  光线质量评分：★1–5 + 一句话建议。由 RatingEngine 根据天气快照算出。
//
//  @author liucs17
//

import Foundation

/// 一场日出 / 日落的"出片潜力"评分。
struct LightRating: Sendable, Equatable {
    let value: Int       // 1...5
    let advice: String   // 一句话建议（人话）

    /// 评分对应的语义档位，用于配色（金=优、灰=平）。
    var isGood: Bool { value >= 4 }
}
