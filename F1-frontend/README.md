# CLAUDE.md — F1_frontend (HarmonyOS ArkTS 前端)

> F1 赛事管理系统 
---

## 项目总览

| 属性 | 值 |
|------|-----|
| 技术栈 | HarmonyOS / ArkTS / ArkUI |
| SDK 目标 | HarmonyOS 6.0.2(22)（API 22） |
| 包名 | `com.f1.racecontrol` |
| 构建工具 | Hvigor |
| 入口 Ability | `EntryAbility` → 加载 `pages/LoginPage` |
| 后端依赖 | Spring Boot 3.1 REST API (f1-backend, port 8080) |
| AI 模型 | DeepSeek Chat（后端中转） |

---

## 设计系统：Paddock

| Token | 值 | 用途 |
|-------|-----|------|
| Background | `#222232` | 页面背景 / 卡片 / 边框（统一暗色） |
| Brand Accent | `#F4A58A` | 品牌强调 / 按钮 / Tab 激活 / 图标着色 |
| Gold | `#FFD600` | P1 排名 / Steward 角色 |
| Text Primary | `#FFFFFF` | 主文字 / 图标 |
| Text Secondary | `#65656B` | 副文字 / 描述 |

---

## 功能模块总览

| 模块 | 页面 | 功能 |
|------|------|------|
| **登录** | LoginPage.ets | 登录 / 注册 / 内联错误 / 角色路由 / 深色模式 |
| **首页** | DashboardView.ets | 积分榜 Top10 + 金银铜排名 + 车队色条 + 年份切换 (2024/2025/2026) |
| **赛事** | RaceListView.ets | 大奖赛列表 + 赛季筛选 + 日期色块(日+月) |
| **车库** | TeamHubView.ets | Admin 入口 / Steward 签约解约 / 车队列表(Logo+国旗+色条) |
| **论坛** | ForumView.ets | 帖子列表 + 发布/删除 + 评论 + 彩色头像 + **AI 问答助手** |
| **个人** | ProfileView.ets | 彩色头像 + My Profile 编辑卡片 + 系统信息 + 退出 |
| **详情** | Pagemap.ets (8 路由) | 赛事/车队/车手详情 + 积分榜 + 图表 + 管理面板 + 论坛详情 |
| **管理** | AdminPanelView.ets | 用户审核 / 车队增删改 / 赛道录入 / 赛事管理 / 成绩+判罚+积分 |

---

## 完整功能清单

### 1. 登录/注册
- F1 Logo+ 碳黑背景
- 内联错误提示（非 Toast）
- 注册模式切换（"No account? Register now" 超链接）
- JWT Token 持久化到 preferences
- 角色路由：Admin → Garage Tab, Guest → Home Tab

### 2. 首页仪表板
- 车手积分榜 Top 10（金银铜排名色 + 车队代表色条）
- 年份切换标签 [2024] [2025] [2026]
- 骨架屏加载态
- "VIEW FULL STANDINGS →" 跳转含年份参数

### 3. 赛事列表 + 详情
- 大奖赛列表（日期色块：日 + 月缩写）
- 元信息：城市 · 圈数 · 赛季
- Header 内联赛季筛选
- 赛事详情：信息卡 + 成绩排名 P1/P2/P3 + 最快圈 ⏱

### 4. 车队/管理枢纽（角色自适应）
- **Admin**：MANAGEMENT CONSOLE → 管理面板
- **Steward**：本车队车手管理 + 签约/解约 + 国旗显示
- **Guest**：车队列表（车队 Logo + 代表色条）
- 车队 Logo：本地图片 `team1~5.png`

#### 4.1 Admin 管理面板
- 4 子 Tab：USERS / TEAMS / TRACKS / RACES（居中 + 下划线激活）
- 用户审核：列表 + 非 Admin 可删除
- 车队管理：新增/编辑表单（含 Steward 账号）+ 删除
- 赛道录入：新增 + 删除
- 赛事管理：新增/编辑 + RES 成绩面板
- 成绩管理：增删改 + 判罚标记 ⚑ + RECALC PTS

#### 4.2 Steward 签约/解约
- 本车队车手列表（含国旗 emoji）
- + SIGN DRIVER 表单（姓名/车号/国籍/年龄 + 全职/储备切换）
- RELEASE 解约

### 5. 赛事论坛
- 帖子列表（复用微信朋友圈布局）
- 首字母彩色头像（8 色轮换，用户名固定色）
- 发布帖子（标题+内容表单）
- 评论详情页 + 发表评论
- 权限：自己/Admin 可删

