# F1 赛事管理系统

> HarmonyOS ArkTS 前端 + Spring Boot 3.1 后端 + MySQL + F1 多智能体 AI 助手

**移动应用开发大作业**

---

## 项目总览

本项目是一个完整的 F1 赛事管理系统，包含前端 HarmonyOS 移动应用、后端 Spring Boot REST API 服务和 Python F1 多智能体 AI 系统。系统支持三种角色（Admin / Steward / Guest），涵盖赛事管理、车队管理、车手签约、积分榜、论坛讨论和 AI 智能问答（支持数据检索、图表生成、RAG、联网搜索）等功能。

| 子项目 | 路径 | 技术栈 | 说明 |
|--------|------|--------|------|
| 前端 App | `F1-frontend/` | HarmonyOS / ArkTS / ArkUI / API 22 | F1 赛事管理移动端应用 |
| 后端 API | `f1-backend/` | Spring Boot 3.1.9 / MyBatis-Plus 3.5.6 / JWT | 41 个 REST 端点 |
| AI 服务 | `f1-agent-service/` | Python / FastAPI / smolagents / FastF1 / FAISS | F1 多智能体系统 |

---

## 功能模块

| 模块 | 功能 |
|------|------|
| 🔐 **登录 / 注册** | F1 暗色登录页、注册、JWT Token 持久化、角色路由 (Admin / Steward / Guest) |
| 🏠 **首页仪表板** | 车手积分榜 Top10、金银铜排名色、车队代表色、年份切换 (2024 / 2025 / 2026) |
| 🏎️ **赛事中心** | 大奖赛列表、赛季筛选、日期色块、赛事详情、成绩排名 P1/P2/P3 |
| 👥 **车队管理** | Admin 全功能 CRUD、Steward 签约解约车手、Guest 浏览、国旗 + Logo |
| 💬 **赛事论坛** | 帖子发布/删除、评论、彩色头像、权限控制 |
| 🤖 **AI 问答** | DeepSeek 大模型驱动、后端中转、Forum 页面悬浮按钮 + 对话弹窗 |
| 📊 **积分榜** | 车手 + 车队积分榜、国籍/车号筛选、年份切换、数据可视化图表 |
| ⚙️ **系统管理** | 用户审核、车队增删改、赛道录入、赛事安排、成绩管理、判罚、积分更新 |
| 👤 **个人中心** | 彩色头像、可编辑 My Profile (Name / Email / Phone / Address)、退出登录 |

---

## 技术栈

| 层 | 技术 |
|----|------|
| 前端 | HarmonyOS ArkTS / ArkUI / API 22 |
| 后端 | Spring Boot 3.1.9 / MyBatis-Plus 3.5.6 / JWT (jjwt 0.12.3) |
| 数据库 | MySQL (10 表 + 1 视图 + 4 触发器 + 2 存储过程) |
| AI | F1 多智能体系统（smolagents + FastF1 + FAISS + OpenRouter GPT-4o-mini） |
| API 文档 | SpringDoc OpenAPI 3 (Swagger UI: `/swagger-ui.html`) |

---

## 项目架构

### 前端 (`F1-frontend/`)

```
F1App/entry/src/main/ets/
├── entryability/EntryAbility.ets       # 入口
├── pages/LoginPage.ets                 # 登录 / 注册
├── view/
│   ├── MainPage.ets                    # 5 Tab 主页 (HOME / RACES / GARAGE / FORUM / ME)
│   ├── DashboardView.ets               # 积分榜仪表板 + 年份切换
│   ├── RaceListView.ets                # 赛事列表 + 赛季筛选
│   ├── TeamHubView.ets                 # 车队 / 管理枢纽 + Steward 签约
│   ├── ForumView.ets                   # 论坛 + AI 悬浮按钮
│   ├── ProfileView.ets                 # 个人中心 + 可编辑 Profile
│   ├── ChartView.ets                   # 积分数据可视化图表（柱状）
│   ├── AdminPanelView.ets              # Admin CRUD 管理面板
│   └── Pagemap.ets                     # 8 路由 Builder + 详情页
├── api/
│   ├── ApiClient.ets                   # HTTP 核心 (JWT 注入)
│   ├── AuthApi.ets / PublicApi.ets     # 认证 / 公开数据
│   ├── AdminApi.ets / StewardApi.ets   # 管理 / 车队
│   └── ForumApi.ets                    # 论坛 + AI
├── model/
│   ├── UserModel.ets                   # 用户 / 登录 / 注册
│   ├── RaceModel.ets                   # 赛事 + 成绩
│   ├── DriverModel.ets                 # 车手
│   ├── TeamModel.ets                   # 车队 + 积分
│   ├── StandingsModel.ets              # 车手积分榜
│   ├── ForumModel.ets                  # 论坛帖 / 评论
│   ├── ApiResponse.ets                 # 后端统一响应包装
│   └── ResponseData.ets                # 页面级聚合响应类型
└── viewmodel/
    ├── AuthViewModel.ets               # 登录 / 注册状态管理
    └── DashboardViewModel.ets          # 首页数据编排
```

