#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

echo "[verify-docs] Checking required Harness documents"

required_files=(
  "AGENTS.md"
  "PLANS.md"
  "README.md"
  "docs/00-project-brief.md"
  "docs/01-harness-overview.md"
  "docs/02-mvp-scope.md"
  "docs/03-domain-model.md"
  "docs/04-user-stories.md"
  "docs/05-permission-model.md"
  "docs/06-tax-and-billing-rules.md"
  "docs/07-api-design.md"
  "docs/08-ui-flows.md"
  "docs/09-test-strategy.md"
  "docs/10-agent-workflow.md"
  "docs/11-done-definition.md"
  "docs/12-risk-register.md"
  "docs/13-deployment-guide.md"
  "docs/14-agent-task-template.md"
  "docs/15-review-checklist.md"
  "docs/16-feedback-sensors.md"
)

for file in "${required_files[@]}"; do
  if [[ ! -s "$file" ]]; then
    echo "[verify-docs] Missing or empty required file: $file"
    exit 1
  fi
done

required_rules=(
  "不允许跳过测试"
  "不允许把金额计算只放在前端"
  "不允许物理删除财务记录"
  "不允许物理删除支付记录"
  "不允许直接修改历史账单金额"
  "财务修正必须通过 void / reverse / adjustment 方式完成"
  "所有敏感操作必须写 AuditLog"
  "所有权限判断必须在后端执行"
  "前端权限控制只用于 UI 展示，不能作为安全边界"
  "不允许在源码中写入真实密钥"
  "不允许在没有更新文档的情况下修改核心领域模型"
  "不允许在没有迁移文件的情况下修改数据库结构"
  "不允许在未通过 lint、typecheck、test、build 的情况下声明任务完成"
  "不允许通过删除测试、放宽 sensor 或移除门禁来掩盖失败"
)

for rule in "${required_rules[@]}"; do
  if ! grep -Fq "$rule" AGENTS.md; then
    echo "[verify-docs] AGENTS.md missing required rule: $rule"
    exit 1
  fi
done

required_plan_markers=(
  "Phase 0.5"
  "Harness 强自治门禁加固"
)

for marker in "${required_plan_markers[@]}"; do
  if ! grep -Fq "$marker" PLANS.md; then
    echo "[verify-docs] PLANS.md missing required marker: $marker"
    exit 1
  fi
done

echo "[verify-docs] OK"
