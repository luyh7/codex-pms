# 04 用户故事

## 用途

本文档按角色描述 MVP 用户故事和验收标准。Agent 实现功能时应优先选择可以被这些故事验证的最小切片。

## Admin

### 用户和权限配置

- 作为 Admin
- 我希望创建用户、分配角色和管理权限
- 以便酒店开业前可以让不同岗位只访问必要功能
- 验收标准：只有具备 `user.manage` 和 `role.manage` 的用户可以操作；变更写入 AuditLog；禁用用户不能登录。

### 系统基础设置

- 作为 Admin
- 我希望配置酒店名称、时区、币种和基础业务参数
- 以便系统按酒店所在地规则运行
- 验收标准：系统默认时区为 `Pacific/Palau`；设置变更需要 `setting.manage`；变更写入 AuditLog。

## Front Desk

### 创建预订

- 作为 Front Desk
- 我希望为客人创建预订并检查房量
- 以便确认客人在指定日期有可用房型
- 验收标准：后端执行房量检查；库存不足时禁止确认；创建和确认预订写 AuditLog。

### Check-in

- 作为 Front Desk
- 我希望为已确认预订办理入住并分配房间
- 以便客人可以入住
- 验收标准：需要 `stay.checkin`；房间不能是维修或停售；入住后房态变为 `OCCUPIED`；写 AuditLog。

### Check-out

- 作为 Front Desk
- 我希望办理退房并确认 Folio 状态
- 以便释放房间并生成清洁任务
- 验收标准：需要 `stay.checkout`；退房后房态变为 `DIRTY`；未结清账单需要明确提示或权限流程；写 AuditLog。

## Manager

### 查看房态

- 作为 Manager
- 我希望查看今日和未来房态
- 以便安排运营和协调前台
- 验收标准：需要 `room.status.view`；可按日期、房型、状态筛选。

### 查看基础报表

- 作为 Manager
- 我希望查看入住率、预订量和收入摘要
- 以便了解每日经营情况
- 验收标准：需要 `report.view`；报表金额来自后端计算；时间按酒店时区展示。

## Finance

### 查看 Folio

- 作为 Finance
- 我希望查看客人 Folio 和账单明细
- 以便核对收入和收款
- 验收标准：需要 `folio.view`；可看到税费明细、支付记录、退款记录和调整记录。

### 处理退款

- 作为 Finance
- 我希望对可退款支付创建退款记录
- 以便正确记录客人退款
- 验收标准：需要 `payment.refund`；退款不能超过可退金额；支付状态正确更新；写 AuditLog。

### 账务调整

- 作为 Finance
- 我希望通过 adjustment 修正账单
- 以便保留历史账务且能追溯原因
- 验收标准：需要 `folio.adjust`；不得直接修改历史金额；调整项保存原因和操作者。

## Housekeeping

### 更新清洁任务

- 作为 Housekeeping
- 我希望查看和更新分配给我的清洁任务
- 以便及时清理退房房间
- 验收标准：任务支持 `TODO -> IN_PROGRESS -> DONE`；状态变化写 AuditLog 或操作日志；房态同步变化。

### 验收房间

- 作为 Housekeeping
- 我希望主管可以将已完成清洁的房间标记为已检查
- 以便前台知道房间可以售卖
- 验收标准：只有授权角色可标记 `VERIFIED`；房态变为 `INSPECTED`。

## Maintenance

### 创建维修任务

- 作为 Maintenance
- 我希望记录房间维修问题
- 以便前台停止售卖有问题的房间
- 验收标准：创建维修任务后可将房态设为 `MAINTENANCE` 或 `OUT_OF_ORDER`；写 AuditLog。

### 完成维修任务

- 作为 Maintenance
- 我希望完成维修任务并恢复房间状态
- 以便房间经过清洁或检查后重新可售
- 验收标准：任务完成记录解决时间；房态恢复逻辑清晰；重要状态变更写 AuditLog。
