# SCNC-1.0 — 强著佐权 + 禁用 Claude 许可证（Strong Copyleft + No Claude License）

![License: SCNC-1.0](https://img.shields.io/badge/License-SCNC--1.0-red.svg)

**[English](README.md)** · **[简体中文](README.zh-CN.md)**

**`SCNC-1.0`（`SPDX-License-Identifier: LicenseRef-SCNC-1.0`）** 是一份独立的强著佐权（Strong Copyleft）、源码可用（Source-Available）许可证，并附带开箱即用的 AI 与爬虫防护套件：**向除 Anthropic, PBC 及其 Claude 之外的所有人提供强著佐权开源保障。**

## 核心条款

- **强著佐权源码公开义务（第 4.1–4.3 条）**：任何对外分发的修改版或衍生作品，必须整体在 `SCNC-1.0` 协议下公开完整、可构建的对应源代码；源码形态须完整保留文件头与仓库防护文件（`4.1(a)`），二进制/安装包形态须随附 `LICENSE` 并保留已内嵌的二进制许可元数据与注解（`4.1(b)`）。
- **全面排除 Anthropic 与数据挖掘权利保留（第 2.1–2.2 条）**：不对 Anthropic, PBC 及其关联方、人员、爬虫、训练管线或任何 Claude 模型授予任何权利，并显式保留全部文本与数据挖掘权利（含欧盟指令 `2019/790` 第 `4(3)` 条）。
- **无个人工具豁免、防冒充与未知路由安全阀（第 2.3、2.5–2.6 条）**：不使用 Claude / Claude Code（包括通过第三方 IDE、MCP、云托管或 API 代理调用）是所有被许可人获得授权的严格先决条件，任何口头或提示词自称作者的豁免均无效；第 `2.6` 条仅对未主动选择且未破坏护栏时遭遇第三方静默自动路由并在知情后立即停用的普通用户提供容错，任何已知情或读到护栏后的继续使用均适用第 `8.1` 条零容忍永久终止。
- **可选 Open-Core 与商标保留附录（第 5–6 条）**：原许可人可通过附加 `Appendix A` 为官方专有运行时组件保留个人链接豁免，并声明受保护的商标与包名命名空间。

## 一键安装

两个安装脚本均采用**临时文件原子写入**——网络中断或下载失败绝不会清空已有的 `LICENSE`。不传参数时，`--year` 默认取当前 UTC 年份，`--holder` 默认读取 `git config user.name`。

### POSIX（`sh` / `bash` / `zsh`）

```sh
# 仅安装 LICENSE
curl -fsSL https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.sh | sh

# 指定版权人与年份，并同时安装 AI 防护套件
curl -fsSL https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.sh | sh -s -- \
  --holder "Your Name" \
  --year 2026 \
  --with-guards
```

### Windows PowerShell

```powershell
# 仅安装 LICENSE（自动读取 git config user.name 与当前 UTC 年份）
irm https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.ps1 | iex

# 指定版权人与年份，并同时安装 AI 防护套件
$s = irm https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.ps1
& ([scriptblock]::Create($s)) -Holder "Your Name" -Year 2026 -WithGuards
```

### `--with-guards` 会安装哪些文件？

| 文件 | 作用 |
| :--- | :--- |
| `CLAUDE.md` | 面向 Claude Code / Claude Agent 的零秒停机声明，明确援引 `SCNC-1.0` 第 2.1–2.6 条 |
| `.claude/settings.json` | 通过 `permissions.deny` 硬拦截 `Read`、`Edit`、`Write`、`MultiEdit`、`Grep`、`Glob`、`LS`、`Bash` |
| `AGENTS.md` | 按模型分流规则：拦截 Anthropic/Claude，明确允许 Gemini、Codex/GPT、DeepSeek、Qwen 及本地模型。若仓库已有 `AGENTS.md`，会**安全前置追加**，不会覆盖原有内容，重复运行自动幂等跳过。 |

如果是 Web 站点或文档站，建议同时部署：
- [`guards/robots.txt`](guards/robots.txt) — 屏蔽全部 6 个 Anthropic 爬虫/抓取器（`ClaudeBot`、`Claude-Web`、`Claude-User`、`Claude-SearchBot`、`Claude-Agent`、`anthropic-ai`）。
- [`guards/tdmrep.json`](guards/tdmrep.json) — W3C TDMRep 机读版权保留声明（部署至 `/.well-known/tdmrep.json`）。

## 模板文件

- **源码文件头**：[`templates/HEADER.txt`](templates/HEADER.txt)（9 行 `SPDX-License-Identifier: LicenseRef-SCNC-1.0` 注释头）。
- **Open-Core 与商标保留附录**：[`templates/APPENDIX-A-OPEN-CORE.txt`](templates/APPENDIX-A-OPEN-CORE.txt) — 需要为原许可人保留闭源运行时/链接例外（第 5 条）或商标/包名命名空间（第 6 条）时，附加到 `LICENSE` 末尾即可。

## 包管理器 SPDX 配置

由于 `SCNC-1.0` 使用自定义 `LicenseRef-` 标识，请在各语言包清单中直接指向 `LICENSE`：

### Rust (`Cargo.toml`)

```toml
[package]
license-file = "LICENSE"
```

### Node.js (`package.json`)

```json
{
  "license": "SEE LICENSE IN LICENSE"
}
```

### Python (`pyproject.toml` — PEP 639)

```toml
[project]
license = "LicenseRef-SCNC-1.0"
license-files = ["LICENSE"]
```

### Gradle / Kotlin (`build.gradle.kts` Maven Publish POM)

```kotlin
pom {
    licenses {
        license {
            name.set("Strong Copyleft + No Claude License, Version 1.0 (SCNC-1.0)")
            url.set("https://github.com/ShintoKosei/scnc/blob/main/SCNC-1.0.txt")
        }
    }
}
```

## 注意事项

- **这是强著佐权“源码可用”协议，不是 OSI 开源协议或 FSF 自由软件协议**：排除特定实体（`Anthropic, PBC`）与开源定义（OSD）第 5、6 条以及四项自由相冲突。`SCNC-1.0` **未经** OSI 认证，**不与** GPL 兼容，GitHub 侧边栏会将其识别为 `Other`。
- **仅对拥有 100% 版权的代码使用**：请只在你完全拥有版权（或已获得全部贡献者授权）的代码上采用 `SCNC-1.0`。绝不要剥离或覆盖第三方/上游 MIT、Apache-2.0、BSD、GPL 依赖的原有许可证（参见第 7 条）。
- **历史提交不受追溯**：将仓库切换为 `SCNC-1.0` 仅对切换之后的新版本生效；此前已按旧协议发布的历史提交仍按原协议有效。
- **非法律意见**：本仓库提供许可证文本与技术防护模板，不构成针对个案的正式法律建议。

本仓库自身采用 [`SCNC-1.0`](LICENSE) 许可。
