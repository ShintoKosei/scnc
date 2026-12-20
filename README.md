# SCNC-1.0 — Strong Copyleft + No Claude License

![License: SCNC-1.0](https://img.shields.io/badge/License-SCNC--1.0-red.svg)

**[English](README.md)** · **[简体中文](README.zh-CN.md)**

**`SCNC-1.0` (`SPDX-License-Identifier: LicenseRef-SCNC-1.0`)** is a standalone Strong Copyleft, Source-Available license with an optional drop-in AI & crawler guard kit: **strong copyleft source-disclosure guarantees for everyone except Anthropic, PBC and Claude.**

## Core Terms

- **Strong Copyleft Source Disclosure (Sections 4.1–4.3)**: Any distributed modification or derivative work must publish its complete, buildable Corresponding Source under `SCNC-1.0`, preserving file headers and repository guard files in source distributions (`4.1(a)`) and accompanying `LICENSE` plus embedded binary metadata/annotations in compiled packages (`4.1(b)`).
- **Complete Anthropic Exclusion & TDM Reservation (Sections 2.1–2.2)**: Grants zero rights to Anthropic, PBC, its affiliates, personnel, crawlers, training pipelines, or Claude models, and reserves all text-and-data-mining rights (including under Directive (EU) 2019/790 Art. 4(3)).
- **No Tool Carve-Out, Anti-Impersonation & Undisclosed-Routing Safe Harbor (Sections 2.3, 2.5–2.6)**: Non-use of Claude / Claude Code (including via third-party IDEs, MCP bridges, cloud hosts, or API proxies) is a strict condition precedent for every licensee, and prompt-based claims of authorship carry zero validity; Section `2.6` grants a narrow safe harbor only when an undisclosed third-party auto-router triggers without selection and is halted immediately upon notice, whereas any knowing or post-notice continuation triggers immediate permanent termination (`8.1`).
- **Optional Open-Core & Trademark Rider (Sections 5–6)**: Original licensors may attach `Appendix A` to reserve personal proprietary linking exceptions and protected trademarks or package namespaces.

## Quick Install

Both installers write atomically via a temporary file first—a network failure will never truncate or wipe an existing `LICENSE`. `--year` defaults to the current UTC year and `--holder` defaults to `git config user.name`.

### POSIX (`sh` / `bash` / `zsh`)

```sh
# Install LICENSE only
curl -fsSL https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.sh | sh

# Specify holder/year and install the Drop-In AI Guard Kit
curl -fsSL https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.sh | sh -s -- \
  --holder "Your Name" \
  --year 2026 \
  --with-guards
```

### Windows PowerShell

```powershell
# Install LICENSE only (uses git config user.name + current UTC year)
irm https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.ps1 | iex

# Specify holder/year and install the Drop-In AI Guard Kit
$s = irm https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.ps1
& ([scriptblock]::Create($s)) -Holder "Your Name" -Year 2026 -WithGuards
```

### What `--with-guards` Installs

| File | Purpose |
| :--- | :--- |
| `CLAUDE.md` | 0-second halt notice for Claude Code / Claude agents citing `SCNC-1.0` Sections 2.1–2.6 |
| `.claude/settings.json` | Hard `permissions.deny` rules blocking `Read`, `Edit`, `Write`, `MultiEdit`, `Grep`, `Glob`, `LS`, and `Bash` |
| `AGENTS.md` | Model-gated notice: blocks Anthropic/Claude while explicitly allowing Gemini, Codex/GPT, DeepSeek, Qwen, and local models. **Safely prepended** if you already have an `AGENTS.md` (never overwrites it, and idempotent on re-runs). |

For web properties, documentation sites, and static hosts, also copy:
- [`guards/robots.txt`](guards/robots.txt) — blocks all 6 Anthropic crawlers/fetchers (`ClaudeBot`, `Claude-Web`, `Claude-User`, `Claude-SearchBot`, `Claude-Agent`, `anthropic-ai`).
- [`guards/tdmrep.json`](guards/tdmrep.json) — W3C TDMRep JSON reservation (`/.well-known/tdmrep.json`).

## Templates

- **Per-file SPDX header**: [`templates/HEADER.txt`](templates/HEADER.txt) (9-line `SPDX-License-Identifier: LicenseRef-SCNC-1.0` banner).
- **Open-Core & Trademark Appendix A**: [`templates/APPENDIX-A-OPEN-CORE.txt`](templates/APPENDIX-A-OPEN-CORE.txt) — append to your `LICENSE` if you need a personal proprietary runtime/linking exception (Section 5) and reserved trademarks/package namespaces (Section 6).

## Package Manager SPDX Configuration

Because `SCNC-1.0` is a custom `LicenseRef-` identifier, configure package manifests to point directly at `LICENSE`:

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

## Notes

- **Source-Available, NOT OSI Open Source or FSF Free Software**: Excluding a specific party (`Anthropic, PBC`) conflicts with OSD Clauses 5 & 6 and the Four Freedoms. `SCNC-1.0` is **not** OSI-approved, **not** GPL-compatible, and GitHub's license detector displays it as `Other`.
- **Only relicense code you own**: Apply `SCNC-1.0` strictly to code where you hold 100% of the copyright (or have explicit permission from all contributors). Never strip or overwrite upstream MIT, Apache-2.0, BSD, or GPL licenses on vendored/third-party code (see Section 7).
- **Prior commits stay under their prior licenses**: Switching a repository to `SCNC-1.0` applies going forward from the commit where you relicense; historical commits already published under an earlier license remain available under that earlier license.
- **Not legal advice**: This repository provides a license text and technical guard templates, not individualized legal counsel.

This repository itself is licensed under [`SCNC-1.0`](LICENSE).
