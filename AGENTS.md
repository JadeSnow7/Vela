# Vela 项目指南

## 关于用户

用户有 ADHD。交流时要降低阅读负担：先说结论，分点表达，一次只推进一件事。不要假设用户有深厚的技术背景，也不要假设用户清楚每一步的后果。重大决定（技术选型、目录结构、删除文件、引入依赖、改动数据结构）之前先和用户确认。已确认的方案范围内的执行细节不再逐项确认。讲解放在任务完成后的汇报里，执行过程中不为讲解而打断。

用户是一位正在学习技术的 AI 开发者。遇到典型问题和代码时，要像老师一样讲解：这段代码怎么工作、为什么这么写、有没有其他写法。

## 文档撰写和交流

- 默认用中文交流。文档避免过度修饰、复杂表达、生硬的类比和比喻。
- 专业词汇第一次出现时，在后面加上简短注释，例如：RLS（Row Level Security，行级安全，数据库按用户隔离每一行数据）。
- 不要在每段回复后面加免责声明，也不要反复强调"我们不做 XX""不代表 XX"，除非这是产品明确的差异化，或已经写进路线图。
- 设计方案时要考虑充分、表达清楚：说明选了什么、为什么、代价是什么。
- 禁止生造名词，禁止使用黑话。
- 画图必须用 mermaid，不用 ASCII 字符画。

## Agent 协作分工

- **规划、汇报与指挥**：由 **Antigravity / Gemini** 负责，包括需求拆解、方案设计、指挥和验收其他 Agent，并作为对接窗口向用户汇报进度与确认重大决定。
- **开发与执行**：由 **Codex / ChatGPT** 负责，按既定方案编写代码、修改配置、补充测试并跑通自动化验证。
- **Codex 模型选择**：
  - 复杂任务（架构搭建、核心算法、跨模块改动、疑难排查等）默认使用 **Astra**（如 `gpt-6.2-astra`）。
  - 简单任务（小范围文案或样式微调、单文件局部修改、常规整理等）使用 **Sol**（如 `gpt-6.2-sol`）。

## 产品概况

Vela 是一款面向全球市场的 AI 显化日记 App，用"八字周期 + 塔罗即时决策 + 长期日记记忆"给用户贴合现实处境的反馈。

V1 只验证一个核心闭环：**用户是否愿意持续记录生活，并在焦虑决策时付费获取"结合个人记忆的深度推演"。**

```mermaid
flowchart LR
    A[建档：八字底盘 + 90 天愿景] --> B[每日日记]
    B --> C[记忆库]
    C --> D[塔罗深度推演]
    D --> E[付费]
    C --> F[周报复盘]
    F --> B
```

### 上架定位

应用商店里定位为"AI 情绪 / 显化日记"，玄学是特色功能。原因：占卜类 App 在 App Store 属于饱和品类，容易被 4.3 条款（重复或垃圾应用）拒审。

### V1 范围（先上 iOS）

| 模块 | V1 必做 |
| --- | --- |
| 1. 能量底盘建档 | 出生时间和出生地输入、真太阳时校正、八字排盘、3 个性格关键词和当前流月基调、90 天愿景、可保存分享的底盘卡、2–3 个现实处境问题（作为初始记忆） |
| 2. 每日显化日记 | 文字输入 + 系统语音识别、情绪标签、AI 回馈 1 句肯定语 + 1 条微行动、晨间推送 |
| 3. 塔罗抽牌台 | 单张和三张牌阵、洗牌 / 选牌 / 3D 翻牌动效与震动反馈、免费的静态牌意、付费的"结合记忆与流月"深度推演（新用户免费体验 3 次） |
| 4. 复盘与追问 | 针对单篇日记或单次抽牌的 3–5 轮追问、可一键加入明日的行动卡、7 日周报（App 内查看） |
| 商业与基础设施 | Apple / Google 登录、云端同步、RevenueCat 订阅（月卡为主，后续可扩展年卡）与阶梯次数包、解锁页可选激励视频兑换（订阅无广告，危机页永无广告）、数据埋点、心理危机兜底、免责声明和隐私政策、App 内删除账号 |

### 延后到 V1.1 及以后

桌面小组件、长图导出、月报、Android 版、云端语音转写。

### 明确不做

