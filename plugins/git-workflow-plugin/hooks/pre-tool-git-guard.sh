#!/usr/bin/env bash
# PreToolUse Hook: Guard against Git rule violations
# Input: JSON via stdin with tool_name and tool_input fields

INPUT=$(cat)
PROTECTED_BRANCHES="main master develop"

get_tool_name() {
  local value=""

  if command -v python3 >/dev/null 2>&1; then
    value=$(printf "%s" "$INPUT" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('tool_name',''))" 2>/dev/null || true)
  fi

  if [ -z "$value" ] && command -v jq >/dev/null 2>&1; then
    value=$(printf "%s" "$INPUT" | jq -r '.tool_name // empty' 2>/dev/null || true)
  fi

  if [ -z "$value" ]; then
    value=$(printf "%s" "$INPUT" | tr '\n' ' ' | sed -nE 's/.*"tool_name"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p')
  fi

  printf "%s" "$value"
}

get_command() {
  local value=""

  if command -v python3 >/dev/null 2>&1; then
    value=$(printf "%s" "$INPUT" | python3 -c "import sys, json; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('command') or d.get('tool_input',{}).get('cmd',''))" 2>/dev/null || true)
  fi

  if [ -z "$value" ] && command -v jq >/dev/null 2>&1; then
    value=$(printf "%s" "$INPUT" | jq -r '.tool_input.command // .tool_input.cmd // empty' 2>/dev/null || true)
  fi

  if [ -z "$value" ]; then
    value=$(printf "%s" "$INPUT" | tr '\n' ' ' | sed -nE 's/.*"command"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p')
  fi

  printf "%s" "$value"
}

is_force_push() {
  local push_cmd="$1"
  echo "$push_cmd" | grep -qE '(^|[[:space:]])(--force-with-lease|--force|-f)([[:space:]]|$)'
}

is_push_to_protected_branch() {
  local push_cmd="$1"
  local branch

  for branch in $PROTECTED_BRANCHES; do
    if echo "$push_cmd" | grep -qE "(^|[[:space:]])origin[[:space:]]+${branch}([[:space:]]|$)"; then
      return 0
    fi

    if echo "$push_cmd" | grep -qE "(:|refs/heads/)${branch}([[:space:]]|$)"; then
      return 0
    fi

    if echo "$push_cmd" | grep -qE "(^|[[:space:]])${branch}([[:space:]]|$)"; then
      return 0
    fi
  done

  return 1
}

TOOL_NAME=$(get_tool_name)

# Only intercept Bash tool calls
if [ "$TOOL_NAME" != "Bash" ]; then
  exit 0
fi

COMMAND=$(get_command)
if [ -z "$COMMAND" ]; then
  echo "WARN: Unable to parse Bash command in PreToolUse hook. Skipping Git guard checks." >&2
  exit 0
fi

# Check 1 and 2: Validate all git push command segments
PUSH_SEGMENTS=$(printf "%s" "$COMMAND" | tr '\n' ';' | sed 's/&&/;/g; s/||/;/g; s/|/;/g')
while IFS= read -r raw_segment; do
  segment=$(echo "$raw_segment" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')

  if ! echo "$segment" | grep -qE "(^|[[:space:]])git[[:space:]]+push([[:space:]]|$)"; then
    continue
  fi

  if is_force_push "$segment"; then
    echo "BLOCK: Force push is not allowed on shared branches."
    echo "If you need to update your branch, use: git pull --rebase"
    exit 2
  fi

  if is_push_to_protected_branch "$segment"; then
    echo "BLOCK: Attempted to push directly to a protected branch."
    echo "Protected branches: $PROTECTED_BRANCHES"
    echo "Use a feature branch: git checkout -b agent/<id>/feat-xxx && git push -u origin HEAD"
    exit 2
  fi
done <<< "$(printf "%s\n" "$PUSH_SEGMENTS")"

# Check 3: Warn if commit message doesn't follow Conventional Commits
if echo "$COMMAND" | grep -qE "git commit -m"; then
  MSG=$(echo "$COMMAND" | sed -n "s/.*-m [\"']\(.*\)[\"'].*/\1/p")
  if [ -n "$MSG" ]; then
    if ! echo "$MSG" | grep -qE "^(feat|fix|docs|style|refactor|test|chore|perf|ci|build|revert)(\(.+\))?: .+ \[agent: .+\]$"; then
      echo "WARN: Commit message may not follow Conventional Commits format."
      echo "Expected: <type>(<scope>): <subject> [agent: <agent-id>]"
      echo "Example:  feat(auth): add JWT support [agent: backend-dev]"
      echo "Proceeding, but please verify the commit message format."
    fi
  fi
fi

exit 0
