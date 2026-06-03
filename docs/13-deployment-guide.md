# 13 部署指南

## 用途

本文档定义第一阶段本地开发和 Docker Compose 部署方式。暂时不设计 Kubernetes。

## 本地开发

推荐环境：

- Node.js LTS
- pnpm
- Docker Desktop 或兼容 Docker 环境
- PostgreSQL 通过 Docker Compose 启动

初始化：

```bash
pnpm install
cp .env.example .env
docker compose up -d postgres
```

## Docker Compose

Phase 0 只提供 PostgreSQL 服务。Phase 1 初始化前后端后，可增加：

- `api`: NestJS API
- `web`: Vue 静态构建或开发服务
- `postgres`: PostgreSQL

当前启动数据库：

```bash
docker compose up -d postgres
docker compose ps
```

## PostgreSQL

默认配置来自 `.env.example`：

- `POSTGRES_DB=hotel_pms`
- `POSTGRES_USER=hotel_pms`
- `POSTGRES_PORT=5432`
- `DATABASE_URL=postgresql://...`

生产环境必须替换密码，不允许使用示例密码。

## 环境变量

- `.env.example` 只存示例值。
- `.env` 不提交 git。
- 真实密钥、生产数据库连接串、支付凭证、OTA 凭证不得写入源码。
- 前端只允许暴露 `VITE_` 前缀且不敏感的配置。

## 数据库迁移

Phase 1 初始化 Prisma 后使用：

```bash
pnpm db:migrate
```

要求：

- schema 修改必须生成 migration。
- migration 必须可在空数据库执行。
- 修改领域模型必须同步更新文档。

## 种子数据

Phase 1 后应提供：

```bash
pnpm db:seed
```

种子数据至少包含：

- 默认 Hotel。
- 系统权限。
- 默认角色。
- 初始管理员创建说明。
- 示例房型和房间可以用于本地开发，但不要进入生产 seed。

## 构建

Phase 1 后使用：

```bash
pnpm build
```

要求：

- 前端构建产物可部署为静态文件。
- 后端构建产物可运行 NestJS API。
- 构建前必须通过 lint、typecheck 和 test。

## 启动

开发模式：

```bash
pnpm dev
```

数据库：

```bash
docker compose up -d postgres
```

后续可将 API 和 Web 加入 Compose，但 Phase 0 不做完整部署编排。

## 基础备份建议

- PostgreSQL 至少每日备份。
- 备份文件应加密并存放在服务器外部位置。
- 备份恢复流程必须定期演练。
- 开业前应确认恢复时间目标。
- AuditLog 和财务记录属于高价值数据，备份策略必须覆盖。

## 暂不做 Kubernetes

第一阶段不使用 Kubernetes，原因：

- 系统范围尚小。
- 酒店开业前更需要简单可维护。
- Docker Compose 足够支持本地开发和初期部署。
- 过早引入复杂运维会分散核心业务交付。