多套玄学体系、玄学知识库、社区、无边界闲聊、重度任务管理、真人咨询撮合。开发中遇到相关需求先和用户确认。

### 首月验证指标

- **记忆留存率**：完成建档的新用户中，7 日内至少记录 3 天日记的比例 ≥ 25%
- **决策付费转化率**：体验过抽牌的用户中，触发付费墙后完成订阅试用或单次购买的比例 ≥ 5%–8%
- **单用户成本**：付费用户月均大模型成本 ≤ 客单价的 15%

这 3 个指标都依赖埋点。新增功能时同步补上对应的埋点事件。

## 界面设计

设计准则见 `DESIGN.md`，视觉稿是 `Vela-Visual-Design.svg`，两者冲突时以 `DESIGN.md` 为准。做任何界面之前先读 `DESIGN.md`，界面上的文字遵守其中第 2 节"界面文字"。

## 技术架构

| 层 | 选型 | 说明 |
| --- | --- | --- |
| 客户端 | Flutter 3.50 + Material 组件 + Riverpod（状态管理）+ go_router（路由） | 底部标签栏用 iOS 样式的 CupertinoTabBar；动效用 CustomPainter（自定义绘制）和 Flutter 动画 API 实现 |
| 八字 | Dart 版 `lunar` + `timezone` 库，在客户端本地计算 | 出生地当地时间先按 IANA 时区转 UTC：北京时间（UTC+8）查节气得年/月柱，当地真太阳时（UTC + 经度×4分 + 均时差）得日/时柱；晚子时默认流派 2（日柱算当天，时干按次日五鼠遁） |
| 后端 | Supabase：Auth（登录）、Postgres、pgvector（向量检索扩展）、Edge Functions（服务器端函数） | 一个人可维护的全托管后端 |
| AI | OpenAI 为主，Google Gemini 为备选 | 日记小模型主用 OpenAI `gpt-6-luna`、备选 Google `gemini-3.5-flash-lite`；向量嵌入用 Google `gemini-embedding-001`（1536 维）；塔罗深度推演、周报和追问主用 OpenAI `gpt-6-luna`、备选 Google `gemini-3.6-flash` |
| 付费 | RevenueCat | 统一管理订阅和消耗型商品 |
| 埋点 | PostHog | 用漏斗验证 3 个首月指标 |

```mermaid
flowchart LR
    App[Flutter App] -->|登录 / 读写数据| SB[(Supabase Postgres + pgvector)]
    App -->|AI 请求| EF[Edge Functions]
    EF -->|检索记忆| SB
    EF -->|模型路由| LLM[OpenAI / Gemini]
    App --> RC[RevenueCat]
    RC -->|订阅状态 Webhook| EF
    App --> PH[PostHog]
```

### AI 与成本规则

- 所有大模型调用都经过 Edge Functions，API Key 不进入客户端。
- 能用确定性代码完成的不调模型：八字排盘、每日流日干支、免费牌意全部是本地计算或静态文案。
- 小模型负责：日记的事件 / 情绪 / 人物提取、每日肯定语和微行动。
- 大模型只用于付费功能：深度推演和追问。
- 上下文只带精选记忆：向量检索的前几条相关日记 + 最近几期周摘要，不塞日记全文。
- 追问每次最多 5 轮；每个账号每天有调用上限。
- 每次模型调用都记录 token 用量和成本，按用户汇总，用于核对 15% 成本红线。
- 会显示在界面上的模型输出（每日肯定语、微行动等），提示词里写明 `DESIGN.md` 第 2.4 节的长度上限。

### 数据与隐私

- 日记需要被服务器端 AI 检索，因此**不做端到端加密**。采用传输加密（TLS）+ 存储加密 + RLS 按用户隔离。对外不宣传"端到端加密"。
- 出生信息和日记属于敏感个人数据，要满足 GDPR（欧盟数据保护条例）和 Apple 隐私要求：可导出、可删除、隐私标签如实填写。
- Apple 要求：提供 Google 登录就必须同时提供 Apple 登录；支持注册的 App 必须能在 App 内删除账号。

### 安全兜底

日记和追问中出现自伤、自杀等内容时，用关键词 + 模型双重识别，命中后暂停玄学解读，展示所在地区的求助资源。

## 代码规范

