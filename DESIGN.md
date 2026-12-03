---
version: alpha
name: AI PPT Desktop
description: Material 3 Flutter desktop app, Apple-minimal surface design, blue accent. Light+dark themes from shared Design Token spec.
colors:
  # --- Light ---
  bg: "#FFFFFF"
  bg-alt: "#F7F8FA"
  text: "#111827"
  text-muted: "#6B7280"
  primary: "#2563EB"
  success: "#16A34A"
  warning: "#D97706"
  danger: "#DC2626"
  border: "#E5E7EB"
  # --- Dark ---
  bg-dark: "#0F1115"
  bg-alt-dark: "#16181D"
  text-dark: "#F3F4F6"
  text-muted-dark: "#9CA3AF"
  primary-dark: "#3B82F6"
  primary-fill-dark: "#1D4ED8"
  success-dark: "#22C55E"
  warning-dark: "#F59E0B"
  danger-dark: "#EF4444"
  border-dark: "#262A33"
  # --- Secondary/accent ---
  secondary: "#8B5CF6"
  accent: "#06B6D4"
rounded:
  card: 8px
  button: 6px
  pill: 999px
spacing:
  s1: 4px
  s2: 8px
  s3: 12px
  s4: 16px
  s5: 24px
  s6: 32px
typography:
  display:
    fontFamily: -apple-system
    fontSize: 28px
    fontWeight: 700
    lineHeight: 1.25
    letterSpacing: "-0.02em"
  heading:
    fontFamily: -apple-system
    fontSize: 20px
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "-0.02em"
  body:
    fontFamily: -apple-system
    fontSize: 14px
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0em"
  label:
    fontFamily: -apple-system
    fontSize: 14px
    fontWeight: 600
    lineHeight: 1.4
    letterSpacing: "0em"
  caption:
    fontFamily: -apple-system
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.4
    letterSpacing: "0em"
components:
  elevated-button:
    backgroundColor: "{colors.primary}"
    textColor: "#FFFFFF"
    typography: "{typography.label}"
    rounded: "{rounded.button}"
    padding: 12px 16px
  outlined-button:
    backgroundColor: "{colors.bg}"
    textColor: "{colors.primary}"
    typography: "{typography.label}"
    rounded: "{rounded.button}"
    padding: 12px 16px
  text-button:
    backgroundColor: "{colors.bg}"
    textColor: "{colors.primary}"
    typography: "{typography.label}"
    rounded: "{rounded.button}"
    padding: 8px 12px
  input:
    backgroundColor: "{colors.bg-alt}"
    textColor: "{colors.text}"
    typography: "{typography.body}"
    rounded: "{rounded.button}"
    padding: 12px 16px
  card:
    backgroundColor: "{colors.bg}"
    textColor: "{colors.text}"
    typography: "{typography.heading}"
    rounded: "{rounded.card}"
    padding: 16px
  snackbar:
    backgroundColor: "{colors.text}"
    textColor: "{colors.bg}"
    typography: "{typography.body}"
    rounded: "{rounded.card}"
    padding: 12px 16px
  appbar:
    backgroundColor: "{colors.bg}"
    textColor: "{colors.text}"
    typography: "{typography.heading}"
    rounded: "0px"
    padding: "0px"
---

# 说明：outlined-button / text-button / appbar 是「透明底」控件（在页面 bg 上渲染），
# DESIGN.md 里标注为 bg 表面色（= 透明 over bg 的实际呈现），保证对比度可计算且准确。
# AI PPT Desktop 设计系统

## Overview

AI PPT Desktop 是 **Material 3 Flutter** 桌面应用，视觉语言是**Apple-minimal 平面**（与 resume-craft 同源，且是共享 Design Token 规范 §3.1 的**参考实现**）：白底 `#FFFFFF`/浅灰 `#F7F8FA`、蓝 accent `#2563EB`、**零阴影**、`elevation: 0` 卡片用细边框 `#E5E7EB` 分区、8px 圆角卡片 / 6px 按钮 / 999px 胶囊。

两套主题（亮/暗）都由 `lib/core/theme/app_theme.dart` 的 `AppTokens`（**真正的 token 类，非文档**）驱动——改设计改这一处即可全局生效。系统字体栈（`-apple-system, "PingFang SC", "Microsoft YaHei", Inter, sans-serif`），**不用** Roboto/google_fonts。

