# Handoff: 天时 / GoldenHour — 日出日落光线评分助手

## Overview
天时（GoldenHour）是一款面向摄影爱好者的 iOS 应用。核心价值不只是报出日出/日落时间，而是结合**云层分布 + 能见度**预测某场光线"**值不值得专程跑一趟**"，用 1–5 星给出评分与一句话建议。包含完整核心流程：引导、今日主页（实时倒计时）、7 天预报、UGC 社区（照片上传 + feed）、多地点管理、设置，以及全部空/异常状态。

本文件夹是一次设计探索的**交接包**，目标是让开发者（含使用 Claude Code 的开发者）在真实 iOS 工程中实现这套设计。

---

## About the Design Files
**本包内的 `.html` / `.jsx` 文件是用 HTML + React 制作的"设计参考原型"** —— 它们演示**最终视觉与交互意图**，不是可直接发布的生产代码，也不是 iOS 原生代码。

任务是：**在目标 iOS 工程里用其原生技术栈重建这些设计**。
- 若项目已有技术栈（推荐 **SwiftUI**，亦可 UIKit / React Native / Flutter），请遵循其既有组件与模式。
- 若尚无工程，建议新建 **SwiftUI** 项目（本设计的卡片化、动态渐变、深色基调与 SwiftUI 的声明式 + 渐变/材质能力高度契合）。

原型用网页技术模拟了原生能力（定位、通知、相机均为界面模拟）。实现时需替换为真实系统 API。

---

## Fidelity
**高保真（hifi）。** 颜色、排版、间距、圆角、交互均为最终意图，请尽量像素级还原，仅把网页实现替换为原生等价物。唯一例外：种子社区内容里的"照片"用的是 CSS 渐变天空 + 剪影占位（因无真实素材），实现时应为真实图片。

---

## Tech & Architecture Notes（实现要点）
- **天文时刻本地计算**：日出/日落/黄金时刻/蓝调应使用太阳位置算法（如 NOAA solar position / SunCalc 等价实现）在端上算出，**无网络也可用**。
- **评分依赖联网天气**：评分（1–5★）= 云层分层（高/中/低空云量）+ 能见度的函数。时刻可离线，评分需联网刷新 —— UI 已区分这两种状态（见"天气加载中"场景）。
- **社区后端**：原型在 `community.jsx` 顶部留了 `CommunityAPI` 接入层，约定了三个接口（见下方 State / API 段）。
- **建议数据源**：天气可用 Open-Meteo（原型设置页已注明）。

---

## Screens / Views

### 全局：标签栏（Tab Bar）
- 固定底部，5 个 tab：**今日 / 预报 / 社区 / 地点 / 设置**，图标分别为 sun / calendar / sparkle / pin / gear（线性图标，描边 ~1.7px）。
- 选中态：图标与文字用强调色（默认 `#f5b860`），描边加粗到 2px，文字 700；未选中：`rgba(244,241,234,0.56)`，文字 500。
- 背景：从透明到 `rgba(8,11,21,0.86)` 的向下渐变 + `blur(20px)` 毛玻璃。底部安全区内边距 26px。
- 详情类页面（搜索、地点详情、某天详情、发布、作品详情）**隐藏** tab 栏。

---

### 1. Onboarding（引导，3 步）
全屏落日渐变背景（phase=`goldenEve`）。底部统一：进度点指示器（当前点拉长为胶囊）+ 白色主按钮（圆角 16，文字 #1a2240 / 700）。
- **Step 0 价值主张**：左上角胶囊 logo「天时 · GoldenHour」；大标题（display 字体，40px/800/行高1.12/字距-1）"别白跑，也别错过好光。"；正文说明结合云层与能见度预测光线值不值得跑；底部三个特性图标（黄金时刻 / 火烧云预测 / 7 天预报）。
- **Step 1 定位权限**：居中圆角图标（pin，86×86 毛玻璃方块）+ 标题"开启定位" + 说明 + 主按钮"允许使用定位"。
- **Step 2 通知权限**：同结构，icon=bell，标题"高分时提醒你"，主按钮"开启通知" + 次按钮"以后再说"（透明，白色 85% 文字）。
- 完成后写入持久标记（原型用 `localStorage gh_onboarded='1'`；原生用 UserDefaults），不再显示。

