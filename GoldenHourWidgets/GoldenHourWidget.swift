//
//  GoldenHourWidget.swift
//  GoldenHourWidgets
//
//  锁屏 + 桌面小组件：下一次日出 / 日落的评分 + 实时倒计时。
//  时刻用共享坐标本地算（离线），评分取 app 最近写入的快照。
//
//  @author liucs17
//

import WidgetKit
import SwiftUI

// MARK: - Entry

struct GHEntry: TimelineEntry {
    let date: Date
    let placeName: String
    let eventName: String?
    let eventStart: Date?
    let phase: SkyPhase
    let rating: Int?

    static let sample = GHEntry(date: Date(), placeName: "北京 · 朝阳区",
                                eventName: "日落",
                                eventStart: Date().addingTimeInterval(2 * 3600 + 13 * 60),
                                phase: .goldenEve, rating: 4)
}

// MARK: - Provider

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> GHEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping (GHEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GHEntry>) -> Void) {
        let entry = makeEntry()
        // 倒计时由 Text(style:.timer) 自走；过 15 分钟刷新一次取最新评分 / 下一刻
        let refresh = Date().addingTimeInterval(15 * 60)
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }

    private func makeEntry() -> GHEntry {
        let snap = SharedStore.read()
        let lat = snap?.latitude ?? 39.9042
        let lon = snap?.longitude ?? 116.4074
        let plan = DayPlanner.plan(latitude: lat, longitude: lon, now: Date())
        return GHEntry(date: Date(),
                       placeName: snap?.placeName ?? "当前位置",
                       eventName: plan.hero?.name,
                       eventStart: plan.hero?.start,
                       phase: plan.hero?.phase ?? plan.currentPhase,
                       rating: snap?.rating)
    }
}

// MARK: - Views

struct GoldenHourWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: GHEntry

    var body: some View {
        switch family {
        case .accessoryInline:      inline
        case .accessoryRectangular: rectangular
        case .accessoryCircular:    circular
        default:                    home
        }
    }

    // 桌面（小 / 中）：天空渐变 + 下一刻 + 倒计时 + 评分
    private var home: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 4) {
                Image(systemName: "mappin").font(.system(size: 11, weight: .semibold))
                Text(entry.placeName).font(.system(size: 11, weight: .medium)).lineLimit(1)
            }
            .foregroundStyle(.white.opacity(0.85))

            Spacer(minLength: 4)

            if let name = entry.eventName, let start = entry.eventStart {
                Text("下一刻 · \(name)")
                    .font(.system(size: 12, weight: .semibold)).foregroundStyle(.white.opacity(0.9))
                Text(start, style: .timer)
                    .font(.system(size: 30, weight: .bold)).monospacedDigit()
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.6).lineLimit(1)
            } else {
                Text("今日无日出日落").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
            }

            Spacer(minLength: 4)

            if let r = entry.rating {
                RatingView(value: r, size: 13, color: .ghStarGold)
            } else {
                Text("评分待刷新").font(.system(size: 11)).foregroundStyle(.white.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(for: .widget) { SkyView(phase: entry.phase, showSun: false) }
    }

    // 锁屏矩形
    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let name = entry.eventName, let start = entry.eventStart {
                HStack(spacing: 4) {
                    Image(systemName: name.contains("日落") ? "sunset" : "sunrise").font(.system(size: 12))
                    Text(name).font(.system(size: 13, weight: .semibold))
                    if let r = entry.rating { Text(stars(r)).font(.system(size: 12)) }
                }
                Text(start, style: .timer).font(.system(size: 20, weight: .bold)).monospacedDigit()
            } else {
                Text("今日无日出日落").font(.system(size: 13, weight: .semibold))
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }

    // 锁屏圆形
    private var circular: some View {
        VStack(spacing: 1) {
            Image(systemName: (entry.eventName?.contains("日落") ?? true) ? "sunset" : "sunrise")
                .font(.system(size: 14, weight: .semibold))
            if let r = entry.rating {
                Text("\(r)★").font(.system(size: 12, weight: .bold))
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }

    // 锁屏行内
    private var inline: some View {
        Group {
            if let name = entry.eventName, let start = entry.eventStart {
                Text("\(name) \(start, style: .timer)\(entry.rating.map { " " + stars($0) } ?? "")")
            } else {
                Text("天时 · 今日无日落")
            }
        }
    }

    private func stars(_ n: Int) -> String { String(repeating: "★", count: n) }
}

// MARK: - Widget

struct GoldenHourWidget: Widget {
    let kind = "GoldenHourWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            GoldenHourWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("天时")
        .description("下一次日出 / 日落的评分与倒计时。")
        .supportedFamilies([.systemSmall, .systemMedium,
                            .accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

@main
struct GoldenHourWidgetBundle: WidgetBundle {
    var body: some Widget { GoldenHourWidget() }
}
