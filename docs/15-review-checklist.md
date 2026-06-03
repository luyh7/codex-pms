# 15 Review 清单

## 用途

本文档定义人工 Review 和 Agent 自审的检查项。强自治模式下，Agent 可以实现和推进任务，但不能绕过 Review 清单中对应的风险门禁。

## 通用检查

- 是否遵守 `AGENTS.md` 和 `PLANS.md`。
- 是否只实现最小可用切片，没有扩展到非 MVP 范围。
- 是否更新了相关 docs。
- 是否更新了 `PLANS.md` 的任务状态、风险或下一步。
- 是否运行并报告了真实验证命令。
- 是否存在未解释的跳过项。
- 是否存在真实密钥、生产连接串或敏感凭证。

## API 检查

- API path 是否使用 `/api/v1`。
- 默认是否需要认证，公开接口是否显式标记。
- DTO 是否校验输入。
- 错误响应是否明确，越权请求是否返回 403。
- OpenAPI 是否与实现同步。
- 修改类接口是否考虑 AuditLog。

## 数据库检查

- Prisma schema 变化是否有 migration。
- migration 是否能在空数据库执行。
- 核心表是否包含 `id`、`createdAt`、`updatedAt`。
- 重要业务表是否包含 `createdBy`、`updatedBy`。
- 金额字段是否使用 Decimal。
- 时间字段是否按 UTC 存储。
- 状态枚举是否同步到 docs 和 shared 类型。

## 权限检查

- 后端是否执行权限判断。
- endpoint 是否声明所需权限。
- 前端权限控制是否仅用于 UI 展示。
- 财务权限是否独立，例如 `folio.adjust`、`payment.create`、`payment.refund`。
- 权限失败路径是否有测试。
- 敏感的失败操作是否记录必要安全审计事件。

## 账务检查

- 金额计算是否在后端执行。
- 前端是否只传业务输入，不传最终可信金额。
- Folio、FolioItem、Payment、Refund 是否不可物理删除。
- 历史账单金额是否禁止直接修改。
- 修正是否通过 void、reverse 或 adjustment。
- 退款是否不能超过可退金额。
- 税费规则是否可配置，并标记需要当地会计确认的口径。
- 财务测试是否覆盖异常路径。

## AuditLog 检查

- 敏感操作是否写 AuditLog。
- AuditLog 是否包含 actor、action、targetType、targetId、before、after、requestId、ip、userAgent、createdAt。
- AuditLog 是否只追加，不提供 update/delete。
- 预订状态、入住退房、退款、权限和设置变更是否覆盖审计测试。

## UI 检查

- 是否符合 `docs/08-ui-flows.md`。
- 前端是否避免承担可信业务计算。
- 表单错误是否清晰。
- 关键用户流程是否有 Playwright smoke 或 E2E 测试。
- 酒店所在地时间是否按 `Pacific/Palau` 展示。

## 合并条件

强自治模式下，低风险任务可在 `pnpm verify` 通过后合并。中高风险任务必须满足：

- 对应测试通过。
- API、DB 或 security verify 通过。
- 文档和 `PLANS.md` 已更新。
- CI 全绿。
- 已知风险写入总结或风险登记。

