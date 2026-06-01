//
//  SolarCalculatorTests.swift
//  GoldenHourTests
//
//  天文引擎测试。核心思路：在"计算出的时刻"反算太阳高度角，应≈对应的目标角度。
//  这是无需外部真值的自洽校验，能抓住算法层面的错误。再加排序 + 极地 + 北京合理区间。
//
//  @author liucs17
//

import XCTest
@testable import GoldenHour

final class SolarCalculatorTests: XCTestCase {

    // 北京（朝阳）
    private let beijingLat = 39.9042
    private let beijingLon = 116.4074

    private func utcDate(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 4) -> Date {
        var c = DateComponents()
        c.year = y; c.month = m; c.day = d; c.hour = h
        c.timeZone = TimeZone(identifier: "GMT")
        return Calendar(identifier: .gregorian).date(from: c)!
    }

    // MARK: 高度角自洽

    func testAltitudeAtComputedTimesMatchesTargetAngles() {
        let date = utcDate(2026, 5, 29)
        let t = SolarCalculator.times(date: date, latitude: beijingLat, longitude: beijingLon)

        func assertAltitude(_ time: Date?, expected: Double, _ label: String) {
            guard let time else { return XCTFail("\(label) 不应为 nil") }
            let alt = SolarCalculator.altitudeDeg(date: time, latitude: beijingLat, longitude: beijingLon)
            XCTAssertEqual(alt, expected, accuracy: 0.4, "\(label) 高度角偏差过大：\(alt)°")
        }

        assertAltitude(t.sunrise, expected: -0.833, "日出")
        assertAltitude(t.sunset, expected: -0.833, "日落")
        assertAltitude(t.dawn, expected: -6, "晨光蓝调起")
        assertAltitude(t.dusk, expected: -6, "昏光蓝调终")
        assertAltitude(t.goldenMorningEnd, expected: 6, "晨光黄金终")
        assertAltitude(t.goldenEveningStart, expected: 6, "昏光黄金起")
    }

    // MARK: 时刻排序

    func testEventOrdering() {
        let date = utcDate(2026, 5, 29)
        let t = SolarCalculator.times(date: date, latitude: beijingLat, longitude: beijingLon)
        let dawn = try! XCTUnwrap(t.dawn)
        let sunrise = try! XCTUnwrap(t.sunrise)
        let goldenEnd = try! XCTUnwrap(t.goldenMorningEnd)
        let goldenStart = try! XCTUnwrap(t.goldenEveningStart)
        let sunset = try! XCTUnwrap(t.sunset)
        let dusk = try! XCTUnwrap(t.dusk)

        XCTAssertLessThan(dawn, sunrise)
        XCTAssertLessThan(sunrise, goldenEnd)
        XCTAssertLessThan(goldenEnd, t.solarNoon)
        XCTAssertLessThan(t.solarNoon, goldenStart)
        XCTAssertLessThan(goldenStart, sunset)
        XCTAssertLessThan(sunset, dusk)
    }

    // MARK: 北京 5 月末日出日落落在合理区间

    func testBeijingLateMayPlausibleWindow() {
        let date = utcDate(2026, 5, 29)
        let t = SolarCalculator.times(date: date, latitude: beijingLat, longitude: beijingLon)

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Shanghai")!

        let srHour = cal.component(.hour, from: try! XCTUnwrap(t.sunrise))
        let ssHour = cal.component(.hour, from: try! XCTUnwrap(t.sunset))
        // 北京 5 月末：日出约 04:48、日落约 19:27（实际天文值）
        XCTAssertTrue((4...5).contains(srHour), "日出小时异常：\(srHour)")
        XCTAssertTrue((19...19).contains(ssHour), "日落小时异常：\(ssHour)")
    }

    // MARK: 极昼 / 极夜

    func testPolarDay() {
        // 斯瓦尔巴（78°N）夏至 → 极昼
        let date = utcDate(2026, 6, 21)
        let t = SolarCalculator.times(date: date, latitude: 78.0, longitude: 15.0)
        XCTAssertNil(t.sunrise)
        XCTAssertNil(t.sunset)
        XCTAssertEqual(SolarCalculator.polarCondition(t), .polarDay)
    }

    func testPolarNight() {
        // 斯瓦尔巴（78°N）冬至 → 极夜
        let date = utcDate(2026, 12, 21)
        let t = SolarCalculator.times(date: date, latitude: 78.0, longitude: 15.0)
        XCTAssertNil(t.sunrise)
        XCTAssertNil(t.sunset)
        XCTAssertEqual(SolarCalculator.polarCondition(t), .polarNight)
    }
}
