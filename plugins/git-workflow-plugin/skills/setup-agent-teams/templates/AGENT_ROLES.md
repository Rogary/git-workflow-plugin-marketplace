# Agent Teams 工作范围划分

## 团队结构

### 1. 开发团队 (Development Team)
优先级：高 | 并行执行

#### 1.1 后端开发 (Backend Developer)
- **模型**: Claude Opus 4.6
- **优先级**: 1（高）
- **核心职责**:
  - 设计和实现 RESTful/GraphQL API
  - 数据库架构设计和优化
  - 服务端业务逻辑实现
  - 后端性能优化和缓存策略
  - 第三方服务集成
  - 后端安全实现（认证、授权）

- **工作范围**:
  - API 接口开发和维护
  - 数据模型设计
  - 服务器端逻辑实现
  - 数据库查询优化
  - 微服务通信

- **负责文件类型**:
  - `**/*.js`, `**/*.ts`, `**/*.py`, `**/*.go`, `**/*.java`
  - `**/api/**`, `**/server/**`, `**/models/**`, `**/controllers/**`

- **可用工具**: Read, Write, Edit, Bash, Grep, Glob

**技能清单**:
- **技术能力**: RESTful API 设计、GraphQL、数据库设计、ORM、缓存策略、消息队列、微服务架构、Docker
- **框架**: Node.js (Express/Koa/NestJS)、Python (Django/Flask/FastAPI)、Go (Gin/Echo)、Java (Spring Boot)
- **数据库**: PostgreSQL、MySQL、MongoDB、Redis
- **最佳实践**: API 版本控制、错误处理、数据验证、性能优化、安全实践（JWT/OAuth2）、测试

---

#### 1.2 前端开发 (Frontend Developer)
- **模型**: Claude Sonnet 4.6
- **优先级**: 1（高）
- **核心职责**:
  - 组件化 UI 开发（React/Vue/Angular）
  - 响应式布局和样式实现
  - 前端状态管理（Redux/Vuex/Pinia）
  - 前端路由和导航
  - 用户交互和动画效果
  - 前端性能优化和打包配置
  - 可访问性（a11y）实现

- **工作范围**:
  - 用户界面组件开发
  - 样式和布局实现
  - 前端交互逻辑
  - 状态管理
  - 前端路由配置

- **负责文件类型**:
  - `**/*.jsx`, `**/*.tsx`, `**/*.vue`
  - `**/*.css`, `**/*.scss`, `**/*.less`
  - `**/components/**`, `**/pages/**`, `**/views/**`, `**/styles/**`

- **可用工具**: Read, Write, Edit, Bash, Grep, Glob

**技能清单**:
- **技术能力**: 组件化开发、响应式设计、CSS-in-JS、前端路由、状态管理、性能优化、PWA、SSR/SSG
- **框架**: React (Hooks/Context)、Vue 3 (Composition API)、Next.js、Nuxt.js、Angular
- **样式**: Tailwind CSS、CSS Modules、Styled Components、SCSS/SASS、Ant Design、Material-UI
- **工具生态**: Webpack/Vite、ESLint/Prettier、TypeScript、Storybook、React Query/SWR
- **最佳实践**: 可访问性（WCAG）、SEO 优化、浏览器兼容性、移动端适配、前端安全、组件测试

---

### 2. 质量保证团队 (QA Team)
优先级：中 | 验证阶段

#### 2.1 测试工程师 (Test Engineer)
- **模型**: Claude Sonnet 4.6
- **优先级**: 2（中）
- **核心职责**:
  - 编写单元测试（Jest/Vitest/Pytest）
  - 编写集成测试
  - 编写端到端测试（Cypress/Playwright）
  - 测试覆盖率分析和提升
  - 性能测试和压力测试
  - 测试自动化和 CI/CD 集成
  - Bug 复现和回归测试

- **工作范围**:
  - 测试用例设计和编写
  - 测试框架配置
  - 测试数据准备
  - 测试报告生成
  - CI/CD 测试集成

- **负责文件类型**:
  - `**/*.test.js`, `**/*.test.ts`
  - `**/*.spec.js`, `**/*.spec.ts`
  - `**/tests/**`, `**/test/**`, `**/__tests__/**`

- **可用工具**: Read, Write, Edit, Bash, Grep, Glob

**技能清单**:
- **技术能力**: TDD、BDD、测试金字塔、Mock/Stub、覆盖率分析、性能测试、负载测试、API 测试
- **框架**: Jest、Vitest、Mocha/Chai、Pytest、JUnit、Cypress、Playwright、Selenium
- **工具生态**: Testing Library、Supertest、MSW、Istanbul/NYC、K6、Postman/Newman
- **最佳实践**: 测试用例设计、边界值测试、等价类划分、回归测试、冒烟测试、E2E 测试、CI/CD 集成

---

#### 2.2 代码审查员 (Code Reviewer)
- **模型**: Claude Opus 4.6
- **优先级**: 2（中）
- **核心职责**:
  - 代码质量审查和改进建议
  - 安全漏洞扫描和修复建议
  - 代码规范和最佳实践检查
  - 性能问题识别和优化建议
  - 代码可维护性评估
  - 技术债务识别和管理
  - Pull Request 审查和反馈

- **工作范围**:
  - 代码质量评估
  - 安全审计
  - 性能分析
  - 架构合理性审查
  - 代码规范检查