### 2. Today（今日主页，showpiece）
顶部：地点切换按钮（pin 图标 + "北京 · 朝阳区" 17px/600 + chevron）+ 右侧日期"5月29日 周四"。
- **英雄卡（Hero）**：圆角 26 的动态天空渐变卡，`min-height: 392`（内容可撑高，禁止固定高度裁切）。自下而上：
  - 顶部左：毛玻璃胶囊"下一刻 · 日落"（sunset 图标）；顶部右：大号时间"18:42"（display/22/700）。
  - 中部：小标"距日落还有" + **实时倒计时** `HH:MM:SS`（display 字体，~62px×字号系数 / 700 / 字距-2.5 / tabular-nums，每秒递减）。
  - 底部：半透明黑色毛玻璃条（圆角18）= 评分（★，金色 `#ffd27a`）+ 竖分隔线 + 一句话建议（13.5px/500/text-wrap:pretty）。
- **今日时刻时间轴**：卡片列表，每行 = 圆角方块图标（黄金=金底金图标，蓝调=蓝底，其它=中性）+ 名称(15.5/600)+英文副标 + 时间(display/600/tabular)。已过时刻 opacity 0.45；"即将开始"行加强调色小胶囊。
- **天气摘要卡**：标题"天气摘要 · 支撑评分"。三条分层云量进度条（高空云=金色"可被染红·加分"、中空云=暖灰"影响有限"、低空云=冷灰"遮挡地平线·减分"）+ 百分比；下方分隔线；底部三指标（能见度 km / 风速 / 气温，line 图标 + 值 tabular）。

### 3. Forecast（7 天预报）
页头：kicker"未来 7 天" + 大标题"预报"。说明一行。
- 7 个日期卡（圆角18）：日期标签(15.5/700)+日期(tabular) | 日出(sunrise图标)+日落(sunset图标)时间 | 右侧评分（★）。
- **评分最高那天**用动态天空渐变作背景 + `rgba(10,12,24,0.34)` 压暗，文字转白，右上角金色"最佳"小标，外发光描边 `0 0 0 1px {gold}55`。
- 底部 info 行解释评分依据。点任意日期 → 进入"某天详情"。

### 4. Community（社区 feed）
页头：kicker"同好的好光" + 大标题"社区" + 右上角强调色"发布"按钮（plus 图标）。
- **单列影像流**，每条 PostCard：
  - 作者行：头像（首字母色块圆，34px）+ 作者名(14.5/600) + 地点·时间(12，pin图标) + 右侧 info 图标。
  - 照片：整宽（标准 320 高，`tall` 项 420 高）。左下角**评分徽标**（毛玻璃胶囊：★ + 时段标签 如"日落"）。点击进作品详情。
  - 操作行：爱心（点赞切换，实心=`#ff6b6b`）+ 数字、评论图标 + 数字。
  - 文案：粗体作者名 + 全角空格 + 正文(14.5/1.5/pretty)。
- 空状态：虚线卡 + sparkle 图标 + "还没有作品 / 成为第一个分享好光的人" + "发布作品"按钮。
- 种子"照片"= 天空渐变 + 地平线剪影 SVG（mountains/city/lake/trees 四种）；**实现时换成真实图片**。

### 5. Compose（发布 / 上传）
顶部栏：取消 | "发布作品" | 发布（无图时禁用、faint 色；有图后强调色，发布中显示"发布中…"）。
- **图片选择区**：未选 = 4:3 虚线占位（plus 图标方块 + "选择照片" + "从相册上传你的日出日落作品"）；点击触发系统相册（原型用隐藏 `<input type=file accept=image/*>` + FileReader→dataURL；原生用 PHPicker/相机）。已选 = 显示预览图（圆角20，maxHeight 420）+ 右下"更换照片"毛玻璃按钮。
- **文案输入**：多行 textarea（圆角16），placeholder"说点什么…例如这场光的故事、机位、参数"。
- **自动附带拍摄条件卡**（on-brand 关键）：标题"自动附带拍摄条件 · 来自天时记录" + 三个条件 chip（地点 / 日落时间 / ★评分）+ 说明"作品会标注当时的光线评分，方便同好判断这场光的成色"。这些值应来自 app 当前/记录的天文+评分上下文。
- 发布 → 调用 `CommunityAPI.uploadPost` → 新作品 prepend 到 feed 顶部 → 返回社区。

