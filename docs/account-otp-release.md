# 验证码登录与分发

「绑定」把经过验证的邮箱或手机号加到当前账号，保留账号 ID；「登录」只进入已存在的账号，不注册、不合并日记。访客仍可直接记录。已绑定的联系方式不会从这个入口被替换。中国大陆手机号可直接填 11 位号码，其他号码须带国际区号。

## 上线前

- 邮箱：在目标 Supabase 配置自定义 SMTP，验证发件域名与测试收件。Magic Link/OTP 和 Change Email 模板都要展示 6 位 `{{ .Token }}`，启用邮件确认，不关闭双向邮箱变更确认。先测 QQ 和 163 邮箱的实际收码。不要把发信密钥放入 Flutter 或 GitHub 构建参数。
- 短信：确认大陆短信签名、验证码模板与实际运营商收码，再配置 Supabase 的发送能力（支持的供应商或 Send SMS Hook）。启用手机号确认。供应商凭据只保存在服务端，设置发送、重试和验证限流。不把本地固定测试码放进任何远程项目。
- 对分享的构建做端到端验证：访客先记一条合成日记，绑定时确认账号 ID 不变；另一台干净设备以同一验证码方式进入该账号，确认日记恢复；验证错误／过期码不切换账号。用既有账号验证回归；不要卸载可能保存旧访客数据的 App。
- 构建开关：`VELA_EMAIL_OTP` 和 `VELA_PHONE_OTP` 默认关闭。每条真实链路独立通过后，将对应 GitHub 仓库变量设为 `true`，然后构建。已安装版本不随变量切换。
- 合入主线会按现有流程上传 iOS TestFlight；版本标签会公开发布签名 APK 到 GitHub Releases，不会上传 Play。先过 CI 和渠道验收，再打标签；公版 APK 不等于 Play 签名版。

## 本地集成测试

用隔离的 Supabase CLI 项目（API 端口 55321、Mailpit 55324），应用本仓库 migrations。开启邮箱和手机号的确认；邮件模板 magic_link 和 email_change 使用正文 `Vela code: {{ .Token }}`，主题分别为 `Vela test sign in` / `Vela test link`。手机号仅在隔离项目里配置 `auth.sms.test_otp`，映射 `8613800000001` 到测试码 `123456`。务必保持运行环境与线上隔离。

```sh
cd app
VELA_OTP_TEST_STACK=/path/to/disposable-stack flutter test test_live/account_otp_live_test.dart
```

测试走真实本地 Auth、Postgres 和邮件收件箱。手机部分验证本地 Auth 流程，不证明任何国内运营商送达。日常 CI 跑格式、分析和单元测试，不自动访问线上短信或邮件。
