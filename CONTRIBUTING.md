# 贡献指南 (Contributing)

感谢你愿意为 AI PPT Desktop 贡献代码！本指南帮你快速、合规地参与。

## 快速开始

```bash
git clone https://github.com/Doesking/ai-ppt-desktop.git
cd ai-ppt-desktop
flutter pub get
flutter analyze          # 静态检查（只关心 error）
flutter test             # 跑全部测试
```

## 分支与提交规范

- 禁止直接推 `main`。
- 分支命名：`feat/xxx`（新功能）、`fix/xxx`（修复）、`i18n/xxx`（文案）、`docs/xxx`（文档）、`chore/xxx`（杂项）。
- 一个 PR 一个关注点。不要在一次 PR 里混多个不相关改动。
- 提交信息用 `type: 简述`（如 `fix: 首页加载崩溃`、`feat: 接入语音转 PPT`）。

## 改之前先确认

1. **先读代码再动手**：不要凭空假设 API / 字段存在，先搜用法。
2. **不破坏现有功能**：先做加法（i18n、UI、文档、测试），再考虑重构；每一步可独立回滚。
3. **文案走 i18n**：界面文案不要写死中文，加到 `lib/l10n/app_zh.arb` / `app_en.arb`。
4. **禁空 catch**：`catch` 必须处理错误（至少 `console.warn` / 日志），不许 `catch(e){}`。
5. **不提交密钥**：任何 API key / token / 密码不得进仓库；提交前自检。

## 怎么验证（必须写进 PR）

- 贴真实命令输出：`flutter analyze`、`flutter test`。
- 改动 UI 时贴截图：亮色首页 / 暗色首页 / 窄窗口三张。
- 说明影响范围（改了什么、可能影响谁）。

## 测试要求

- 修复 bug 用 TDD：先写失败测试（RED），再修到绿（GREEN）。
- `flutter test` 必须全绿才能提 PR。

## 代码风格

- 遵循仓库已有风格，不引入无关格式化。
- 不把 100 行写成 1000 行；保持简洁。
