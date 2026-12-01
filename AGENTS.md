# AGENTS.md — ai-ppt-desktop AI 开发纪律

> 给 Claude Code / Codex / Cursor / Hermes 等 AI Agent 的自动生效约定。
> 本文件是本项目自己的原创纪律，不是对任何第三方仓库的复制。

## 项目速览

- **是什么**：AI PPT Desktop —— Flutter Desktop 应用（macOS / Windows / Linux）。语音 / 视频转 PPT、模板推荐、品牌管理、实时协作。
- **怎么跑**：`python3 start.py`（唯一入口）；或 `flutter pub get && flutter build macos --debug`。
- **怎么验**：`flutter analyze`（目标 0 error）+ `flutter test`（test/ 全绿）。
- **目录分层**：`lib/ai`（引擎 / 处理器）、`lib/data`（服务）、`lib/core`（主题 / 服务 / 常量）、`lib/presentation`（页面）。
- **主题规范**：Design Token 唯一来源 `lib/core/theme/app_theme.dart` 的 `AppTokens`（亮 / 暗两套）。改颜色、圆角、间距一律引用 token，禁止页面内写死色值。
- **多语言**：中文默认（`lib/l10n/app_zh.arb`），英文可切（`app_en.arb`）。代码里不许写死中文文案。

## AI 开发纪律（必须遵守）

1. **不瞎写**：先读要改的代码和它的调用方，再动手。没读过就写 = 猜。
2. **不瞎假设**：不清楚就查证（读源码、查文档、跑一次）。查不到就问人，不要编一个看起来合理的实现。
3. **不把 100 行写成 1000 行**：能 3 行解决就不写 30 行。不要顺手加没人要的抽象、配置项、"以后可能用到"的分支。删比加好。
4. **不改无关代码**：修 bug 只碰这个 bug；不做无关重构、无关格式化、无关重命名。一个 PR 一个关注点。
5. **不破坏现有功能**：先做加法（i18n、UI、文档、测试），再做重构。每一步都能独立回滚，main 永远可运行。
6. **改完要验**：`flutter analyze` + `flutter test` 都跑过，把真实输出贴出来。不写测试就说"测过了"= 没测。
7. **不提交密钥**：token / API key / 证书一律走环境变量，不进仓库。

## 分支 / PR 纪律

- 分支命名：`feat/xxx`、`fix/xxx`、`i18n/xxx`、`docs/xxx`、`theme/xxx`。
- **禁止直接推 main**。每个改动走分支 + Pull Request。
- PR 必须写清三件事：**改了什么、怎么验证、截图 / 录屏**。
- 一次 PR 只改一个项目的一个问题。

## 产品原则（验收红线）

- **60 秒上手**：新用户打开后 60 秒内看到价值，不用看文档、不用配环境、不用注册。
- **一个入口**：只留一个 README、一个快速开始命令、一个在线 Demo。
- **不无限转圈**：空状态 / 加载 / 错误每种都要有文案 + 操作按钮。
- **响应式**：桌面 ≥1024px 多栏，窄窗口必须容错（不许 `RenderFlex overflowed`）。

## 项目技能

`.claude/skills/` 下有本项目要用的 Skill，自动加载：

| Skill | 什么时候用 |
|---|---|
| `ai-ppt-desktop-flutter` | 改 lib/、加页面、改主题、加文案、跑测试 / 构建前必读 |
| `tdd` | 写功能 / 修 bug / 补测试，先写会失败的测试 |
| `planning-and-task-breakdown` | 任务太大不知从哪开始，先拆成小任务 |
| `code-review-and-quality` | 提交 PR 前、验收前做五轴评审 |
| `ponytail` | 防过度设计，找最简方案 |
| `find-docs` | 查 Flutter / Dart / 插件的最新官方文档 |

## 溯源

第三方 Skill 的上游来源与许可证见 `.claude/skills/NOTICE.md`。
