#!/usr/bin/env sh
# SPDX-License-Identifier: LicenseRef-SCNC-1.0
# Atomic installer for Strong Copyleft + No Claude License (SCNC-1.0)
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/ShintoKosei/scnc/main/install.sh | sh -s -- --holder "Your Name" --year 2026 --with-guards

set -eu

BASE_URL="${SCNC_BASE_URL:-https://raw.githubusercontent.com/ShintoKosei/scnc/main}"
LOCAL_DIR="${SCNC_LOCAL_DIR:-}"
HOLDER=""
YEAR=""
WITH_GUARDS=0
GUARD_MARKER="<!-- SCNC-1.0-AI-GUARD:START -->"

usage() {
  cat <<'EOF'
SCNC-1.0 Atomic Installer (Strong Copyleft + No Claude License)

Options:
  --holder <name>     Copyright holder name (default: git config user.name)
  --year <YYYY>       Copyright year (default: current UTC year)
  --with-guards       Also install CLAUDE.md, .claude/settings.json, and prepend AGENTS.md
  --base-url <url>    Override upstream base URL (env: SCNC_BASE_URL)
  --local-dir <path>  Install from a local scnc checkout instead of network (env: SCNC_LOCAL_DIR)
  -h, --help          Show this help message
EOF
}

die() {
  printf 'scnc install error: %s\n' "$1" >&2
  exit 1
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --holder)
      [ "$#" -ge 2 ] || die "--holder requires a value"
      HOLDER="$2"
      shift 2
      ;;
    --holder=*)
      HOLDER="${1#*=}"
      shift
      ;;
    --year)
      [ "$#" -ge 2 ] || die "--year requires a value"
      YEAR="$2"
      shift 2
      ;;
    --year=*)
      YEAR="${1#*=}"
      shift
      ;;
    --with-guards)
      WITH_GUARDS=1
      shift
      ;;
    --base-url)
      [ "$#" -ge 2 ] || die "--base-url requires a value"
      BASE_URL="$2"
      shift 2
      ;;
    --base-url=*)
      BASE_URL="${1#*=}"
      shift
      ;;
    --local-dir)
      [ "$#" -ge 2 ] || die "--local-dir requires a value"
      LOCAL_DIR="$2"
      shift 2
      ;;
    --local-dir=*)
      LOCAL_DIR="${1#*=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown option: $1 (use --help for usage)"
      ;;
  esac
done

if [ -z "$YEAR" ]; then
  YEAR="$(date -u +%Y)"
fi

if [ -z "$HOLDER" ]; then
  if command -v git >/dev/null 2>&1; then
    HOLDER="$(git config --get user.name 2>/dev/null || true)"
  fi
fi

if [ -z "$HOLDER" ]; then
  die "copyright holder not specified and 'git config user.name' is empty; pass --holder \"Your Name\""
fi

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/scnc-install.XXXXXX")"
STAGING_FILES=""

cleanup() {
  rm -rf "$TMP_DIR"
  if [ -n "$STAGING_FILES" ]; then
    for f in $STAGING_FILES; do
      rm -f "$f" 2>/dev/null || true
    done
  fi
}
trap cleanup EXIT INT TERM

fetch_file() {
  rel_path="$1"
  dest_path="$2"

  if [ -n "$LOCAL_DIR" ]; then
    src_path="${LOCAL_DIR%/}/${rel_path}"
    [ -f "$src_path" ] || die "local source file not found: $src_path"
    cp "$src_path" "$dest_path"
  else
    url="${BASE_URL%/}/${rel_path}"
    if command -v curl >/dev/null 2>&1; then
      curl -fsSL "$url" -o "$dest_path" || die "failed to download $url"
    elif command -v wget >/dev/null 2>&1; then
      wget -qO "$dest_path" "$url" || die "failed to download $url"
    else
      die "neither curl nor wget is installed"
    fi
  fi

  [ -s "$dest_path" ] || die "fetched file is empty: $rel_path"
}

atomic_install() {
  src_file="$1"
  target_file="$2"
  target_dir="$(dirname "$target_file")"
  mkdir -p "$target_dir"
  stage_file="${target_dir}/.scnc-tmp-$$-$(basename "$target_file")"
  STAGING_FILES="$STAGING_FILES $stage_file"
  cp "$src_file" "$stage_file"
  mv -f "$stage_file" "$target_file"
}

# 1. Fetch and render SCNC-1.0.txt -> LICENSE atomically
RAW_LICENSE="$TMP_DIR/SCNC-1.0.txt"
RENDERED_LICENSE="$TMP_DIR/LICENSE"
fetch_file "SCNC-1.0.txt" "$RAW_LICENSE"

SCNC_YEAR="$YEAR" SCNC_HOLDER="$HOLDER" awk '
  function replace_all(str, needle, repl,    pos, out) {
    out = ""
    while ((pos = index(str, needle)) > 0) {
      out = out substr(str, 1, pos - 1) repl
      str = substr(str, pos + length(needle))
    }
    return out str
  }
  {
    line = replace_all($0, "<year>", ENVIRON["SCNC_YEAR"])
    line = replace_all(line, "<copyright holders>", ENVIRON["SCNC_HOLDER"])
    print line
  }
' "$RAW_LICENSE" > "$RENDERED_LICENSE"

if grep -q '<year>\|<copyright holders>' "$RENDERED_LICENSE"; then
  die "template placeholder substitution failed"
fi

atomic_install "$RENDERED_LICENSE" "./LICENSE"
printf 'Installed LICENSE (SCNC-1.0, Copyright (c) %s %s)\n' "$YEAR" "$HOLDER"

# 2. Optional Drop-In AI Guard Kit
if [ "$WITH_GUARDS" -eq 1 ]; then
  RAW_CLAUDE="$TMP_DIR/CLAUDE.md"
  RAW_AGENTS="$TMP_DIR/AGENTS.md"
  RAW_SETTINGS="$TMP_DIR/claude-settings.json"

  fetch_file "guards/CLAUDE.md" "$RAW_CLAUDE"
  fetch_file "guards/AGENTS.md" "$RAW_AGENTS"
  fetch_file "guards/claude-settings.json" "$RAW_SETTINGS"

  atomic_install "$RAW_CLAUDE" "./CLAUDE.md"
  printf 'Installed CLAUDE.md\n'

  atomic_install "$RAW_SETTINGS" "./.claude/settings.json"
  printf 'Installed .claude/settings.json\n'

  MERGED_AGENTS="$TMP_DIR/AGENTS.merged.md"
  if [ -f "./AGENTS.md" ]; then
    if grep -Fq "$GUARD_MARKER" "./AGENTS.md"; then
      printf 'Skipped AGENTS.md (SCNC-1.0 guard already present)\n'
    else
      {
        cat "$RAW_AGENTS"
        printf '\n'
        cat "./AGENTS.md"
      } > "$MERGED_AGENTS"
      atomic_install "$MERGED_AGENTS" "./AGENTS.md"
      printf 'Prepended SCNC-1.0 guard to existing AGENTS.md\n'
    fi
  else
    atomic_install "$RAW_AGENTS" "./AGENTS.md"
    printf 'Installed AGENTS.md\n'
  fi
fi
