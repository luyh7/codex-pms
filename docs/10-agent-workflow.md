# 10 Agent 开发流程

## 用途

本文档定义 AI Agent 每次接任务时的标准流程。目标是让 Agent 小步、可验证、可审计地开发，而不是凭一次性 Prompt 大量生成代码。

项目默认允许 Agent 强自治推进，但强自治只在强门禁下成立：风险等级、验证命令、CI、Review 清单和 `PLANS.md` 更新缺一不可。

## 标准流程

每次任务必须遵循：

```text
Read -> Plan -> Implement -> Verify -> Fix -> Summarize
```

## Read

Agent 接任务前必须阅读：

- `AGENTS.md`
- `PLANS.md`
- 与任务相关的 docs

任务相关文档选择：

- 领域模型：`docs/03-domain-model.md`
- 用户故事：`docs/04-user-stories.md`
- 权限：`docs/05-permission-model.md`
- 账务：`docs/06-tax-and-billing-rules.md`
- API：`docs/07-api-design.md`
- UI：`docs/08-ui-flows.md`
- 测试：`docs/09-test-strategy.md`
- 完成标准：`docs/11-done-definition.md`
- 任务模板：`docs/14-agent-task-template.md`
- Review 清单：`docs/15-review-checklist.md`
- Feedback Sensors：`docs/16-feedback-sensors.md`

## Plan

Agent 应将任务拆成最小可用切片，说明：

- 要修改哪些文件。
- 任务风险等级：Low、Medium 或 High。
- 需要新增哪些测试。
- 是否涉及数据库迁移。
- 是否涉及权限、审计、账务规则。
- 验证命令是什么。
- 默认分支名是什么，格式为 `codex/<phase>-<slice>`。

如果任务要求不清，应先提出具体问题，不要擅自设计复杂业务。

涉及数据库结构、权限、账务、支付、退款、AuditLog 或 OpenAPI contract 的任务自动视为 High。

## Implement

实现时要求：

- 小步修改，避免无关重构。
- 优先沿用项目现有结构和工具链。
- 业务逻辑放在后端，前端只负责输入和展示。
- 权限、审计、账务逻辑不能遗漏。
- 修改核心领域模型时同步更新文档。

## Verify

根据修改范围运行：

```bash
pnpm lint
pnpm typecheck
pnpm test
pnpm build
pnpm test:e2e
pnpm verify
```

如果涉及数据库：

```bash
pnpm db:migrate
bash scripts/verify/verify-db.sh
```

如果涉及 API：

```bash
bash scripts/verify/verify-api.sh
```

如果涉及权限、账务或审计：

```bash
bash scripts/verify/verify-security.sh
```

## Fix

验证失败时：

- 先阅读失败输出。
- 修复根因。
- 重新运行相关验证。
- 不允许删除测试、放宽规则或跳过检查来掩盖失败。

## Summarize

任务结束时必须输出：

- 变更摘要。
- 更新的文档。
- 新增或修改的测试。
- 验证命令和结果。
- 已知风险和未完成事项。
- PLANS.md 是否已更新。

## 人类如何 Review

人类 Review 重点：

- 是否符合 MVP 范围。
- 是否遵守 AGENTS.md 禁止事项。
- 是否有权限、审计、账务遗漏。
- 是否有迁移和测试。
- 是否存在未记录的风险。
- 验证结果是否真实。
- 是否按 `docs/15-review-checklist.md` 完成对应领域检查。

## 什么时候可以进入下一阶段

- 当前 Phase 的任务状态为 Done。
- 自动化验证通过。
- 核心风险已经记录或解决。
- 人类 Review 已接受。
- 下一阶段的首个最小切片清晰。

## 强自治合并原则

- Low 风险任务：`pnpm verify` 通过且文档状态正确后可推进。
- Medium 风险任务：必须有相关测试，lint、typecheck、test 或 build 按范围通过。
- High 风险任务：必须通过相关 API、DB、security sensor，并覆盖权限、账务或 AuditLog 测试。
- 任何失败 sensor 都必须修复后重跑，不允许通过删除测试、放宽脚本或改写规则来掩盖失败。