### 后端 (`f1-backend/`)

```
f1-backend/
├── pom.xml                                  # Maven 依赖
├── database/
│   ├── schema.sql                           # 建库 + 8 表 + 1 视图
│   ├── procedure.sql                        # 2 个存储过程
│   ├── trigger.sql                          # 4 个触发器
│   ├── seed_data.sql                        # 测试种子数据
│   ├── forum_schema.sql                     # 论坛 2 表
│   └── user.sql                             # ALTER TABLE 添加 profile 字段
└── src/main/
    ├── java/com/f1/
    │   ├── F1Application.java               # 启动类
    │   ├── config/WebConfig.java            # CORS + JWT 拦截器注册
    │   ├── interceptor/JwtInterceptor.java  # JWT 校验拦截器
    │   ├── exception/GlobalExceptionHandler.java  # 全局异常处理
    │   ├── utils/
    │   │   ├── Result.java                  # 统一响应格式 {code, msg, data}
    │   │   ├── JwtUtil.java                 # JWT 创建/解析/验证
    │   │   ├── Md5Util.java                 # MD5 哈希工具
    │   │   └── DeepSeekApiUtil.java         # F1 Agent 客户端 (调用 Python AI 服务)
    │   ├── entity/                          # 实体类 + DTO/VO
    │   ├── controller/                      # 5 个控制器 (41 端点)
    │   ├── service/                         # 5 个业务服务
    │   └── mapper/                          # 10 个 MyBatis-Plus Mapper
    └── resources/
        └── application.yml                  # 数据源 + JWT + F1 Agent 配置
```

### AI 服务 (`f1-agent-service/`)

```
f1-agent-service/
├── server.py                                # FastAPI 入口（启动时初始化 Agent）
├── tools.py                                 # 图表生成 / 分析 / RAG 检索工具
├── data_agent_tools.py                      # FastF1 数据检索工具
├── requirements.txt                         # Python 依赖 (FastAPI, smolagents, etc.)
├── .env                                     # API Key 配置 (OpenRouter + Serper)
├── run.bat                                  # Windows 一键启动脚本
├── pdfs/                                    # 2025 赛季罚单 / 技术升级 PDF
│   ├── Spanish/ Monaco/ Miami/ .../         # 各站罚单
│   └── sporting_regulations/                # 体育规则
└── examples/                                # 示例图表（可选）
```

**AI 服务架构：**

```
                    POST /api/chat
Spring Boot ──────────────────────▶ FastAPI (port 8000)
                                       │
                                       ▼
                              ┌─────────────────┐
                              │   F1 Main Agent  │ (smolagents CodeAgent)
                              │   - 图表生成      │
                              │   - 图表分析      │
                              │   - 路由调度      │
                              └───────┬─────────┘
                                      │ manages
                 ┌────────────────────┼────────────────────┐
                 ▼                    ▼                    ▼
        ┌────────────┐     ┌──────────────┐     ┌──────────────┐
        │ Data Agent  │     │Retriever Agent│     │Web Search Ag.│
        │ FastF1 API  │     │ FAISS RAG     │     │ Serper+Visit │
        │ 遥测/圈速   │     │ 罚单/规则PDF  │     │ 联网搜索     │
        └────────────┘     └──────────────┘     └──────────────┘
```

---

## 数据库设计

### F1 业务表（8 表）

