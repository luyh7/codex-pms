# 11 完成定义

## 用途

本文档定义任务完成标准。Agent 不允许在未满足完成定义时宣布任务完成。

## 完成标准

### 需求完成

- 实现了用户故事或任务要求的最小可用切片。
- 没有引入与任务无关的大型功能。
- 异常路径有明确处理。

### 文档更新

- 修改领域模型时更新 `docs/03-domain-model.md`。
- 修改权限时更新 `docs/05-permission-model.md`。
- 修改账务时更新 `docs/06-tax-and-billing-rules.md`。
- 修改 API 时更新 `docs/07-api-design.md` 和 OpenAPI。
- 修改 UI 流程时更新 `docs/08-ui-flows.md`。
- 任务状态和风险更新到 `PLANS.md`。

### 数据库迁移

- Prisma schema 变更必须有 migration。
- migration 能在空数据库执行。
- 种子数据按需要更新。
- 不允许无迁移修改数据库结构。

### 单元测试

- 核心业务逻辑有 Vitest 单元测试。
- 金额计算、状态流转、权限 helper 必须覆盖异常路径。

### 集成测试

- 后端 API、Service、Prisma、Guard 和 AuditLog 行为有集成测试。
- 权限失败、校验失败、事务失败路径需要覆盖。

### E2E 测试

- 关键用户流程有 Playwright 测试。
- 新增页面至少有 smoke 级覆盖。

### 权限检查

- 后端 endpoint 声明权限。
- 越权请求返回 403。
- 前端权限隐藏不作为安全依据。

### 审计日志检查

- 敏感操作写 AuditLog。
- AuditLog 包含 actor、action、target、before、after、requestId。
- AuditLog 不提供修改或删除路径。

### 财务检查

- 金额由后端计算。
- 金额使用 Decimal。
- 财务记录不可物理删除。
- 历史账单金额不可直接修改。
- 修正通过 void / reverse / adjustment。

### 验证通过

必须按修改范围运行：

- lint 通过。
- typecheck 通过。
- test 通过。
- build 通过。
- 相关 verify 脚本通过。
- GitHub Actions Verify workflow 通过，或本地环境阶段性缺失时有明确说明。

### 变更摘要

结束时说明：

- 改了什么。
- 为什么这样改。
- 运行了哪些验证。
- 有哪些风险和未完成事项。
- 对应 feedback sensors 是否真实执行或安全跳过。

## 高风险任务额外标准

涉及数据库、权限、账务、支付、退款、AuditLog 或 OpenAPI contract 的任务，必须额外满足：

- 风险等级在计划和总结中明确标记为 High。
- 相关 docs、OpenAPI 或 Prisma migration 已同步。
- 权限失败、账务异常或审计写入路径有测试。
- `verify-api.sh`、`verify-db.sh` 或 `verify-security.sh` 按范围通过。
- Review 清单中对应领域检查项无未解释缺口。

## 允许跳过的情况

只有当项目尚未初始化对应 app/package、工具链不存在或外部环境不可用时，才允许跳过某项验证。跳过必须说明原因，并在 PLANS.md 或总结中记录后续补齐计划。
