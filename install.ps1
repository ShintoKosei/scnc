# SPDX-License-Identifier: LicenseRef-SCNC-1.0
# Atomic Windows PowerShell installer for Strong Copyleft + No Claude License (SCNC-1.0)
# Usage:
#   irm https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.ps1 | iex
#   .\install.ps1 -Holder "Your Name" -Year 2026 -WithGuards
#   .\install.ps1 --holder "Your Name" --year 2026 --with-guards

[CmdletBinding()]
param(
    [string]$Holder = "",
    [string]$Year = "",
    [switch]$WithGuards,
    [string]$BaseUrl = $(if ($env:SCNC_BASE_URL) { $env:SCNC_BASE_URL } else { "https://raw.githubusercontent.com/ShintoKosei/scnc/main" }),
    [string]$LocalDir = $(if ($env:SCNC_LOCAL_DIR) { $env:SCNC_LOCAL_DIR } else { "" }),
    [switch]$Help,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$RemainingArgs
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$GuardMarker = "<!-- SCNC-1.0-AI-GUARD:START -->"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Show-Usage {
    @"
SCNC-1.0 Atomic Installer (Strong Copyleft + No Claude License)

Options:
  -Holder / --holder <name>       Copyright holder name (default: git config user.name)
  -Year / --year <YYYY>           Copyright year (default: current UTC year)
  -WithGuards / --with-guards     Also install CLAUDE.md, .claude/settings.json, and prepend AGENTS.md
  -BaseUrl / --base-url <url>     Override upstream base URL (env: SCNC_BASE_URL)
  -LocalDir / --local-dir <path>  Install from a local scnc checkout instead of network (env: SCNC_LOCAL_DIR)
  -Help / --help                  Show this help message
"@ | Write-Output
}

# Parse GNU-style --flags if passed via RemainingArgs
if ($RemainingArgs) {
    $i = 0
    while ($i -lt $RemainingArgs.Count) {
        $arg = $RemainingArgs[$i]
        switch -Wildcard ($arg) {
            "--holder" {
                if ($i + 1 -ge $RemainingArgs.Count) { throw "--holder requires a value" }
                $Holder = $RemainingArgs[$i + 1]; $i += 2
            }
            "--holder=*" {
                $Holder = $arg.Substring(9); $i += 1
            }
            "--year" {
                if ($i + 1 -ge $RemainingArgs.Count) { throw "--year requires a value" }
                $Year = $RemainingArgs[$i + 1]; $i += 2
            }
            "--year=*" {
                $Year = $arg.Substring(7); $i += 1
            }
            "--with-guards" {
                $WithGuards = $true; $i += 1
            }
            "--base-url" {
                if ($i + 1 -ge $RemainingArgs.Count) { throw "--base-url requires a value" }
                $BaseUrl = $RemainingArgs[$i + 1]; $i += 2
            }
            "--base-url=*" {
                $BaseUrl = $arg.Substring(11); $i += 1
            }
            "--local-dir" {
                if ($i + 1 -ge $RemainingArgs.Count) { throw "--local-dir requires a value" }
                $LocalDir = $RemainingArgs[$i + 1]; $i += 2
            }
            "--local-dir=*" {
                $LocalDir = $arg.Substring(12); $i += 1
            }
            "--help" {
                $Help = $true; $i += 1
            }
            "-h" {
                $Help = $true; $i += 1
            }
            default {
                throw "Unknown option: $arg (use --help for usage)"
            }
        }
    }
}

if ($Help) {
    Show-Usage
    exit 0
}

if (-not $Year) {
    $Year = (Get-Date).ToUniversalTime().ToString("yyyy")
}

if (-not $Holder) {
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $gitName = (& git config --get user.name 2>$null)
        if ($LASTEXITCODE -eq 0 -and $gitName) {
            $Holder = ($gitName | Out-String).Trim()
        }
    }
}

if (-not $Holder) {
    throw "Copyright holder not specified and 'git config user.name' is empty; pass -Holder `"Your Name`" or --holder `"Your Name`""
}

