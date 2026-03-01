# Agent Teams Git 工作流规范

## 分支策略

### 分支命名规范

```
main                          # 生产分支，受保护
develop                       # 开发集成分支
agent/<agent-id>/<type>-<desc>  # Agent 工作分支

示例：
agent/backend-dev/feat-auth
agent/frontend-dev/fix-cache
agent/code-reviewer/review-pr-42
agent/architect/refactor-api
```

### 分支保护规则

#### main 分支
- ✅ 要求 Pull Request
- ✅ 要求至少 1 个审查批准
- ✅ 要求 CI 通过
- ✅ 要求分支是最新的
- ❌ 禁止直接推送
- ❌ 禁止 force push
- ❌ 禁止删除

#### develop 分支
- ✅ 要求 Pull Request
- ✅ 要求 CI 通过
- ❌ 禁止 force push
- ⚠️  仅 Orchestrator 可直接推送

## Agent 角色与权限

### 1. Orchestrator（主协调者）
**权限：**
- ✅ 可以合并到 main/develop
- ✅ 可以创建和删除分支
- ✅ 可以分配任务和 Issue
- ✅ 可以解决冲突

**职责：**
- 任务分配和协调
- PR 最终审批和合并
- 冲突仲裁
- 版本发布

### 2. Dev Agent（开发代理）
**权限：**
- ✅ 可以创建自己的 feature 分支
- ✅ 可以推送到自己的分支
- ✅ 可以创建 PR
- ❌ 不能直接合并到 main/develop
- ❌ 不能操作其他 Agent 的分支

**职责：**
- 功能开发
- Bug 修复
- 代码重构
- 单元测试

### 3. Review Agent（审查代理）
**权限：**
- ✅ 可以查看所有分支
- ✅ 可以评论 PR
- ✅ 可以批准/拒绝 PR
- ❌ 不能直接修改代码

**职责：**
- 代码审查
- 安全审计
- 最佳实践检查
- 性能分析

### 4. CI Agent（持续集成代理）
**权限：**
- ✅ 可以运行测试
- ✅ 可以构建项目
- ✅ 可以更新 PR 状态
- ❌ 不能修改代码

**职责：**
- 自动化测试
- 构建验证
- 安全扫描
- 部署触发

## 标准工作流程

### 1. 开始新任务

```bash
# 1. 同步最新代码
git checkout develop
git pull --rebase origin develop

# 2. 创建 Agent 专属分支
git checkout -b agent/<agent-id>/<type>-<description>

# 示例
git checkout -b agent/backend-dev/feat-jwt-auth
```

### 2. 开发过程

```bash
# 原子提交，保持职责单一
git add -p  # 交互式暂存
git commit -m "feat(auth): implement JWT token generation [agent: backend-dev]"

# 定期同步主线变更
git fetch origin
git rebase origin/develop
```

### 3. 创建 Pull Request

```bash
# 推送到远程
git push -u origin HEAD

# 创建 PR（通过 GitHub CLI 或 Web 界面）
gh pr create \
  --base develop \
  --title "feat(auth): JWT authentication system" \
  --body "Implements JWT token generation and validation. Closes #123"
```

### 4. 代码审查

- Review Agent 自动分析差异
- 提供改进建议
- 检查安全问题
- 验证测试覆盖率

### 5. 合并（Orchestrator 执行）

```bash
# Squash merge 保持历史整洁
git checkout develop
git pull --rebase
git merge --squash agent/backend-dev/feat-jwt-auth
git commit -m "feat(auth): JWT authentication system [agent: backend-dev]"
git push origin develop

# 删除已合并分支
git branch -d agent/backend-dev/feat-jwt-auth
git push origin --delete agent/backend-dev/feat-jwt-auth
```

## 提交规范（Conventional Commits）

### 格式

```
<type>(<scope>): <subject> [agent: <agent-id>]

[optional body]

[optional footer]
```

### Type 类型

| Type | 说明 | 版本号影响 | 示例 |
|------|------|-----------|------|
| `feat` | 新功能 | MINOR | 新增 API 端点 |
| `fix` | Bug 修复 | PATCH | 修复空指针异常 |
| `feat!` / `BREAKING` | 破坏性变更 | MAJOR | API 接口重构 |
| `refactor` | 代码重构 | - | 提取公共方法 |
| `test` | 测试相关 | - | 添加单元测试 |
| `chore` | 维护任务 | - | 依赖更新 |
| `docs` | 文档更新 | - | 更新 README |
| `style` | 代码格式 | - | 格式化代码 |
| `perf` | 性能优化 | - | 优化查询 |
| `ci` | CI/CD | - | 更新 workflow |

