#!/usr/bin/env bash
# PreToolUse Hook: Guard against Git rule violations
# Input: JSON via stdin with tool_name and tool_input fields

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_name',''))" 2>/dev/null)

# Only intercept Bash tool calls
if [ "$TOOL_NAME" != "Bash" ]; then
  exit 0
fi

COMMAND=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('command',''))" 2>/dev/null)

# Check 1: Block direct push to protected branches
if echo "$COMMAND" | grep -qE "git push.*origin (main|master|develop)$|git push.*(main|master|develop)"; then
  if echo "$COMMAND" | grep -qv "\-u origin HEAD"; then
    echo "BLOCK: Attempted to push directly to a protected branch."
    echo "Protected branches: main, master, develop"
    echo "Use a feature branch: git checkout -b agent/<id>/feat-xxx && git push -u origin HEAD"
    exit 2
  fi
fi

# Check 2: Block force push to any branch
if echo "$COMMAND" | grep -qE "git push.*(--force|-f)"; then
  echo "BLOCK: Force push is not allowed on shared branches."
  echo "If you need to update your branch, use: git pull --rebase"
  exit 2
fi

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
