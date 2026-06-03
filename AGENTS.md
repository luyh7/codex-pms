# AGENTS.md

## Project Overview

本项目是为一家即将开业的帕劳酒店开发的酒店 PMS。第一版目标是做小而可靠的核心 PMS 闭环：房型、房间、房态、预订、入住、退房、客人、Folio、支付、退款、客房清洁、维修、RBAC、AuditLog 和基础报表。

本仓库采用 Harness Engineering 思想约束 AI Agent：开发前依赖明确文档和规则，开发后依赖确定性验证命令、测试、审计和人工 Review。Agent 不允许只凭一次 Prompt 宣布完成。

项目默认采用强自治但强门禁模式：Agent 可以端到端实现、验证、提交和开 PR，但必须让文档、测试、验证脚本、CI 和 Review 清单形成不可绕过的证据链。低风险任务可以依赖自动门禁推进；数据库、权限、账务、支付、退款、AuditLog 和 API contract 变化必须按高风险任务处理。

## Tech Stack

- Frontend: Vue 3 + Vite + TypeScript + PrimeVue
- Backend: NestJS + TypeScript
- Database: PostgreSQL
- ORM: Prisma
- Package Manager: pnpm
- Monorepo: pnpm workspace
- Unit Test: Vitest
- E2E Test: Playwright
- Backend Integration Test: NestJS testing utilities + test database
- API Contract: REST API + OpenAPI
- Deploy: Docker Compose in Phase 0/1

## Monorepo Structure

```text
apps/web            Vue 3 admin frontend
apps/api            NestJS REST API
packages/shared     shared types, constants, DTO helpers
packages/database   Prisma schema, migrations, seed
packages/config     shared lint, tsconfig, app config
tests/e2e           Playwright E2E tests
docs/               project guides and rules
scripts/verify      deterministic feedback sensors
scripts/check       custom rule checks
scripts/seed        seed helpers
.github/workflows   CI verification workflows
```

## Setup Commands

```bash
pnpm install
cp .env.example .env
docker compose up -d postgres
pnpm db:migrate
pnpm db:seed
```

Phase 0.5 尚未初始化具体 app/package，因此部分命令目前会按 sensor 设计安全跳过。

## Development Commands

```bash
pnpm dev
pnpm --filter @hotel-pms/web dev
pnpm --filter @hotel-pms/api dev
docker compose up -d postgres
```

## Verification Commands

```bash
pnpm verify
pnpm lint
pnpm typecheck
pnpm test
pnpm build
pnpm test:e2e
bash scripts/verify/verify-docs.sh
bash scripts/verify/verify-api.sh
bash scripts/verify/verify-db.sh
bash scripts/verify/verify-security.sh
```

不允许在未通过 lint、typecheck、test、build 的情况下声明任务完成。Phase 0 的验证脚本允许对尚未初始化的包安全跳过，但后续一旦 app/package 存在，必须执行真实检查。

API、DB、security sensor 不允许长期停留在 TODO。对应 app/package 初始化后，验证脚本必须变成真实检查。

## Coding Rules

- 文档、业务说明、规则说明、测试策略和开发流程尽量使用中文。
- 代码标识符、数据库表名、字段名、API path 使用英文。
- TypeScript 必须开启严格类型策略。
- 不要写大量无意义注释，只有复杂业务规则、账务规则、权限规则需要注释。
- 优先使用现有目录和工具链，不为了架构复杂度引入额外框架。
- 不允许马上实现完整酒店系统，应按 PLANS.md 的最小可用切片推进。

## Database Rules

- 推荐主键使用 `cuid` 或 UUID；Prisma 默认优先考虑 `cuid()`，跨系统集成强需求时再改 UUID。
- 所有核心业务表必须包含 `id`、`createdAt`、`updatedAt`。
- 重要业务表必须包含 `createdBy`、`updatedBy`。
- 金额字段必须使用 Decimal，不允许使用 float/double。
- 时间字段统一保存 UTC，前端按酒店所在地时区 `Pacific/Palau` 展示。
- 枚举状态必须集中定义，并在文档、Prisma schema 和共享类型中保持一致。
- Prisma schema 修改必须配套迁移文件和文档更新。
- 不允许在没有迁移文件的情况下修改数据库结构。
- 审计记录不能修改，不能删除。

## Billing Rules

- 所有金额计算必须在后端执行。
- 前端不能传最终可信金额，只能传业务输入，例如房价计划、数量、折扣申请、支付方式。
- 数据库必须保存计算明细、税费明细、订单来源、客人支付金额、酒店实收金额和代理佣金。
- 税率、税种和适用规则必须可配置，帕劳当地税务细节标记为“需要当地会计确认”。
- 不允许把金额计算只放在前端。
- 不允许物理删除财务记录。
- 不允许物理删除支付记录。
- 不允许直接修改历史账单金额。
- 财务修正必须通过 void / reverse / adjustment 方式完成。

