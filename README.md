# git-workflow-plugin

A Claude Code plugin that configures Git workflow best practices and multi-agent team collaboration for your projects.

## Features

- **/setup-git-workflow** — Configure Conventional Commits, pre-commit hooks, branch strategy, and AI enforcement rules
- **/setup-agent-teams** — Configure multi-agent collaboration with specialized roles and Git workflow integration
- **SessionStart hook** — Automatically detects if Git workflow is configured when opening a project
- **PreToolUse hook** — Guards against Git rule violations (force push, push to protected branches)

## Installation

### Via GitHub Marketplace

```bash
claude plugin marketplace add <your-github>/git-workflow-plugin-marketplace
claude plugin install git-workflow-plugin@git-workflow-plugin-marketplace
```

### Local Development

```bash
claude --plugin-dir /path/to/git-workflow-plugin
```

## Usage

After installation:

```
/setup-git-workflow    # Configure Git workflow for current project
/setup-agent-teams     # Configure multi-agent collaboration
```

The hooks run automatically:
- **On session start**: Checks if project has Git workflow configured
- **Before Bash tool**: Intercepts violating `git push` and `git commit` commands

## License

MIT
