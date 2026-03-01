#!/bin/bash

# Agent Teams Git 配置快速设置脚本
# 用于初始化项目的 Git 最佳实践配置

set -e

echo "🚀 Agent Teams Git 配置初始化"
echo "================================"
echo ""

# 检查是否在 Git 仓库中
if [ ! -d ".git" ]; then
    echo "❌ 错误：当前目录不是 Git 仓库"
    echo "请先运行: git init"
    exit 1
fi

echo "✅ 检测到 Git 仓库"
echo ""

# 1. 设置提交模板
echo "📝 配置提交模板..."
if [ -f ".gitmessage" ]; then
    git config --local commit.template .gitmessage
    echo "✅ 提交模板已设置"
else
    echo "⚠️  警告：.gitmessage 文件不存在"
fi
echo ""

# 2. 配置 Git 基础设置
echo "⚙️  配置 Git 基础设置..."
git config --local push.default current
git config --local push.autoSetupRemote true
git config --local pull.rebase true
git config --local rebase.autoStash true
git config --local branch.autoSetupMerge always
echo "✅ Git 基础设置完成"
echo ""

# 3. 安装 pre-commit hooks（如果可用）
echo "🔧 检查 pre-commit hooks..."
if command -v pre-commit &> /dev/null; then
    if [ -f ".pre-commit-config.yaml" ]; then
        echo "正在安装 pre-commit hooks..."
        pre-commit install
        pre-commit install --hook-type commit-msg
        echo "✅ Pre-commit hooks 已安装"
    else
        echo "⚠️  警告：.pre-commit-config.yaml 文件不存在"
    fi
else
    echo "⚠️  警告：pre-commit 未安装"
    echo "   安装方法: pip install pre-commit"
fi
echo ""

# 4. 创建默认分支（如果不存在）
echo "🌿 检查分支结构..."
current_branch=$(git branch --show-current)
if [ -z "$current_branch" ]; then
    echo "创建初始提交..."
    git add .
    git commit -m "chore: initial commit [agent: orchestrator]" || true
fi

# 检查 develop 分支
if ! git show-ref --verify --quiet refs/heads/develop; then
    echo "创建 develop 分支..."
    git branch develop
    echo "✅ develop 分支已创建"
else
    echo "✅ develop 分支已存在"
fi
echo ""

# 5. 显示配置摘要
echo "📊 配置摘要"
echo "================================"
echo "提交模板: $(git config --local commit.template || echo '未设置')"
echo "Push 策略: $(git config --local push.default)"
echo "Pull 策略: $(git config --local pull.rebase)"
echo "当前分支: $(git branch --show-current)"
echo ""

# 6. 显示下一步操作
echo "✨ 配置完成！"
echo ""
echo "📚 下一步操作："
echo "1. 查看 Git 工作流文档: cat GIT_WORKFLOW.md"
echo "2. 配置 Agent 身份:"
echo "   cp .gitconfig.agent-template ~/.gitconfig.agent"
echo "   编辑 ~/.gitconfig.agent 替换 [ROLE] 和 [role]"
echo "3. 创建第一个 feature 分支:"
echo "   git checkout -b agent/<agent-id>/<type>-<description>"
echo "4. 开始开发并遵循 Conventional Commits 规范"
echo ""
echo "🔗 相关文档："
echo "- GIT_WORKFLOW.md - Git 工作流完整指南"
echo "- ClaudeCodeGitBestPractices.html - 最佳实践可视化文档"
echo "- .gitmessage - 提交消息模板"
echo ""
