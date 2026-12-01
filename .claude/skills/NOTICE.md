# NOTICE — 上游 Skill 溯源与许可证

本项目 `.claude/skills/` 中的部分 Skill 移植自开源社区仓库。已逐个读取源码、检查许可证，并扫描脚本（无 curl / wget / base64 / eval / subprocess 等可疑模式）。

## 上游来源

| Skill 目录 | 上游仓库 | 许可证 | 源文件 |
|---|---|---|---|
| `tdd/` | [mattpocock/skills](https://github.com/mattpocock/skills) | MIT | `skills/engineering/tdd/` |
| `code-review-and-quality/` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) | MIT | `skills/code-review-and-quality/` |
| `planning-and-task-breakdown/` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) | MIT | `skills/planning-and-task-breakdown/` |
| `ponytail/` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | MIT | `skills/ponytail/` |
| `find-docs/` | [mxyhi/ok-skills](https://github.com/mxyhi/ok-skills) | Apache-2.0 | `find-docs/` |

## 本地改动

- 按本项目需求把每个 SKILL.md 的 `description` 改成**中文触发场景**（保留关键英文触发词），便于 Agent 自动命中。
- **未改动** SKILL.md 正文的方法论内容。

## 自研 Skill

- `ai-ppt-desktop-flutter/` —— 本项目原创（技术栈 / Design Token / i18n / 测试 / 构建 / 已知坑位）。
- 项目根 `AGENTS.md` —— 本项目原创的 AI 开发纪律，不复制任何第三方内容。

## 暂存未装（P1）

- `security-audit`（[cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill)，MIT）——处理上传文件（.pptx / .pdf / .mp3 / .wav / .mp4）前必跑；体量大（348K），按"仓库精简、装多了 Agent 会乱"原则留到 P1 再装。

## 参考但未采用

无 LICENSE 文件的仓库（anthropics/skills、JPeetz/agent-skills、ZyanWan/Skill-Hub、multica-ai/andrej-karpathy-skills）只读作格式参考，**未逐字复制**。AGPL-3.0 的 jub0t/Concat 仅作架构参考，未照搬代码。