#### 5.1 AI 问答助手
- 右下角红色 [AI] 悬浮按钮
- 对话弹窗（75% 屏占比）
- DeepSeek 大模型驱动 / SpringBoot 后端中转
- 聊天记录（我：白底 / AI：绿底）
- 关闭弹窗清空对话

### 6. 个人中心
- 80px 首字母彩色头像
- **MY PROFILE** 可编辑卡片：
  - NAME / EMAIL / PHONE / ADDRESS（各带图标 `icon_name/email/phone/address.png`）
  - ✎ EDIT 按钮 → 切换为输入框 + SAVE/CANCEL
  - SAVE → `PUT /api/auth/profile` 持久化到数据库
  - 重新登录自动加载已保存数据
- 系统信息卡片（ROLE / TEAM ID / API）
- 轮廓样式退出按钮

### 7. 详情页（8 路由）
- RaceDetail：赛事信息 + 成绩 P1/P2/P3 + 最快圈
- TeamDetail：车队信息 + Logo + 车手列表（国旗+色条）
- DriverDetail：车手信息 + 参赛成绩历史
- StandingsPage：车手+车队积分榜 + 国籍/车号筛选 + 年份
- ChartView：积分数据可视化图表（柱状/折线）
- ForumDetail：帖子内容 + 评论区（彩色头像+删除权限）
- AdminPanel：完整 CRUD 管理面板
- MainPage：5 Tab 主页容器

### 8. 车队代表色 + Logo

| 车队 | 颜色 | 色值 | Logo 文件 |
|------|------|------|-----------|
| Red Bull Racing | 海军蓝 | `#1E41FF` | `team1.png` |
| Mercedes | 马石油绿 | `#00D2BE` | `team2.png` |
| Ferrari | 法拉利红 | `#DC0000` | `team3.png` |
| McLaren | 木瓜橙 | `#FF8700` | `team4.png` |
| Aston Martin | 英伦绿 | `#006F62` | `team5.png` |

### 9. 国旗映射（Unicode Emoji）

| 国籍 | 国旗 | 国籍 | 国旗 |
|------|------|------|------|
| Dutch | 🇳🇱 | British | 🇬🇧 |
| Mexican | 🇲🇽 | Monégasque | 🇲🇨 |
| Spanish | 🇪🇸 | Australian | 🇦🇺 |
| German | 🇩🇪 | New Zealander | 🇳🇿 |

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

## 项目架构

```
F1App/entry/src/main/ets/
├── entryability/EntryAbility.ets       # 深色模式入口
├── pages/LoginPage.ets                 # 登录/注册
├── view/
│   ├── MainPage.ets                    # 5 Tab 主页 (HOME/RACES/GARAGE/FORUM/ME)
│   ├── DashboardView.ets               # 积分榜仪表板 + 年份切换
│   ├── RaceListView.ets                # 赛事列表 + 筛选
│   ├── TeamHubView.ets                 # 车队/管理枢纽 + Steward 签约
│   ├── ForumView.ets                   # 论坛 + AI 悬浮按钮
│   ├── ProfileView.ets                 # 个人中心 + 可编辑 Profile
│   ├── ChartView.ets                    # 积分数据可视化图表（柱状）
│   ├── AdminPanelView.ets              # Admin CRUD 管理面板
│   └── Pagemap.ets                     # 8 路由 Builder + 详情页
├── api/
│   ├── ApiClient.ets                   # HTTP 核心 (JWT 注入)
│   ├── AuthApi.ets / PublicApi.ets     # 认证 / 公开数据
│   ├── AdminApi.ets / StewardApi.ets   # 管理 / 车队
│   └── ForumApi.ets                    # 论坛 + AI
├── model/
│   ├── UserModel.ets                   # 用户/登录/注册
│   ├── RaceModel.ets                   # 赛事 + 成绩
│   ├── DriverModel.ets                 # 车手
│   ├── TeamModel.ets                   # 车队 + 积分
│   ├── StandingsModel.ets              # 车手积分榜
│   ├── ForumModel.ets                  # 论坛帖/评论
│   ├── ApiResponse.ets                 # 后端统一响应包装
│   └── ResponseData.ets                # 页面级聚合响应类型
└── viewmodel/
    ├── AuthViewModel.ets               # 登录/注册状态管理
    └── DashboardViewModel.ets          # 首页数据编排
```

## 图标

| 文件 | 用途 | 建议规格 |
|------|------|----------|
| `team1~5.png` | 车队 Logo | 96×96px PNG 透明背景 |
| `icon_name.png` | Profile 姓名图标 | 48×48px PNG |
| `icon_email.png` | Profile 邮箱图标 | 48×48px PNG |
| `icon_phone.png` | Profile 电话图标 | 48×48px PNG |
| `icon_address.png` | Profile 地址图标 | 48×48px PNG |
