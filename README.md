# SyncFlow (`v0.1.0-alpha` HarmonyOS ArkTS Prototype)

基于 **HarmonyOS 5.1.1 (API 19, Stage Model)** 与 **ArkTS** 的个人与团队效能工作台**演示原型**。

> **重要定位声明（`v0.1.0-alpha`）**：
> 本项目为 **UI 与系统 Kit 封装原型**，**不是**包含真实后端认证的生产级系统。当前版本已改为**无密码本地演示模式**（不采集、不存储、不比对任何密码或真实鉴权令牌），并已通过真实的 `hvigorw assembleHap`（Debug）编译打包验证（`0 errors`, `24 deprecation warnings`）。

## 1. 项目背景

探索 HarmonyOS Stage Model 分层架构，练习 ArkTS 声明式 UI、Ability 生命周期初始化、权限管理、音视频/相册系统 Kit 封装及 Preferences 本地存储。

## 2. 技术栈

- **平台与语言**：HarmonyOS 5.1.1（API 19，Stage Model）、ArkTS、TypeScript
- **系统 Kit 封装**：`@kit.AbilityKit`（`abilityAccessCtrl`）、`@kit.MediaKit`（`AVRecorder`）、`@kit.CoreFileKit`（`PhotoViewPicker` / `fileIo`）、`@kit.NetworkKit`（`http`）、`@ohos.data.preferences`
- **构建与测试**：Hvigor、ohpm、`@ohos/hypium`、`@ohos/hamock`（默认骨架用例）

## 3. 技术架构

```mermaid
flowchart TB
    A["EntryAbility.onCreate()\n调用 PermissionUtil.init(context)"] --> B["pages/Auth.ets\nv0.1.0-alpha 无密码演示入口"]
    B --> C["services/AuthService.ets\n演示会话(mode='demo')"]
    C --> D["UserPreferenceService.ets\n本地非敏感演示档案"]
    B --> E["pages/MainPage.ets\n3-Tab 导航壳"]
    E --> F["HomeView.ets\nMock 资讯流(NewsService)"]
    E --> G["WorkView.ets\n工作台宫格路由"]
    E --> H["MineView.ets\n演示用户信息与退出"]
    G --> I["pages/work/*\n考勤 / 审批 / 日报 / 会议 / 报销\n(均为 Mock / 静态 UI 原型)"]
```

## 4. 模块真实性矩阵（严格区分真实封装与 Mock 原型）

| 模块 | 状态分类 | 说明 |
| :--- | :---: | :--- |
| `EntryAbility.ets` | **已实现并接线** | 已在 `onCreate()` 中初始化 `PermissionUtil.init(this.context)` |
| `utils/PermissionUtil.ets` | **真实 Kit 封装（已修复编译）** | 封装 `abilityAccessCtrl`，P3-A 已将 `string` 修复为严格类型 `Permissions` 并通过 ArkTS 编译 |
| `utils/AudioRecorderUtil.ets` | **真实 Kit 封装（未接入页面）** | 封装 `media.createAVRecorder` 与 `fileIo`；因未挂载的 `MessageView.ets` 已移除，当前无 UI 入口调用 |
| `utils/CameraUtil.ets` | **真实 Picker 封装（未接入页面）** | 封装 `PhotoViewPicker`；当前无 UI 入口调用 |
| `utils/HttpUtil.ets` | **真实网络封装（未接入业务）** | 封装 `http.createHttp()`，默认 `http://10.0.2.2:3000`；当前无业务调用 |
| `utils/UserStore.ts` | **真实存储封装（未接入业务）** | 封装 `preferences` + `AppStorage`；当前无业务调用 |
| `services/UserPreferenceService.ets` | **真实本地存储（无敏感字段）** | 仅保存 `id` / `username` / `mode: 'demo'` / `avatar` 演示档案 |
| `services/AuthService.ets` + `pages/Auth.ets` | **无密码演示模式** | 已移除全部密码输入、明文密码存储/比对与伪造 Token；界面显式提示“本地演示模式” |
| `NewsService` / `HomeView` / `WorkService` / `WorkView` / `MineView` / 5 个 `pages/work/*` | **Mock / 静态 UI 原型** | 考勤定位/人脸、审批列表、会议预定、报销 OCR（固定金额）、日报提交、资讯流均为前端演示数据 |
| `views/MessageView.ets` | **已移除** | 原文件未被挂载且引用了不存在的 `../services/RecordService`，P3-A 已在清洗副本中移除以修复断链 |

## 5. 编译验证记录（真实命令行构建结果）

在独立临时副本中使用 DevEco Studio 工具链执行：

```powershell
node "<DEVECO_HOME>\tools\hvigor\bin\hvigorw.js" assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
```

- **结果**：`BUILD SUCCESSFUL in 13 s 742 ms`（退出码 `0`，`CompileArkTS` 与 `PackageHap` / `PackingCheck` 全部通过；因未配置签名证书跳过 `SignHap`）。
- **告警说明**：共 24 条 API 19 弃用告警（主要为 `router.back` 与 `promptAction.showToast` 建议迁移新 API），**0 编译错误**。
- **未执行范围**：无真机/模拟器 CLI 界面点测；未编写完整业务单元测试。

## 6. 打开与运行方式

1. 使用支持 **HarmonyOS 5.1.1（API 19）** 的 **DevEco Studio** 打开本目录。
2. Sync 工程拉取 `@ohos/hypium` 与 `@ohos/hamock` 依赖。
3. 使用模拟器或配置个人签名后运行（默认进入 `pages/Auth` 无密码演示入口）。

## 7. 个人贡献、局限与授权状态

- **个人贡献**：经本人确认，本项目由本人**独立完成**（无需联合作者署名或授权）。部分界面原型与文档编写使用了 AI 编程辅助。
- **主要局限**：无真实后端服务与用户认证；`AudioRecorderUtil`、`CameraUtil`、`HttpUtil`、`UserStore` 尚未接入实际页面；测试目录仅含默认占位用例。
- **第三方依赖**：HarmonyOS 官方 SDK/Kits 及 ohpm 测试依赖（`@ohos/hypium`、`@ohos/hamock`），仓库不含第三方源码。
- **品牌脱敏**：`bundleName` 已脱敏为 `com.example.syncflow`，UI 中原占位组织名已统一替换为 `SyncFlow 演示组织`。
- **许可证状态**：待本人最终确认授权方式后补充 `LICENSE` 文件。

## English Overview

**SyncFlow** (`v0.1.0-alpha`) is a HarmonyOS ArkTS collaboration workspace UI & Kit prototype (~2.96k SLOC). It runs in a **no-password local demo mode** (no credentials or tokens collected/stored) and has passed a debug `hvigorw assembleHap` build (`0 errors`, `24 deprecation warnings`). Screenshots from DevEco Studio previewer/emulator are listed as pending display assets.
