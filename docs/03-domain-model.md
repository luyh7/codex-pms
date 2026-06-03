# 03 领域模型

## 用途

本文档描述 PMS 核心领域模型、关系、状态枚举和重要业务规则。后续生成 Prisma schema、DTO、API 和测试时必须以本文档为依据。修改核心领域模型必须同步更新本文档。

## 数据库通用原则

- 推荐主键使用 `cuid`；如果未来需要和外部系统统一 UUID，再迁移到 UUID。
- 所有核心业务表包含 `id`、`createdAt`、`updatedAt`。
- 重要业务表包含 `createdBy`、`updatedBy`。
- 金额字段使用 Decimal，不使用 float。
- 时间字段保存 UTC，前端按酒店所在地时区 `Pacific/Palau` 展示。
- 枚举状态集中定义，并同步到 Prisma schema 与 `packages/shared`。
- 财务记录只追加，不物理删除。
- AuditLog 只追加，不修改，不删除。

## 状态枚举

### ReservationStatus

- `DRAFT`: 草稿预订，未正式确认。
- `CONFIRMED`: 已确认预订，占用库存。
- `CANCELLED`: 已取消。
- `NO_SHOW`: 未到店。
- `CHECKED_IN`: 已入住。
- `CHECKED_OUT`: 已退房。

### RoomStatus

- `VACANT`: 空房，可根据清洁状态决定是否可售。
- `OCCUPIED`: 已入住。
- `DIRTY`: 脏房，需要清洁。
- `CLEANING`: 清洁中。
- `CLEAN`: 已清洁，待查房或可进入下一步。
- `INSPECTED`: 已检查，可售。
- `OUT_OF_ORDER`: 停售，通常因维修或管理原因。
- `MAINTENANCE`: 维修中。

### FolioStatus

- `OPEN`: 开放账单，可追加项目。
- `CLOSED`: 已关闭，不能直接修改。
- `VOIDED`: 已作废，必须保留历史。

### PaymentStatus

- `PENDING`: 待确认。
- `PAID`: 已支付。
- `PARTIALLY_REFUNDED`: 部分退款。
- `REFUNDED`: 已全额退款。
- `FAILED`: 支付失败。
- `VOIDED`: 已作废。

### HousekeepingTaskStatus

- `TODO`: 待处理。
- `IN_PROGRESS`: 处理中。
- `DONE`: 已完成。
- `VERIFIED`: 已验收。

## 核心模型

### User

- 用途：系统用户，参与登录、操作、审计和权限判断。
- 关键字段：`id`、`email`、`name`、`passwordHash`、`status`、`lastLoginAt`、`createdAt`、`updatedAt`。
- 关系：多对多关联 `Role`；作为 `createdBy`、`updatedBy`、`AuditLog.actorId`。
- 重要规则：密码只保存哈希；禁用用户不能登录；用户权限由后端根据角色计算。

### Role

- 用途：权限集合，例如 Hotel Admin、Front Desk、Finance。
- 关键字段：`id`、`name`、`description`、`isSystem`、`createdAt`、`updatedAt`。
- 关系：多对多关联 `User` 和 `Permission`。
- 重要规则：系统内置角色不能随意删除；修改角色权限属于敏感操作，必须写 AuditLog。

### Permission

- 用途：后端授权最小粒度。
- 关键字段：`id`、`key`、`description`、`category`。
- 关系：多对多关联 `Role`。
- 重要规则：权限 key 使用英文点分格式，例如 `reservation.create`；后端是唯一安全边界。

### Hotel

- 用途：酒店基础信息。MVP 只支持单酒店，但保留模型便于未来扩展。
- 关键字段：`id`、`name`、`legalName`、`timezone`、`currency`、`address`、`phone`。
- 关系：拥有 `RoomType`、`Room`、`SystemSetting`。
- 重要规则：MVP 默认 `timezone=Pacific/Palau`，时间存 UTC、展示按酒店时区。

### RoomType

- 用途：描述可售房型，例如 Garden View King。
- 关键字段：`id`、`code`、`name`、`description`、`baseOccupancy`、`maxOccupancy`、`baseRate`、`isActive`。
- 关系：一个房型有多个 `Room`、多个 `RatePlan`，预订可关联房型。
- 重要规则：已被历史预订引用的房型不物理删除，只能禁用。

### Room

- 用途：实际房间，例如 `101`。
- 关键字段：`id`、`roomNumber`、`floor`、`roomTypeId`、`status`、`isActive`、`notes`。
- 关系：属于 `RoomType`；可关联 `Stay`、`HousekeepingTask`、`MaintenanceTask`。
- 重要规则：房号在酒店内唯一；维修或停售房间不能被分配入住。

### RatePlan

- 用途：价格计划，例如标准价、含早价、旅行社合同价。
- 关键字段：`id`、`roomTypeId`、`code`、`name`、`rate`、`currency`、`isActive`、`validFrom`、`validTo`。
- 关系：属于 `RoomType`；可被 `Reservation` 引用。
- 重要规则：MVP 可以先使用基础价格，复杂季节价和动态价后续扩展。

### Guest

- 用途：客人资料。
- 关键字段：`id`、`firstName`、`lastName`、`email`、`phone`、`documentType`、`documentNumber`、`nationality`、`notes`。
- 关系：通过 `ReservationGuest` 关联预订；可关联 `Stay`。
- 重要规则：证件信息属于敏感数据，查询和导出必须受权限控制。

