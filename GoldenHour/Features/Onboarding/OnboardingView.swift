//
//  OnboardingView.swift
//  GoldenHour
//
//  三步引导：价值主张 → 定位权限 → 通知权限。完成后写 onboarded。
//  对应设计原型 onboarding.jsx。
//
//  @author liucs17
//

import SwiftUI
import UserNotifications

struct OnboardingView: View {
    @Environment(AppStore.self) private var store
    var onDone: () -> Void

    @State private var step = 0

    var body: some View {
        ZStack {
            SkyView(phase: .goldenEve).ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                Group {
                    switch step {
                    case 0: valueStep
                    case 1: permissionStep(icon: "pin", title: "开启定位",
                                           body: "用于计算你所在位置的日出、日落与黄金时刻。时刻完全本地计算，无网络也能查看。")
                    default: permissionStep(icon: "bell", title: "高分时提醒你",
                                            body: "只有当某场日出 / 日落预测为高分（如 ★★★★ 以上）时才推送，绝不打扰。")
                    }
                }
                Spacer(minLength: 0)
                footer
            }
            .padding(.horizontal, 30)
            .padding(.top, Theme.Space.padTop + 8)
            .padding(.bottom, 40)
            .foregroundStyle(.white)
        }
    }

    // MARK: 步骤 0：价值

    private var valueStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 7) {
                Image(systemName: Icon.symbol("spark")).font(.system(size: 15))
                    .foregroundStyle(Color(hex: 0xffd98a))
                Text("天时 · GoldenHour").font(.system(size: 13, weight: .semibold))
            }
            .padding(.horizontal, 14).padding(.vertical, 7)
            .background(Color.black.opacity(0.22), in: Capsule())

            Text("别白跑，\n也别错过好光。")
                .font(.ghDisplay(40, weight: .heavy))
                .tracking(-1)
                .lineSpacing(2)
                .shadow(color: .black.opacity(0.3), radius: 24, y: 2)
                .padding(.top, 22)

            Text("不只告诉你日出日落的时间——还结合云层与能见度，预测这场光线**值不值得专程跑一趟**。")
                .font(.system(size: 16, weight: .medium))
                .lineSpacing(5)
                .foregroundStyle(.white.opacity(0.88))
                .frame(maxWidth: 300, alignment: .leading)
                .padding(.top, 18)

            HStack(spacing: 22) {
                feature("sunset", "黄金时刻")
                feature("spark", "火烧云预测")
                feature("calendar", "7 天预报")
            }
            .padding(.top, 26)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func feature(_ icon: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Image(systemName: Icon.symbol(icon)).font(.system(size: 22))
                .foregroundStyle(Color(hex: 0xffd98a))
            Text(label).font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(.white.opacity(0.85))
        }
    }

    // MARK: 步骤 1/2：权限

    private func permissionStep(icon: String, title: String, body: String) -> some View {
        VStack(spacing: 0) {
            Image(systemName: Icon.symbol(icon))
                .font(.system(size: 40, weight: .light))
                .frame(width: 86, height: 86)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .padding(.bottom, 28)
            Text(title).font(.ghDisplay(28, weight: .bold)).tracking(-0.6)
                .shadow(color: .black.opacity(0.3), radius: 16, y: 2)
            Text(body)
                .font(.system(size: 15.5, weight: .medium))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .foregroundStyle(.white.opacity(0.88))
                .frame(maxWidth: 290)
                .padding(.top, 14)
        }
    }

    // MARK: 底部进度点 + 按钮

    private var footer: some View {
        VStack(spacing: 8) {
            HStack(spacing: 7) {
                ForEach(0..<3, id: \.self) { i in
                    Capsule()
                        .fill(i == step ? Color.white : Color.white.opacity(0.4))
                        .frame(width: i == step ? 22 : 7, height: 7)
                        .animation(.easeInOut(duration: 0.25), value: step)
                }
            }
            .padding(.bottom, 14)

            Button(action: primaryAction) {
                Text(step == 0 ? "开始" : step == 1 ? "允许使用定位" : "开启通知")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color(hex: 0x1a2240))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }

            if step == 2 {
                Button(action: onDone) {
                    Text("以后再说")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                }
            }
        }
    }

    private func primaryAction() {
        switch step {
        case 0:
            step = 1
        case 1:
            Task {
                await store.resolveLocation()   // 触发系统定位授权
                step = 2
            }
        default:
            Task {
                _ = try? await UNUserNotificationCenter.current()
                    .requestAuthorization(options: [.alert, .sound, .badge])
                onDone()
            }
        }
    }
}
