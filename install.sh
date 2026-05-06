#!/usr/bin/env bash
# install.sh — Install OpenAPI agent skills into AI coding tools
#
# Usage:
#   bash install.sh                  # Install into Claude Code + Cursor (default)
#   bash install.sh --claude         # Claude Code only
#   bash install.sh --cursor         # Cursor only
#   bash install.sh --windsurf       # Windsurf / Codeium only
#   bash install.sh --all            # All supported tools
#   bash install.sh --project        # Project-scoped install (.claude/ and .cursor/)
#   bash install.sh --help           # Show this help

set -euo pipefail

SKILLS=(openapi-spec-create openapi-spec-edit openapi-spec-review)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ─── colour helpers ───────────────────────────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; RESET='\033[0m'
ok()   { echo -e "${GREEN}✓${RESET} $*"; }
warn() { echo -e "${YELLOW}!${RESET} $*"; }
err()  { echo -e "${RED}✗${RESET} $*"; }
info() { echo -e "  $*"; }

# ─── helpers ─────────────────────────────────────────────────────────────────
check_skill_dirs() {
  for skill in "${SKILLS[@]}"; do
    if [[ ! -d "$SCRIPT_DIR/$skill" ]]; then
      err "Skill directory not found: $SCRIPT_DIR/$skill"
      echo "Run this script from the repo root that contains the skill folders."
      exit 1
    fi
  done
}

copy_skills() {
  local dest="$1"
  mkdir -p "$dest"
  for skill in "${SKILLS[@]}"; do
    cp -r "$SCRIPT_DIR/$skill" "$dest/"
    ok "Copied $skill → $dest/$skill"
  done
}

# ─── installers ──────────────────────────────────────────────────────────────
install_claude_code() {
  local dest="${HOME}/.claude/skills"
  echo ""
  echo "── Claude Code ─────────────────────────────────────────────────────────"
  copy_skills "$dest"
  info "Skills are auto-discovered from ~/.claude/skills/ — no further config needed."
}

install_cursor() {
  local dest="${HOME}/.cursor/skills"
  local agents_md="${HOME}/.cursor/AGENTS.md"
  echo ""
  echo "── Cursor ───────────────────────────────────────────────────────────────"
  copy_skills "$dest"

  # Append skill registrations to AGENTS.md if not already present
  if ! grep -q "openapi-spec-create" "$agents_md" 2>/dev/null; then
    mkdir -p "$(dirname "$agents_md")"
    cat >> "$agents_md" << 'BLOCK'

<available_skills>
<agent_skill fullPath="~/.cursor/skills/openapi-spec-create/SKILL.md">Create new OpenAPI 3.1/3.2 specs from scratch with version selection, API interview, templates, and Spectral validation.</agent_skill>
<agent_skill fullPath="~/.cursor/skills/openapi-spec-edit/SKILL.md">Edit existing OpenAPI specs, add endpoints, migrate 3.1→3.2, with minimal diffs and lint validation.</agent_skill>
<agent_skill fullPath="~/.cursor/skills/openapi-spec-review/SKILL.md">Audit OpenAPI specs for correctness, security, and completeness with a severity-tagged findings report.</agent_skill>
</available_skills>
BLOCK
    ok "Registered skills in $agents_md"
  else
    warn "Skills already registered in $agents_md — skipped"
  fi
}

install_windsurf() {
  local dest="${HOME}/.codeium/windsurf/rules"
  echo ""
  echo "── Windsurf (Codeium) ───────────────────────────────────────────────────"
  mkdir -p "$dest"
  for skill in "${SKILLS[@]}"; do
    cp "$SCRIPT_DIR/$skill/SKILL.md" "$dest/${skill}.md"
    ok "Copied $skill/SKILL.md → $dest/${skill}.md"
  done
  info "Windsurf loads .md rule files automatically from ~/.codeium/windsurf/rules/"
}

