# Hotel PMS

这是一个为帕劳新酒店准备的酒店 PMS 项目。当前仓库处于 Phase 0.5: Harness 强自治门禁加固阶段，目标不是立刻实现完整业务，而是先建立适合 AI Agent 主导开发的工程护栏。

## 当前阶段

- 已建立项目结构、文档体系、`AGENTS.md`、`PLANS.md`、Agent 任务模板、Review 清单、Feedback Sensors 和 CI 骨架。
- `apps/web`、`apps/api`、`packages/*` 暂时为空目录占位，下一阶段再初始化 Vue 3、NestJS 与 Prisma。
- 第一版只聚焦 PMS 核心闭环，不做酒店集团、多门店复杂管理、真实支付、真实 OTA、餐饮 POS、库存、人事、财务总账和复杂收益管理。
- 默认采用强自治但强门禁模式：Agent 可实现和验证任务，但必须通过文档、测试、验证脚本、CI 和 Review 清单形成证据链。

## 技术栈

- Frontend: Vue 3 + Vite + TypeScript + PrimeVue
- Backend: NestJS + TypeScript
- Database: PostgreSQL
- ORM: Prisma
- Package Manager: pnpm
- Monorepo: pnpm workspace
- Unit Test: Vitest
- E2E Test: Playwright
- API Contract: REST API + OpenAPI
- Deploy: Docker Compose

## 常用命令

```bash
pnpm install
pnpm verify
docker compose up -d postgres
```

当前 Phase 0.5 尚未创建具体 app/package，`pnpm verify` 会安全跳过尚未初始化的 lint/typecheck/test/build，并执行文档、密钥扫描、API/DB/security sensor 入口检查。

## 重要文档

- [AGENTS.md](AGENTS.md): Agent 开发总规则。
- [PLANS.md](PLANS.md): 阶段计划与任务状态。
- [docs/01-harness-overview.md](docs/01-harness-overview.md): Harness Engineering 说明。
- [docs/03-domain-model.md](docs/03-domain-model.md): 核心领域模型。
- [docs/06-tax-and-billing-rules.md](docs/06-tax-and-billing-rules.md): 账务与税费规则。
- [docs/09-test-strategy.md](docs/09-test-strategy.md): 测试策略。
- [docs/14-agent-task-template.md](docs/14-agent-task-template.md): Agent 任务模板。
- [docs/15-review-checklist.md](docs/15-review-checklist.md): Review 清单。
- [docs/16-feedback-sensors.md](docs/16-feedback-sensors.md): Feedback Sensors 说明。

## 下一步

建议下一个任务是创建项目基础脚手架：Vue 3 前端、NestJS 后端、Prisma 数据库包、共享类型包和基础 Docker Compose 开发流程。