### Reservation

- 用途：预订主记录。
- 关键字段：`id`、`code`、`status`、`source`、`channelId`、`roomTypeId`、`ratePlanId`、`arrivalDate`、`departureDate`、`adults`、`children`、`totalEstimatedAmount`、`currency`、`cancelledAt`。
- 关系：关联 `ReservationGuest`、`Stay`、`Folio`、`Channel`。
- 重要规则：`CONFIRMED` 预订占用库存；取消、No-show、入住、退房都必须写 AuditLog；房量检查必须在后端执行。

### ReservationGuest

- 用途：预订与客人的关联，支持一个预订多个客人。
- 关键字段：`id`、`reservationId`、`guestId`、`isPrimary`。
- 关系：属于 `Reservation` 和 `Guest`。
- 重要规则：每个预订必须有且只有一个主客人。

### Stay

- 用途：实际入住记录，从预订转化或 walk-in 创建。
- 关键字段：`id`、`reservationId`、`roomId`、`primaryGuestId`、`status`、`checkedInAt`、`checkedOutAt`、`expectedDepartureDate`。
- 关系：关联 `Reservation`、`Room`、`Guest`、`Folio`。
- 重要规则：Check-in 后房间状态变为 `OCCUPIED`；Check-out 后房间通常变为 `DIRTY`；换房、延住、提前退房必须写 AuditLog。

### Folio

- 用途：账单容器，记录住宿相关收费、调整、税费和支付。
- 关键字段：`id`、`reservationId`、`stayId`、`guestId`、`status`、`currency`、`openedAt`、`closedAt`。
- 关系：拥有多个 `FolioItem`、`Payment`、`Refund`。
- 重要规则：关闭后不能直接修改；修正必须通过 adjustment、void 或 reverse；财务记录不能物理删除。

### FolioItem

- 用途：账单明细，例如房费、税费、服务费、调整项。
- 关键字段：`id`、`folioId`、`type`、`description`、`quantity`、`unitAmount`、`taxAmount`、`totalAmount`、`currency`、`sourceType`、`sourceId`、`voidedAt`、`reversedItemId`。
- 关系：属于 `Folio`；可关联 `TaxRule` 或原始业务记录。
- 重要规则：金额由后端计算并保存明细；历史项目不能直接改金额，只能 void / reverse / adjustment。

### Payment

- 用途：收款记录。MVP 记录线下收款或占位，不接真实支付。
- 关键字段：`id`、`folioId`、`method`、`status`、`amount`、`currency`、`paidAt`、`reference`、`voidedAt`。
- 关系：属于 `Folio`；可被 `Refund` 引用。
- 重要规则：支付记录不能物理删除；失败、作废、退款都必须保留。

### Refund

- 用途：退款记录。
- 关键字段：`id`、`paymentId`、`folioId`、`status`、`amount`、`currency`、`reason`、`refundedAt`。
- 关系：属于 `Payment` 和 `Folio`。
- 重要规则：退款需要单独权限 `payment.refund`；退款不能超过可退金额；必须写 AuditLog。

### TaxRule

- 用途：可配置税费规则，不写死帕劳税务细节。
- 关键字段：`id`、`name`、`type`、`rate`、`appliesTo`、`includedInPrice`、`isActive`、`validFrom`、`validTo`。
- 关系：可被 FolioItem 计算引用。
- 重要规则：税率、税种、适用范围需要当地会计确认；计算结果必须可追溯。

### HousekeepingTask

- 用途：客房清洁任务。
- 关键字段：`id`、`roomId`、`status`、`taskType`、`assignedToId`、`dueAt`、`completedAt`、`verifiedAt`。
- 关系：关联 `Room` 和 `User`。
- 重要规则：Check-out 可自动创建清洁任务；任务完成后可将房态推进到 `CLEAN` 或 `INSPECTED`。

### MaintenanceTask

- 用途：维修任务。
- 关键字段：`id`、`roomId`、`status`、`priority`、`description`、`assignedToId`、`openedAt`、`resolvedAt`。
- 关系：关联 `Room` 和 `User`。
- 重要规则：严重维修可将房态设置为 `MAINTENANCE` 或 `OUT_OF_ORDER`；恢复可售必须记录审计。

### AuditLog

- 用途：不可变操作审计。
- 关键字段：`id`、`actorId`、`action`、`targetType`、`targetId`、`before`、`after`、`requestId`、`ip`、`userAgent`、`createdAt`。
- 关系：可关联 `User` 作为 actor。
- 重要规则：只追加，不更新，不删除；财务、权限、设置、预订状态、入住退房、退款都必须记录。

### Channel

- 用途：订单来源，例如 Direct、OTA、Travel Agency、Corporate。
- 关键字段：`id`、`code`、`name`、`type`、`commissionMode`、`commissionRate`、`isActive`。
- 关系：被 `Reservation` 引用。
- 重要规则：必须能记录客人支付金额、酒店实收金额和代理佣金；真实 OTA 接入不属于 MVP。

### SystemSetting

- 用途：系统配置，例如酒店时区、币种、税费开关、业务默认值。
- 关键字段：`id`、`key`、`value`、`valueType`、`updatedBy`、`updatedAt`。
- 关系：属于 `Hotel`。
- 重要规则：配置修改属于敏感操作，必须有 `setting.manage` 权限并写 AuditLog。
