# 05 权限模型

## 用途

本文档定义 RBAC 权限模型。任何后端接口、前端菜单、报表导出和敏感操作都必须遵守本文档。

## 核心原则

- 后端是唯一安全边界。
- 前端只负责隐藏或禁用 UI，不能作为安全边界。
- 所有权限判断必须在后端执行。
- 敏感操作必须记录 AuditLog。
- 财务类权限必须单独控制，不随普通前台权限自动包含。
- 默认拒绝：没有明确权限即禁止访问。

## 角色

| 角色 | 用途 |
| --- | --- |
| Super Admin | 系统最高权限，用于初始化和紧急管理，数量应极少 |
| Hotel Admin | 酒店管理员，管理用户、角色、基础设置和基础数据 |
| Manager | 运营管理，查看报表、房态、预订和关键数据 |
| Front Desk | 前台，处理预订、入住、退房、客人资料和基础收款 |
| Finance | 财务，查看 Folio、收款、退款、账务调整和报表 |
| Housekeeping | 客房清洁，查看和更新清洁任务 |
| Maintenance | 维修，查看和更新维修任务 |
| Readonly Auditor | 只读审计，查看审计日志和报表，不修改业务数据 |

## 权限分类

| 权限 | 用途 |
| --- | --- |
| `user.manage` | 创建、编辑、禁用用户 |
| `role.manage` | 创建、编辑角色和分配权限 |
| `room.manage` | 管理房型、房间和房间基础信息 |
| `room.status.view` | 查看房态 |
| `reservation.create` | 创建预订 |
| `reservation.update` | 修改预订 |
| `reservation.cancel` | 取消预订 |
| `stay.checkin` | 办理入住 |
| `stay.checkout` | 办理退房 |
| `folio.view` | 查看 Folio 和账单明细 |
| `folio.adjust` | 创建账务调整、void 或 reverse |
| `payment.create` | 创建收款记录 |
| `payment.refund` | 创建退款记录 |
| `report.view` | 查看基础报表 |
| `audit.view` | 查看 AuditLog |
| `setting.manage` | 修改系统设置 |

## 推荐角色权限矩阵

| 权限 | Super Admin | Hotel Admin | Manager | Front Desk | Finance | Housekeeping | Maintenance | Readonly Auditor |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `user.manage` | yes | yes | no | no | no | no | no | no |
| `role.manage` | yes | yes | no | no | no | no | no | no |
| `room.manage` | yes | yes | yes | no | no | no | no | no |
| `room.status.view` | yes | yes | yes | yes | yes | yes | yes | yes |
| `reservation.create` | yes | yes | yes | yes | no | no | no | no |
| `reservation.update` | yes | yes | yes | yes | no | no | no | no |
| `reservation.cancel` | yes | yes | yes | yes | no | no | no | no |
| `stay.checkin` | yes | yes | yes | yes | no | no | no | no |
| `stay.checkout` | yes | yes | yes | yes | no | no | no | no |
| `folio.view` | yes | yes | yes | yes | yes | no | no | yes |
| `folio.adjust` | yes | no | no | no | yes | no | no | no |
| `payment.create` | yes | yes | no | yes | yes | no | no | no |
| `payment.refund` | yes | no | no | no | yes | no | no | no |
| `report.view` | yes | yes | yes | no | yes | no | no | yes |
| `audit.view` | yes | yes | no | no | yes | no | no | yes |
| `setting.manage` | yes | yes | no | no | no | no | no | no |

矩阵是 MVP 默认建议，实际酒店可在开业前由管理者确认。

## 后端实现要求

- NestJS API 使用认证 Guard 和权限 Guard。
- 每个受保护 endpoint 必须声明所需权限。
- 财务、权限、设置、审计接口必须额外 Review。
- 越权访问返回 403，不泄露敏感数据。
- 失败的敏感操作可记录安全审计事件，至少记录 actor、action、target 和结果。

## 前端实现要求

- 前端根据当前用户权限隐藏菜单和按钮。
- 前端禁用按钮时应避免误导，但不能依赖此逻辑保护数据。
- 前端不能缓存或伪造权限结果。

## 敏感操作 AuditLog

以下操作必须记录 AuditLog：

- 用户、角色、权限变更。
- 预订创建、修改、取消、No-show。
- Check-in、Check-out、换房、延住、提前退房。
- Folio item 创建、void、reverse、adjustment。
- Payment 创建、void。
- Refund 创建、确认、失败。
- 税费规则和系统设置变更。
- 房间进入或离开 `OUT_OF_ORDER`、`MAINTENANCE`。