| 表 | 关键字段 | 说明 |
|----|---------|------|
| `team` | team_id, team_name, team_address, team_leader | 车队信息 |
| `track` | track_id, track_name, track_city, track_length | 赛道信息 |
| `user` | user_id, user_name, password, user_role, team_id, email, phone, address | 用户（MD5 加密） |
| `driver` | driver_id, driver_name, driver_num, driver_nation, driver_age, team_id | 车手（父表，车号 UNIQUE） |
| `fulltime_driver` | driver_id (PK+FK), driver_salary | 全职车手（子表） |
| `reserve_driver` | driver_id (PK+FK), test_hours | 储备车手（子表） |
| `grandprix` | gp_id, gp_name, gp_date, gp_season, gp_laps, track_id, audit_user_id | 大奖赛 |
| `result` | result_id, result_rank, result_points, fastest_lap, finish_time, penalty_info, driver_id, gp_id | 比赛成绩 |

### 论坛表（2 表）

| 表 | 关键字段 | 说明 |
|----|---------|------|
| `post` | post_id, post_title, post_content, user_id, post_date | 论坛帖子 |
| `comment` | comment_id, comment_content, user_id, post_id, comment_date | 帖子评论 |

### 数据库对象

- **视图** `driver_standings_view` — 多表关联车手/车队/成绩/赛事，含总积分、参赛次数、冠军数
- **触发器** (4 个) — 车手年龄 ≥18 校验、成绩积分 0~25 与名次 ≥1 校验
- **存储过程** (2 个) — `update_race_result`（事务更新成绩）、`recalculate_season_points`（重算赛季积分）

---

## API 端点（41 个）

### 统一响应格式

```json
{ "code": 200, "msg": "操作成功", "data": ... }      // 成功
{ "code": 500, "msg": "错误描述", "data": null }      // 业务失败
{ "code": 401, "msg": "Token无效或已过期", "data": null }  // 未认证
{ "code": 403, "msg": "权限不足", "data": null }      // 无权限
```

### Auth 模块 — `/api/auth`（4 端点）

| 端点 | 方法 | 认证 | 说明 |
|------|------|------|------|
| `/api/auth/login` | POST | ❌ | 登录，返回 JWT token + 用户信息 |
| `/api/auth/register` | POST | ❌ | 注册 Guest 账号 |
| `/api/auth/me` | GET | ✅ | 获取当前用户完整信息 |
| `/api/auth/profile` | PUT | ✅ | 保存个人信息 (email/phone/address) |

### Admin 模块 — `/api/admin`（17 端点，仅 Admin）

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/admin/users` | GET / DELETE | 用户列表 / 删除用户 |
| `/api/admin/teams` | GET / POST | 车队列表 / 创建车队（含 Steward 账号） |
| `/api/admin/teams/{id}` | PUT / DELETE | 修改车队 / 事务删除车队（级联） |
| `/api/admin/tracks` | GET / POST | 赛道列表 / 添加赛道 |
| `/api/admin/tracks/{id}` | DELETE | 删除赛道 |
| `/api/admin/races` | GET / POST | 大奖赛列表（支持赛季筛选）/ 创建 |
| `/api/admin/races/{id}` | PUT | 修改大奖赛 |
| `/api/admin/races/{gpId}/results` | GET / POST | 查看成绩 / 录入成绩 |
| `/api/admin/results/{id}` | PUT / DELETE | 修改 / 删除成绩 |
| `/api/admin/procedure/update-result` | POST | 调用存储过程更新成绩 |

### Steward 模块 — `/api/steward`（3 端点，Steward / Admin）

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/steward/dashboard` | GET | 车队面板（Admin 看全部，Steward 看本队） |
| `/api/steward/drivers` | POST | 签约车手（事务写入 driver + 子表） |
| `/api/steward/drivers/{id}` | DELETE | 解约车手（仅限本队，Admin 不限） |

