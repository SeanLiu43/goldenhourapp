//
//  SolarCalculator.swift
//  GoldenHour
//
//  纯 Swift 太阳位置 / 日出日落算法（移植自 SunCalc，作者 Vladimir Agafonkin，BSD-2）。
//  完全离线、确定性计算——无网络也能给出当地的日出、日落、黄金时刻与蓝调时刻。
//
//  @author liucs17
//

import Foundation

/// 一天里我们关心的几个太阳高度角临界时刻（均为绝对时间 Date）。
/// 任一字段为 nil 表示当天太阳未越过该高度角（极昼 / 极夜）。
struct SunTimes: Sendable {
    var dawn: Date?            // 晨光蓝调起点（太阳 -6°，上升）
    var sunrise: Date?         // 日出（-0.833°，上升）
    var goldenMorningEnd: Date? // 晨光黄金时刻终点（+6°，上升）
    var solarNoon: Date         // 太阳中天
    var goldenEveningStart: Date? // 昏光黄金时刻起点（+6°，下降）
    var sunset: Date?          // 日落（-0.833°，下降）
    var dusk: Date?            // 昏光蓝调终点（-6°，下降）

    /// 太阳在中天时的高度角（度）。用于判断极昼 / 极夜。
    var noonAltitudeDeg: Double = 0
}

/// 极地特殊情况。
enum PolarCondition: Sendable {
    case normal
    case polarDay    // 极昼：太阳全天在地平线之上
    case polarNight  // 极夜：太阳全天在地平线之下
}

enum SolarCalculator {

    private static let rad = Double.pi / 180
    private static let J1970 = 2440588.0
    private static let J2000 = 2451545.0
    private static let obliquity = rad * 23.4397   // 黄赤交角

    // MARK: 儒略日 <-> Date

    private static func toJulian(_ date: Date) -> Double {
        date.timeIntervalSince1970 / 86400 - 0.5 + J1970
    }
    private static func fromJulian(_ j: Double) -> Date {
        Date(timeIntervalSince1970: (j + 0.5 - J1970) * 86400)
    }
    private static func toDays(_ date: Date) -> Double {
        toJulian(date) - J2000
    }

    // MARK: 太阳黄道坐标

    private static func solarMeanAnomaly(_ d: Double) -> Double {
        rad * (357.5291 + 0.98560028 * d)
    }
    private static func eclipticLongitude(_ M: Double) -> Double {
        let C = rad * (1.9148 * sin(M) + 0.02 * sin(2 * M) + 0.0003 * sin(3 * M)) // 中心方程
        let P = rad * 102.9372 // 近日点黄经
        return M + C + P + Double.pi
    }
    private static func declination(_ l: Double) -> Double {
        asin(sin(obliquity) * sin(l))
    }
    private static func rightAscension(_ l: Double) -> Double {
        atan2(sin(l) * cos(obliquity), cos(l))
    }
    private static func siderealTime(_ d: Double, _ lw: Double) -> Double {
        rad * (280.16 + 360.9856235 * d) - lw
    }

    // MARK: 日升 / 日落儒略日

    private static let J0 = 0.0009
    private static func julianCycle(_ d: Double, _ lw: Double) -> Double {
        (d - J0 - lw / (2 * Double.pi)).rounded()
    }
    private static func approxTransit(_ Ht: Double, _ lw: Double, _ n: Double) -> Double {
        J0 + (Ht + lw) / (2 * Double.pi) + n
    }
    private static func solarTransitJ(_ ds: Double, _ M: Double, _ L: Double) -> Double {
        J2000 + ds + 0.0053 * sin(M) - 0.0069 * sin(2 * L)
    }
    /// 给定高度角 h，求太阳降到该角度的时角；越界（极昼/极夜）返回 nil。
    private static func hourAngle(_ h: Double, _ phi: Double, _ dec: Double) -> Double? {
        let x = (sin(h) - sin(phi) * sin(dec)) / (cos(phi) * cos(dec))
        guard x >= -1, x <= 1 else { return nil }
        return acos(x)
    }
    private static func setJ(_ h: Double, _ lw: Double, _ phi: Double, _ dec: Double,
                             _ n: Double, _ M: Double, _ L: Double) -> Double? {
        guard let w = hourAngle(h, phi, dec) else { return nil }
        let a = approxTransit(w, lw, n)
        return solarTransitJ(a, M, L)
    }

    // MARK: 对外 API

    /// 太阳高度角（度），用于判断当前相位与极昼/极夜。
    static func altitudeDeg(date: Date, latitude: Double, longitude: Double) -> Double {
        let lw = rad * -longitude
        let phi = rad * latitude
        let d = toDays(date)
        let M = solarMeanAnomaly(d)
        let L = eclipticLongitude(M)
        let dec = declination(L)
        let ra = rightAscension(L)
        let H = siderealTime(d, lw) - ra
        let alt = asin(sin(phi) * sin(dec) + cos(phi) * cos(dec) * cos(H))
        return alt / rad
    }

    /// 计算给定日期、经纬度下的各太阳时刻。`date` 取当天任意时刻即可（按 UTC 当日求解）。
    static func times(date: Date, latitude: Double, longitude: Double) -> SunTimes {
        let lw = rad * -longitude
        let phi = rad * latitude
        let d = toDays(date)
        let n = julianCycle(d, lw)
        let ds = approxTransit(0, lw, n)
        let M = solarMeanAnomaly(ds)
        let L = eclipticLongitude(M)
        let dec = declination(L)
        let Jnoon = solarTransitJ(ds, M, L)

        // 中天 + 中天高度角
        let noon = fromJulian(Jnoon)
        var result = SunTimes(solarNoon: noon)
        result.noonAltitudeDeg = altitudeDeg(date: noon, latitude: latitude, longitude: longitude)

        // (角度, 设值到 result 的 rise / set 闭包)
        func compute(_ angleDeg: Double, rise: (Date?) -> Void, set: (Date?) -> Void) {
            guard let Jset = setJ(angleDeg * rad, lw, phi, dec, n, M, L) else {
                rise(nil); set(nil); return
            }
            let Jrise = Jnoon - (Jset - Jnoon)
            rise(fromJulian(Jrise))
            set(fromJulian(Jset))
        }

        compute(-0.833, rise: { result.sunrise = $0 }, set: { result.sunset = $0 })
        compute(-6, rise: { result.dawn = $0 }, set: { result.dusk = $0 })
        compute(6, rise: { result.goldenMorningEnd = $0 }, set: { result.goldenEveningStart = $0 })

        return result
    }

    /// 判断极地状况。无日出 / 日落时，用中天高度角区分极昼 / 极夜。
    static func polarCondition(_ times: SunTimes) -> PolarCondition {
        if times.sunrise != nil && times.sunset != nil { return .normal }
        return times.noonAltitudeDeg > 0 ? .polarDay : .polarNight
    }
}
