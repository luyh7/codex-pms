# 01 Harness 概览

## 用途

本文档说明本项目的 Harness Engineering 设计。Agent 和人类开发者都应把 Harness 当作工程系统，而不是某个单独工具。

## 为什么需要 Harness

酒店 PMS 涉及房态、预订、入住、账务、支付、退款、权限和审计。AI Agent 如果只依赖一次性 Prompt，很容易出现以下问题：

- 忽略业务边界，过早实现复杂系统。
- 将金额计算放在前端，造成账务风险。
- 只在前端做权限隐藏，形成安全漏洞。
- 修改核心模型但不更新文档、测试和迁移。
- 没有审计日志，后续无法追责。
- 自称完成但没有验证证据。

Harness 的目标是让 Agent 在明确轨道内开发，并让错误尽早被确定性检查发现。

本项目采用强自治但强门禁模式。Agent 可以端到端推进任务，但必须把每次修改绑定到明确文档、风险等级、验证命令、CI 结果和 Review 清单。Agent 的文字总结不能替代 sensor 证据。

## Harness 组成

### Feedforward Guides

开发前提供上下文和约束：

- `AGENTS.md`: Agent 总规则和禁止事项。
- `PLANS.md`: 阶段目标、任务状态、验收标准、风险和下一步。
- `docs/03-domain-model.md`: 核心领域模型和状态枚举。
- `docs/05-permission-model.md`: RBAC 权限模型。
- `docs/06-tax-and-billing-rules.md`: 账务、税费、退款和调整规则。
- `docs/07-api-design.md`: REST API 初步设计。
- `docs/08-ui-flows.md`: 前端页面和流程。
- `docs/09-test-strategy.md`: 测试策略。
- `docs/11-done-definition.md`: 完成定义。
- `docs/14-agent-task-template.md`: Agent 任务模板和风险分级。
- `docs/15-review-checklist.md`: 人工 Review 和 Agent 自审清单。
- `docs/16-feedback-sensors.md`: 验证脚本、CI 和反馈传感器说明。

### Agent Execution Protocol

Agent 每次任务固定执行：

```text
Read -> Plan -> Implement -> Verify -> Fix -> Summarize
```

任务必须声明 Phase、最小切片、风险等级、影响范围、涉及规则和验证命令。默认分支命名为 `codex/<phase>-<slice>`。

数据库结构、权限、账务、支付、退款、AuditLog 和 OpenAPI contract 变化自动视为高风险任务。

### Feedback Sensors

开发后用确定性反馈发现问题：

- lint
- typecheck
- unit tests
- backend integration tests
- Playwright E2E tests
- build
- Prisma migration check
- API contract check
- audit log rule check
- permission rule check
- financial record safety check
- GitHub Actions verify workflow

Phase 0 的传感器入口位于 `scripts/verify/`，后续随着应用初始化逐步变成真实检查。

一旦 `apps/api` 或 `packages/database` 初始化，对应 sensor 不允许继续只输出 TODO。CI 必须重复执行本地验证，避免 Agent 只在本地声明完成。

## Agent 如何使用文档

每次任务开始前，Agent 必须按任务类型阅读文档：

- 所有任务：`AGENTS.md`、`PLANS.md`
- 任务计划和风险分级：`docs/14-agent-task-template.md`
- 修改领域模型：`docs/03-domain-model.md`
- 修改权限：`docs/05-permission-model.md`
- 修改账务或支付：`docs/06-tax-and-billing-rules.md`
- 修改 API：`docs/07-api-design.md`
- 修改 UI：`docs/08-ui-flows.md`
- 修改测试：`docs/09-test-strategy.md`
- 修改验证脚本或 CI：`docs/16-feedback-sensors.md`
- 准备收尾：`docs/11-done-definition.md`

Agent 不能只读当前 Prompt 后直接实现。

## Agent 如何接受反馈

Agent 完成实现后必须运行相关验证命令。失败时必须先修复失败，不能将失败解释为“可忽略”。只有在工具不可用、依赖未初始化或环境缺失时，才允许标记为跳过，并必须说明原因和后续补救计划。

## 人类开发者如何 Review

Review 时重点检查：

- 是否遵守 MVP 边界。
- 是否按照 `docs/14-agent-task-template.md` 声明风险等级。
- 是否通过 `docs/15-review-checklist.md` 对应检查项。
- 是否更新了相关文档。
- 数据库变更是否有迁移。
- 权限判断是否在后端执行。
- 敏感操作是否写 AuditLog。
- 财务记录是否只追加或通过 void / reverse / adjustment 修正。
- 测试是否覆盖成功路径、失败路径和越权路径。
- `pnpm verify` 是否通过。

## 进入下一阶段的条件

一个 Phase 进入下一阶段前，需要满足：

- Phase 任务的验收标准已完成。
- 关键测试和验证命令通过。
- PLANS.md 已更新。
- 已知风险被记录，阻塞问题有负责人或处理计划。
- 人类开发者完成 Review。
