# CLAUDE.md — f1-backend (Spring Boot 3.1 REST API)

> F1 赛事管理系统后端 — 41 个 REST 端点 + JWT 认证 + F1 多智能体 AI + 论坛 + 用户 Profile

---

## 项目总览

| 属性 | 值 |
|------|-----|
| 框架 | Spring Boot 3.1.9 |
| ORM | MyBatis-Plus 3.5.6（注解方式，无 XML Mapper） |
| Java | 17 |
| 数据库 | MySQL `f1_race_control`（10 表 + 1 视图 + 4 触发器 + 2 存储过程） |
| 端口 | 8080 |
| 认证 | JWT（jjwt 0.12.3, HMAC-SHA256, 24h 过期） |
| API 文档 | SpringDoc OpenAPI 3（Swagger UI: `/swagger-ui.html`，API Docs: `/v3/api-docs`） |
| AI | F1 多智能体系统（Python FastAPI :8000，smolagents + FastF1 + FAISS） |
| 密码 | MD5 哈希（兼容 Flask 原版数据库） |
| 包结构 | `com.f1` — controller / service / mapper / entity / entity.dto / config / interceptor / exception / utils |
| 入口类 | `com.f1.F1Application`（`@MapperScan("com.f1.mapper")`） |

---

## 项目文件结构

```
f1-backend/
├── pom.xml                                  # Maven 依赖
├── database/
│   ├── schema.sql                           # 建库 + 8 表 + 1 视图
│   ├── procedure.sql                        # 2 个存储过程
│   ├── trigger.sql                          # 4 个触发器
│   ├── seed_data.sql                        # 测试种子数据
│   ├── forum_schema.sql                     # 论坛 2 表 (post + comment)
│   └── user.sql                             # ALTER TABLE 添加 profile 字段
└── src/main/
    ├── java/com/f1/
    │   ├── F1Application.java               # 启动类
    │   ├── config/
    │   │   └── WebConfig.java               # CORS + JWT 拦截器注册
    │   ├── interceptor/
    │   │   └── JwtInterceptor.java          # JWT 校验拦截器
    │   ├── exception/
    │   │   └── GlobalExceptionHandler.java  # 全局异常处理
    │   ├── utils/
    │   │   ├── Result.java                  # 统一响应格式 {code, msg, data}
    │   │   ├── JwtUtil.java                 # JWT 创建/解析/验证
    │   │   ├── Md5Util.java                 # MD5 哈希工具
    │   │   └── DeepSeekApiUtil.java         # F1 Agent 客户端（调用 Python AI 服务）
    │   ├── entity/
    │   │   ├── User.java                    # 用户 (含 email/phone/address)
    │   │   ├── Team.java                    # 车队
    │   │   ├── Driver.java                  # 车手 (父表)
    │   │   ├── FulltimeDriver.java          # 全职车手 (子表)
    │   │   ├── ReserveDriver.java           # 储备车手 (子表)
    │   │   ├── Track.java                   # 赛道
    │   │   ├── GrandPrix.java               # 大奖赛
    │   │   ├── Result.java                  # 比赛成绩
    │   │   ├── Post.java                    # 论坛帖子
    │   │   ├── Comment.java                 # 论坛评论
    │   │   └── dto/
    │   │       ├── LoginDTO.java            # 登录请求体
    │   │       ├── UserInfoDTO.java         # 登录/个人信息响应
    │   │       ├── DriverVO.java            # 车手视图 (含车队名/类型/薪资)
    │   │       └── StandingsVO.java         # 积分榜视图
    │   ├── controller/
    │   │   ├── AuthController.java          # /api/auth/* (4 端点)
    │   │   ├── AdminController.java         # /api/admin/* (17 端点)
    │   │   ├── PublicController.java        # /api/public/* (9 端点)
    │   │   ├── StewardController.java       # /api/steward/* (3 端点)
    │   │   └── ForumController.java         # /api/forum/* (8 端点)
    │   ├── service/
    │   │   ├── UserService.java             # 用户业务 (登录/注册/CRUD)
    │   │   ├── TeamService.java             # 车队业务 (含事务创建/删除)
    │   │   ├── DriverService.java           # 车手业务 (含事务签约)
    │   │   ├── RaceService.java             # 赛事+赛道业务
    │   │   └── ResultService.java           # 成绩业务 (含存储过程调用)
    │   └── mapper/
    │       ├── UserMapper.java              # BaseMapper + 注解 SQL
    │       ├── TeamMapper.java              # BaseMapper + 积分聚合查询
    │       ├── DriverMapper.java            # BaseMapper + LEFT JOIN 子表
    │       ├── FulltimeDriverMapper.java    # BaseMapper
    │       ├── ReserveDriverMapper.java     # BaseMapper
    │       ├── TrackMapper.java             # BaseMapper
    │       ├── GrandPrixMapper.java          # BaseMapper + 多表 JOIN
    │       ├── ResultMapper.java            # BaseMapper + 存储过程 + 事务删除
    │       ├── PostMapper.java              # BaseMapper + JOIN user
    │       └── CommentMapper.java           # BaseMapper + JOIN user
    └── resources/
        └── application.yml                  # 数据源 + JWT + DeepSeek 配置
```

