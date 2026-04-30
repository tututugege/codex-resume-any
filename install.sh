#!/usr/bin/env bash
set -euo pipefail

prefix="${PREFIX:-$HOME/.local}"
bindir="$prefix/bin"

mkdir -p "$bindir"
install -m 0755 "$(dirname "$0")/bin/codex-resume-any" "$bindir/codex-resume-any"

cat <<EOF
Installed: $bindir/codex-resume-any

Make sure this directory is in PATH:
  export PATH="\$HOME/.local/bin:\$PATH"

Optional zsh alias:
  alias cra="codex-resume-any"
EOF
