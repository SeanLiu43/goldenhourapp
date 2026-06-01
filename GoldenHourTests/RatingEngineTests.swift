//
//  RatingEngineTests.swift
//  GoldenHourTests
//
//  评分引擎测试：验证档位方向正确（理想光线高分、低云阴天低分）与 1–5 的钳制。
//
//  @author liucs17
//

import XCTest
@testable import GoldenHour

final class RatingEngineTests: XCTestCase {

    private func snapshot(high: Int, mid: Int, low: Int, vis: Double) -> WeatherSnapshot {
        WeatherSnapshot(highCloud: high, midCloud: mid, lowCloud: low,
                        visibilityKm: vis, temperatureC: 20, windKmh: 8, sampledAt: Date())
    }

    func testIdealConditionsScoreHigh() {
        // 高空卷云适量、低云极少、能见度好 → 应为高分（≥4）
        let r = RatingEngine.rate(snapshot(high: 50, mid: 10, low: 5, vis: 30))
        XCTAssertGreaterThanOrEqual(r.value, 4)
        XCTAssertFalse(r.advice.isEmpty)
    }

    func testOvercastLowCloudScoresLow() {
        // 低空厚云遮地平线、能见度差 → 应为低分（≤2）
        let r = RatingEngine.rate(snapshot(high: 90, mid: 80, low: 95, vis: 5))
        XCTAssertLessThanOrEqual(r.value, 2)
    }

    func testMiddlingConditions() {
        let r = RatingEngine.rate(snapshot(high: 15, mid: 30, low: 30, vis: 15))
        XCTAssertTrue((2...3).contains(r.value), "中等条件评分异常：\(r.value)")
    }

    func testClampWithinOneToFive() {
        for high in stride(from: 0, through: 100, by: 20) {
            for low in stride(from: 0, through: 100, by: 20) {
                let r = RatingEngine.rate(snapshot(high: high, mid: 50, low: low, vis: 10))
                XCTAssertTrue((1...5).contains(r.value), "评分越界：high=\(high) low=\(low) → \(r.value)")
            }
        }
    }

    func testAdviceMatchesValue() {
        let r = RatingEngine.rate(snapshot(high: 50, mid: 10, low: 5, vis: 30))
        XCTAssertEqual(r.advice, RatingEngine.advice[r.value])
    }
}