### Public 模块 — `/api/public`（9 端点，所有角色）

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/public/teams` | GET | 车队列表 + 车手分组 + 积分榜 |
| `/api/public/teams/{id}` | GET | 车队详情 + 车手列表 |
| `/api/public/drivers` | GET | 车手列表（支持国籍/冠军筛选） |
| `/api/public/drivers/{id}` | GET | 车手详情 + 历史成绩 |
| `/api/public/races` | GET | 大奖赛列表（支持赛季/城市筛选） |
| `/api/public/races/{id}` | GET | 大奖赛详情 + 成绩排名 |
| `/api/public/standings` | GET | 车手 + 车队积分榜 |
| `/api/public/standings/drivers` | GET | 车手积分榜视图查询 |
| `/api/public/standings/teams` | GET | 车队积分榜聚合查询 |

### Forum 模块 — `/api/forum`（8 端点）

| 端点 | 方法 | 说明 |
|------|------|------|
| `/api/forum/posts` | GET / POST | 帖子列表 / 发布帖子 |
| `/api/forum/posts/{id}` | GET / DELETE | 帖子详情 / 删除（仅自己或 Admin） |
| `/api/forum/posts/{id}/comments` | GET / POST | 评论列表 / 发表评论 |
| `/api/forum/comments/{id}` | DELETE | 删除评论（仅自己或 Admin） |
| `/api/forum/ai/chat` | POST | F1 多智能体 AI 问答（数据检索 + 图表生成 + RAG + 联网搜索） |

---

## 权限矩阵

| 功能 | Admin | Steward | Guest |
|------|-------|---------|-------|
| 浏览全部数据 | ✅ | ✅ | ✅ |
| 车队签约/解约 | ✅ (全部) | ✅ (本队) | ❌ |
| 管理面板 CRUD | ✅ | ❌ | ❌ |
| 删除用户 | ✅ | ❌ | ❌ |
| 论坛发帖 | ✅ | ✅ | ✅ |
| 删自己帖/评论 | ✅ | ✅ | ✅ |
| 删他人帖/评论 | ✅ | ❌ | ❌ |
| AI 问答 | ✅ | ✅ | ✅ |
| 编辑个人 Profile | ✅ | ✅ | ✅ |

---

## JWT 认证流程

1. **注册**: `POST /api/auth/register` → 创建 Guest 用户
2. **登录**: `POST /api/auth/login` → 返回 JWT token（HMAC-SHA256，24h 过期）
3. **请求**: 后续请求 Header 携带 `token: <jwt_string>`
4. **拦截器** `JwtInterceptor` 校验 token，将 `userId` / `userName` / `userRole` / `teamId` 注入请求上下文
5. **白名单**: `/api/auth/login`、`/api/auth/register`、Swagger 资源、OPTIONS 预检

---

## 设计系统 — Paddock

```
Background  #222232  — 页面背景 / 卡片 / 边框（统一暗色）
Brand       #F4A58A  — 按钮 / Tab 激活 / 品牌强调
Gold        #FFD600  — P1 排名 / Steward 角色
White       #FFFFFF  — 主文字 / 图标
Gray        #65656B  — 副文字 / 描述
```

### 车队代表色

| 车队 | 颜色 | 色值 | Logo |
|------|------|------|------|
| Red Bull Racing | 海军蓝 | `#1E41FF` | `team1.png` |
| Mercedes | 马石油绿 | `#00D2BE` | `team2.png` |
| Ferrari | 法拉利红 | `#DC0000` | `team3.png` |
| McLaren | 木瓜橙 | `#FF8700` | `team4.png` |
| Aston Martin | 英伦绿 | `#006F62` | `team5.png` |

---

## 快速启动

### 0. 环境准备

| 组件 | 版本要求 | 说明 |
|------|----------|------|
| JDK | 17+ | Eclipse 自带 JDK 21 可用 |
| MySQL | 5.7+ | 本地服务已含 MySQL 8.0 |
| Python | 3.10+ | AI 服务运行环境 |
| DevEco Studio | API 22 | 前端开发工具 |
| OpenRouter API Key | — | AI 服务调用 LLM 必需 |
| Serper API Key | — | AI 联网搜索（可选） |

### 1. 数据库初始化

```bash
cd f1-backend/
mysql -u root -p < database/schema.sql        # 建库 + 8 表 + 1 视图
mysql -u root -p < database/procedure.sql     # 2 个存储过程
mysql -u root -p < database/trigger.sql       # 4 个触发器
mysql -u root -p < database/seed_data.sql     # 种子数据
mysql -u root -p < database/forum_schema.sql  # 论坛 2 表
mysql -u root -p < database/user.sql          # 添加 profile 字段
```

### 2. AI 服务启动（F1 多智能体）

```bash
cd f1-agent-service/

# 编辑 .env，填入 API Key：
#   OPENROUTER_API_KEY=sk-or-...
#   SERPER_API_KEY=...（可选）

# 首次运行会自动安装依赖
run.bat

# 验证：http://localhost:8000/docs
```

