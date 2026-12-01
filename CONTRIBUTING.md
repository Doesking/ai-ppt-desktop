# 参与贡献 / Contributing

感谢你愿意为 AI PPT Desktop 贡献力量！本指南介绍如何参与。中文 | [English](#english)

## 一、如何运行 / How to run

```bash
# 一键启动（推荐）
python3 start.py

# 或手动
flutter pub get
flutter run -d macos   # 或 -d windows / -d linux
```

## 二、如何提 PR / How to open a PR

1. Fork 本仓库，创建功能分支：
   ```bash
   git checkout -b feat/your-feature
   # 分支命名：feat/xxx、fix/xxx、i18n/xxx、docs/xxx
   ```
2. 提交更改（遵循 [Conventional Commits](https://www.conventionalcommits.org/)）：
   ```bash
   git commit -m "feat: add xxx"
   ```
3. 推送并创建 Pull Request：
   ```bash
   git push origin feat/your-feature
   ```
4. PR 描述请写明：**改了什么、怎么验证、截图/录屏**。

## 三、代码规范 / Code style

- 遵循 [Dart 官方规范](https://dart.dev/guides/language/analysis-options)
- 使用 `flutter analyze` 与 `flutter test` 通过后再提交
- 所有用户可见文案必须走 i18n（`lib/core/i18n/`），**禁止硬编码中英文文案**
- 提交前运行 `dart format .`

## 四、Issue 模板 / Issues

- 提交 Bug：使用 `.github/ISSUE_TEMPLATE/bug_report.md`
- 新功能建议：使用 `.github/ISSUE_TEMPLATE/feature_request.md`

---

## English

Thanks for your interest in contributing to AI PPT Desktop!

### How to run
```bash
python3 start.py   # or: flutter pub get && flutter run -d macos
```

### How to open a PR
1. Fork the repo, create a feature branch: `git checkout -b feat/your-feature`
2. Commit with [Conventional Commits](https://www.conventionalcommits.org/)
3. Push and open a PR. In the PR description, state **what changed, how to verify, screenshots/recording**.

### Code style
- Follow [Dart style guide](https://dart.dev/guides/language/analysis-options)
- `flutter analyze` and `flutter test` must pass before submitting
- All user-facing strings go through i18n (`lib/core/i18n/`) — **no hardcoded strings**
- Run `dart format .` before committing
