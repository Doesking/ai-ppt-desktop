---
name: ai-ppt-desktop-flutter
description: ai-ppt-desktop 项目内部约定。改 lib/ 任何 Dart 代码、加页面/组件、改主题、加文案、跑测试或构建时先读这个 Skill——它写死了 Design Token、i18n、测试、构建命令与已知坑位。适用于"改首页"、"加功能"、"改颜色"、"跑测试"、"打包"。
license: MIT
---

# ai-ppt-desktop 项目约定

Flutter Desktop 应用（macOS / Windows / Linux），语音 / 视频转 PPT、模板推荐、品牌管理、协作。

## 技术栈

- Flutter Desktop，Dart 3.9+（本机 Flutter 3.44.4）
- 状态管理：`flutter_riverpod`（根组件 `ProviderScope`，见 `lib/main.dart` / `lib/app.dart`）
- 生成 PPT：`dart_pptx` 0.1.x（**不是** `flutter_pptx`）
- 本地模型：`tflite_flutter`；音频：`flutter_sound`；窗口：`window_manager`
- 目录分层：`lib/ai`（引擎/处理器）、`lib/data`（服务）、`lib/core`（主题/服务/常量）、`lib/presentation`（页面）

## Design Token（§3.1，三项目统一）

**唯一来源**：`lib/core/theme/app_theme.dart` 的 `AppTokens` 类。新颜色 / 圆角 / 间距一律引用 token，禁止在页面里写死色值或魔法数字。

| Token | 亮色 | 暗色 |
|---|---|---|
| 背景 bg | #FFFFFF / #F7F8FA | #0F1115 / #16181D |
| 文字 text | #111827 | #F3F4F6 |
| 次要文字 muted | #6B7280 | #9CA3AF |
| 主色 primary | #2563EB | #3B82F6 |
| 成功 / 警告 / 危险 | #16A34A / #D97706 / #DC2626 | #22C55E / #F59E0B / #EF4444 |
| 边框 border | #E5E7EB | #262A33 |
| 圆角 | 卡片 8 / 按钮 6 / 胶囊 999 | 同左 |
| 间距 | 4 / 8 / 12 / 16 / 24 / 32 | 同左 |

- 字体：**系统字体栈** `-apple-system, "PingFang SC", "Microsoft YaHei", Inter, sans-serif`（标题 20/18/16，正文 14，辅助 12）。**不用** `google_fonts` / Roboto（规范 §3.1 明确禁用，且 5.x 与 Dart 3.9+ 不兼容）。
- 主题入口：`AppTheme.lightTheme` / `AppTheme.darkTheme`。
- 组件规范：卡片白底 / 暗底 + 1px 边框 + 8px 圆角 + 克制阴影；输入框聚焦 2px 主色描边；空状态 / 加载 / 错误必须有文案 + 操作按钮，**不许无限转圈**。

## i18n（中文默认，英文可切）

- 语言文件：`lib/l10n/app_zh.arb`、`lib/l10n/app_en.arb`，生成 `AppLocalizations`（`flutter_localizations`）。
- 默认 `zh-CN`；右上角 `中文 / EN` 一点即切，全站生效，刷新后记住选择。
- **代码里不许写死中文文案**：错误提示、按钮、占位符全部走 i18n。
- 改动 arb 后跑 `flutter gen-l10n`。

## 常用命令

```bash
python3 start.py          # 一键启动（唯一入口）
flutter pub get           # 依赖
flutter analyze           # 静态检查（目标：0 error）
flutter test              # 测试（test/ 下）
flutter build macos --debug   # 构建（需 CocoaPods）
```

## 测试

- `flutter test` 跑 `test/`（widget_test 冒烟 + ppt_service + ai_engine + full_functional + app_integration）。
- **插件在 headless 测试下会 MissingPluginException**（`flutter_sound`、`window_manager`、`tflite`）：
  - 需要 mock 通道时用 `TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(...)`；
  - 或改成直接渲染不依赖服务的子组件（见 `HomePage`）。
- 测试截图（golden）默认用 Ahem 占位字体，文本会渲染成方块；需要真文本时用 `FontLoader` 加载中文字体（如 `/System/Library/Fonts/STHeiti Medium.ttc`）。
- 测试会在项目根写出 `test_presentation.pptx`、`integration_test.pptx`，已 gitignore。

## 已知坑位

- **首页阻塞在服务初始化**：`MainAppPage._initializeServices()` 串行 await 全部服务（含 `AudioService.initialize()` 依赖 flutter_sound 插件）。任一服务失败 → `_isInitialized` 保持 false → **永久加载屏**（违反「60 秒上手」与「不许无限转圈」）。改这里时让初始化优雅降级、首页先渲染，服务后台就绪后再点亮对应功能。
- **`ErrorService` / `PerformanceService` 是单例**：测试 `tearDown` 里 `dispose()` 会关掉共享单例的流，后续 `handleError` / `recordMetric` 抛 `Cannot add new events after calling close`。写日志 / 指标前必须判 `!controller.isClosed`。
- **窄窗口溢出**：桌面布局在 <768px 会 `RenderFlex overflowed`。桌面应用移动端 N/A，但紧凑窗口需容错。
- **macOS 脚手架**：`macos/` 必须完整入库（`Runner.xcodeproj`、`Configs`、`Assets.xcassets`），否则新用户 clone 后 `flutter build macos` 报 `No macOS desktop project configured`。

## 分支 / PR 纪律

分支命名 `feat/xxx`、`fix/xxx`、`i18n/xxx`、`docs/xxx`、`theme/xxx`；**禁止直接推 main**。PR 必须写清：改了什么、怎么验证、截图 / 录屏。