> **注意：** 首次启动会下载 embedding 模型 (~200MB) 并构建 FAISS 索引，可能需要 3-5 分钟。

### 3. 后端启动

```bash
cd f1-backend/

# 设置 JAVA_HOME（如使用 Eclipse 自带 JDK）
set JAVA_HOME=D:\eclipse\plugins\org.eclipse.justj.openjdk.hotspot.jre.full.win32.x86_64_21.0.10.v20260205-0638\jre

# 启动后端服务
./mvnw spring-boot:run

# 访问 Swagger UI: http://localhost:8080/swagger-ui.html
```

### 4. 前端启动

1. 用 DevEco Studio 打开 `F1-frontend/` 项目
2. 修改 `entry/src/main/ets/api/ApiClient.ets` 中的 `BASE_URL` 为后端实际 IP
3. 连接 HarmonyOS 设备或启动模拟器
4. 点击 Run 按钮

### 5. 测试登录

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"123456"}'
```

### 6. 测试 AI 问答

```bash
# 直接测试 Python AI 服务
curl -X POST http://localhost:8000/api/chat \
  -H "Content-Type: application/json" \
  -d '{"question":"Show me the 2025 Spanish GP race results"}'

# 通过后端中转
curl -X POST http://localhost:8080/api/forum/ai/chat \
  -H "Content-Type: application/json" \
  -H "token: <your_jwt_token>" \
  -d '{"question":"谁赢得了2025年西班牙大奖赛？"}'
```

---

## 测试账号

| 用户名 | 密码 | 角色 | 所属车队 | 权限说明 |
|--------|------|------|----------|----------|
| `admin` | `123456` | Admin | — | 全部权限，可管理所有数据 |
| `steward1` | `123456` | Steward | Red Bull Racing | 仅管理本队车手 |
| `steward2` | `123456` | Steward | Mercedes | 仅管理本队车手 |
| `steward3` | `123456` | Steward | Ferrari | 仅管理本队车手 |
| `steward4` | `123456` | Steward | McLaren | 仅管理本队车手 |
| `steward5` | `123456` | Steward | Aston Martin | 仅管理本队车手 |
| `guest1` | `123456` | Guest | — | 只读浏览 |

---

## 国旗映射

| 国籍 | 国旗 | 国籍 | 国旗 |
|------|------|------|------|
| Dutch | 🇳🇱 | British | 🇬🇧 |
| Mexican | 🇲🇽 | Monégasque | 🇲🇨 |
| Spanish | 🇪🇸 | Australian | 🇦🇺 |
| German | 🇩🇪 | New Zealander | 🇳🇿 |

---

## 图标资源

| 文件 | 用途 | 建议规格 |
|------|------|----------|
| `team1~5.png` | 车队 Logo | 96×96px PNG 透明背景 |
| `icon_name.png` | Profile 姓名图标 | 48×48px PNG |
| `icon_email.png` | Profile 邮箱图标 | 48×48px PNG |
| `icon_phone.png` | Profile 电话图标 | 48×48px PNG |
| `icon_address.png` | Profile 地址图标 | 48×48px PNG |

---

## 注意事项

1. **前端 IP 配置**: `ApiClient.ets` 中的 `BASE_URL` 需改为实际后端 IP 地址
2. **数据库密码**: `application.yml` 中使用 `${MYSQL_PASSWORD}` 占位符，默认值仅用于本地开发，生产环境应设置环境变量覆盖
3. **API Key**: `f1-agent-service/.env` 中的 `OPENROUTER_API_KEY` 需替换为自己的 OpenRouter 密钥，`SERPER_API_KEY` 用于联网搜索（可选）
4. **端口**: 后端默认 8080，AI 服务默认 8000
5. **密码加密**: 用户密码使用 MD5 哈希存储（兼容 Flask 原版数据库），生产环境建议升级为 BCrypt
6. **数据库脚本执行顺序**: 必须按 schema → procedure → trigger → seed_data → forum_schema → user 的顺序执行
7. **AI 服务首次启动**: 需下载 embedding 模型（~200MB）和 FastF1 数据缓存，建议先手动运行一次 `f1-agent-service/run.bat` 完成初始化