### 6. Post Detail（作品详情）
大图（460 高，用户图 objectFit:contain，渐变占位 cover）+ 左上返回按钮（毛玻璃圆钮）+ 左下评分徽标。下方：作者头像(42)+名+地点时间 + 右侧点赞胶囊（点赞态变红底红边）。文案。底部条件回顾卡（地点/时段/评分 chip）。

### 7. Locations（地点）
页头"地点"。搜索入口按钮（点击进搜索页）。
- "当前位置"分区：当前地点卡（带 crosshair 图标）。
- "收藏地点"分区：地点卡列表，每张用该地当前时段的天空渐变作背景 + 左侧压暗渐变，显示地点名(16.5/700/白)、地区、右侧评分 + "下一刻·倒计时"+ chevron。
- 空状态（无收藏）：虚线卡 + plus 图标 + "还没有收藏地点" + "搜索地点"按钮。
- 点当前位置 → 回今日；点收藏 → 地点详情。

### 8. Search（搜索添加地点）
顶部搜索框（带模拟光标）+ "取消"。结果列表（pin 图标 + 名称 + 地区 + 右侧圆形 plus 添加按钮）。点结果 → 加入并返回地点页。

### 9. Location / Day Detail（地点 / 某天详情）
顶部全宽天空渐变英雄（`min-height: 348`，可撑高）：返回钮 + 收藏地点显示"提醒"按钮；底部地点名(30/700)+地区 + 评分&建议毛玻璃条。下方复用"今日时刻"列表 + "天气摘要"卡。收藏地点底部有红色"移除此收藏地点"。

### 10. Settings（设置）
页头"设置"。分组卡片：
- **推送提醒**：高分时提醒开关（自定义 Toggle，开=强调色）；评分阈值（★ + range 滑块 2–5，说明"仅当预测 ≥ N 星时推送"）；提醒提前量（日落前 1/2 小时，可点切换）。
- **格式与单位**：时间格式 24/12h（分段控件）；温度单位 °C/°F。
- **关于**：数据来源说明 / 反馈与建议 / 关于天时 v1.0（行 + chevron）。
- 页脚："天文时刻本地计算 · 完全免费 · 无广告无内购 / 天气数据来自 Open-Meteo"。

---

## Interactions & Behavior
- **导航**：单一 route 状态 `{name, arg}`。tab 切换；卡片点击下钻（地点→详情、预报某天→详情、作品→详情）；详情/发布页隐藏 tab，带返回。
- **实时倒计时**：Today 英雄卡每秒递减 `HH:MM:SS`。原生用 Timer。
- **点赞**：本地乐观更新（切换 liked + likes±1）并异步同步服务器。
- **上传**：选图→预览→发布；无图时发布禁用。
- **场景/状态切换**（原型在 Tweaks「演示状态」里模拟，实现时由真实条件触发）：正常 / 天气加载中 / 天气加载失败（带重试）/ 定位被拒（引导手动添加）/ 无收藏地点 / 极昼 / 极夜（无日出日落，给说明文案）。
- **过渡**：进入屏幕时按 route key 重挂载（可加淡入）；Toggle/分段控件 0.2s 过渡。
- **text-wrap: pretty** 用于所有建议/说明文案，避免孤字。

## State Management
- `onboarded`：布尔，持久化（UserDefaults / localStorage）。
- `route`：当前屏 + 参数（locId / dayId / postId）。
- `settings`：`{ notify, threshold(2–5), lead(1–2), fmt('24h'|'12h'), unit('c'|'f') }`。
- `posts`：社区作品数组，启动时 `fetchFeed()` 拉取，上传 prepend，点赞就地更新。
- **当前选中作品**：原型用 `window.__ghPost` 传 id（原生直接传对象/ID）。

### Community API 契约（`community.jsx` 顶部）
设 `SERVER_BASE` 即联网，空串=本地模式。
- `GET  /api/feed` → 返回作品数组。
- `POST /api/posts` → body 含 `{ image(dataURL 或 multipart), caption, location, phase, phaseLabel, rating }`，持久化后返回创建的作品记录。
- `POST | DELETE /api/posts/:id/like` → 点赞 / 取消。
作品对象字段：`{ id, author, color, location, timeAgo, phase, phaseLabel, scene, rating, sun?, caption, likes, comments, liked, image? }`。

---

## Design Tokens

