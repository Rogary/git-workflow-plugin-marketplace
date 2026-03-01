---
description: Configure Git workflow best practices for the current project (Conventional Commits, pre-commit hooks, branch strategy)
allowed-tools: [Read, Write, Edit, Bash, Glob, Grep, AskUserQuestion]
---

# Setup Git Workflow

为当前项目配置 Git 版本管理最佳实践。

## Instructions

Follow the setup-git-workflow skill instructions to:

1. 询问用户项目类型和 Agent 身份
2. 备份现有 Git 配置（如有）
3. 从 skill 模板复制配置文件到项目根目录
4. 执行参数化替换
5. 安装 pre-commit hooks
6. 更新或创建 CLAUDE.md
7. 输出配置完成报告

Arguments provided by user: $ARGUMENTS
