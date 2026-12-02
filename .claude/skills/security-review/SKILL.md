---
name: security-review
description: ai-ppt-desktop 的安全检查清单。改动文件导入、用户路径、模型加载、品牌 JSON、或准备合并任何处理外部输入的 PR 前用这个 Skill 自查一遍。适用于"处理上传文件"、"导入视频/音频"、"导入品牌文件"、"安全审计"。
license: MIT
---

# ai-ppt-desktop 安全检查清单

完整审计结论见根目录 [`SECURITY.md`](../../../SECURITY.md)。

## 每次改动前问一遍

### 1. 外部输入从哪来？

本项目有 4 类外部输入：

| 来源 | 例子 | 风险 |
|---|---|---|
| 用户选文件 | `FilePicker` 选音频 / 视频 / 品牌 JSON | 内容不可信 |
| 应用写文件 | 导出 `.pptx`、录音文件 | 输出路径 |
| 应用包内资源 | `assets/models/*.tflite` | 打包期供应链 |
| （当前无）网络 | — | 未来才有 |

### 2. 七个必查项

```bash
# 1) 有没有引入 shell 命令（最高危）
grep -rn "Process\.run\|Process\.start" lib/ --include=*.dart

# 2) 有没有新增网络调用
grep -rn "HttpClient\|http\.get\|Uri(" lib/ --include=*.dart

# 3) 有没有硬编码凭据
grep -rniE "(api[_-]?key|secret|token|password|bearer)[\"' ]*[:=]" lib/ --include=*.dart

# 4) 有没有动态执行
grep -rn "eval(" lib/ --include=*.dart

# 5) 新加的 File() 路径来自哪里？是不是用户可控？
grep -rn "File(" lib/ --include=*.dart

# 6) 有没有新的 jsonDecode / fromMap（不可信数据反序列化）
grep -rn "jsonDecode\|fromMap" lib/ --include=*.dart

# 7) 有没有新的三方依赖（供应链面）
git diff origin/main -- pubspec.yaml
```

### 3. 硬性规则

- **禁止** `Process.run(..., shell: true)`。要用外部程序，走**参数数组**：
  `Process.run('ffmpeg', ['-i', path, out])`，因为文件名可能含 `` ` ``、`$()`、`;`
- 用户路径先 `p.normalize()` 再校验前缀；输出文件名**不要**拼用户输入
- `jsonDecode` 必须包在 `try/catch`，且**不要**把原始 `$e` 回传到 UI
- 新依赖要问：真用了吗？没用就删（见 SECURITY.md 的 L-1）

## 输出格式

审完按这个结构汇报，不要只说"没问题"：

```
## 安全自查：<改动名>
- 外部输入来源：...
- 7 项检查结果：1. 无 / 2. 无 / ...
- 新增风险：无 / 有（说明）
- 结论：可合并 / 需修改
```

## 什么时候必须跑

- 合并任何动到文件导入 / 导出、用户路径、模型加载的 PR
- 新增三方依赖时
- 接入 `ffmpeg` / `ffprobe` 时（现在还没有，但一旦接入立即重审）