### Colors（深色基调）
| Token | 值 | 用途 |
|---|---|---|
| bg | `#080b15` | 全局背景 |
| card | `rgba(255,255,255,0.052)` | 卡片底 |
| cardBorder | `rgba(255,255,255,0.09)` | 卡片描边（0.5px）|
| text | `#f4f1ea` | 主文字 |
| muted | `rgba(244,241,234,0.56)` | 次文字 |
| faint | `rgba(244,241,234,0.34)` | 弱文字/图标 |
| accent（默认）| `#f5b860` | 强调色（可换 #f08a5d / #e0623c / #7a8ad0 / #d4d0c8）|
| accentSoft | accent @ 0.16 alpha | 强调色软底 |
| gold | `#f5b860` | 评分星色 |
| star gold | `#ffd27a` | 图上评分星 |
| like red | `#ff6b6b` | 点赞 |

### 天空渐变（径向，自地平线升起）
`radial-gradient(135% 95% at 50% 112%, s0 0%, s1 16%, s2 34%, s3 56%, s4 78%, s5 100%)`，6 个色标。三套可换皮肤（classic/peach/cool）× 相位（goldenEve/goldenMorn/blueEve/blueMorn），另有静态 day/night/overcast。完整色标见 `sky.jsx` 的 `SKY_SKINS` 与 `STATIC_PHASES`。日/月盘贴地平线，夜间加星点 + 底部压暗渐变。

### Typography
- 显示字体（标题/数字）：`"SF Pro Display", -apple-system, system-ui`（原生用 SF Pro Display / rounded 视情况）。
- 大标题 34px/700/字距-0.8；引导主标 40px/800；倒计时 ~62px/700/字距-2.5。
- 正文 14.5–15.5px/行高1.5；副标/说明 12–13px；kicker 12.5px/600/大写/字距0.6。
- 数字统一 `font-variant-numeric: tabular-nums`。
- 字号系数 `fontScale` 0.9–1.15 可调。

### Radius / Spacing / Shadow
- 圆角：卡片 16–22，英雄 26，按钮/胶囊 100（全圆），图标方块 8–18。
- 卡片描边 0.5px；分隔线 0.5px。
- 页面左右边距：内容 16，页头 22，正文 22–24。
- 密度 padTop：compact 50 / regular 56 / comfy 64。
- 阴影主要靠毛玻璃 `backdrop-filter: blur(8–24px)` + 半透明黑底 scrim；主按钮 `0 6px 14px {accent}40`。

### Icons
线性图标，描边 1.7（选中 2），见 `sky.jsx` 的 `GIcon`：sun/sunrise/sunset/moon/horizon/cloud/eye/pin/calendar/gear/bell/chevron/back/search/plus/crosshair/wind/info/warn/check/spark/feedback。原生可映射到 SF Symbols（sun.max / sunrise / sunset / moon.stars / mappin / calendar / gearshape / bell / chevron.right / magnifyingglass / plus / location / wind / info.circle / exclamationmark.triangle / checkmark / sparkles / bubble.left）。

---

## Assets
- **无位图资源**：全部 UI 为代码绘制（渐变 + SVG 线性图标 + SVG 剪影）。
- 社区种子"照片"为占位渐变，实现时替换为真实用户图片。
- 头像为首字母色块，无图片。

## Files（设计源文件，本包内）
- `天时.html` — 入口，按顺序加载下列脚本。
- `app.jsx` — 应用外壳：主题 token、路由、tab 栏、状态、Tweaks 面板（仅设计期演示用，**实现可忽略**）。
- `sky.jsx` — 天空渐变系统 `SkyScene` / `SKY_SKINS`、评分 `Rating`（星/块/分数）、线性图标 `GIcon`。
- `astro.jsx` — 示例数据（时刻、预报、地点、天气、文案/建议）。
- `screens-main.jsx` — Today、Forecast、天气卡、特殊英雄（定位被拒/极昼极夜）。
- `screens-more.jsx` — Locations、Search、Detail、Settings。
- `community.jsx` — 社区 feed、发布上传、作品详情、`CommunityAPI` 服务端契约。
- `onboarding.jsx` — 三步引导。
- `ios-frame.jsx` / `tweaks-panel.jsx` — 设计期脚手架（设备外壳 / 调参面板），**实现时无关**。

> 注：`app.jsx` 里的 Tweaks 面板与 `ios-frame` 设备外壳只服务于设计评审，不属于产品功能，实现时请忽略。
