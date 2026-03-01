---
name: setup-agent-teams
description: Use when setting up multi-agent collaboration system with specialized roles, responsibilities, and Git workflow integration
allowed-tools: "Read, Write, Edit, Bash, Glob, Grep, AskUserQuestion"
---

# Setup Agent Teams

配置多代理协作系统，包括：
- 专业 Agent 角色定义
- 职责和权限分配
- Git 工作流集成
- Skills 和 Plugins 配置

## When to Use

- 需要多个 AI Agent 协作
- 大型或复杂项目
- 需要角色分工明确
- 需要代码审查和质量保证
- 需要前后端分离开发

## What This Skill Provides

### 配置文件
- `agent-teams-config.json` - Agent Teams 配置
- `CLAUDE.md` - Agent 行为约束规则
- `AGENT_ROLES.md` - Agent 角色说明
- `SKILLS_MATRIX.md` - Skills 矩阵

### 预设配置
- **frontend-team** - 前端开发团队（frontend-dev + tester）
- **backend-team** - 后端开发团队（backend-dev + tester）
- **fullstack-team** - 全栈开发团队（backend-dev + frontend-dev + tester + code-reviewer）
- **data-science-team** - 数据科学团队（researcher + data-engineer + tester）

## Prerequisites

在使用此 Skill 前，建议先运行 `/setup-git-workflow` 配置 Git 工作流。

## Implementation Steps

### Step 1: 收集项目信息

使用 AskUserQuestion 询问用户：

1. **项目类型**：
   - 前端项目（Frontend）
   - 后端项目（Backend）
   - 全栈项目（Fullstack）
   - 数据科学项目（Data Science）
   - 自定义配置（Custom）

2. **团队规模**：
   - 小型（2-3 个 Agents）
   - 中型（4-5 个 Agents）
   - 大型（6+ 个 Agents）

3. **是否已有 Agent Teams 配置**：
   - 是（需要备份现有配置）
   - 否（全新配置）

### Step 2: 选择或创建配置

根据用户选择的项目类型，使用对应的预设配置：

```bash
# 获取 Skill 目录路径（优先使用插件安装路径，兼容旧版 skills 目录）
if [ -n "$CLAUDE_PLUGIN_ROOT" ] && [ -d "$CLAUDE_PLUGIN_ROOT/skills/setup-agent-teams" ]; then
  SKILL_DIR="$CLAUDE_PLUGIN_ROOT/skills/setup-agent-teams"
elif [ -d "$HOME/.claude/skills/setup-agent-teams" ]; then
  SKILL_DIR="$HOME/.claude/skills/setup-agent-teams"
else
  echo "❌ 未找到 setup-agent-teams skill 目录"
  exit 1
fi

# 根据项目类型选择预设
case "$PROJECT_TYPE" in
  "frontend")
    PRESET="$SKILL_DIR/presets/frontend-team.json"
    ;;
  "backend")
    PRESET="$SKILL_DIR/presets/backend-team.json"
    ;;
  "fullstack")
    PRESET="$SKILL_DIR/presets/fullstack-team.json"
    ;;
  "data-science")
    PRESET="$SKILL_DIR/presets/data-science-team.json"
    ;;
  "custom")
    # 使用完整的模板配置
    PRESET="$SKILL_DIR/templates/agent-teams-config.json"
    ;;
esac
```

### Step 3: 创建 .claude 目录

如果项目中还没有 `.claude` 目录，创建它：

```bash
mkdir -p .claude
```

### Step 4: 复制配置文件

从预设或模板复制配置文件到项目：

```bash
# 复制 Agent Teams 配置
cp "$PRESET" .claude/agent-teams-config.json

# 复制文档模板
cp "$SKILL_DIR/templates/AGENT_ROLES.md" .
cp "$SKILL_DIR/templates/SKILLS_MATRIX.md" .
```

### Step 5: 更新或创建 CLAUDE.md

如果项目已有 CLAUDE.md，添加 Agent Teams 配置说明：

