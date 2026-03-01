# 如何保证 AI 按照 Git 最佳实践指南实施

## 🎯 多层保障机制

要确保 AI Agent 严格遵守 Git 最佳实践，需要建立**多层防护机制**，从软约束到硬约束逐层加强。

---

## 1️⃣ 第一层：CLAUDE.md 强制规则（已实施 ✅）

### 工作原理
- Claude Code 在每次会话开始时会自动读取 `CLAUDE.md`
- 文件内容会被注入到 AI 的系统提示中
- AI 在执行任何操作前都会参考这些规则

### 已实施的内容
✅ 在 `CLAUDE.md` 中添加了完整的 Git 强制规则：
- 绝对禁止的操作（BLOCKING）
- 必须执行的操作（REQUIRED）
- 操作前自检清单
- Agent 权限矩阵
- 违规处理流程

### 优势
- **零配置**：AI 自动遵守
- **实时生效**：每次会话都会加载
- **可追溯**：规则变更有 Git 历史

### 局限性
- 依赖 AI 的"自觉性"
- 无法物理阻止操作
- 需要 AI 正确理解规则

---

## 2️⃣ 第二层：Git Hooks 技术约束

### 实施方案

#### A. Pre-commit Hook（提交前检查）

创建 `.git/hooks/pre-commit`：

```bash
#!/bin/bash
# Pre-commit hook - 提交前验证

echo "🔍 执行 pre-commit 检查..."

# 1. 检查敏感文件
SENSITIVE_FILES=$(git diff --cached --name-only | grep -E '\.(env|key|pem|p12|pfx)$|secrets/|credentials\.json')
if [ -n "$SENSITIVE_FILES" ]; then
    echo "❌ 错误：检测到敏感文件"
    echo "$SENSITIVE_FILES"
    echo "这些文件不应提交到版本控制"
    exit 1
fi

# 2. 检查文件大小
LARGE_FILES=$(git diff --cached --name-only | xargs -I {} sh -c 'if [ -f "{}" ] && [ $(stat -f%z "{}") -gt 1048576 ]; then echo "{}"; fi')
if [ -n "$LARGE_FILES" ]; then
    echo "⚠️  警告：检测到大文件（>1MB）"
    echo "$LARGE_FILES"
    read -p "是否继续？(y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# 3. 运行 linter（如果配置了）
if [ -f "package.json" ] && grep -q "\"lint\"" package.json; then
    npm run lint --silent
    if [ $? -ne 0 ]; then
        echo "❌ Linter 检查失败"
        exit 1
    fi
fi

echo "✅ Pre-commit 检查通过"
```

#### B. Commit-msg Hook（提交消息检查）

创建 `.git/hooks/commit-msg`：

```bash
#!/bin/bash
# Commit-msg hook - 验证提交消息格式

COMMIT_MSG_FILE=$1
COMMIT_MSG=$(cat "$COMMIT_MSG_FILE")

# Conventional Commits 正则表达式
PATTERN="^(feat|fix|docs|style|refactor|perf|test|chore|ci)(\(.+\))?!?: .+ \[agent: [a-z-]+\]$"

if ! echo "$COMMIT_MSG" | grep -qE "$PATTERN"; then
    echo "❌ 提交消息不符合规范"
    echo ""
    echo "当前消息："
    echo "$COMMIT_MSG"
    echo ""
    echo "正确格式："
    echo "<type>(<scope>): <subject> [agent: <agent-id>]"
    echo ""
    echo "示例："
    echo "feat(auth): implement JWT token [agent: backend-dev]"
    echo "fix(cache): resolve Redis issue [agent: backend-dev]"
    exit 1
fi

echo "✅ 提交消息格式正确"
```

#### C. Pre-push Hook（推送前检查）

创建 `.git/hooks/pre-push`：

