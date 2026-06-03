# 14 Agent 任务模板

## 用途

本文档定义 AI Agent 接到任务时必须填写和执行的最小任务模板。目标是让强自治开发有清晰输入、可审计输出和确定性验证证据。

Agent 不应把本模板当作形式化文案，而应把它当作任务执行前后的检查单。每次任务结束必须把状态、风险或下一步更新到 `PLANS.md`。

## 任务头

每个任务开始前，Agent 必须明确以下信息：

| 字段 | 要求 |
| --- | --- |
| 任务名称 | 使用业务含义命名，例如“初始化 NestJS API health endpoint” |
| Phase | 对应 `PLANS.md` 中的 Phase |
| 最小切片 | 描述本次只完成什么，不做什么 |
| 风险等级 | Low、Medium、High |
| 分支名 | 默认 `codex/<phase>-<slice>` |
| 影响范围 | docs、web、api、database、shared、e2e、deploy、ci |
| 涉及规则 | 权限、账务、审计、API、数据库、UI、部署 |
| 验证命令 | 本次必须运行的命令 |

## 风险等级

| 等级 | 适用场景 | 最低要求 |
| --- | --- | --- |
| Low | 文档、样式、无业务状态变化的轻量修改 | 相关文档或 lint/typecheck |
| Medium | 普通 API、UI 页面、非财务业务状态变更 | 单元测试或集成测试，必要时 E2E smoke |
| High | 数据库结构、权限、账务、支付、退款、AuditLog、OpenAPI contract | 单元测试、集成测试、相关 verify 脚本、文档和 `PLANS.md` 更新 |

以下变化必须自动视为 High：

- Prisma schema 或 migration 变化。
- 权限 key、角色矩阵、Guard 或认证逻辑变化。
- Folio、FolioItem、Payment、Refund、TaxRule、报表口径变化。
- AuditLog 模型、写入逻辑或查询逻辑变化。
- OpenAPI contract 或对外 API 行为变化。
- 任何删除、作废、冲销、退款或历史数据修正逻辑。

## Read 阶段

Agent 必须阅读：

- `AGENTS.md`
- `PLANS.md`
- 与任务相关的 `docs/`

任务涉及多个领域时，必须阅读所有相关文档。例如退款任务至少阅读权限、账务、API、测试和完成定义文档。

## Plan 阶段

计划必须包含：

- 本次会修改哪些文件或模块。
- 是否涉及数据库迁移。
- 是否涉及 OpenAPI。
- 是否涉及权限、账务、AuditLog。
- 新增或修改哪些测试。
- 运行哪些验证命令。
- 明确不做哪些超出 MVP 的内容。

## Implement 阶段

实现要求：

- 小步修改，避免无关重构。
- 后端执行权限判断、金额计算和状态流转。
- 前端只负责输入、展示和交互，不作为安全边界。
- 修改领域模型、权限、账务、API、部署方式时同步更新 docs。
- 不为了让验证通过而删除测试、放宽规则或绕开 sensor。

## Verify 阶段

至少运行与风险等级匹配的验证：

| 风险等级 | 必跑命令 |
| --- | --- |
| Low | `pnpm verify` 或相关文档检查 |
| Medium | `pnpm verify`、`pnpm lint`、`pnpm typecheck`、相关测试 |
| High | `pnpm verify`、`pnpm lint`、`pnpm typecheck`、`pnpm test`、`pnpm build`、相关 API/DB/security verify |

如果当前 Phase 尚未初始化对应包，允许脚本安全跳过，但必须说明跳过原因和后续补齐计划。

## Summarize 阶段

总结必须包含：

- 变更摘要。
- 更新的文档。
- 新增或修改的测试。
- 验证命令和结果。
- 已知风险和未完成事项。
- `PLANS.md` 是否已更新。

