# 安全审计 — ai-ppt-desktop

**日期**：2026-12-01
**范围**：`lib/` 全部 Dart 源码（语音 / 视频转 PPT、模板、品牌、协作、导出）
**方法**：静态审计 + `grep` 面扫描，逐项对照攻击面清单

---

## 结论

**未发现高危问题。** 本项目的攻击面比典型桌面 AI 应用小，核心原因是它**当前没有外部命令执行、没有网络调用、模型全部来自应用包**。

| 等级 | 数量 |
|---|---|
| 高危（RCE / 远程执行 / 凭据泄露） | 0 |
| 中危（路径穿越 / 反序列化执行） | 0 |
| 低危（信息泄露 / 依赖冗余） | 2（见下） |

---

## 攻击面清单与结论

### 1. 子进程 / 命令注入 — 不存在

```
$ grep -rn "Process\.run\|Process\.start" lib/ test/ --include=*.dart
(空)
```

`lib/` 与 `test/` 中**没有任何子进程调用**。视频 / 音频处理目前是纯 Dart 实现（`video_service.dart` 里 `// in real implementation, this would use ffmpeg` 仍是 mock），因此**没有命令注入面**。

> ⚠️ **未来风险**：一旦真的接入 `ffmpeg` / `ffprobe`，必须用**参数数组**形式（`Process.run('ffmpeg', ['--i', path, ...])`），**禁止** `shell: true` 拼字符串。用户选定的文件名可能包含 `` ` ``、`$()`、`;` 等元字符。

### 2. 网络调用 / SSRF — 不存在

```
$ grep -rn "HttpClient\|http\.get\|Uri(" lib/ --include=*.dart
(空)
```

`lib/` 里没有任何网络请求。`pubspec.yaml` 声明了 `dio`，但**代码未使用**（见低危 L-1）。

### 3. 模型文件来源 — 供应链安全

```dart
// lib/ai/models/model_manager.dart
final path = modelPath ?? 'assets/models/$modelName';
await engine.loadModel(path);
```

`.tflite` 模型从**应用包内的 `assets/models/`** 加载，不在运行时从网络拉取。恶意模型替换只能发生在**打包前**（仓库被入侵），不属于运行时攻击面。

### 4. 文件路径 — 低危 L-2

语音 / 视频导入的用户路径来自系统 `FilePicker`（用户显式选择的真实文件），输出路径由本应用用 `getApplicationDocumentsDirectory()` + 时间戳生成：

```dart
final name = '${prefix}_${DateTime.now().millisecondsSinceEpoch ~/ 1000}.pptx';
return p.join(dir.path, name);
```

`prefix` 是应用内硬编码字符串，不含用户输入，因此**不存在路径穿越**。

### 5. 不可信 JSON 反序列化 — 已缓解

`BrandService.importBrandFromFile()` 会 `jsonDecode` 用户提供的文件：

```dart
try {
  final content = await file.readAsString();
  final brandData = jsonDecode(content) as Map<String, dynamic>;
  return await createBrandProfile(...);
} catch (e) {
  throw Exception('Failed to import brand: $e');
}
```

- 反序列化整体包在 `try/catch` 中：格式错误、`as Map<String, dynamic>` 类型断言失败、`BrandColors.fromMap()` 收到非 Map 都会被捕获
- Dart 的 `jsonDecode` **不会执行任意代码**，只产出 `Map`/`List`/`String`/`num`/`bool`/`null`
- ⚠️ 低危：错误消息把原始 `$e`（可能含文件片段）回传给 UI

### 6. 动态代码执行 — 不存在

```
$ grep -rn "eval\|Function(" lib/ --include=*.dart
（仅 _tryCreate<T>(T Function() create) 等普通函数类型，非动态求值）
```

### 7. 硬编码凭据 — 不存在

```
$ grep -rniE "(api[_-]?key|secret|token|password|bearer)[\"' ]*[:=]" lib/ --include=*.dart
(空)
```

项目内不含任何 API key / token / 密码字面量。

---

## 低危项

| ID | 问题 | 建议 |
|---|---|---|
| **L-1** | `pubspec.yaml` 声明 `dio: ^5.2.1+1` 但 `lib/` 未使用 | 移除，减少供应链暴露面与体积 |
| **L-2** | `importBrandFromFile` 的异常消息直接回传原始 `$e` | 改成本地化提示 + 记日志，避免把文件片段展示到 UI |

---

## 未来加功能时的检查纪律

1. **禁止** `Process.run(..., shell: true)`；用参数数组
2. 所有外部输入路径先做 `p.normalize()` + 前缀校验
3. 新增网络调用必须走白名单 host，且要有证书校验
4. 用户文件一律 `try/catch` 包住反序列化，错误消息不回传原始异常
5. PR 前跑一次 `security-review` skill 的检查项（见 `.claude/skills/security-review/`）

## 漏洞报告

请通过 GitHub Issue（勾选 `security` 标签）私密报告，不要公开提交未修补的漏洞细节。

## 配套

- `.claude/skills/security-review/`：把上面 7 项检查做成 Agent 可自动命中的 Skill
- 未直接采用 [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill)（MIT，348K / 20 文件）：体量过大且是通用清单，改为本项目自研的精简版，只保留真实攻击面