```bash
#!/bin/bash
# Pre-push hook - 推送前验证

CURRENT_BRANCH=$(git branch --show-current)
PROTECTED_BRANCHES="^(main|master|develop)$"

# 检查是否推送到保护分支
if echo "$CURRENT_BRANCH" | grep -qE "$PROTECTED_BRANCHES"; then
    echo "❌ 错误：禁止直接推送到保护分支 '$CURRENT_BRANCH'"
    echo ""
    echo "正确做法："
    echo "1. 创建 feature 分支"
    echo "2. 推送 feature 分支"
    echo "3. 创建 Pull Request"
    exit 1
fi

# 检查分支命名规范
BRANCH_PATTERN="^agent/[a-z-]+/(feat|fix|refactor|test|chore|docs)-[a-z0-9-]+$"
if ! echo "$CURRENT_BRANCH" | grep -qE "$BRANCH_PATTERN"; then
    echo "⚠️  警告：分支名称不符合规范"
    echo "当前分支：$CURRENT_BRANCH"
    echo "推荐格式：agent/<agent-id>/<type>-<description>"
    echo ""
    read -p "是否继续推送？(y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo "✅ Pre-push 检查通过"
```

### 安装 Hooks

创建安装脚本 `install-git-hooks.sh`：

```bash
#!/bin/bash
echo "📦 安装 Git Hooks..."

# 复制 hooks
cp hooks/pre-commit .git/hooks/pre-commit
cp hooks/commit-msg .git/hooks/commit-msg
cp hooks/pre-push .git/hooks/pre-push

# 添加执行权限
chmod +x .git/hooks/pre-commit
chmod +x .git/hooks/commit-msg
chmod +x .git/hooks/pre-push

echo "✅ Git Hooks 安装完成"
```

---

## 3️⃣ 第三层：GitHub 分支保护规则

### 在 GitHub 仓库设置中配置

#### 保护 `main` 分支：
1. Settings → Branches → Add rule
2. Branch name pattern: `main`
3. 启用以下规则：
   - ✅ Require a pull request before merging
   - ✅ Require approvals (至少 1 个)
   - ✅ Require status checks to pass before merging
   - ✅ Require branches to be up to date before merging
   - ✅ Do not allow bypassing the above settings
   - ✅ Restrict who can push to matching branches
   - ✅ Block force pushes
   - ✅ Do not allow deletions

#### 保护 `develop` 分支：
1. Settings → Branches → Add rule
2. Branch name pattern: `develop`
3. 启用以下规则：
   - ✅ Require a pull request before merging
   - ✅ Require status checks to pass before merging
   - ✅ Block force pushes

### 配置 CODEOWNERS

创建 `.github/CODEOWNERS`：

```
# 代码所有者配置
# 需要特定 Agent 审查的文件

# 后端代码
/api/**                 @architect
/server/**              @architect
/models/**              @architect

# 前端代码
/components/**          @architect
/pages/**               @architect
/styles/**              @architect

# 测试代码
/tests/**               @code-reviewer
/__tests__/**           @code-reviewer

# 配置文件
/.github/**             @architect
/CLAUDE.md              @architect
/GIT_WORKFLOW.md        @architect
```

---

## 4️⃣ 第四层：CI/CD 自动化检查

### GitHub Actions 工作流

创建 `.github/workflows/pr-validation.yml`：

```yaml
name: PR Validation

on:
  pull_request:
    branches: [develop, main]

jobs:
  validate-commits:
    name: 验证提交消息
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: 检查 Conventional Commits
        run: |
          # 获取 PR 中的所有提交
          COMMITS=$(git log --format=%s origin/${{ github.base_ref }}..HEAD)

          # 验证每个提交消息
          echo "$COMMITS" | while read -r msg; do
            if ! echo "$msg" | grep -qE '^(feat|fix|docs|style|refactor|perf|test|chore|ci)(\(.+\))?!?: .+ \[agent: [a-z-]+\]$'; then
              echo "❌ 提交消息不符合规范: $msg"
              exit 1
            fi
          done

  validate-branch:
    name: 验证分支名称
    runs-on: ubuntu-latest
    steps:
      - name: 检查分支命名
        run: |
          BRANCH="${{ github.head_ref }}"
          if ! echo "$BRANCH" | grep -qE '^agent/[a-z-]+/(feat|fix|refactor|test|chore|docs)-[a-z0-9-]+$'; then
            echo "❌ 分支名称不符合规范: $BRANCH"
            echo "应为: agent/<agent-id>/<type>-<description>"
            exit 1
          fi

  security-scan:
    name: 安全扫描
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: 检查敏感文件
        run: |
          SENSITIVE=$(git diff --name-only origin/${{ github.base_ref }}...HEAD | grep -E '\.(env|key|pem|p12|pfx)$|secrets/|credentials\.json' || true)
          if [ -n "$SENSITIVE" ]; then
            echo "❌ 检测到敏感文件:"
            echo "$SENSITIVE"
            exit 1
          fi

      - name: Secret 扫描
        uses: trufflesecurity/trufflehog@main
        with:
          path: ./
          base: ${{ github.event.repository.default_branch }}
          head: HEAD

  lint-and-test:
    name: 代码检查和测试
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'

      - name: Install dependencies
        run: npm ci

      - name: Run linter
        run: npm run lint

      - name: Run tests
        run: npm test

      - name: Build
        run: npm run build
```