- 同样的功能，优先选择最简洁、最清晰的实现。不要堆防御性代码；异常情况优先通过测试发现并修复根因，而不是在业务代码里层层兜底，否则代码会变得冗长、难以维护。系统外部边界除外：用户输入、Webhook（外部服务主动回调的接口，例如 RevenueCat 订阅回调）、大模型输出的解析必须显式校验。
- 不允许使用 mock、假数据或只为通过测试而写的实现。外部依赖用真实环境测试：
  - 数据库：本地 Supabase（`supabase start` 在 Docker 里运行真实的 Postgres）
  - 付费：RevenueCat 和 App Store 的沙盒环境（官方提供的测试环境）
  - 大模型：集成测试调用真实 API，控制调用次数
  - 八字：用已核对过的真实命盘作为测试用例
- 真实环境不可用（Docker 没开、`supabase start` 失败、缺少测试用的 API Key），或同一个真实集成测试连续失败 2 次时：停下来，贴出完整报错向用户汇报。不要改用 mock 或假数据，也不要跳过测试。
- 密钥、`.env` 文件和真实用户数据不提交到仓库（根目录 `.gitignore` 已忽略 `.env*`、`*.p8`、`*.p12`）。已提交的 `supabase/migrations/` 文件不再修改，数据库结构变更一律新增迁移文件。
- 按功能划分目录（feature-first），每个功能的界面、状态、数据访问放在一起。

### Flutter 3.50 的注意事项

- Material 和 Cupertino 组件已从 Flutter 框架拆成独立的包。导入 `package:material_ui/material_ui.dart` 和 `package:cupertino_ui/cupertino_ui.dart`，不要用已弃用的 `package:flutter/material.dart`、`package:flutter/cupertino.dart`。
- 同理，`flutter gen-l10n` 生成的 `AppLocalizations.localizationsDelegates` 仍引用旧的本地化代理，会导致中文界面报错。`app.dart` 里手动列出代理，不要改回去。生成的文件 `lib/l10n/app_localizations*.dart` 不做静态分析。
- 新依赖遵守"发布满 7 天"的规则。`go_router` 固定在 18.1.5、`cupertino_ui` 固定在 1.1.7，原因是更新的版本发布不足 7 天，之后可以升级。

### 目录结构

```text
app/                       Flutter 客户端
  lib/main.dart            入口
  lib/app.dart             MaterialApp：主题、本地化、路由
  lib/core/theme/          配色和字号（来自 DESIGN.md）
  lib/core/router/         路由和底部标签栏
  lib/core/widgets/        通用组件
  lib/l10n/                界面文字（app_en.arb 为模板，app_zh.arb 为中文）
  lib/features/            按功能划分：past / today / tomorrow 三个标签页、onboarding（建档）、bazi（八字排盘）；之后的 journal / tarot / companion / report / paywall 也放这里
  test/                    测试
supabase/
  config.jsonc             本地 Supabase 配置
  migrations/              数据库结构变更
  functions/               Edge Functions（TypeScript）
```

新增界面文字时，同时写进 `app_en.arb` 和 `app_zh.arb`。

### 常用命令

```bash
# 客户端（在 app/ 下执行）
dart format lib test
flutter analyze
flutter test
flutter test test/<文件>_test.dart --name "<用例名>"   # 只跑一个文件或一个用例
flutter gen-l10n            # 改了 .arb 文件后重新生成
flutter run -d <模拟器 ID>   # xcrun simctl list devices available 查看 ID

# 模拟器
xcrun simctl ui <ID> appearance dark            # 切换深色外观
xcrun simctl io <ID> screenshot <路径>.png       # 截图

# 后端（在仓库根目录执行，需要先打开 Docker）
supabase start
supabase db reset
supabase functions serve
```

## 保证质量的优先顺序

越靠前越优先依赖：

1. 代码库本身：良好的 API 设计、清晰的架构、持续重构
2. 静态分析：`flutter analyze`、类型检查
3. 自动化验证：单元测试、集成测试
4. 文字规则：本文件中的约定
5. 人工验证：用户在真机上体验

## 资产管理

- 未经用户同意不要删除文件，自己创建的临时文件除外。
- 任务结束时，关闭不再需要的浏览器、后台进程和端口监听。
- 工作树（git worktree）合并完成后，删除对应的废弃工作树和临时分支。

## 待确认事项

- App 界面语言：首发支持哪些语言
- 订阅定价：周卡、年卡、次数包的价格