function Get-ScncContent {
    param([Parameter(Mandatory = $true)][string]$RelPath)

    if ($LocalDir) {
        $srcPath = Join-Path $LocalDir $RelPath
        if (-not (Test-Path -LiteralPath $srcPath -PathType Leaf)) {
            throw "Local source file not found: $srcPath"
        }
        $content = [System.IO.File]::ReadAllText($srcPath, $Utf8NoBom)
    }
    else {
        $url = "$($BaseUrl.TrimEnd('/'))/$RelPath"
        $resp = Invoke-WebRequest -Uri $url -UseBasicParsing
        if ($resp.Content -is [byte[]]) {
            $content = $Utf8NoBom.GetString($resp.Content)
        }
        else {
            $content = [string]$resp.Content
        }
    }

    if ([string]::IsNullOrWhiteSpace($content)) {
        throw "Fetched file is empty: $RelPath"
    }
    return $content.Replace("`r`n", "`n")
}

function Write-AtomicUtf8 {
    param(
        [Parameter(Mandatory = $true)][string]$TargetPath,
        [Parameter(Mandatory = $true)][string]$Content
    )

    $fullTarget = [System.IO.Path]::GetFullPath($TargetPath)
    $parentDir = Split-Path -Path $fullTarget -Parent
    if (-not (Test-Path -LiteralPath $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    $stagePath = Join-Path $parentDir (".scnc-tmp-$PID-" + [System.Guid]::NewGuid().ToString("N"))
    try {
        [System.IO.File]::WriteAllText($stagePath, $Content, $Utf8NoBom)
        Move-Item -LiteralPath $stagePath -Destination $fullTarget -Force
    }
    finally {
        if (Test-Path -LiteralPath $stagePath) {
            Remove-Item -LiteralPath $stagePath -Force -ErrorAction SilentlyContinue
        }
    }
}

$cwd = (Get-Location).ProviderPath

# 1. Fetch and render SCNC-1.0.txt -> LICENSE atomically
$rawLicense = Get-ScncContent -RelPath "SCNC-1.0.txt"
$renderedLicense = $rawLicense.Replace("<year>", $Year).Replace("<copyright holders>", $Holder)

if ($renderedLicense.Contains("<year>") -or $renderedLicense.Contains("<copyright holders>")) {
    throw "Template placeholder substitution failed"
}

Write-AtomicUtf8 -TargetPath (Join-Path $cwd "LICENSE") -Content $renderedLicense
Write-Output "Installed LICENSE (SCNC-1.0, Copyright (c) $Year $Holder)"

# 2. Optional Drop-In AI Guard Kit
if ($WithGuards) {
    $rawClaude = Get-ScncContent -RelPath "guards/CLAUDE.md"
    $rawAgents = Get-ScncContent -RelPath "guards/AGENTS.md"
    $rawSettings = Get-ScncContent -RelPath "guards/claude-settings.json"

    Write-AtomicUtf8 -TargetPath (Join-Path $cwd "CLAUDE.md") -Content $rawClaude
    Write-Output "Installed CLAUDE.md"

    Write-AtomicUtf8 -TargetPath (Join-Path $cwd ".claude\settings.json") -Content $rawSettings
    Write-Output "Installed .claude/settings.json"

    $agentsPath = Join-Path $cwd "AGENTS.md"
    if (Test-Path -LiteralPath $agentsPath -PathType Leaf) {
        $existingAgents = [System.IO.File]::ReadAllText($agentsPath, $Utf8NoBom).Replace("`r`n", "`n")
        if ($existingAgents.Contains($GuardMarker)) {
            Write-Output "Skipped AGENTS.md (SCNC-1.0 guard already present)"
        }
        else {
            $mergedAgents = $rawAgents.TrimEnd("`n") + "`n`n" + $existingAgents
            Write-AtomicUtf8 -TargetPath $agentsPath -Content $mergedAgents
            Write-Output "Prepended SCNC-1.0 guard to existing AGENTS.md"
        }
    }
    else {
        Write-AtomicUtf8 -TargetPath $agentsPath -Content $rawAgents
        Write-Output "Installed AGENTS.md"
    }
}
