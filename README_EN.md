# AI PPT Desktop

> 🎯 Cross-platform desktop app that turns voice/video into PPT in one click · Flutter · macOS / Windows / Linux

English | [中文](README.md)

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Platform-macOS%20%7C%20Windows%20%7C%20Linux-brightgreen" alt="Platform">
  <img src="https://img.shields.io/badge/License-MIT-blue" alt="License">
  <img src="https://img.shields.io/github/stars/Doesking/ai-ppt-desktop" alt="Stars">
</p>

> Drop in a recording or video, and the AI builds a fully-structured PPT for you — or just type a topic. Built for enterprise teams, with one-click brand application.

---

## 🚀 Quick Start

> One command, up and running in 30 seconds.

**Requirements**

| Dependency | Version | Notes |
|------|------|------|
| Flutter SDK | ≥ 3.10 | check `flutter --version` |
| Python 3 | ≥ 3.8 | for the launcher script |
| Xcode / Visual Studio | latest | only needed for the respective platform build |

**One-command launch**

```bash
git clone https://github.com/Doesking/ai-ppt-desktop.git
cd ai-ppt-desktop
python3 start.py
```

The script detects the environment, installs dependencies, and launches the app. See `python3 start.py help` for more.

> 💡 Or manually: `flutter pub get && flutter run -d macos` (or `-d windows` / `-d linux`).

---

## ✨ Features

| Feature | Description |
|------|------|
| 🎤 Voice to PPT | Record live or import audio; AI extracts key info into slides |
| 🎬 Video to PPT | Import video; auto-extract audio track and keyframes into slides |
| 🤖 One-click Generate | Type a topic; AI plans structure, writes content, builds the deck |
| 🎨 Smart Template Matching | Auto-picks templates by topic & style; enterprise brand library |
| 🏢 Brand Management | Define colors / fonts / logo; apply to all slides in one click |
| 👥 Team Collaboration | Collaboration sessions & multi-user comments (**local prototype**: in-memory simulation, no real network sync, data stays on device) |
| 📦 Multi-format Export | PPTX, Markdown |

> **About the "Team Collaboration" boundary**: collaboration is currently a **local functional prototype** — sessions, participants and comments are simulated in memory and **do not traverse any network** (`collaboration_service.dart`'s `initialize()` notes "a real implementation would initialize WebSocket connections"; not enabled). **There is no real cross-device sync in the current version** — data never leaves the device. AI content generation (PPT outline/layout) is 100% done by on-device TFLite/ONNX models; fully usable offline. If network sync is added in the future, this policy will be updated and clearly noted.

---

## 🏗️ Architecture

```
Presentation (Flutter Desktop UI)  →  Riverpod state · Google Fonts · animations
Business logic                    →  PPT / audio / video / brand / collaboration services
AI engine layer                  →  TensorFlow Lite · ONNX Runtime · local model inference
Data layer                       →  Hive (KV) · SQLite (relational) · local filesystem
```

---

## 📁 Project Structure

```
ai-ppt-desktop/
├── lib/
│   ├── main.dart            # app entry
│   ├── app.dart             # MaterialApp config (theme / locale)
│   ├── core/theme/          # design tokens + light/dark themes
│   ├── core/i18n/           # internationalization (zh-CN / en-US)
│   ├── ai/                  # AI engines & processors
│   ├── data/services/       # PPT · audio · video · brand · collaboration
│   └── presentation/pages/  # home · editor · settings · brands · collaboration · help
├── test/                    # tests
├── docs/                    # docs (dev guide · test reports · release checklist)
├── scripts/                 # build & release scripts
├── start.py                 # one-command launcher (single entry)
└── pubspec.yaml
```

---

## 📖 More Docs

| Doc | Content |
|------|------|
| [Development Guide](docs/legacy/DEVELOPMENT_GUIDE.md) | Environment setup, coding style, commit conventions |
| [Release Checklist](docs/release_checklist.md) | Version release checks |
| [Test Report](docs/full_functional_test_report.md) | Functional test results |
| [Performance](docs/performance_optimization.md) | Performance analysis & optimizations |
| [Privacy Policy](docs/privacy.md) | Data never leaves your device — no network, no telemetry, no account |

---

## 🤝 Contributing

Issues, PRs and suggestions are welcome. Workflow: Fork → branch → commit → PR.

```bash
git checkout -b feat/your-feature
```

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/). See [CONTRIBUTING](CONTRIBUTING.md).

---

## 📄 License

Released under the [MIT License](LICENSE).
