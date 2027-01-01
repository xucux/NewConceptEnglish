# server_go — 新概念英语 App 自托管后端（Go + 内嵌数据库）

单二进制、无外部依赖的传输型后端，承接三类能力：

1. **资源分发**：按与现有 App 完全兼容的 URL 布局提供 `manifest.json`、`packs/*.zip`（Range 断点续传 / HEAD / 416）、`models/manifest.json`、`models/*`；
2. **用户注册登录与个人资料**：用户名 + 密码注册（可选昵称）/ 登录 / 登出 / 查询 / 修改昵称与头像 / 注销账号，Argon2id 哈希、不透明会话令牌（只存摘要）；
3. **学习数据同步**：客户端开启「云端托管」后把 8 张学习数据表按 revision 增量推送 / 拉取，LWW 冲突处理，支持删除墓碑。

> 这里才是**真正的后端**。`tools/resource_server/`（Python 脚本）仅保留为开发期本地小工具（快速起局域网资源服务 / 重建 manifest），公网或长期部署请用本目录。

## 技术选型

| 项 | 选择 | 说明 |
| --- | --- | --- |
| 语言 | Go 1.26（仅标准库 + 2 个依赖） | `go 1.26` 工具链 |
| 数据库 | [bbolt](https://github.com/etcd-io/bbolt) v1.4.3 单文件内嵌库 | 纯 Go、无 CGO、单文件 `nce.db`，事务串行化天然保证计数一致；Docker 构建 `CGO_ENABLED=0` 静态二进制 |
| 密码哈希 | `golang.org/x/crypto/argon2`（Argon2id，19MiB / t=2 / p=1，16B 随机盐） | 存储格式 `argon2id$v=19$m=...,t=...,p=...$salt$hash` |
| 令牌 | 32 字节随机值 base64url，数据库只存 SHA-256 摘要，90 天过期 | `Authorization: Bearer <token>` |
| HTTP | 标准库 `net/http`（Go 1.22+ 路由模式） | 静态资源用 `http.ServeContent` 原生获得 Range / 206 / 416 / HEAD |

## 快速开始

### 本地运行（无 Docker）

```bash
cd server_go
# 依赖已缓存时可离线整理：GOSUMDB=off GOPROXY=off go mod tidy
go test ./...
go run ./cmd/nce-server -addr :8080 -data ./data -dist ../tools/dist
# 或先编译：go build -o nce-server ./cmd/nce-server && ./nce-server
```

参数也可用环境变量（优先级：命令行 flag > 环境变量）：

| flag | 环境变量 | 默认 | 说明 |
| --- | --- | --- | --- |
| `-addr` | `NCE_ADDR` | `:8080` | 监听地址 |
| `-data` | `NCE_DATA_DIR` | `./data` | 数据目录，数据库文件为 `<data>/nce.db` |
| `-dist` | `NCE_DIST_DIR` | `../tools/dist` | 资源目录（`manifest.json`、`packs/`、`models/`）；未提供或缺失时资源接口 404，账号/同步照常可用 |

启动后：

```bash
curl http://127.0.0.1:8080/health
# {"status":"ok","service":"nce-server","version":"1.0.0","distReady":true,...}
```

App 侧（设置 → 账号与同步 / 离线资源管理）：

- 资源地址：`http://<服务器IP>:8080/manifest.json`（与旧 Python 资源服务协议一致）
- 同步服务地址：`http://<服务器IP>:8080`（只需填 base URL）

### Docker 部署

```bash
cd server_go
# 资源目录放到 ../tools/dist（或改 docker-compose.yml 里的 volumes / NCE_DIST_DIR）
docker compose up -d --build
docker compose logs -f
curl http://127.0.0.1:8080/health
```

- 镜像分两阶段：`golang:1.26-alpine` 静态编译 → `alpine:3.20` 运行（非 root 用户 `nce`，uid 10001），内置 `HEALTHCHECK` 调 `/health`。

### 通过 GitHub 制品部署（无需本机装 Go / 现场 build）

- **GHCR 镜像（amd64 + arm64）**：推送 `v*` tag（如 `v1.2.0`）后，`.github/workflows/release.yml` 会自动构建并推送
  `ghcr.io/<owner>/nce-server:{1.2.0,1.2,1,latest}`。服务器直接：

  ```bash
  docker run -d --name nce-server --restart unless-stopped -p 8080:8080     -v /srv/nce/data:/data -v /srv/nce/dist:/dist:ro     ghcr.io/<owner>/nce-server:latest
  ```

  （首次发布后 GitHub 上的 Package 默认私有，可在 Packages 页面手动改为 public；私有时服务器需
  `docker login ghcr.io`。compose 部署也可以把 `image:` 改成 GHCR 地址并去掉 `build:`。）
- **二进制 Release**：同一 tag workflow 会交叉编译 `nce-server_linux-amd64` / `nce-server_linux-arm64`
  静态二进制（含 `checksums.txt`）挂到 GitHub Release，服务器不需要装 Docker：

  ```bash
  wget https://github.com/<owner>/<repo>/releases/download/v1.2.0/nce-server_linux-amd64
  chmod +x nce-server_linux-amd64
  ./nce-server_linux-amd64 -addr :8080 -data ./data -dist /srv/nce/dist
  ```

- 触发前提：本地 git 仓库需先推送到 GitHub（`git remote add origin … && git push -u origin main --tags`）。
- 数据卷：`./data:/data`（内嵌数据库 `nce.db` 持久化）；资源卷：`../tools/dist:/dist:ro`。
- 升级：重新 `docker compose up -d --build`，数据在 `./data` 不受影响。
- 备份：停服复制 `data/nce.db`（或在线用 `bbolt` 工具做快照）即可，单文件包含全部用户与同步数据。
- 网络说明：容器内为明文 HTTP；公网部署请在前面加 Nginx/Caddy 反代 TLS（HTTPS 证书），不要把 8080 明文端口直接暴露公网。App 的 `AndroidManifest.xml` 已允许明文 HTTP（`usesCleartextTraffic="true"`），便于局域网/内网自托管。

## API

统一返回 JSON；错误格式 `{"error":"中文原因"}`。除 `/health`、`/` 与资源接口外，`/api/v1/*` 中除注册/登录外均需 `Authorization: Bearer <token>`。

### 资源（兼容现有 App manifest 协议）

| 方法与路径 | 说明 |
| --- | --- |
| `GET /health` | 健康检查：`status` / `service` / `version` / `distReady` / `time` |
| `GET /` | 服务信息与端点索引 |
| `GET /manifest.json` | 资源清单（App「离线资源管理」拉取，`books[].packUrl` 为相对路径 `packs/NCE1.zip`） |
| `GET /packs/{name}` | 资源包 zip，支持 Range（`206` + `Content-Range`；非法 Range `416`）、HEAD、`Accept-Ranges` |
| `GET /models/manifest.json` | 模型清单（文件不存在时返回 `{"models":[]}`，与 Python 资源服务行为一致） |
| `GET /models/{name}` | 模型文件，支持 Range/HEAD |

白名单：只允许 `dist/` 下的 `manifest.json`、`packs/<安全文件名>.zip`、`models/<安全文件名>`（`[A-Za-z0-9_.-]+`，拒绝 `..` 与目录穿越）；其余路径一律 404。不暴露 `dist` 下任意其他文件。

### 账号

| 方法与路径 | 请求体 | 成功响应 |
| --- | --- | --- |
| `POST /api/v1/auth/register` | `{"username":"alice_01","password":"secret123","nickname":"可选昵称"}` | `201 {"token":"...","user":{"id","username","nickname","avatarVersion","createdAtMs","syncRev"}}` |
| `POST /api/v1/auth/login` | `{"username":"alice_01","password":"secret123"}` | `200 {"token":"...","user":{...}}` |
| `POST /api/v1/auth/logout` | 空 | `200 {"ok":true}`（令牌立即失效） |
| `GET /api/v1/me` | — | `200 {"user":{...},"serverRev":<全局修订号>}` |
| `PATCH /api/v1/me` | `{"nickname":"小明","avatar":"data:image/png;base64,..."}`（字段可省略；`"avatar":null` 清除头像） | `200 {"user":{...}}` |
| `GET /api/v1/me/avatar?v=<avatarVersion>` | — | `200 image/png`（二进制，需鉴权；未设置时 `404`） |
| `DELETE /api/v1/me` | `{"password":"secret123"}` | `200 {"ok":true}`（删除账号 + 会话 + 头像 + 全部同步数据） |

规则：
- `username` 为不可变登录名：3–32 位 `[A-Za-z0-9_]`，唯一性不区分大小写（保留注册时的大小写）；密码 6–128 位；
- `nickname` 为展示昵称：1–32 个字符（去首尾空白，拒绝控制字符），注册留空时默认取 `username`，登录/查询/资料更新均返回最新值，随账号跨设备同步；
- `avatar` 为 `data:image/(jpeg|png|webp|gif);base64,...` data URL，按文件头校验真实图片类型，解码后 ≤ 512KB，存于 bbolt `avatars` bucket；`avatarVersion` 单调递增（0 表示无头像），客户端用 `?v=` 绕过缓存；App 端选图后居中裁切并压缩至 192×192 PNG 再上传；
- 登录/注册接口带内存限流（同 IP 5 分钟内失败 10 次后返回 429）。错误码：`400` 参数不合法、`401` 未登录/密码错误、`409` 用户名已存在、`413` 头像过大、`429` 过于频繁。

### 同步

同步范围（8 张表，与 App 端一致）：`study_progress`、`study_sessions`、`word_review`、`practice_attempts`、`wrong_questions`、`practice_sessions`、`shadowing_records`、`wordbook`。设备偏好（外观/资源地址等）、资源包与模型、跟读录音文件**不同步**。

**数据模型**：服务端不感知表结构，只存「表名 + 记录键 + 整行 JSON + 客户端更新时间 + 服务端修订号」。每个用户有独立变更日志，键 = 表名 + `\x00` + 记录键；同步修订号为全局单调递增整数（`rev`）。

**`POST /api/v1/sync/push`**

```json
{
  "changes": [
    {"table": "wordbook", "key": "excuse", "data": {"lemma": "excuse", "meaningCn": "原谅"}, "updatedAtMs": 1735700000000},
    {"table": "study_progress", "key": "1:1", "deleted": true, "updatedAtMs": 1735700001000}
  ]
}
```

响应：

```json
{"results": [{"table":"wordbook","key":"excuse","accepted":true,"rev":12}], "serverRev": 12}
```

- 单次最多 500 条；单行 `data` ≤ 256KB；`table` 必须在 8 张表白名单内；`key` 1–256 字节；`updatedAtMs > 0`（客户端毫秒时间戳）。
- **冲突策略 LWW**：服务端保存该记录最新版本的 `updatedAtMs`，新变更 `updatedAtMs >=` 已存值才接受（相同时后来者覆盖）；否则 `accepted=false` 并返回当前 `rev`，客户端随后用 `pull` 拉回服务端版本覆盖本地。
- 删除用墓碑：`deleted=true`（可不带 `data`），墓碑会作为一条普通变更被其他设备拉取。

**`GET /api/v1/sync/pull?since=<rev>&limit=<n>`**

- `since` 默认 0（首次同步拉全量状态变更历史），`limit` 默认 200、最大 500。
- 响应：`{"changes":[{table,key,deleted,data,updatedAtMs,rev}],"nextRev":..,"serverRev":..,"hasMore":true|false}`。
- 循环拉取直到 `hasMore=false`，把本地游标更新为 `nextRev`；`serverRev` 为服务端当前最新修订号。

## 测试

```bash
cd server_go
go test ./... -v
```

- `internal/secure`：Argon2id 哈希/校验/篡改拒绝、令牌与 ID 生成。
- `internal/store`：注册/登录/会话/过期语义、重名与非法参数、昵称规整与头像读写/版本递增/注销清理、推送/拉取/revision 排序/LWW 拒绝旧版本/墓碑/分页/用户隔离、注销清数据、重开文件持久化。
- `internal/api`：HTTP 全链路（注册带昵称/登录/登出/资料与头像更新/头像读取/注销、鉴权、同步推拉/冲突/隔离/限流前置校验/非法参数）、资源接口（manifest、HEAD、完整下载、Range 206/416、模型清单与文件、白名单与穿越 404）、CORS 预检。
- 已用真实 `tools/dist`（2.1G 资源包）烟测 `/health`、`/manifest.json`、`/packs/NCE1.zip` Range 206、`/models/manifest.json`、注册→推送→拉取。

## 目录

```
server_go/
├── cmd/nce-server/main.go        # 入口：flag/env、优雅退出
├── internal/
│   ├── api/                      # 路由、账号/同步 handler、资源分发、CORS、限流、测试
│   ├── store/                    # bbolt 存储：users / sessions / 同步状态与变更日志、测试
│   └── secure/                   # Argon2id、随机令牌/ID、测试
├── Dockerfile  docker-compose.yml  .dockerignore
└── README.md
```

## 已知边界与后续可扩展

- 暂未做邮箱验证 / 找回密码（无邮件服务）：忘记密码只能重新注册或由管理员手工清理数据；如需可加「管理员 CLI」或邮箱 SMTP。
- 变更日志不做自动归档（每用户一直累积）：学习数据量级很小（单用户通常几 MB），后续可加按修订号截断/压缩。
- 单实例部署（bbolt 文件锁不支持多进程同时写）：需要水平扩展时应换 PostgreSQL/MySQL；当前定位是个人/小团队自托管。
- 资源下载当前为公开只读（与现有 App 获取资源流程一致，不强制登录）；如需私有资源鉴权，可在 `packs/models` 路由加 `withAuth` 并由 App 附带令牌。
- 本地未安装 Docker，Dockerfile / compose 已按多阶段静态编译编写但**未在本机实际 `docker build` 验证**（构建需能拉取 `golang:1.26-alpine`、`alpine:3.20` 基础镜像）。