```bash
if [ -f "CLAUDE.md" ]; then
  # 检查是否已包含 Agent Teams 配置
  if ! grep -q "Agent Teams 项目配置" CLAUDE.md; then
    # 在文件开头添加 Agent Teams 配置
    cat "$SKILL_DIR/templates/CLAUDE.md.template" CLAUDE.md > CLAUDE.md.tmp
    mv CLAUDE.md.tmp CLAUDE.md
  fi
else
  # 创建新的 CLAUDE.md
  cp "$SKILL_DIR/templates/CLAUDE.md.template" CLAUDE.md
fi
```

### Step 6: 参数化替换

根据实际配置，替换 CLAUDE.md 中的占位符：

```bash
# 读取配置文件，计算团队和 Agent 数量
TEAM_COUNT=$(jq '.teams | length' .claude/agent-teams-config.json)
AGENT_COUNT=$(jq '[.teams[].agents | length] | add' .claude/agent-teams-config.json)

# 生成团队描述
TEAM_DESCRIPTION=$(jq -r '.teams[] | "- \(.name)：\([.agents[].role] | join("、"))"' .claude/agent-teams-config.json)

# 替换占位符
sed -i.bak "s/\[TEAM_COUNT\]/$TEAM_COUNT/g" CLAUDE.md
sed -i.bak "s/\[AGENT_COUNT\]/$AGENT_COUNT/g" CLAUDE.md
sed -i.bak "s|\[TEAM_DESCRIPTION\]|$TEAM_DESCRIPTION|g" CLAUDE.md

# 清理备份文件
rm -f CLAUDE.md.bak
```

### Step 7: 验证配置

验证配置文件的有效性：

```bash
# 验证 JSON 格式
if jq empty .claude/agent-teams-config.json 2>/dev/null; then
  echo "✅ Agent Teams 配置文件格式正确"
else
  echo "❌ Agent Teams 配置文件格式错误"
  exit 1
fi

# 检查必需字段
REQUIRED_FIELDS=("version" "enabled" "teams")
for field in "${REQUIRED_FIELDS[@]}"; do
  if jq -e ".$field" .claude/agent-teams-config.json > /dev/null; then
    echo "✅ 字段 '$field' 存在"
  else
    echo "❌ 缺少必需字段 '$field'"
    exit 1
  fi
done
```

### Step 8: 显示配置摘要

向用户展示配置的摘要信息：

```bash
echo "=== Agent Teams 配置摘要 ==="
echo ""
echo "团队数量: $TEAM_COUNT"
echo "Agent 数量: $AGENT_COUNT"
echo ""
echo "团队和 Agent："
jq -r '.teams[] | "\n团队: \(.name)\n描述: \(.description)\nAgents:\n\(.agents[] | "  - \(.id) (\(.role))")"' .claude/agent-teams-config.json
```

### Step 9: 安装推荐的 Plugins（可选）

根据配置的 Agents，安装推荐的 Plugins：

```bash
# 提取所有 Agent 使用的 plugins
PLUGINS=$(jq -r '[.teams[].agents[].plugins[]] | unique | .[]' .claude/agent-teams-config.json)

echo ""
echo "推荐安装的 Plugins："
echo "$PLUGINS"
echo ""
echo "使用以下命令安装："
echo "claude plugin install <plugin-name>"
```

### Step 10: 输出完成报告

向用户展示配置完成的摘要：

```markdown
✅ Agent Teams 配置完成！

## 已安装的配置

### 配置文件
- .claude/agent-teams-config.json - Agent Teams 配置
- CLAUDE.md - Agent 行为约束规则
- AGENT_ROLES.md - Agent 角色说明
- SKILLS_MATRIX.md - Skills 矩阵

### 配置的团队

[显示团队和 Agent 列表]

## 下一步

1. **阅读文档**
   - 查看 AGENT_ROLES.md 了解每个 Agent 的职责
   - 查看 SKILLS_MATRIX.md 了解 Skills 分配

2. **自定义配置**（可选）
   - 编辑 .claude/agent-teams-config.json 调整 Agent 配置
   - 修改 CLAUDE.md 添加项目特定规则

3. **安装推荐的 Plugins**
   ```bash
   # 根据配置安装 plugins
   claude plugin install feature-dev
   claude plugin install commit-commands
   claude plugin install superpowers
   # ... 其他 plugins
   ```

4. **开始协作**
   - 使用 `/brainstorming` 规划任务
   - 分配任务给不同的 Agents
   - 遵循 Git 工作流规范

## 配置说明

### 前端团队（frontend-team）
- **frontend-dev** - 前端开发
- **tester** - 测试工程师

适用于：React/Vue/Angular 项目、单页应用、移动端 Web 应用

### 后端团队（backend-team）
- **backend-dev** - 后端开发
- **tester** - 测试工程师

适用于：API 服务、微服务、服务端应用

### 全栈团队（fullstack-team）
- **backend-dev** - 后端开发
- **frontend-dev** - 前端开发
- **tester** - 测试工程师
- **code-reviewer** - 代码审查员

适用于：全栈 Web 应用、SaaS 产品、企业应用

### 数据科学团队（data-science-team）
- **researcher** - 技术研究员
- **data-engineer** - 数据工程师
- **tester** - 测试工程师

适用于：数据分析项目、机器学习项目、数据管道

## 需要帮助？

- 查看 AGENT_ROLES.md 了解 Agent 角色详情
- 查看 SKILLS_MATRIX.md 了解 Skills 分配
- 查看 CLAUDE.md 了解 Git 工作流规则
- 使用 `/brainstorming` 开始任务规划
```

