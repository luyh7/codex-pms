# 16 Feedback Sensors

## 用途

本文档定义项目的确定性反馈传感器。强自治模式下，Agent 的总结不能替代 sensor 证据；验证命令的 exit code、CI 结果和测试输出才是完成依据。

## Sensor 分层

| 层级 | Sensor | 目标 |
| --- | --- | --- |
| 文档 | `verify-docs.sh` | 检查 Harness 文档和强制规则存在 |
| API | `verify-api.sh` | 检查 API 文档、OpenAPI contract 和 API check 脚本 |
| 数据库 | `verify-db.sh` | 检查 Prisma schema、migration、seed 和数据库验证脚本 |
| 安全 | `verify-security.sh` | 检查密钥、权限、审计和财务安全规则 |
| 工作区 | `pnpm lint`、`pnpm typecheck`、`pnpm test`、`pnpm build` | 检查代码质量、类型、测试和构建 |
| E2E | `pnpm test:e2e` | 检查关键用户流程 |
| CI | GitHub Actions `Verify` workflow | 在 PR 和主分支上重复执行本地验证 |

## Phase 0 行为

Phase 0 中 app/package 尚未初始化，部分 sensor 允许安全跳过。跳过必须满足：

- 对应目录尚无 `package.json`。
- 脚本输出明确说明跳过原因。
- `PLANS.md` 记录后续补齐计划。

一旦对应 app/package 初始化，sensor 必须转为真实检查，不允许长期保持 TODO。

## API Sensor

`verify-api.sh` 在 `apps/api` 未初始化时只检查 API 设计文档。初始化后必须：

- 要求提交 OpenAPI contract，例如 `docs/openapi.json` 或 `docs/openapi.yaml`。
- 要求 API package 提供 `openapi:check` 脚本。
- 运行 OpenAPI contract check。
- 确认 API 设计文档仍声明 `/api/v1`、认证默认开启和 OpenAPI 要求。

## DB Sensor

`verify-db.sh` 在 `packages/database` 未初始化时安全跳过。初始化后必须：

- 要求 `prisma/schema.prisma` 存在。
- 要求 database package 提供 `db:validate` 脚本。
- 当 schema 中存在 model 时要求 migration 目录存在。
- 当 migration 存在时要求 `db:migrate:check` 脚本存在并通过。
- 检查金额相关字段不能使用 Float 或 Double。

## Security Sensor

`verify-security.sh` 必须始终执行密钥扫描。API 初始化后还必须检查：

- 业务 controller 需要显式权限或公开标记。
- 敏感领域代码出现时必须存在 AuditLog 实现。
- AuditLog 不允许 update/delete。
- Folio、FolioItem、Payment、Refund 不允许物理删除。
- Prisma schema 中金额字段不允许 Float 或 Double。

## CI Sensor

GitHub Actions `Verify` workflow 必须在 pull request 和主分支 push 时运行：

- 安装 pnpm。
- 安装依赖。
- 提供 PostgreSQL service。
- 运行 `pnpm verify`。
- 上传 OpenAPI、coverage 和 Playwright 报告等可用 artifacts。

## 失败处理

Sensor 失败时，Agent 必须：

- 阅读失败输出。
- 修复根因。
- 重新运行失败的命令。
- 在总结中说明最终结果。

不允许通过删除测试、移除规则、放宽 sensor 或把失败解释为“可忽略”来结束任务。