## Permission Rules

- 所有权限判断必须在后端执行。
- RBAC 权限判断必须在后端执行。
- 前端权限控制只用于 UI 展示，不能作为安全边界。
- 财务类权限必须单独控制，例如 `folio.adjust`、`payment.create`、`payment.refund`。
- 无权限请求必须返回明确错误，并记录必要的安全审计事件。

## AuditLog Rules

- 所有敏感操作必须写 AuditLog。
- AuditLog 至少记录 actor、action、targetType、targetId、before、after、requestId、ip、userAgent、createdAt。
- 财务、权限、预订状态、入住退房、退款、系统设置变更都属于敏感操作。
- AuditLog 只能追加，不允许修改或删除。

## Testing Rules

- 不允许跳过测试。
- 新增或修改核心领域逻辑必须添加单元测试。
- API、数据库和权限行为必须添加后端集成测试。
- 关键用户流程必须添加 Playwright E2E 测试。
- 财务规则必须有 Billing Test。
- 权限规则必须有 Permission Test。
- 敏感操作必须有 AuditLog Test。
- 迁移必须有 Migration Test 或至少通过迁移验证脚本。

## Documentation Rules

- 不允许在没有更新文档的情况下修改核心领域模型。
- 修改权限、账务、API、状态枚举、部署方式时，必须更新对应 docs。
- 每次任务必须参考 `docs/14-agent-task-template.md`。
- Review 或自审必须参考 `docs/15-review-checklist.md`。
- 修改验证脚本、CI 或门禁策略时，必须更新 `docs/16-feedback-sensors.md`。
- 每次任务结束必须更新 PLANS.md 的任务状态、风险或下一步。
- API 行为必须同步 OpenAPI 文档。

## Security Rules

- 不允许在源码中写入真实密钥、真实支付凭证、真实 OTA 凭证或生产数据库连接串。
- 环境变量只通过 `.env.example` 给出示例。
- 所有后端接口默认需要认证，公开接口必须显式说明。
- 输入必须在后端校验。
- 任何导出、报表和 AuditLog 查询都必须受权限控制。

## Agent Workflow

每次任务必须遵循：

```text
Read -> Plan -> Implement -> Verify -> Fix -> Summarize
```

1. Read: 阅读 AGENTS.md、PLANS.md 和相关 docs。
2. Plan: 给出最小切片计划，确认会改哪些文件，声明风险等级和验证命令。
3. Implement: 小步修改，避免无关重构。
4. Verify: 运行相关验证命令和测试。
5. Fix: 修复失败，不能忽略失败。
6. Summarize: 输出变更摘要、验证结果、风险和未完成事项。

默认分支命名为 `codex/<phase>-<slice>`。任务风险等级按 `docs/14-agent-task-template.md` 判断，涉及数据库、权限、账务、支付、退款、AuditLog 或 OpenAPI contract 的任务自动为 High。

## Definition of Done

任务完成前必须满足：

- 需求已按最小可用切片实现。
- 相关文档已更新。
- 数据库结构变更已包含 Prisma migration。
- 单元测试、集成测试、E2E 测试按风险添加。
- 权限检查、审计日志检查、财务安全检查已覆盖。
- lint、typecheck、test、build 已通过。
- 对应 feedback sensors 和 CI 已通过或有明确环境阻塞说明。
- 已更新 PLANS.md。
- 已输出变更摘要、验证结果和已知风险。

## Forbidden Actions

- 不允许跳过测试。
- 不允许把金额计算只放在前端。
- 不允许物理删除财务记录。
- 不允许物理删除支付记录。
- 不允许直接修改历史账单金额。
- 不允许绕过 void / reverse / adjustment 修改历史账务。
- 不允许省略敏感操作 AuditLog。
- 不允许只在前端做权限判断。
- 不允许在源码中写入真实密钥。
- 不允许在没有更新文档的情况下修改核心领域模型。
- 不允许在没有迁移文件的情况下修改数据库结构。
- 不允许在未通过 lint、typecheck、test、build 的情况下声明任务完成。
- 不允许通过删除测试、放宽 sensor 或移除门禁来掩盖失败。
- 不要马上实现完整酒店系统。
- 不要接入真实支付。
- 不要接入真实 OTA。
- 不要做复杂会员系统、餐饮 POS、库存采购、工资人事、复杂收益管理。
- 不要做 Kubernetes。
- 不要引入过多微服务。
- 不要为追求架构复杂度牺牲可维护性。
- 不要在需求不清时擅自设计复杂业务。