---

## 数据库

### F1 业务表（8 表）
| 表 | 字段 | 说明 |
|----|------|------|
| `team` | team_id, team_name, team_address, team_leader | 车队 |
| `track` | track_id, track_name, track_city, track_length | 赛道 |
| `user` | user_id, user_name, password, user_role, team_id, email, phone, address | 用户（MD5 密码） |
| `driver` | driver_id, driver_name, driver_num, driver_nation, driver_age, team_id | 车手（父表，车号 UNIQUE） |
| `fulltime_driver` | driver_id (PK+FK), driver_salary | 全职车手（子表） |
| `reserve_driver` | driver_id (PK+FK), test_hours | 储备车手（子表） |
| `grandprix` | gp_id, gp_name, gp_date, gp_season, gp_laps, track_id, audit_user_id | 大奖赛 |
| `result` | result_id, result_rank, result_points, fastest_lap, finish_time, penalty_info, driver_id, gp_id | 比赛成绩 |

### 论坛表（2 表）
| 表 | 字段 | 说明 |
|----|------|------|
| `post` | post_id, post_title, post_content, user_id, post_date | 论坛帖子 |
| `comment` | comment_id, comment_content, user_id, post_id, comment_date | 帖子评论 |

### 数据库对象
- **视图**: `driver_standings_view` — 多表关联 driver + team + result + grandprix，含 total_points / races_count / wins
- **触发器** (4 个):
  - `before_driver_insert` — 车手年龄 ≥18 校验
  - `before_driver_update` — 车手更新时年龄 ≥18 校验
  - `before_result_insert` — 成绩积分 0~25、名次 ≥1 校验
  - `before_result_update` — 成绩更新时积分 0~25、名次 ≥1 校验
- **存储过程** (2 个):
  - `update_race_result` — 事务更新成绩 + 联动积分
  - `recalculate_season_points` — 重新计算赛季车手积分榜

### 关键约束
- `driver_num` UNIQUE（车号唯一）
- 所有外键均为 CASCADE 或 SET NULL
- `driver` ↔ `fulltime_driver` / `reserve_driver` 为父子表关系（子表 PK 即 FK）

---

## API 端点（41 个）

### 统一响应格式 `Result<T>`
```json
{ "code": 200, "msg": "操作成功", "data": ... }   // 成功
{ "code": 500, "msg": "错误描述", "data": null }   // 业务失败
{ "code": 401, "msg": "未登录或Token已过期", "data": null }  // 未认证
{ "code": 403, "msg": "权限不足", "data": null }   // 无权限
```

### Auth 模块 — `/api/auth`（4 端点）

| 端点 | 方法 | 认证 | 说明 |
|------|------|------|------|
| `/api/auth/login` | POST | ❌ 白名单 | 登录，Body: `{username, password}` → token + 用户信息 |
| `/api/auth/register` | POST | ❌ 白名单 | 注册 Guest 账号 |
| `/api/auth/me` | GET | ✅ | 获取当前用户完整信息（含 email/phone/address） |
| `/api/auth/profile` | PUT | ✅ | 保存个人信息（email/phone/address），Body: `{email?, phone?, address?}` |

### Admin 模块 — `/api/admin`（17 端点）— 仅 Admin

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/admin/users` | GET | 用户列表 |
| `/api/admin/users/{id}` | DELETE | 删除用户 |
| `/api/admin/teams` | GET | 车队列表 |
| `/api/admin/teams` | POST | 创建车队（可选同步创建 Steward 账号，@Transactional） |
| `/api/admin/teams/{id}` | PUT | 修改车队 |
| `/api/admin/teams/{id}` | DELETE | 事务删除车队（级联删除全部车手/成绩） |
| `/api/admin/tracks` | GET | 赛道列表 |
| `/api/admin/tracks` | POST | 添加赛道 |
| `/api/admin/tracks/{id}` | DELETE | 删除赛道（有 GP 引用时拒绝） |
| `/api/admin/races` | GET | 大奖赛列表（可选 `?season=` 筛选） |
| `/api/admin/races` | POST | 创建大奖赛 |
| `/api/admin/races/{id}` | PUT | 修改大奖赛 |
| `/api/admin/races/{gpId}/results` | GET | 查看某赛事成绩 |
| `/api/admin/races/{gpId}/results` | POST | 录入成绩（触发器校验积分 0~25） |
| `/api/admin/results/{id}` | PUT | 修改成绩 |
| `/api/admin/results/{id}` | DELETE | 删除成绩 |
| `/api/admin/procedure/update-result` | POST | 调用存储过程更新成绩 |

### Steward 模块 — `/api/steward`（3 端点）— Steward / Admin

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/steward/dashboard` | GET | 车队面板（Admin 看全部车队，Steward 看自己车队） |
| `/api/steward/drivers` | POST | 签约车手（选择全职/储备类型，@Transactional 写入 driver + subclass） |
| `/api/steward/drivers/{id}` | DELETE | 解约车手（仅限本车队，Admin 无限制） |