### 示例

```bash
# 新功能
feat(auth): implement JWT refresh token rotation [agent: backend-dev]

# Bug 修复
fix(cache): resolve race condition in Redis pool [agent: backend-dev]

# 重构
refactor(api): extract validation middleware [agent: backend-dev]

# 测试
test(auth): add integration tests for token expiry [agent: tester]

# 破坏性变更
feat(api)!: redesign authentication endpoints [agent: architect]

BREAKING CHANGE: Authentication endpoints now require OAuth2 flow
```

## 冲突处理

### 预防策略

1. **任务拆分细粒度**：避免多个 Agent 同时修改同一文件
2. **定期同步**：每天至少 rebase 一次到 develop
3. **文件依赖图**：Orchestrator 在分配任务时检查依赖

### 冲突检测

```bash
# 尝试 rebase
git rebase origin/develop

# 如果有冲突，记录冲突文件
git diff --name-only --diff-filter=U

# 中止 rebase，保留原始状态
git rebase --abort
```

### 冲突解决

1. **Dev Agent 不自行解决跨 Agent 冲突**
2. **上报给 Orchestrator**：
   ```
   CONFLICT: files [auth.ts, token.ts] overlap with agent/frontend-dev
   Needs orchestrator review.
   ```
3. **Orchestrator 协调**：
   - 分析冲突原因
   - 决定保留哪个版本
   - 或者重新设计接口

## 安全规则

### 绝对禁止 ❌

- 直接 push 到 main/develop
- `git push --force` 到共享分支
- 提交敏感信息（密钥、密码、API Key）
- 跳过 CI 强制合并
- 删除共享历史提交

### 必须执行 ✅

- 每个任务独立分支
- 使用 Conventional Commits
- PR 前 rebase 到最新
- CI 通过后才合并
- 合并后删除分支

### 最佳实践 ⭐

- 原子提交，职责单一
- 每天同步 develop
- PR 描述关联 Issue
- Squash merge 保持整洁
- Tag 语义化版本

## Git 配置

### Agent 基础配置

```bash
# 使用项目提供的模板
cp .gitconfig.agent-template ~/.gitconfig.agent

# 编辑配置，替换 [ROLE] 和 [role]
# 例如：backend-dev, frontend-dev, code-reviewer

# 在项目中使用
git config --local include.path ~/.gitconfig.agent
```

### 提交模板

```bash
# 设置提交模板
git config --local commit.template .gitmessage
```

### Pre-commit Hooks

```bash
# 安装 pre-commit
pip install pre-commit

# 安装 hooks
pre-commit install
pre-commit install --hook-type commit-msg

# 手动运行检查
pre-commit run --all-files
```

## CI/CD 集成

### GitHub Actions 示例

```yaml
name: PR Validation

on:
  pull_request:
    branches: [develop, main]

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Lint
        run: npm run lint
      - name: Type Check
        run: npm run type-check
      - name: Unit Tests
        run: npm run test:unit
      - name: Security Scan
        run: npm audit
      - name: Build
        run: npm run build
```

## 快速参考

### 常用命令

```bash
# Agent 同步主线
git fetch origin && git rebase origin/develop

# Agent 推送分支
git push -u origin HEAD

# 清理已合并分支
git branch --merged | grep -v '\*\|main\|develop' | xargs -n 1 git branch -d

# 查看提交历史
git log --graph --oneline --all

# 查看文件变更
git diff --stat origin/develop
```

### 问题排查

```bash
# 查看当前状态
git status -sb

# 查看远程分支
git branch -r

# 查看冲突文件
git diff --name-only --diff-filter=U

# 撤销最后一次提交（保留更改）
git reset --soft HEAD~1

# 放弃本地更改
git restore <file>
```

## 版本发布

### 语义化版本

- **MAJOR**：破坏性变更（feat! / BREAKING CHANGE）
- **MINOR**：新功能（feat）
- **PATCH**：Bug 修复（fix）

### 发布流程

```bash
# 1. 从 develop 创建 release 分支
git checkout -b release/v1.2.0 develop

# 2. 更新版本号和 CHANGELOG
npm version minor -m "chore(release): v1.2.0"

# 3. 合并到 main
git checkout main
git merge --no-ff release/v1.2.0
git tag -a v1.2.0 -m "Release v1.2.0"

# 4. 合并回 develop
git checkout develop
git merge --no-ff release/v1.2.0

# 5. 推送
git push origin main develop --tags

# 6. 删除 release 分支
git branch -d release/v1.2.0
```

---

**文档版本**：v1.0
**最后更新**：2026-02-28
**维护者**：Orchestrator Agent
