# キラキラ · kirakira

基于 [Predidit/Kazumi](https://github.com/Predidit/Kazumi) 的个人定制番剧应用，使用 Flutter 开发。在完整保留原有规则采集、在线播放、自建多平台弹幕、追番同步、离线缓存与超分辨率等全部功能的基础上，融合**小王子星光插画**与 **Apple 流体毛玻璃设计语言**，打造更通透、轻盈且富有物理手感的跨平台追番体验。本仓库保留上游历史与 GPL-3.0 许可证。

当前定制版本为 **2.3.14**。本项目独立于 Kazumi 上游，也不是弹弹play官方客户端。

![キラキラ Windows 首页](docs/screenshots/windows-home.jpg)

## 定制内容

- **小王子星光 × Apple 流体毛玻璃界面**：浅色纸白嫩绿与深色星空暖金双主题、OLED 纯黑适配、画廊式小王子首页横幅与 Great Vibes 花体品牌排版。
- **物理流体交互与毛玻璃层级**：桌面悬浮毛玻璃侧栏、移动端半透明底部栏、滚动毛玻璃顶栏与底部弹窗、可中断物理弹簧按压反馈、Apple 光学字距排版及高对比度 / 减弱动态无障碍适配。
- **快捷明暗切换**：首页右上角太阳 / 月亮按钮一键切换明暗模式并持久保存，外观设置中保留跟随系统与自定义/动态配色。
- **独立品牌与跨平台一致体验**：应用显示名称为「キラキラ」，首页品牌为 `kirakira`；Windows 与 Android 共用主题与界面代码，播放器选集条目独立显示集数标签并保留原标题。
- **搜索、评论与自建弹幕增强**：缺少 Kazumi 镜像凭据时自动兼容 Bangumi 官方公开接口，普通关键词搜索补全精准同名结果；支持自建多平台弹幕服务接入。
- **独立更新通道**：应用更新只检查本仓库的 GitHub Releases，支持 Windows EXE / ZIP 和 Android ARM64 APK 与 SHA256 校验；保留独立的播放源规则更新与兼容性校验。

更多改动见 [主题与构建说明](KIRAKIRA-THEME.md)、[更新通道说明](UPDATE-CHANNEL.md) 和 [评论、弹幕接口说明](COMMENTS-DANMAKU.md)。

## 2.3.14 Apple 流体毛玻璃界面升级

仅升级前端视觉与交互质感，不改动播放、弹幕、搜索、收藏、同步、下载或更新通道等任何功能逻辑：

- 保留小王子浅色插画与深色星空氛围，优化明暗与 OLED 层级对比度、细高光描边（hairline border）与多层环境阴影。
- 引入可中断物理弹簧按压反馈（pointer-down 即时响应与桌面悬浮轻抬）以及 Apple 光学排版字距与行高层级。
- 升级桌面侧栏导航、移动端底部栏、顶栏与底部弹窗为半透明毛玻璃层次，支持高对比度与减弱动态效果（reduced motion）无障碍回退。
- 统一推荐海报卡片、时间表、追番库、详情页、搜索框、个人中心、历史记录、设置侧栏与选集条目的视觉工艺。

## 2.3.13 弹幕入口修复

发行包的自建弹幕连接迁移到独立的 `danmaku.20061124.xyz` HTTPS 入口，修复旧域名解析缺失后弹幕无法加载的问题。接口令牌仍在仓库外配置，新版本需要覆盖安装或通过应用内检查更新获取。

服务端已验证真实搜索、分集匹配和弹幕返回，以及无效令牌拒绝和管理接口隔离。此验证不保证所有作品、播放源或剧情时间轴均匹配。

## 弹幕接入说明

2.3.11 新增 [LogVar 自建多平台弹幕](DANMAKU-SERVICE.md)。配置 `DANMAKU_API_BASE_URL` 后，可连接自己的 HTTPS 服务，按番剧名、年份和集数匹配，再读取服务返回的真实 episodeId。服务选择直接平台来源时不依赖弹弹play应用审核。弹幕数据不随源码分发。

已通过应用请求代码实测自动匹配、完整28集列表和手动获取，《葬送的芙莉莲》第1集返回2869条弹幕。当前相关回归45项通过；结果不保证所有作品、来源和时间轴都可用。

没有配置自建服务时，保留 [弹弹play开放弹幕网络](https://doc.dandanplay.com/open/) 的授权接口兼容性：

目前使用的功能包括：

| 功能 | 官方请求路径 |
| --- | --- |
| 用 Bangumi 条目编号匹配番剧 | `GET /api/v2/bangumi/bgmtv/{id}` |
| 获取番剧分集列表 | `GET /api/v2/bangumi/{id}` |
| 手动按番剧名检索 | `GET /api/v2/search/episodes` |
| 读取分集弹幕并整合关联来源 | `GET /api/v2/comment/{episodeId}` |

实现可查看 [弹幕 API](lib/request/apis/danmaku_api.dart)、[签名请求客户端](lib/request/clients/danmaku_client.dart) 和 [播放器弹幕控制器](lib/pages/player/controller/player_danmaku_controller.dart)。当前客户端用于读取、匹配和展示弹幕，上述流程不发送弹幕。

**弹弹play独立应用接入尚未获批。** 此前验证返回 `403 / Invalid AppId`；自建服务接入不代表获得了弹弹play官方权限。

`AppId` / `AppSecret` 由维护者自行申请。真实凭据保存在源码目录外，通过构建参数注入；仓库仅包含空值示例，不包含 AppSecret、Android 发布私钥、用户账户 Token 或观看记录。请勿使用其他应用的凭据。

## 本地构建

工具链以 [pubspec.yaml](pubspec.yaml) 为准：Flutter **3.47.7**，并安装相应平台的编译工具。

```sh
flutter pub get
flutter analyze
flutter test
```

不配置弹幕服务也可以编译和查看界面；在线弹幕需要自己的可用服务配置，或者有效的弹弹play独立应用凭据。

```sh
flutter build windows --release
flutter build apk --release --split-per-abi --target-platform android-arm64
```

自建服务配置示例见 [DANMAKU-SERVICE.md](DANMAKU-SERVICE.md)；官方接口配置示例见 [tools/dandan-credentials.example.json](tools/dandan-credentials.example.json)。将自己的配置放在仓库目录外，再通过 `--dart-define-from-file=<本地私有配置路径>` 传入构建。不要把实际密钥填写到示例文件中。

Windows 安装包使用 [tools/package-windows.ps1](tools/package-windows.ps1) 和 Inno Setup 6。原生依赖 `ech_http` 在 Windows 上的编译说明见 [KIRAKIRA-THEME.md](KIRAKIRA-THEME.md)。

Android 定制包的应用 ID 为 `com.predidit.kazumi.kirakira`。发行构建须配置自己的签名文件；[tools/package-android.ps1](tools/package-android.ps1) 从仓库外读取签名配置。未配置私有签名的直接构建仅适合开发测试，不能覆盖使用其他密钥签名的安装包。

软件只检查 [本仓库 Releases](https://github.com/RUI-JACK/kirakira/releases) 的正式版本，并验证定制文件名、仓库下载地址及 GitHub 提供的 SHA256 摘要。设置 → 更新设置可开启或关闭启动检查；关于 → 检查更新可随时手动检查。旧设置中的开关选择会保留。

**推送源码不等于发布软件更新。** 发布新版本需要在 Releases 创建更高版本的标签（例如 `v2.3.11`），上传该版本的定制安装包。发布步骤、文件名和安卓签名要求见 [UPDATE-CHANNEL.md](UPDATE-CHANNEL.md)。仓库没有正式 Release 时，软件会提示等待发布，不会退回 Kazumi 原版通道。

仓库保留的上游 CI 工作流需要维护者自行配置凭据和签名服务；当前没有为本仓库配置自动发布。不要将原版 Kazumi 安装包作为本定制版更新。

## 验证范围

- Windows x64：已完成本机构建、安装和启动检查。
- Android ARM64：已在 Android 16 模拟器安装同一发布 APK，验证主题切换、搜索和作品吐槽显示。
- 评论接口：分集匹配和解析实测可读取《葬送的芙莉莲》第 1 集讨论；2026-10-22 的相关回归共 26 项通过。
- 自建弹幕：已通过公网 HTTPS 实测搜索、自动匹配、完整选集和实际弹幕解析；管理接口不向客户端开放。
- 实体手机、所有播放源、完整播放、下载及投屏未完成全面验证。
- iOS、macOS、Linux 保留上游代码及定制品牌配置，本机未验证发布构建。

## 反馈与隐私

本定制版问题请提交到 [本仓库 Issues](https://github.com/RUI-JACK/kirakira/issues)。反馈时请删除日志中的账户信息、密钥及带签名的播放地址。

联网功能会按配置请求 Bangumi、自建弹幕服务或弹弹play及用户所选的播放源。不要将自己的本地配置、缓存、观看记录或签名文件上传到公开仓库。

## 来源与许可

代码沿用上游 [GPL-3.0 许可证](LICENSE)，原作者与贡献者的署名保留。上游介绍归档在 [README.upstream.md](README.upstream.md)，其中原项目下载链接、赞助和签名信息属于上游项目。

主题插画和应用图标由本地使用者提供，第三方美术素材不因代码使用 GPL-3.0 而自动成为自由授权素材，其权利归相应权利人所有；本仓库不额外授予这些素材的商用许可。Great Vibes 字体许可见 [licenses/great_vibes/OFL.txt](licenses/great_vibes/OFL.txt)，MiSans 等资源沿用各自原有许可说明。

感谢 [Kazumi](https://github.com/Predidit/Kazumi)、[Bangumi](https://bangumi.tv/)、[LogVar danmu_api](https://github.com/huangxd-/danmu_api)、[弹弹play](https://www.dandanplay.com/)、media-kit、Anime4K 及其他上游依赖和贡献者。
