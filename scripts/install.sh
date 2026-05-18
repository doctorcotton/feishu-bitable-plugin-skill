#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="feishu-bitable-plugin"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CANONICAL="$(cd "${SCRIPT_DIR}/.." && pwd)"

if [[ ! -f "${CANONICAL}/SKILL.md" ]]; then
  echo "Error: SKILL.md not found at ${CANONICAL}" >&2
  exit 1
fi

install_link() {
  local agent_dir="$1"
  local target="${agent_dir}/${SKILL_NAME}"
  mkdir -p "${agent_dir}"
  if [[ -e "${target}" ]]; then
    rm -rf "${target}"
  fi
  ln -s "${CANONICAL}" "${target}"
  echo "Linked: ${target} -> ${CANONICAL}"
}

install_link "${HOME}/.cursor/skills"
install_link "${HOME}/.claude/skills"
install_link "${HOME}/.codex/skills"

echo "Install complete."
echo "  Repo: ${CANONICAL}"
echo "  Symlinks updated for Cursor, Claude Code, and Codex."