---

## 5️⃣ 第五层：Agent 配置约束

### 在 agent-teams-config.json 中明确权限

已在配置中为每个 Agent 定义：
- `responsibilities`：明确职责范围
- `plugins`：限制可用的工具
- `file_patterns`：限制可操作的文件

### 示例：backend-dev 的约束

```json
{
  "id": "backend-dev",
  "responsibilities": [
    "创建和维护 feature 分支（agent/backend-dev/*）",
    "遵循 Conventional Commits 规范提交代码",
    "定期 rebase 到 develop 分支",
    "创建 Pull Request 并关联 Issue"
  ],
  "plugins": [
    "feature-dev",
    "commit-commands",  // 强制使用规范的提交命令
    "superpowers"
  ]
}
```

---

## 📊 保障机制总结

| 层级 | 机制 | 约束强度 | 实施难度 | 状态 |
|------|------|---------|---------|------|
| 1 | CLAUDE.md 规则 | 软约束 | 低 | ✅ 已实施 |
| 2 | Git Hooks | 中等约束 | 中 | 📝 待实施 |
| 3 | GitHub 分支保护 | 强约束 | 低 | 📝 待配置 |
| 4 | CI/CD 检查 | 强约束 | 中 | 📝 待实施 |
| 5 | Agent 配置 | 软约束 | 低 | ✅ 已实施 |

---

## 🚀 实施步骤

### 立即可用（已完成）
1. ✅ CLAUDE.md 中的强制规则
2. ✅ Agent Teams 配置更新
3. ✅ Git 工作流文档

### 需要手动配置
1. 📝 安装 Git Hooks：
   ```bash
   ./install-git-hooks.sh
   ```

2. 📝 配置 GitHub 分支保护：
   - 登录 GitHub → Settings → Branches
   - 按照第 3 层的说明配置

3. 📝 添加 CI/CD 工作流：
   - 创建 `.github/workflows/pr-validation.yml`
   - 提交并推送到仓库

---

## 🎯 效果验证

### 测试场景 1：尝试直接推送到 main
```bash
git checkout main
git push origin main
```
**预期结果**：
- Pre-push hook 阻止
- 显示错误消息和正确做法

### 测试场景 2：提交不规范的消息
```bash
git commit -m "added new feature"
```
**预期结果**：
- Commit-msg hook 阻止
- 显示格式要求和示例

### 测试场景 3：提交敏感文件
```bash
git add .env
git commit -m "feat: add config"
```
**预期结果**：
- Pre-commit hook 阻止
- 提示文件不应提交

---

## 💡 最佳实践建议

1. **渐进式实施**：
   - 先启用 CLAUDE.md 规则（已完成）
   - 再添加 Git Hooks
   - 最后配置 GitHub 保护

2. **定期审查**：
   - 每周检查 Git 操作日志
   - 发现违规及时调整规则

3. **持续改进**：
   - 收集 AI 的违规案例
   - 更新 CLAUDE.md 规则
   - 优化 Hooks 检查逻辑

4. **团队培训**：
   - 确保所有使用者了解规则
   - 提供快速参考文档
   - 建立问题反馈机制

---

## 📚 相关文件

- `CLAUDE.md` - AI 强制规则（已更新）
- `GIT_WORKFLOW.md` - 完整工作流指南
- `setup-git-config.sh` - 快速设置脚本
- `.pre-commit-config.yaml` - Pre-commit 配置
- `ClaudeCodeGitBestPractices.html` - 可视化文档

---

**总结**：通过多层保障机制，从 AI 的"自觉遵守"到技术的"强制约束"，确保 Git 最佳实践得到严格执行。