### Public 模块 — `/api/public`（9 端点）— 需登录，所有角色

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/public/teams` | GET | 车队列表 + 车手分组 + 积分榜（`?season=&leader=`） |
| `/api/public/teams/{id}` | GET | 车队详情 + 车手列表 |
| `/api/public/drivers` | GET | 车手列表（`?nation=&champion=0\|1`） |
| `/api/public/drivers/{id}` | GET | 车手详情 + 历史成绩（`?season=`） |
| `/api/public/races` | GET | 大奖赛列表（`?season=&city=`，JOIN track） |
| `/api/public/races/{id}` | GET | 大奖赛详情 + 成绩排名 |
| `/api/public/standings` | GET | 车手 + 车队积分榜（`?season=`） |
| `/api/public/standings/drivers` | GET | 车手积分榜视图查询 |
| `/api/public/standings/teams` | GET | 车队积分榜聚合查询 |

### Forum 模块 — `/api/forum`（8 端点）

| 端点 | 方法 | 认证 | 说明 |
|------|------|------|------|
| `/api/forum/posts` | GET | ✅ | 帖子列表（JOIN user 显示作者名，按日期倒序） |
| `/api/forum/posts` | POST | ✅ | 发布帖子 |
| `/api/forum/posts/{id}` | GET | ✅ | 帖子详情 |
| `/api/forum/posts/{id}` | DELETE | ✅ | 删除帖子（仅自己或 Admin） |
| `/api/forum/posts/{id}/comments` | GET | ✅ | 评论列表（JOIN user 显示作者名） |
| `/api/forum/posts/{id}/comments` | POST | ✅ | 发表评论 |
| `/api/forum/comments/{id}` | DELETE | ✅ | 删除评论（仅自己或 Admin） |
| `/api/forum/ai/chat` | POST | ✅ | F1 多智能体 AI 问答（数据检索 + 图表生成 + RAG + 联网搜索），Body: `{question}` → `{aiReply, ?imageBase64}` |

---

## JWT 认证流程

1. **注册**: `POST /api/auth/register` → 创建 Guest 用户（免认证）
2. **登录**: `POST /api/auth/login` → 返回 JWT token（HMAC-SHA256, 24h 过期）
3. **请求**: 后续请求在 Header 中携带 `token: <jwt_string>`
4. **拦截器** `JwtInterceptor.preHandle()`:
   - 从 `token` header 读取 JWT（注意：非 `Authorization` header）
   - 解析 Claims，将 `userId` / `userName` / `userRole` / `teamId` 注入 `HttpServletRequest` attributes
   - 无效 token → `{"code":401,"msg":"Token无效或已过期"}`
5. **白名单** (WebConfig 中配置):
   - `/api/auth/login`、`/api/auth/register`
   - `/swagger-ui/**`、`/v3/**`、`/swagger-resources/**`、`/webjars/**`
   - 所有 OPTIONS 预检请求（拦截器内部放过）

### JWT Token 包含的 Claims
| Claim | 说明 |
|-------|------|
| `userId` | 用户 ID |
| `userName` | 用户名 |
| `userRole` | 角色: Admin / Steward / Guest |
| `teamId` | 所属车队 ID（Guest 为 null） |
| `sub` | 用户 ID（标准 claim） |
| `iat` / `exp` | 签发时间 / 过期时间 |

### 角色权限矩阵
| 角色 | Admin 端点 | Steward 端点 | Public 端点 | Forum 端点 |
|------|-----------|-------------|------------|-----------|
| Admin | ✅ | ✅ | ✅ | ✅ |
| Steward | ❌ | ✅（仅本车队） | ✅ | ✅ |
| Guest | ❌ | ❌ | ✅ | ✅ |

---

## 新增功能

### 用户 Profile 管理
- `user` 表新增 `email` / `phone` / `address` 列（通过 `user.sql` ALTER TABLE 添加）
- `PUT /api/auth/profile` — 保存个人信息（Body 中出现的字段才更新）
- `GET /api/auth/me` — 返回完整 profile（含 email/phone/address）
- 数据持久化，重新登录后自动加载

### 论坛系统
- `post` 表 + `comment` 表，外键 CASCADE 删除
- 帖子和评论均 JOIN user 表显示作者名
- 权限：仅自己或 Admin 可删除

### F1 多智能体 AI
- `DeepSeekApiUtil`：RestTemplate 调用 Python FastAPI AI 服务（端口 8000）
- 子 Agent 架构：**Data Agent**（FastF1 遥测/圈速/成绩）+ **Retriever Agent**（FAISS RAG 罚单/规则）+ **Web Search Agent**（Serper 联网搜索）
- 能力：F1 数据检索、图表生成（遥测对比/比赛节奏/策略图）、图表分析、联网搜索、RAG 检索
- 配置：`application.yml` → `f1-agent.url` / `f1-agent.timeout`
- AI 服务启动：`cd f1-agent-service/ && run.bat`（需 Python 3.10+ 和 OpenRouter API Key）

### 事务保证
- `TeamService.createTeam()` — 创建车队 + Steward 账号，同事务
- `TeamService.deleteTeamWithDrivers()` — 级联删除 result → subclass → driver → team（5 步依次执行）
- `DriverService.createDriver()` — 插入 driver 主表 + 子表记录，同事务
- `ResultService.callUpdateRaceResult()` — 调用存储过程

---

## 配置 (`application.yml`)

```yaml
server.port: 8080

spring.datasource:
  url: jdbc:mysql://localhost:3306/f1_race_control?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai
  username: root
  password: ${MYSQL_PASSWORD:你的密码}

mybatis-plus:
  configuration.map-underscore-to-camel-case: true
  global-config.db-config.id-type: auto

jwt:
  secret: F1RaceManagementSecretKey2024!@#$%^&*
  expire: 86400000   # 24h (ms)

# F1 多智能体 AI 服务 (Python FastAPI)
f1-agent:
  url: http://localhost:8000/api/chat
  timeout: 120000     # 2min agent reasoning

springdoc:
  swagger-ui.path: /swagger-ui.html
  api-docs.path: /v3/api-docs
```

⚠️ **安全注意**: 数据库密码已硬编码在配置文件中，生产环境应迁移到环境变量或配置中心。AI 服务 API Key 配置在 `f1-agent-service/.env` 中。

---

## 运行步骤

### 前置条件
- JDK 17+
- MySQL 5.7+
- Maven 3.6+
- Python 3.10+（AI 服务）

### 步骤

```bash
# 0. 启动 AI 服务（另开终端）
cd f1-agent-service/
# 编辑 .env 填入 API Key，然后：
run.bat    # 首次运行会自动安装依赖

# 1. 执行 SQL 脚本（按顺序）
mysql -u root -p < database/schema.sql        # 建库 + 8 表 + 视图
mysql -u root -p < database/procedure.sql     # 2 个存储过程
mysql -u root -p < database/trigger.sql       # 4 个触发器
mysql -u root -p < database/seed_data.sql     # 种子数据
mysql -u root -p < database/forum_schema.sql  # 论坛 2 表
mysql -u root -p < database/user.sql          # 添加 profile 字段

# 2. 修改 application.yml 中的数据库密码

# 3. 启动后端
cd f1-backend/
./mvnw spring-boot:run

# 4. 访问 Swagger UI
# http://localhost:8080/swagger-ui.html

# 5. 测试登录
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"123456"}'

# 6. 测试 AI 问答
curl -X POST http://localhost:8000/api/chat \
  -H "Content-Type: application/json" \
  -d '{"question":"Who won the 2025 Spanish GP?"}'
```

### 种子数据默认账号
| 用户名 | 密码 | 角色 | 所属车队 |
|--------|------|------|----------|
| `admin` | `123456` | Admin | — |
| `steward1` | `123456` | Steward | Red Bull Racing |
| `steward2` | `123456` | Steward | Mercedes |
| `steward3` | `123456` | Steward | Ferrari |
| `steward4` | `123456` | Steward | McLaren |
| `steward5` | `123456` | Steward | Aston Martin |
| `guest1` | `123456` | Guest | — |

---

## CORS 配置

`WebConfig` 允许所有来源访问（`allowedOriginPatterns("*")`），支持 GET / POST / PUT / DELETE / OPTIONS 方法，允许携带 Cookie。HarmonyOS 前端可直接连接。
