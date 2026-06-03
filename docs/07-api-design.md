# 07 API 初步设计

## 用途

本文档定义 REST API 的初步路径和用途。它不是最终 OpenAPI 文件，但后续实现 OpenAPI 时必须与本文档保持一致。

## 通用约定

- API 前缀：`/api/v1`
- 返回 JSON。
- 默认需要认证，公开接口必须显式标记。
- 后端执行所有权限判断和金额计算。
- 修改类接口必须记录必要 AuditLog。
- 列表接口默认支持分页：`page`、`pageSize`。
- 时间字段使用 UTC ISO 字符串，前端按酒店时区展示。

## Auth

| Method | Path | 用途 |
| --- | --- | --- |
| POST | `/api/v1/auth/login` | 登录 |
| POST | `/api/v1/auth/refresh` | 刷新 token |
| POST | `/api/v1/auth/logout` | 退出登录 |
| GET | `/api/v1/auth/me` | 获取当前用户、角色和权限 |

## Users

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/users` | 用户列表 |
| POST | `/api/v1/users` | 创建用户 |
| GET | `/api/v1/users/:id` | 用户详情 |
| PATCH | `/api/v1/users/:id` | 更新用户 |
| PATCH | `/api/v1/users/:id/disable` | 禁用用户 |
| PATCH | `/api/v1/users/:id/roles` | 更新用户角色 |

## Roles

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/roles` | 角色列表 |
| POST | `/api/v1/roles` | 创建角色 |
| GET | `/api/v1/roles/:id` | 角色详情 |
| PATCH | `/api/v1/roles/:id` | 更新角色 |
| PATCH | `/api/v1/roles/:id/permissions` | 更新角色权限 |
| GET | `/api/v1/permissions` | 权限列表 |

## RoomTypes

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/room-types` | 房型列表 |
| POST | `/api/v1/room-types` | 创建房型 |
| GET | `/api/v1/room-types/:id` | 房型详情 |
| PATCH | `/api/v1/room-types/:id` | 更新房型 |
| PATCH | `/api/v1/room-types/:id/disable` | 禁用房型 |

## Rooms

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/rooms` | 房间列表 |
| POST | `/api/v1/rooms` | 创建房间 |
| GET | `/api/v1/rooms/:id` | 房间详情 |
| PATCH | `/api/v1/rooms/:id` | 更新房间 |
| PATCH | `/api/v1/rooms/:id/status` | 更新房间状态 |
| PATCH | `/api/v1/rooms/:id/disable` | 禁用房间 |

## RoomStatus

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/room-status` | 当前房态看板 |
| GET | `/api/v1/room-status/calendar` | 按日期范围查看房态 |
| GET | `/api/v1/availability` | 按日期、房型、数量检查可用房量 |

## Guests

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/guests` | 客人列表 |
| POST | `/api/v1/guests` | 创建客人 |
| GET | `/api/v1/guests/:id` | 客人详情 |
| PATCH | `/api/v1/guests/:id` | 更新客人 |

## Reservations

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/reservations` | 预订列表 |
| POST | `/api/v1/reservations` | 创建预订 |
| GET | `/api/v1/reservations/:id` | 预订详情 |
| PATCH | `/api/v1/reservations/:id` | 修改预订 |
| POST | `/api/v1/reservations/:id/confirm` | 确认预订 |
| POST | `/api/v1/reservations/:id/cancel` | 取消预订 |
| POST | `/api/v1/reservations/:id/no-show` | 标记 No-show |

## Stays

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/stays` | 入住记录列表 |
| POST | `/api/v1/stays/check-in` | 办理入住 |
| POST | `/api/v1/stays/:id/check-out` | 办理退房 |
| POST | `/api/v1/stays/:id/change-room` | 换房 |
| POST | `/api/v1/stays/:id/extend` | 延住 |
| POST | `/api/v1/stays/:id/early-checkout` | 提前退房 |

## Folios

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/folios` | Folio 列表 |
| GET | `/api/v1/folios/:id` | Folio 详情 |
| POST | `/api/v1/folios/:id/items` | 添加账单项目 |
| POST | `/api/v1/folios/:id/items/:itemId/void` | 作废账单项目 |
| POST | `/api/v1/folios/:id/items/:itemId/reverse` | 创建反向冲销 |
| POST | `/api/v1/folios/:id/adjustments` | 创建账务调整 |
| POST | `/api/v1/folios/:id/close` | 关闭 Folio |

## Payments

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/payments` | 支付列表 |
| POST | `/api/v1/folios/:id/payments` | 创建收款记录 |
| GET | `/api/v1/payments/:id` | 支付详情 |
| POST | `/api/v1/payments/:id/void` | 作废支付记录 |

## Refunds

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/refunds` | 退款列表 |
| POST | `/api/v1/payments/:id/refunds` | 创建退款 |
| GET | `/api/v1/refunds/:id` | 退款详情 |

## Housekeeping

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/housekeeping/tasks` | 清洁任务列表 |
| POST | `/api/v1/housekeeping/tasks` | 创建清洁任务 |
| PATCH | `/api/v1/housekeeping/tasks/:id/status` | 更新清洁任务状态 |
| PATCH | `/api/v1/housekeeping/tasks/:id/assign` | 分配清洁任务 |

## Maintenance

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/maintenance/tasks` | 维修任务列表 |
| POST | `/api/v1/maintenance/tasks` | 创建维修任务 |
| PATCH | `/api/v1/maintenance/tasks/:id/status` | 更新维修任务状态 |
| PATCH | `/api/v1/maintenance/tasks/:id/assign` | 分配维修任务 |

## Reports

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/reports/dashboard` | Dashboard 摘要 |
| GET | `/api/v1/reports/daily-revenue` | 每日收入报表 |
| GET | `/api/v1/reports/occupancy` | 入住率报表 |
| GET | `/api/v1/reports/room-status-summary` | 房态摘要 |

## AuditLogs

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/audit-logs` | 审计日志列表 |
| GET | `/api/v1/audit-logs/:id` | 审计日志详情 |

AuditLog 不提供 update/delete API。

## Settings

| Method | Path | 用途 |
| --- | --- | --- |
| GET | `/api/v1/settings` | 设置列表 |
| PATCH | `/api/v1/settings/:key` | 更新设置 |
| GET | `/api/v1/tax-rules` | 税费规则列表 |
| POST | `/api/v1/tax-rules` | 创建税费规则 |
| PATCH | `/api/v1/tax-rules/:id` | 更新税费规则 |
| PATCH | `/api/v1/tax-rules/:id/disable` | 禁用税费规则 |

## OpenAPI 要求

- NestJS 使用 Swagger/OpenAPI 生成文档。
- DTO 字段、错误响应、分页响应必须可见。
- 权限要求应在描述或扩展字段中体现。
- API contract check 后续应比较生成的 OpenAPI 文件是否与实现同步。