install_project() {
  echo ""
  echo "── Project-scoped (current directory: $(pwd)) ───────────────────────────"

  # Claude Code project scope
  local claude_dest=".claude/skills"
  copy_skills "$claude_dest"

  # Cursor project scope
  local cursor_dest=".cursor/skills"
  copy_skills "$cursor_dest"

  # Register in project AGENTS.md
  local agents_md="AGENTS.md"
  if ! grep -q "openapi-spec-create" "$agents_md" 2>/dev/null; then
    cat >> "$agents_md" << 'BLOCK'

<available_skills>
<agent_skill fullPath=".cursor/skills/openapi-spec-create/SKILL.md">Create new OpenAPI 3.1/3.2 specs from scratch.</agent_skill>
<agent_skill fullPath=".cursor/skills/openapi-spec-edit/SKILL.md">Edit existing OpenAPI specs.</agent_skill>
<agent_skill fullPath=".cursor/skills/openapi-spec-review/SKILL.md">Audit OpenAPI specs for correctness and security.</agent_skill>
</available_skills>
BLOCK
    ok "Registered skills in $agents_md"
  else
    warn "Skills already registered in $agents_md — skipped"
  fi

  # Windsurf project scope
  local windsurf_dest=".windsurf/rules"
  mkdir -p "$windsurf_dest"
  for skill in "${SKILLS[@]}"; do
    cp "$SCRIPT_DIR/$skill/SKILL.md" "$windsurf_dest/${skill}.md"
    ok "Copied $skill/SKILL.md → $windsurf_dest/${skill}.md"
  done
}

print_help() {
  cat << 'EOF'
install.sh — Install OpenAPI agent skills

Usage:
  bash install.sh [OPTIONS]

Options:
  (none)        Install into Claude Code + Cursor (global, recommended)
  --claude      Claude Code global install only  (~/.claude/skills/)
  --cursor      Cursor global install only       (~/.cursor/skills/)
  --windsurf    Windsurf global install only     (~/.codeium/windsurf/rules/)
  --all         Install into all supported tools
  --project     Project-scoped install in current directory
  --help        Show this help

Manual install instructions for other tools (Aider, Continue.dev, GitHub Copilot):
  See README.md → Installation Guide
EOF
}

# ─── parse args ──────────────────────────────────────────────────────────────
DO_CLAUDE=false
DO_CURSOR=false
DO_WINDSURF=false
DO_PROJECT=false

if [[ $# -eq 0 ]]; then
  DO_CLAUDE=true
  DO_CURSOR=true
fi

for arg in "$@"; do
  case "$arg" in
    --claude)   DO_CLAUDE=true ;;
    --cursor)   DO_CURSOR=true ;;
    --windsurf) DO_WINDSURF=true ;;
    --all)      DO_CLAUDE=true; DO_CURSOR=true; DO_WINDSURF=true ;;
    --project)  DO_PROJECT=true ;;
    --help|-h)  print_help; exit 0 ;;
    *)
      err "Unknown option: $arg"
      print_help
      exit 1
      ;;
  esac
done

# ─── main ────────────────────────────────────────────────────────────────────
echo "OpenAPI Skill Installer"
echo "Skills: ${SKILLS[*]}"

check_skill_dirs

$DO_CLAUDE   && install_claude_code
$DO_CURSOR   && install_cursor
$DO_WINDSURF && install_windsurf
$DO_PROJECT  && install_project

echo ""
echo "────────────────────────────────────────────────────────────────────────"
ok "Done! Restart your AI tool if it was already running."
echo ""
echo "Try it out:"
echo "  'Create an OpenAPI spec for a REST API with JWT auth'"
echo "  'Add a POST /orders endpoint to openapi.yaml'"
echo "  'Review this OpenAPI spec for security issues'"
echo ""
echo "For Aider, Continue.dev, and GitHub Copilot install instructions:"
echo "  see README.md → Installation Guide"