> **WCAG AA 实测缺陷（记录）**：暗色主题主按钮为白字 on `#3B82F6`，对比度 **3.68:1**，低于 4.5:1（普通文字）。`ColorScheme.fromSeed` 在暗色下仍给 `onPrimary` 白字，因此这是真实缺陷。规范修正：暗色实底按钮用 `primary-fill-dark #1D4ED8`（白字 6.73:1 ✅）；`#3B82F6` 保留为暗色上的文字/描边 accent（on dark `#0F1115` = 5.12:1 ✅）。

## Colors

### 亮色

| Token | 值 | 用途 |
|---|---|---|
| bg | `#FFFFFF` | 页面 |
| bg-alt | `#F7F8FA` | 输入框底、分区 |
| text | `#111827` | 主文字 |
| text-muted | `#6B7280` | 次级 |
| primary | `#2563EB` | 唯一 accent（白字 5.15:1 ✅） |
| success | `#16A34A` | 成功 |
| warning | `#D97706` | 警告 |
| danger | `#DC2626` | 错误 |
| border | `#E5E7EB` | 分隔线、卡片描边 |

### 暗色

| Token | 值 | 用途 |
|---|---|---|
| bg-dark | `#0F1115` | 页面 |
| bg-alt-dark | `#16181D` | 输入框底、分区 |
| text-dark | `#F3F4F6` | 主文字 |
| text-muted-dark | `#9CA3AF` | 次级 |
| primary-dark | `#3B82F6` | 文字/描边 accent（on dark 5.12:1 ✅） |
| primary-fill-dark | `#1D4ED8` | 实底按钮（白字 6.73:1 ✅，见缺陷） |
| success-dark | `#22C55E` | 成功 |
| warning-dark | `#F59E0B` | 警告 |
| danger-dark | `#EF4444` | 错误 |
| border-dark | `#262A33` | 分隔线、卡片描边 |

### 次级 accent

secondary `#8B5CF6`（紫）、accent `#06B6D4`（青）——仅作少量点缀/图表系列色，不作主 CTA。

## Typography

系统字体栈（见 Overview）。无 webfont。

| Role | Size | Weight | 用途 |
|---|---|---|---|
| display | 28px | 700 | 首屏大标题 |
| heading | 20px | 600 | 页头/卡片标题 |
| body | 14px | 400 | 正文、按钮（14 语义） |
| label | 14px | 600 | 按钮/强调 |
| caption | 12px | 400 | 辅助 |

## Layout Principles

- **零阴影平面**：卡片 `elevation: 0`，用 `border` 细线 + 8px 圆角分区，不投影。
- **间距 4 的倍数**（4/8/12/16/24/32）。
- **AppBar 无 elevation**、透明底、居中标题。
- **浮动 SnackBar**（`SnackBarBehavior.floating`，8px 圆角）。

## Shapes

卡片 8px / 按钮 6px / 胶囊 999px。无渐变、无阴影、无描边双层。

## Components（Material 3 widget 映射）

- **elevated-button** — `ElevatedButton`：primary 实底、白字、6px 圆角、`elevation: 0`。暗色用 `primary-fill-dark`。
- **outlined-button** — `OutlinedButton`：primary 描边+文字、6px 圆角。
- **text-button** — `TextButton`：primary 文字、6px 圆角。
- **input** — `TextField`：`bg-alt` 填充、`border` 描边 6px；聚焦描边变 primary 且 2px。
- **card** — `Card`：`elevation: 0`、8px 圆角、`border` 描边。
- **snackbar** — `SnackBar`：`text` 底色、`bg` 字色、floating、8px 圆角。
- **appbar** — `AppBar`：透明、居中标题、`elevation: 0`。

## Do's and Don'ts

- **Do** 所有颜色/间距/圆角走 `AppTokens` 常量，**不要**在页面里硬编码色值——`app_theme.dart` 是唯一的 token 来源。
- **Do** 亮色用 `#2563EB`、暗色用 `#3B82F6`（文字/描边）与 `#1D4ED8`（实底按钮）。
- **Do** 卡片零阴影、边框分区（Apple-minimal）。
- **Do** 聚焦输入框描边变 primary（2px）。
- **Don't** 用 `#3B82F6` 作暗色实底按钮（白字 3.68:1 fail AA）——用 `#1D4ED8`。
- **Don't** 给卡片加阴影/渐变——本系统零阴影零渐变。
- **Don't** 用 Roboto / google_fonts——系统字体栈。
- **Don't** 在主 CTA 上使用 secondary 紫/ accent 青（仅点缀/图表）。
