# 06 税费与账务规则

## 用途

本文档定义 Folio、FolioItem、Payment、Refund、TaxRule 和财务修正规则。账务是 PMS 高风险领域，任何相关实现都必须先读本文档。

## 重要前提

帕劳当地税务细节、酒店服务费、政府税费、报表口径、发票要求、OTA 佣金确认方式都需要当地会计确认。本系统第一阶段只设计可配置、可追溯的账务模型，不假设具体税率一定正确。

## 账务核心原则

- 所有金额计算在后端执行。
- 前端不能传最终可信金额，只能传业务输入。
- 金额字段使用 Decimal，不使用 float。
- 数据库存储币种、税费明细、计算来源和计算时间。
- 财务记录不可物理删除。
- 历史账单金额不可直接修改。
- 修正必须通过 void / reverse / adjustment。
- 所有财务敏感操作必须写 AuditLog。
- 税率、税种、适用规则必须可配置。
- 税费计算要可追溯，能够解释每一笔金额如何得出。

## Folio 和 FolioItem

Folio 是账单容器，FolioItem 是账单明细。

Folio 关键字段：

- `id`
- `reservationId`
- `stayId`
- `guestId`
- `status`
- `currency`
- `openedAt`
- `closedAt`

FolioItem 关键字段：

- `id`
- `folioId`
- `type`
- `description`
- `quantity`
- `unitAmount`
- `taxAmount`
- `totalAmount`
- `currency`
- `taxBreakdown`
- `sourceType`
- `sourceId`
- `voidedAt`
- `reversedItemId`
- `adjustmentReason`

规则：

- 房费、税费、服务费、调整项都应以 FolioItem 形式记录。
- `totalAmount = netAmount + taxAmount + feeAmount` 的计算必须由后端完成。
- 关闭的 Folio 不能直接追加普通项目，必须通过授权调整流程。
- Folio 关闭后若发现错误，应创建反向或调整记录，而不是直接改旧记录。

## Payment 和 Refund

Payment 记录收款，Refund 记录退款。

Payment 关键字段：

- `id`
- `folioId`
- `method`
- `status`
- `amount`
- `currency`
- `paidAt`
- `reference`
- `voidedAt`

Refund 关键字段：

- `id`
- `paymentId`
- `folioId`
- `status`
- `amount`
- `currency`
- `reason`
- `refundedAt`

规则：

- Payment 不能物理删除。
- Refund 不能超过该 Payment 的可退金额。
- 退款需要 `payment.refund` 权限。
- 收款和退款都必须写 AuditLog。
- MVP 不接真实支付网关，只记录线下支付或占位支付。
- 未来接入真实支付时，网关回调必须幂等，并保留第三方 reference。

## TaxRule 设计

TaxRule 必须可配置，不能写死帕劳税率。

建议字段：

- `id`
- `name`
- `type`
- `rate`
- `appliesTo`
- `includedInPrice`
- `calculationMode`
- `isActive`
- `validFrom`
- `validTo`
- `createdBy`
- `updatedBy`

示例适用范围：

- 房费
- 服务费
- 其他收费
- 调整项

规则：

- 税率变更不能覆盖历史计算结果。
- FolioItem 必须保存当时使用的税费快照或计算明细。
- 税费是否含在价格内需要配置。
- 税费四舍五入规则需要当地会计确认。
- 税费报表口径需要当地会计确认。

## OTA / 旅行社 / 线下订单来源

订单来源需要通过 `Channel` 记录：

- `DIRECT`: 酒店直订或 walk-in。
- `OTA`: 线上旅行社。
- `TRAVEL_AGENCY`: 旅行社。
- `CORPORATE`: 企业客户。

必须能记录：

- 客人看到或支付的金额。
- 酒店确认收入金额。
- 酒店实际到账金额。
- 代理佣金。
- 佣金计算方式。
- 第三方订单号。

规则：

- 不同来源的价格口径不能混用。
- OTA 订单可能存在客人已向 OTA 支付、酒店后续收款或净额结算，需要在模型中区分。
- 真实 OTA 自动同步不属于 MVP，但模型应保留来源和 reference。

## 金额字段设计原则

- Decimal 存储，不使用 float。
- 所有金额字段带 `currency`。
- 保存税前、税额、税后或明细 breakdown，不能只存一个总数。
- 后端统一金额计算和舍入。
- 前端只展示后端返回金额。
- 汇总报表必须从不可变财务记录计算，不能从前端临时计算。

## 为什么不能物理删除财务记录

财务记录关系到收入、退款、审计和纠错。物理删除会导致：

- 无法追溯谁做了什么。
- 报表前后不一致。
- 退款和支付无法核对。
- 人工或系统错误难以恢复。

因此财务记录只能追加、作废或反向冲销。

## 为什么不能直接修改历史账单

直接修改历史金额会破坏审计链。正确做法是保留原记录，并新增说明原因的修正记录。这样日报、审计和人工核对都能看到完整变化过程。

## void / reverse / adjustment 的区别

| 类型 | 用途 | 示例 |
| --- | --- | --- |
| void | 作废尚未最终确认或允许作废的记录，保留原记录并标记作废 | 前台误录一笔未结账费用 |
| reverse | 创建反向金额记录抵消原记录，常用于已确认或已入报表项目 | 昨日房费入错，需要今日冲销 |
| adjustment | 创建正向或负向调整项，解释差额原因 | 给客人补偿折扣、手工修正尾差 |

所有类型都需要权限、原因和 AuditLog。

## 每日收入报表基础口径

MVP 可先提供基础日报：

- 按酒店时区的营业日统计。
- 收入来源于 FolioItem 中已确认、未作废的收费项目。
- 退款从 Refund 中统计。
- 税费单独列示。
- 支付方式分组统计 Payment。
- void / reverse / adjustment 单独列示。

需要当地会计确认：

- 营业日切换时间是否为自然日午夜。
- 税费是否按收入确认日或收款日统计。
- OTA 净额结算与佣金的报表展示口径。
- 押金、预授权、取消费、No-show 费用的确认规则。

## 需要酒店当地会计确认的事项

- 帕劳适用税种、税率和税基。
- 服务费是否应税。
- 房费含税或不含税展示规则。
- 四舍五入规则。
- 每日收入报表口径。
- OTA 佣金和净额结算口径。
- 退款跨日处理方式。
- 作废和冲销是否影响历史报表或在当日报表体现。
