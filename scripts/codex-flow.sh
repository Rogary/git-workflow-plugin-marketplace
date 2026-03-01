#!/usr/bin/env bash
set -euo pipefail

PROTECTED_BRANCHES_REGEX='^(main|master|develop)$'

usage() {
  cat <<'USAGE'
Usage:
  scripts/codex-flow.sh start <task-slug>
  scripts/codex-flow.sh submit "<commit-message>" "<pr-title>" ["<pr-body>"]

Commands:
  start   Create and checkout branch codex/<task-slug> from main.
  submit  Add, commit, push current branch, and create PR to main.
USAGE
}

require_git_repo() {
  git rev-parse --git-dir >/dev/null 2>&1 || {
    echo "ERROR: Current directory is not a git repository." >&2
    exit 1
  }
}

current_branch() {
  git rev-parse --abbrev-ref HEAD
}

ensure_not_protected_branch() {
  local branch
  branch="$(current_branch)"
  if [[ "$branch" =~ $PROTECTED_BRANCHES_REGEX ]]; then
    echo "ERROR: Refusing to continue on protected branch '$branch'." >&2
    exit 1
  fi
}

cmd_start() {
  local slug branch
  slug="${1:-}"

  if [[ -z "$slug" ]]; then
    echo "ERROR: Missing task slug." >&2
    usage
    exit 1
  fi

  if [[ ! "$slug" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
    echo "ERROR: task-slug must match ^[a-z0-9][a-z0-9-]*$" >&2
    exit 1
  fi

  branch="codex/$slug"

  git fetch origin main >/dev/null 2>&1 || true
  git checkout main
  git pull --ff-only origin main >/dev/null 2>&1 || true

  if git show-ref --verify --quiet "refs/heads/$branch"; then
    git checkout "$branch"
  else
    git checkout -b "$branch"
  fi

  echo "READY: working on branch '$branch'"
}

build_compare_url() {
  local remote_url branch owner_repo
  branch="$(current_branch)"
  remote_url="$(git remote get-url origin)"

  if [[ "$remote_url" =~ ^https://github.com/(.+)\.git$ ]]; then
    owner_repo="${BASH_REMATCH[1]}"
    echo "https://github.com/${owner_repo}/compare/main...${branch}?expand=1"
    return 0
  fi

  if [[ "$remote_url" =~ ^git@github.com:(.+)\.git$ ]]; then
    owner_repo="${BASH_REMATCH[1]}"
    echo "https://github.com/${owner_repo}/compare/main...${branch}?expand=1"
    return 0
  fi

  echo ""
}

cmd_submit() {
  local commit_msg title body branch compare_url
  commit_msg="${1:-}"
  title="${2:-}"
  body="${3:-Auto-created by scripts/codex-flow.sh}"

  if [[ -z "$commit_msg" || -z "$title" ]]; then
    echo "ERROR: submit needs commit message and PR title." >&2
    usage
    exit 1
  fi

  ensure_not_protected_branch
  branch="$(current_branch)"

  git add -A

  if git diff --cached --quiet; then
    echo "ERROR: No staged changes to commit." >&2
    exit 1
  fi

  git commit -m "$commit_msg"
  git push -u origin "$branch"

  if command -v gh >/dev/null 2>&1; then
    gh pr create --base main --head "$branch" --title "$title" --body "$body"
    return 0
  fi

  compare_url="$(build_compare_url)"
  if [[ -n "$compare_url" ]]; then
    echo "NOTICE: gh not installed. Open this URL to create PR:"
    echo "$compare_url"
  else
    echo "NOTICE: gh not installed and could not build compare URL from origin remote."
  fi
}

main() {
  local cmd
  cmd="${1:-}"
  shift || true

  require_git_repo

  case "$cmd" in
    start)
      cmd_start "$@"
      ;;
    submit)
      cmd_submit "$@"
      ;;
    -h|--help|help|"")
      usage
      ;;
    *)
      echo "ERROR: Unknown command '$cmd'" >&2
      usage
      exit 1
      ;;
  esac
}

main "$@"