## Customization

用户可以根据需要自定义配置：

### 1. 添加新的 Agent

编辑 `.claude/agent-teams-config.json`，在对应的 team 中添加新的 agent：

```json
{
  "id": "new-agent-id",
  "role": "新角色",
  "description": "角色描述",
  "capabilities": ["capability1", "capability2"],
  "responsibilities": [
    "职责1",
    "职责2"
  ],
  "tools": ["Read", "Write", "Edit", "Bash"],
  "file_patterns": ["**/*.ext"],
  "plugins": ["plugin1", "plugin2"],
  "model": "claude-opus-4-6",
  "priority": 1
}
```

### 2. 修改 Agent 权限

在 `tools` 字段中添加或删除工具：

```json
"tools": ["Read", "Write", "Edit", "Bash", "Grep", "Glob"]
```

### 3. 调整文件访问范围

修改 `file_patterns` 字段：

```json
"file_patterns": [
  "**/*.js",
  "**/*.ts",
  "**/src/**",
  "!**/node_modules/**"
]
```

### 4. 配置 Plugins 和 Skills

在 `plugins` 字段中添加需要的 plugins：

```json
"plugins": [
  "feature-dev",
  "commit-commands",
  "code-review",
  "superpowers"
]
```

## Integration with Other Skills

这个 Skill 可以与以下 Skills 配合使用：

- `/setup-git-workflow` - 配置 Git 工作流（建议先运行）
- `/brainstorming` - 任务规划和分工
- `/commit` - 自动生成规范的提交消息
- `/review-pr` - 代码审查
- `/feature-dev` - 功能开发

## Error Handling

### 常见问题

1. **配置文件格式错误**
   - 使用 `jq` 验证 JSON 格式
   - 检查是否有缺失的必需字段

2. **Agent ID 冲突**
   - 确保每个 Agent 的 ID 唯一
   - 使用描述性的 ID（如 `backend-dev`，而不是 `agent1`）

3. **Plugin 不存在**
   - 检查 Plugin 名称是否正确
   - 使用 `claude plugin list` 查看可用的 Plugins

4. **权限问题**
   - 确保 `.claude` 目录有正确的权限
   - 使用 `chmod 755 .claude` 设置权限

## Advanced Configuration

### 使用环境变量

可以在配置中使用环境变量：

```json
{
  "model": "${CLAUDE_MODEL:-claude-opus-4-6}",
  "priority": "${AGENT_PRIORITY:-1}"
}
```

### 条件配置

根据项目类型或环境启用不同的配置：

```json
{
  "enabled": true,
  "environment": "development",
  "teams": [...]
}
```

### 配置继承

可以创建基础配置，然后在项目中扩展：

```bash
# 全局基础配置
~/.claude/.claude/agent-teams-config.json

# 项目特定配置（会覆盖全局配置）
<project>/.claude/agent-teams-config.json
```

## Notes

- Agent Teams 配置是项目级的，不会影响其他项目
- 建议将配置文件提交到版本控制，团队共享
- 可以根据项目阶段调整 Agent 配置（开发阶段 vs 维护阶段）
- 定期审查和更新 Agent 配置，确保符合项目需求
