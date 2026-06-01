//
//  SettingsView.swift
//  GoldenHour
//
//  设置：推送提醒（开关 + 评分阈值 + 提前量）、格式与单位、关于。
//  对应原型 screens-more.jsx 的 ScreenSettings。设置经 AppStore 持久化。
//
//  @author liucs17
//

import SwiftUI

struct SettingsView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        @Bindable var store = store
        return ZStack {
            Color.ghBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    PageHeader(kicker: "偏好", title: "设置")

                    SubHead(label: "推送提醒")
                    notifyCard($store.settings)

                    SubHead(label: "格式与单位")
                    formatCard($store.settings)

                    SubHead(label: "关于")
                    aboutCard

                    footer
                }
                .padding(.bottom, 24)
            }
        }
    }

    // MARK: 推送

    private func notifyCard(_ s: Binding<AppSettings>) -> some View {
        VStack(spacing: 0) {
            row(icon: "bell", label: "高分时提醒") {
                Toggle("", isOn: s.notify).labelsHidden().tint(.ghAccent)
            }
            if s.wrappedValue.notify {
                Divider().background(Color.ghCardBorder)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("评分阈值").font(.system(size: 14.5)).foregroundStyle(.ghText)
                        Spacer()
                        RatingView(value: s.wrappedValue.threshold, size: 15)
                    }
                    Slider(value: Binding(
                        get: { Double(s.wrappedValue.threshold) },
                        set: { s.wrappedValue.threshold = Int($0.rounded()) }
                    ), in: 2...5, step: 1).tint(.ghAccent)
                    Text("仅当预测 ≥ \(s.wrappedValue.threshold) 星时推送，避免打扰。")
                        .font(.system(size: 12)).foregroundStyle(.ghMuted)
                }
                .padding(.horizontal, 16).padding(.vertical, 14)
                Divider().background(Color.ghCardBorder)
            }
            Button {
                s.wrappedValue.leadHours = s.wrappedValue.leadHours == 1 ? 2 : 1
            } label: {
                row(label: "提醒提前量", detail: "日落前 \(s.wrappedValue.leadHours) 小时") {
                    Image(systemName: Icon.symbol("chevron")).font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.ghFaint)
                }
            }
            .buttonStyle(.plain)
        }
        .ghCard().padding(.horizontal, Theme.Space.content)
    }

    // MARK: 格式

    private func formatCard(_ s: Binding<AppSettings>) -> some View {
        VStack(spacing: 0) {
            row(label: "时间格式") {
                Segmented(selection: Binding(
                    get: { s.wrappedValue.timeFormat == .h24 ? 0 : 1 },
                    set: { s.wrappedValue.timeFormat = $0 == 0 ? .h24 : .h12 }
                ), options: ["24 小时", "12 小时"])
            }
            Divider().background(Color.ghCardBorder)
            row(label: "温度单位") {
                Segmented(selection: Binding(
                    get: { s.wrappedValue.tempUnit == .celsius ? 0 : 1 },
                    set: { s.wrappedValue.tempUnit = $0 == 0 ? .celsius : .fahrenheit }
                ), options: ["°C", "°F"])
            }
        }
        .ghCard().padding(.horizontal, Theme.Space.content)
    }

    // MARK: 关于

    private var aboutCard: some View {
        VStack(spacing: 0) {
            aboutRow(icon: "info", label: "数据来源说明")
            Divider().background(Color.ghCardBorder)
            aboutRow(icon: "feedback", label: "反馈与建议")
            Divider().background(Color.ghCardBorder)
            aboutRow(icon: "spark", label: "关于 天时", detail: "v1.0")
        }
        .ghCard().padding(.horizontal, Theme.Space.content)
    }

    private func aboutRow(icon: String, label: String, detail: String? = nil) -> some View {
        row(icon: icon, label: label, detail: detail) {
            Image(systemName: Icon.symbol("chevron")).font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.ghFaint)
        }
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Text("天文时刻本地计算 · 完全免费 · 无广告无内购")
            Text("天气数据来自 Open-Meteo")
        }
        .font(.system(size: 12)).foregroundStyle(.ghFaint)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity).padding(22)
    }

    // MARK: 行

    private func row<Trailing: View>(icon: String? = nil, label: String, detail: String? = nil,
                                     @ViewBuilder trailing: () -> Trailing) -> some View {
        HStack(spacing: 12) {
            if let icon {
                Image(systemName: Icon.symbol(icon)).font(.system(size: 16)).foregroundStyle(.ghAccent)
                    .frame(width: 30, height: 30)
                    .background(Color.ghAccentSoft, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            Text(label).font(.system(size: 15.5)).foregroundStyle(.ghText)
            Spacer()
            if let detail {
                Text(detail).font(.system(size: 14.5)).foregroundStyle(.ghMuted)
            }
            trailing()
        }
        .padding(.horizontal, 16).padding(.vertical, 13)
    }
}

/// 小型分段控件（金色选中底）。
private struct Segmented: View {
    @Binding var selection: Int
    let options: [String]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(Array(options.enumerated()), id: \.offset) { i, label in
                Button { selection = i } label: {
                    Text(label).font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(selection == i ? .white : .ghMuted)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(selection == i ? Color.ghAccent : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
    }
}
