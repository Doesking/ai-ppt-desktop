# AI PPT Desktop

> 🎯 语音 / 视频一键转 PPT 的跨平台桌面应用 · Flutter · macOS / Windows / Linux

> 🎨 Design system: [DESIGN.md](./DESIGN.md)

[English](README_EN.md) | 中文

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Platform-macOS%20%7C%20Windows%20%7C%20Linux-brightgreen" alt="Platform">
  <img src="https://img.shields.io/badge/License-MIT-blue" alt="License">
  <img src="https://img.shields.io/github/stars/Doesking/ai-ppt-desktop" alt="Stars">
</p>

> 打开即用：把一段录音或视频拖进来，AI 自动生成结构完整的 PPT；也可输入主题一键生成。支持品牌规范一键套用。

| 浅色主题 | 深色主题 | 紧凑布局 |
|---|---|---|
| ![浅色主题首页](docs/screenshots/light_home.png) | ![深色主题首页](docs/screenshots/dark_home.png) | ![紧凑布局首页](docs/screenshots/compact_home.png) |

---

## 🚀 快速开始

> 只需一条命令，30 秒跑起来。

**环境要求**

| 依赖 | 版本 | 说明 |
|------|------|------|
| Flutter SDK | ≥ 3.10 | `flutter --version` 查看 |
| Python 3 | ≥ 3.8 | 用于一键启动脚本 |
| Xcode / Visual Studio | 最新 | 仅对应平台构建需要 |

**一键启动**

```bash
git clone https://github.com/Doesking/ai-ppt-desktop.git
cd ai-ppt-desktop
python3 start.py
```

脚本自动检测环境、安装依赖、启动应用。更多命令见 `python3 start.py help`。

> 💡 也可以 `flutter pub get && flutter run -d macos`（或 `-d windows` / `-d linux`）手动运行。

---

## ✨ 核心功能

| 功能 | 说明 |
|------|------|
| 🎤 语音转 PPT | 实时录音或导入音频，AI 提取关键信息生成幻灯片 |
| 🎬 视频转 PPT | 导入视频，自动提取音频轨道与关键帧生成幻灯片 |
| 🤖 一键生成 | 输入主题，AI 规划结构、撰写内容、生成完整演示文稿 |
| 🎨 智能模板推荐 | 按主题与风格自动匹配模板，支持品牌库 |
| 🏢 品牌管理 | 定义配色 / 字体 / Logo，一键应用到所有幻灯片 |
| 👥 团队协作 | 协作会话与多人评论（**本地原型**：内存模拟，未接入真实网络同步，数据不出设备） |
| 📦 多格式导出 | PPTX、Markdown |

> **关于「团队协作」的边界**：协作当前为**本地功能原型**——会话、参与人与评论存储在内存中模拟，**不经过任何网络**（`collaboration_service.dart` 的 `initialize()` 注明"真实实现将初始化 WebSocket 连接"，当前未启用）。**当前版本没有真实跨设备同步**，数据不出设备。AI 内容生成（PPT 大纲/版面）100% 由本机 TFLite/ONNX 模型完成，断网可完整使用。若未来接入网络同步，将更新隐私政策并明确标注。

---

## 🏗️ 技术架构

```
表现层 (Flutter Desktop UI)  →  Riverpod 状态管理 · Google Fonts · 动画
业务逻辑层                  →  PPT / 音频 / 视频 / 品牌 / 协作 服务
AI 引擎层                  →  TensorFlow Lite · ONNX Runtime · 本地模型推理
数据层                     →  Hive (KV) · SQLite (关系) · 本地文件系统
```

---

## 📁 项目结构

```
ai-ppt-desktop/
├── lib/
│   ├── main.dart            # 应用入口
│   ├── app.dart             # MaterialApp 配置（主题 / 语言）
│   ├── core/theme/          # 设计 Token + 亮/暗主题
│   ├── core/i18n/           # 国际化（zh-CN / en-US）
│   ├── ai/                  # AI 引擎与处理器
│   ├── data/services/       # PPT · 音频 · 视频 · 品牌 · 协作
│   └── presentation/pages/  # 首页 · 编辑器 · 设置 · 品牌 · 协作 · 帮助
├── test/                    # 测试
├── docs/                    # 文档（开发指南 · 测试报告 · 发布清单）
├── scripts/                 # 构建与发布脚本
├── start.py                 # 一键启动脚本（唯一入口）
└── pubspec.yaml
```

---

## 📖 更多文档

| 文档 | 内容 |
|------|------|
| [开发指南](docs/legacy/DEVELOPMENT_GUIDE.md) | 环境准备、编码规范、提交规范 |
| [发布清单](docs/release_checklist.md) | 版本发布检查项 |
| [测试报告](docs/full_functional_test_report.md) | 功能测试结果 |
| [性能优化](docs/performance_optimization.md) | 性能分析与优化记录 |
| [隐私政策](docs/privacy.md) | 数据不出设备——无网络、无遥测、无账号 |

---

## 🤝 参与贡献

欢迎提交 Issue、PR 或建议。流程：Fork → 创建分支 → 提交 → 提 PR。

```bash
git checkout -b feat/your-feature
```

提交信息遵循 [Conventional Commits](https://www.conventionalcommits.org/)。详见 [CONTRIBUTING](CONTRIBUTING.md)。

---

## 📄 许可证

本项目基于 [MIT License](LICENSE) 开源。
