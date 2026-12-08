# Vela

Vela 是一款 AI 显化日记 App，用八字周期、塔罗抽牌和长期日记记忆给用户贴合现实处境的反馈。V1 先上 iOS。

## 环境依赖

开发时使用的版本：Flutter 3.50.1（Dart 3.14.0；`app/pubspec.yaml` 约束 `sdk: ^3.14.0`）、Xcode 27.2（含 iOS 模拟器）、Docker 28.5.2、Supabase CLI 3.5.0。

## 本地运行

客户端（在 `app/` 下执行）：

```bash
flutter pub get
flutter run -d <模拟器 ID>   # xcrun simctl list devices available 查看 ID
```

后端（在仓库根目录执行，需先打开 Docker）：

```bash
supabase start
supabase db reset
supabase functions serve
```

## 检查与测试

在 `app/` 下执行：`dart format lib test`、`flutter analyze`、`flutter test`。

## 文档

- [AGENTS.md](AGENTS.md)：项目规则、技术架构、开发约定（AI Agent 和开发者都遵守）
- [DESIGN.md](DESIGN.md)：界面设计准则
- [Vela-Visual-Design.svg](Vela-Visual-Design.svg)：三屏视觉稿（与 DESIGN.md 冲突时以 DESIGN.md 为准）