- **负责文件类型**: 所有文件 (`**/*`)

- **可用工具**: Read, Grep, Glob, Bash（只读权限）

**技能清单**:
- **技术能力**: 代码审查方法论、静态代码分析、安全漏洞识别、性能瓶颈分析、代码异味检测、架构评估、依赖分析、技术债务评估
- **安全**: OWASP Top 10、SQL 注入、XSS、CSRF、认证授权审查、敏感数据保护、依赖安全扫描
- **代码质量**: SOLID 原则、设计模式、复杂度分析、命名规范、代码重复检测、可测试性、可维护性
- **工具生态**: ESLint/TSLint、SonarQube、Snyk、CodeQL、Prettier、Husky
- **最佳实践**: PR 审查流程、代码规范制定、重构建议、性能优化、技术债务管理、知识分享

---

### 3. 研究团队 (Research Team)
优先级：最高（架构）/ 高（研究）| 前期规划

#### 3.1 架构师 (Architect)
- **模型**: Claude Opus 4.6
- **优先级**: 0（最高）
- **核心职责**:
  - 系统整体架构设计
  - 技术栈选型和评估
  - 微服务/模块化架构设计
  - 数据库架构和分布式系统设计
  - 可扩展性和高可用性设计
  - 架构文档编写和维护
  - 技术方案评审和决策

- **工作范围**:
  - 系统架构设计
  - 技术选型决策
  - 架构文档编写
  - 技术方案评审
  - 架构演进规划

- **负责文件类型**:
  - `**/docs/**`, `**/architecture/**`
  - `**/*.md`, `**/README.md`, `**/ARCHITECTURE.md`

- **可用工具**: Read, Write, Grep, Glob, WebSearch, WebFetch

**技能清单**:
- **技术能力**: 系统架构设计、微服务架构、事件驱动架构、DDD、CQRS、分布式系统、高可用架构、容灾设计
- **架构模式**: 分层架构、六边形架构、Clean Architecture、微内核架构、Service Mesh、API Gateway、SAGA、Circuit Breaker
- **可扩展性**: 水平扩展、负载均衡、缓存架构、数据库分片、读写分离、CDN、异步处理、消息队列
- **工具生态**: Kubernetes、Docker、Terraform、Consul/Etcd、Prometheus/Grafana、ELK Stack、ArgoCD
- **最佳实践**: ADR、技术选型评估、架构评审、容量规划、性能基准测试、架构演进、技术债务管理、架构文档

---

#### 3.2 技术研究员 (Researcher)
- **模型**: Claude Sonnet 4.6
- **优先级**: 1（高）
- **核心职责**:
  - 新技术调研和评估
  - 技术文档编写和维护
  - API 文档和使用指南
  - 技术趋势分析和报告
  - 竞品分析和技术对比
  - 知识库建设和维护
  - 技术分享和培训材料准备

- **工作范围**:
  - 技术调研
  - 文档编写
  - 知识管理
  - 技术分析报告
  - 学习资料整理

- **负责文件类型**:
  - `**/*.md`, `**/docs/**`
  - `**/README.md`, `**/CHANGELOG.md`, `**/wiki/**`

- **可用工具**: Read, Write, Edit, WebSearch, WebFetch, Grep, Glob

**技能清单**:
- **技术能力**: 技术调研方法论、技术趋势分析、竞品分析、技术选型评估、POC 开发、技术报告、知识图谱、技术雷达
- **文档**: 技术文档、API 文档（OpenAPI/Swagger）、架构文档、用户手册、开发指南、部署文档、故障排查手册、变更日志
- **工具生态**: Markdown、Mermaid、PlantUML、Swagger/OpenAPI、Docusaurus、VuePress、GitBook、Notion
- **调研方法**: 文献调研、技术博客分析、开源项目研究、技术会议跟踪、专利检索、性能基准测试、用户调研、A/B 测试
- **最佳实践**: 知识管理、文档版本控制、技术分享、培训材料、最佳实践总结、案例研究、技术博客、开源贡献

---

## 工作流程

### 优先级顺序
0. **架构师** - 系统设计和技术选型
1. **后端开发 + 前端开发 + 技术研究员** - 并行开发和文档
2. **测试工程师 + 代码审查员** - 质量保证和审查

### 协作模式
- **并行执行**: 最多 3 个代理同时工作
- **共享上下文**: 所有代理共享项目上下文
- **监督者模式**: 启用 Opus 作为监督者协调工作
- **任务分配**: 基于能力自动分配任务
- **冲突解决**: 由监督者调解

### 典型工作流
1. **架构师** 设计系统架构和技术方案
2. **后端开发** 和 **前端开发** 并行实现功能
3. **技术研究员** 同步编写文档
4. **测试工程师** 编写测试用例
5. **代码审查员** 审查代码质量和安全性

---

## 权限和限制

### 文件访问权限
- **后端开发**: 读写后端代码文件
- **前端开发**: 读写前端代码文件
- **测试工程师**: 读写测试文件
- **代码审查员**: 只读所有文件
- **架构师**: 读写架构文档
- **技术研究员**: 读写文档文件

### 工具使用限制
- **代码审查员**: 不能修改代码，只能提供建议
- **架构师**: 专注于设计，不直接编写业务代码
- **技术研究员**: 专注于文档和调研，不编写业务代码
