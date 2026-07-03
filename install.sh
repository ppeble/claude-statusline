#!/usr/bin/env bash
# Install the Claude Code statusline: symlink the script into ~/.claude/
# and patch ~/.claude/settings.json to point at it. Idempotent.
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
claude_dir="${HOME}/.claude"
script_src="${repo_dir}/statusline.sh"
script_dst="${claude_dir}/statusline.sh"
settings="${claude_dir}/settings.json"

command -v jq >/dev/null 2>&1 || { echo "error: jq is required (brew/apt install jq)"; exit 1; }

mkdir -p "${claude_dir}"

# 1. Symlink the script so 'git pull' in this repo updates it live.
ln -sfn "${script_src}" "${script_dst}"
echo "symlinked ${script_dst} -> ${script_src}"

# 2. Patch settings.json (create it if missing), backing up first.
if [ ! -f "${settings}" ]; then
  echo '{}' > "${settings}"
fi
cp "${settings}" "${settings}.bak.$(date +%Y%m%d%H%M%S)"

tmp="$(mktemp)"
jq '.statusLine = {"type":"command","command":"~/.claude/statusline.sh","padding":1}' \
  "${settings}" > "${tmp}"
mv "${tmp}" "${settings}"
echo "patched ${settings} (backup written alongside)"

echo "done. Start a new Claude Code session to see the statusline."
