# 09 测试策略

## 用途

本文档定义测试分层、关键场景和验证命令。Agent 新增功能时必须按风险选择合适测试，不允许跳过测试。

## 测试分层

### Unit Test

- 工具：Vitest。
- 范围：纯函数、领域服务、金额计算、状态流转、权限 helper。
- 要求：账务、权限和状态流转必须覆盖异常路径。

### Integration Test

- 工具：NestJS testing utilities + 测试数据库。
- 范围：Controller、Service、Prisma、Guard、AuditLog 写入。
- 要求：后端权限判断、数据库事务、迁移后的模型行为必须测试。

### E2E Test

- 工具：Playwright。
- 范围：核心用户流程。
- 要求：覆盖登录、房型、房间、预订、入住、退房、Folio、支付、退款的关键路径。

### Permission Test

- 验证无权限用户无法访问接口。
- 验证前端隐藏 UI 不代表权限通过。
- 验证财务权限独立控制。

### Billing Test

- 验证金额由后端计算。
- 验证税费明细保存。
- 验证 void / reverse / adjustment。
- 验证历史账单金额不能直接修改。

### AuditLog Test

- 验证敏感操作写 AuditLog。
- 验证 AuditLog 包含 actor、action、target、before、after、requestId。
- 验证 AuditLog 不可更新和不可删除。

### Migration Test

- 验证 Prisma migration 能在空数据库执行。
- 验证 schema 与迁移一致。
- 验证种子数据能创建默认角色和权限。

### Smoke Test

- 验证 API health endpoint。
- 验证 Web 可以打开登录页。
- 验证数据库连接正常。
- 验证 OpenAPI 文档可生成。

## 关键测试场景

- 创建房型。
- 创建房间。
- 创建预订。
- 取消预订。
- 房量不足时禁止预订。
- Check-in 后房态变化为 `OCCUPIED`。
- Check-out 后房态变化为 `DIRTY` 并创建清洁任务。
- 添加账单项目。
- 收款。
- 退款。
- 财务记录不能物理删除。
- 支付记录不能物理删除。
- 无权限用户不能退款。
- 敏感操作必须写 AuditLog。
- 关闭 Folio 后不能直接修改历史账单金额。
- 税率变更不影响历史 FolioItem 的税费快照。

## 验证命令

```bash
pnpm lint
pnpm typecheck
pnpm test
pnpm build
pnpm test:e2e
pnpm verify
```

Phase 0 中具体 app/package 尚未初始化，`pnpm verify` 会安全跳过尚未存在的包级命令。Phase 1 后不应再把核心验证长期保持为跳过。

## 测试数据原则

- 使用 fixtures 创建稳定测试数据。
- 测试金额不要使用 float。
- 每个测试应隔离数据，避免依赖执行顺序。
- 权限测试应显式创建不同角色用户。
- 财务测试应覆盖正向金额、负向调整、退款和作废。

## Agent 规则

- 不允许删除失败测试来让验证通过。
- 不允许只测试成功路径。
- 修改账务、权限、审计时必须添加对应测试。
- 测试失败必须修复或明确记录真实阻塞原因。
