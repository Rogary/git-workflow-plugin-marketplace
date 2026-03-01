#!/usr/bin/env bash
# SessionStart Hook: Check if Git workflow is configured for current project
# Reads project directory from CLAUDE_PROJECT_DIR env var (set by Claude Code)

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Only check if we're in a git repository
if ! git -C "$PROJECT_DIR" rev-parse --git-dir > /dev/null 2>&1; then
  exit 0
fi

# Check for Git workflow configuration files
CONFIGURED=true
MISSING=()

if [ ! -f "$PROJECT_DIR/.pre-commit-config.yaml" ]; then
  CONFIGURED=false
  MISSING+=(".pre-commit-config.yaml")
fi

if [ ! -f "$PROJECT_DIR/.gitmessage" ]; then
  CONFIGURED=false
  MISSING+=(".gitmessage")
fi

# If not configured, output a prompt message to Claude
if [ "$CONFIGURED" = false ]; then
  echo "Git workflow not configured for this project. Missing: ${MISSING[*]}"
  echo "Run /setup-git-workflow to configure Conventional Commits, pre-commit hooks, and branch strategy."
fi

exit 0
