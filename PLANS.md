# PLANS.md

## 当前阶段

Phase 0.5: Harness 强自治门禁加固

## 阶段目标

在不实现完整业务功能的前提下，建立 AI Agent 可依赖的项目护栏：目录结构、文档体系、AGENTS.md、验证命令、基础 CI、测试策略、Agent 任务模板、Review 清单、Feedback Sensors 和第一阶段开发路线。

Phase 0 已完成基础 Harness。Phase 0.5 目标是把强自治 Agent 的门禁补齐。Phase 1 建议周期：不超过 2 周。

## 阶段路线

| Phase | 名称 | 目标 | 建议周期 |
| --- | --- | --- | --- |
| Phase 0 | Harness 初始化 | 建立项目结构、文档、规则、验证入口、测试策略 | 3-5 天 |
| Phase 0.5 | Harness 强自治门禁加固 | 建立 Agent 任务模板、Review 清单、CI Verify 和可升级 sensors | 1-2 天 |
| Phase 1 | 基础数据闭环 | 房型管理、房间管理、房态查看、用户和角色基础结构 | 2 周内 |
| Phase 2 | 预订闭环 | 创建、修改、取消预订，房量检查，预订审计日志 | 2 周内 |
| Phase 3 | 入住与退房闭环 | Check-in、Check-out、换房、延住、提前退房、房态自动变化 | 2 周内 |
| Phase 4 | 账单与支付闭环 | Folio、FolioItem、Payment、Refund、TaxRule、财务审计、基础日报 | 2 周内 |

## Phase 0 任务列表

| 任务 | 状态 | 验收标准 |
| --- | --- | --- |
| 检查当前仓库 | Done | 明确是否为空、是否已有 package.json、是否已有前后端项目、是否为 git 仓库 |
| 创建目录结构 | Done | `apps/`、`packages/`、`docs/`、`scripts/`、`tests/` 结构存在 |
| 创建 AGENTS.md | Done | 包含开发命令、验证命令、编码规则、数据库规则、账务规则、权限规则、审计规则、完成定义和禁止事项 |
| 创建 PLANS.md | Done | 包含阶段目标、任务状态、验收标准、风险、阻塞和下一步计划 |
| 创建 docs 文档 | Done | `docs/00` 到 `docs/13` 全部存在且有实际规则 |
| 创建验证脚本 | Done | `scripts/verify/*.sh` 存在，空项目可安全运行，后续可扩展为 sensors |
| 创建根配置 | Done | `package.json`、`pnpm-workspace.yaml`、`.env.example`、`.gitignore`、`docker-compose.yml`、`README.md` 存在 |
| 运行验证 | Done | `pnpm install` 成功；`pnpm verify` 成功，Phase 0 对未初始化 app/package 的检查按脚本设计安全跳过 |

## Phase 0.5 任务列表

| 任务 | 状态 | 验收标准 |
| --- | --- | --- |
| 新增 Agent 任务模板 | Done | `docs/14-agent-task-template.md` 定义任务头、风险等级、执行阶段和验证要求 |
| 新增 Review 清单 | Done | `docs/15-review-checklist.md` 覆盖通用、API、数据库、权限、账务、AuditLog 和 UI 检查 |
| 新增 Feedback Sensors 文档 | Done | `docs/16-feedback-sensors.md` 定义 docs/API/DB/security/workspace/E2E/CI sensors |
| 接入强自治规则 | Done | `AGENTS.md`、`docs/01-harness-overview.md`、`docs/10-agent-workflow.md`、`docs/11-done-definition.md` 已说明高风险门禁 |
| 新增 CI Verify workflow | Done | `.github/workflows/verify.yml` 在 PR 和主分支 push 时运行 `pnpm verify` |
| 升级验证脚本 | Done | API、DB、security sensors 在 app/package 初始化后转为硬门禁，Phase 0.5 空包状态安全跳过 |

## Phase 1 任务列表

| 任务 | 状态 | 验收标准 |
| --- | --- | --- |
| 初始化 Vue 3 前端 | Pending | `apps/web` 可运行 Vite + TypeScript + PrimeVue，含基础管理后台布局 |
| 初始化 NestJS API | Pending | `apps/api` 可运行，含 health endpoint、全局 validation、OpenAPI 基础配置 |
| 初始化 Prisma 数据库包 | Pending | `packages/database` 含 Prisma schema、迁移入口、seed 入口 |
| 初始化共享包 | Pending | `packages/shared` 含共享枚举、基础 DTO 类型、金额与时间类型约定 |
| 房型管理 | Pending | 支持创建、编辑、禁用、列表；含权限、审计、测试 |
| 房间管理 | Pending | 支持创建、编辑、禁用、列表；房间归属房型；含权限、审计、测试 |
| 房态查看 | Pending | 可查看房间基础状态；状态枚举与 docs 一致 |
| 用户和角色基础结构 | Pending | 初始 RBAC 表、角色、权限 seed；后端权限 guard 生效 |

## 风险

- 帕劳当地税费规则尚未确认，账务文档只能提供可配置模型，不能写死税率。
- Phase 0.5 尚未初始化真实 app/package，业务测试仍需在 Phase 1 后逐步补齐。
- 后续 Agent 如果绕过 PLANS.md、任务模板和 Review 清单，可能出现模型漂移，需要 CI 和 Review 强制检查。
- 强自治模式下，高风险任务必须依赖 sensor 证据，不能只依赖 Agent 总结。

## 阻塞问题

- 暂无工程阻塞。
- 税费、服务费、OTA 佣金、押金和发票口径需要酒店当地会计确认。

## 下一步计划

建议下一个任务是：创建项目基础脚手架，包括 Vue 3 前端、NestJS 后端、Prisma 数据库包、共享类型包和基础 Docker Compose 开发流程。
