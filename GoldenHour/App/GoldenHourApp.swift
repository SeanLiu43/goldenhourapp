//
//  GoldenHourApp.swift
//  GoldenHour（天时）
//
//  App 入口：注入共享 AppStore，未引导先走 3 步引导，引导后进 4-tab 主界面。
//
//  @author liucs17
//

import SwiftUI

@main
struct GoldenHourApp: App {
    @State private var store = AppStore()

    /// 仅 DEBUG：GH_ONBOARDED=1 时跳过引导，方便截图验证。
    private static var skipOnboarding: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.environment["GH_ONBOARDED"] == "1"
        #else
        return false
        #endif
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if store.onboarded || Self.skipOnboarding {
                    RootTabView()
                } else {
                    OnboardingView(onDone: { store.completeOnboarding() })
                }
            }
            .environment(store)
            .preferredColorScheme(.dark)
        }
    }
}
