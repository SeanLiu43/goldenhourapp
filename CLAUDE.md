# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> 项目注释、文案均为中文，作者署名统一 `@author liucs17`。本文档也用中文。

## 项目是什么

**天时 / GoldenHour** —— 给摄影爱好者的 iOS app：不只报日出/日落时间，还结合云层分层 + 能见度预测「这场光线值不值得专程跑一趟」（★1–5 评分 + 一句话建议）。纯 SwiftUI，iOS 17+，仅 iPhone 竖屏，强制深色，中文（zh-Hans）。零后端、零账号、免费无内购。

产品定义见 `golden-hour-app-design-brief.md`；高保真设计原型见 `_design_ref/design_handoff_goldenhour/*.jsx`（React/HTML，仅表达视觉意图，需用 SwiftUI 原生重建，不是生产代码）。

## 构建与测试

工程用 **XcodeGen** 管理：`project.yml` 是唯一事实来源，`GoldenHour.xcodeproj` 是生成产物。**新增/删除/移动源文件后必须重新生成工程**，否则文件不会进编译：

```bash
xcodegen generate                    # 改了 project.yml 或增删文件后运行
```

构建 / 测试（`build/` 目录即 derivedDataPath；模拟器名按 `xcrun simctl list devices available` 选一个存在的）：

```bash
# 构建
xcodebuild build -project GoldenHour.xcodeproj -scheme GoldenHour \
  -destination 'platform=iOS Simulator,name=iPhone 17' -derivedDataPath build

# 跑全部测试
xcodebuild test -project GoldenHour.xcodeproj -scheme GoldenHour \
  -destination 'platform=iOS Simulator,name=iPhone 17' -derivedDataPath build

# 跑单个测试
xcodebuild test ... -only-testing:GoldenHourTests/SolarCalculatorTests/testPolarDay
```

注意：**此目录不是 git 仓库**。测试框架是 XCTest（非 Swift Testing）。

三个 target：`GoldenHour`（app）、`GoldenHourWidgetsExtension`（小组件）、`GoldenHourTests`。Bundle 前缀 `com.tianshi`，App Group `group.com.tianshi.goldenhour`。

DEBUG 专用环境变量（方便截图验证，仅 DEBUG 生效）：`GH_ONBOARDED=1` 跳过引导；`GH_TAB=N` 指定启动 tab。

## 架构主线（需跨多个文件才能看清的部分）

### 离线/联网二分 —— 全 app 最核心的设计约束

- **天文时刻完全本地、确定性计算**，无网也能显示：`Core/Astro/SolarCalculator.swift`（纯 Swift，移植自 SunCalc/BSD-2）。所有时刻按**绝对 UTC `Date`** 计算与解析。
- **评分必须联网**：`Core/Weather/OpenMeteoClient.swift`（Open-Meteo，免费无 key）拉分层云量+能见度 → `Core/Rating/RatingEngine.swift` 出 ★1–5。
- UI 必须区分这两种状态：见 `Features/Shared/WeatherLoadState.swift`（idle/loading/ready/failed）。改任何加载流程时都要保住「时刻先离线显示、评分再异步刷新」这个分层。

时区坑：Open-Meteo 请求固定 `timezone=GMT`，逐小时时间按 GMT 解析成绝对 `Date`，下游一律用绝对时刻取样，**不要引入本地时区转换**，否则取样错位。

### 数据流水线

```
SolarCalculator.times() → DayPlanner.plan()  → DayPlan { events 时刻轴, currentPhase, hero 下一关键时刻 }
OpenMeteoClient.hourly() → HourlyWeather.snapshot(at:) → WeatherSnapshot → RatingEngine.rate() → LightRating
```

- `DayPlan.ratingTargetTime` = hero 事件时刻，即评分取样点。
- 7 天预报：`Core/Forecast/ForecastBuilder.swift`，每天取「日落那一小时」天气评分；`hourly` 为 nil 时只出时刻、评分留空（离线先显示）。
- 这些组装逻辑都是**纯函数**，单测直接喂固定 `now`/经纬度即可。

### 状态与共享

- `Core/App/AppStore.swift`：`@MainActor @Observable`，通过 `.environment(store)` 注入。持有「设备定位解析结果（今日/预报/地点共用）+ 收藏地点 + 设置 + 引导标记」，全部持久化到 UserDefaults。改设置会触发通知重排。
- `Features/Shared/PlaceDayViewModel.swift`：「某地点今天的光线」可复用 VM —— **今日页（当前定位）和地点/某天详情共用同一份加载逻辑**，不要为详情页另写一套。

### 小组件（App Group 共享）

- widget target 直接把 `GoldenHour/Core` 和 `GoldenHour/DesignSystem` 编进自己的 sources（见 `project.yml`），所以这两个目录的代码 app 与 widget 都用，**改它们时要顾及 widget 也在编译**。
- app↔widget 数据通过 App Group：`Core/Widget/WidgetSnapshot.swift` 的 `SharedStore`（写在 `Features/Today/TodayView.swift`）。widget 用坐标本地重算「下一刻」+ 倒计时（离线），评分读 app 写入的最近快照。

### 通知（无后端，纯本地）

`Core/Notifications/NotificationScheduler.swift` 刻意把**决策**（`planned()` 纯函数，可单测）与**系统调度**（`reschedule()` 落 UNCalendar 触发器）分离。只在评分 ≥ 用户阈值时排，最多 5 条。新逻辑请加在 `planned()` 里保持可测。

## 几个容易判断错的点

- **RatingEngine 是启发式近似，不是真值**：竞品（Alpenglow 等）算法不公开。规则=高空卷云适量加分、低空厚云减分、能见度高加分。调参方向写在文件头注释里；五档建议文案在 `RatingEngine.advice`（移植自 `astro.jsx` 的 ADVICE）。改数值属正常迭代，不是 bug。
- **极昼/极夜**：`SunTimes` 字段可为 nil；`SolarCalculator.polarCondition()` 用中天高度角区分极昼/极夜。任何消费时刻的代码都要处理 nil。
- **设计系统 token 集中在** `DesignSystem/Theme.swift`（`Color.gh*` 十六进制色、`Font.gh*`）与 `SkyPalette.swift`（随 `SkyPhase` 流动的天空渐变）。新 UI 复用这些 token，别硬编码颜色/字号。强调色 `#f5b860`。

## 范围纪律（首版明确不做，别加）

账号/登录/云同步、社交社区/UGC、付费订阅、Android/Web/iPad/Watch、AR/罗盘——全部排除。

⚠️ `_design_ref` 原型里有「社区(community)」tab 和 `CommunityAPI`，那是设计探索，**已上线的 app 是 4 个 tab（今日/预报/地点/设置），没有社区**（见 `Features/Root/RootTabView.swift`）。不要照原型把社区做进来。
