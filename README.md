# TDMC

土豆MC（`td-mc.cn`）的桌面端与安卓客户端。Flutter 单代码库，Windows 和 Android 双端。

[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Android-lightgrey.svg)](#)

---

## 功能

| 页面 | Android | Windows | 说明 |
|---|:---:|:---:|---|
| 简介 | ✅ | ✅ | 服务器信息、进服地址（点击复制）、三步教程 |
| 帮助 | ✅ | ✅ | 常见问题折叠列表与联系方式 |
| 状态 | ✅ | ✅ | 读取 `www.td-mc.cn/api/status`（FC 转 mcstatus.io），30 秒自动刷新，支持下拉刷新 |
| **mod 同步** | — | ✅ | 见下 |

### mod 同步（仅桌面端）

把本地 `mods` 目录和服务器上的清单对齐：

1. 选择本地 `mods` 文件夹
2. 检查更新 —— 拉取 `https://www.td-mc.cn/api/mods`（FC 读取 OSS 里的 mods.json），扫描本地 `*.jar`
3. 得到三类差异：

| 情况 | 动作 |
|---|---|
| 服务端有、本地无 | 下载 |
| 同名但大小或 sha256 不同 | 重新下载 |
| 本地有、服务端无 | 移入 `mods/_tdmc_backup_<时间戳>/`，**不直接删除** |

4. 开始同步：逐个下载 → 校验 sha256 → 原子替换（先写 `.part` 再改名）

多余文件只移走不删除，是刻意的：同步工具误删别人东西的代价太高。

> Windows 上如果选的是桌面 / 文档 / 图片目录，可能被「受控文件夹访问」拦截而无法写入。建议使用 `D:\TDMC\mods` 这类普通目录，或在 Windows 安全中心放行本程序。

---

## 技术栈

- Flutter 3.50 / Dart 3.14
- `http`、`crypto`、`file_picker`、`path`
- 无后端依赖，直接调用 `td-mc.cn` 的公开接口

## 服务端接口

| 接口 | 用途 |
|---|---|
| `GET https://www.td-mc.cn/api/status` | MC 状态（含在线人数），形状与旧接口一致 |
| `GET https://www.td-mc.cn/api/mods` | mod 清单 `{"base":"/mods/","files":[{"name","size","sha256","url"}]}` |
| `url`（可选） | 每个 mod 的完整下载地址， EdgeCOS 外链；没有时用 `https://www.td-mc.cn/mods/<name>` |

发布 mod：在后台 `https://www.td-mc.cn/admin/` 的「mod 清单」里添加链接（文件名、EdgeCOS URL、大小、sha256），或直接改 `mods.json`。清单由 FC 的 `/api/mods` 读出。

---

## 构建

### 环境

- Flutter 3.35+（验证于 3.50.1 / Dart 3.14）
- **Windows 端**：Visual Studio 2019/2022，需勾选「使用 C++ 的桌面开发」工作负载（含 C++ CMake tools、Windows SDK）
- **Android 端**：Android SDK（platforms + build-tools + licenses）

### 命令

```bash
flutter pub get
flutter run -d windows     # 桌面调试
flutter run -d <设备ID>     # 安卓调试，flutter devices 查看

flutter build windows --release   # build/windows/x64/runner/Release/
flutter build apk --release       # build/app/outputs/flutter-apk/app-release.apk
```

### 国内网络

如果 `maven.google.com` / `dl.google.com` 不可达，构建会长时间卡住。仓库里已经做好三处适配：

| 改动 | 位置 |
|---|---|
| Gradle 发行版走腾讯镜像 | `android/gradle/wrapper/gradle-wrapper.properties` |
| Maven 仓库走阿里云镜像 | `android/settings.gradle.kts`、`android/build.gradle.kts` |
| HTTP 超时（失败快于挂起） | `android/gradle.properties` |

仍可能需要手动补两样（AGP 会从 Google 下载，国内不通）：

1. **NDK 28.2.13676358**
   `https://mirrors.cloud.tencent.com/AndroidSDK/android-ndk-r28c-windows.zip`
   解压到 `%LOCALAPPDATA%\Android\sdk\ndk\28.2.13676358`
2. **Platform 36**
   `https://mirrors.cloud.tencent.com/AndroidSDK/platform-36_r02.zip`
   解压到 `%LOCALAPPDATA%\Android\sdk\platforms\android-36`

另外 `file_picker 8.3.7` 把 `compileSdk` 写死成 34，本机没有 platform-34 时需临时改成 36（或升级到 10.x）。这个问题在本仓库的 `android/build.gradle.kts` 里有注释说明。

---

## 目录结构

```
lib/main.dart          应用主体：主题、四个页面、mod 同步
test/widget_test.dart  简介页渲染测试
android/               安卓工程
windows/               桌面工程
```

`main.dart` 单文件是有意的：这个体量拆文件反而增加跳转成本。页面之间没有耦合，需要时按 `pages/` 拆分即可。

## 微软商店

`store/` 目录里是提交 Microsoft Store 需要的全部材料：

- [store/README.md](store/README.md)：Partner Center 注册、身份替换、打包、商店文案、提交步骤
- `store/screenshots/`：商店截图（简介、mod 同步、帮助）
- `assets/store-logo-300.png`：商店图标
- `store/build_msix.ps1`：一键打包 MSIX（自动复制到 ASCII 路径构建）
- 隐私政策：<https://www.td-mc.cn/privacy/>

MSIX 配置在 `pubspec.yaml` 的 `msix_config`，当前是占位身份；提交前要换成 Partner Center 的 `Package/Identity/Name` 和 `Package/Properties/Publisher`。

## 已知限制

- mod 同步只处理 `mods` 目录顶层的 `.jar`，不支持子目录
- 没有应用内自动更新
- release APK 未做正式签名（当前用 debug 签名，仅便于安装测试）
- Windows 的 exe / 安装包未做代码签名，直接运行会遇到 SmartScreen 提示；走商店（MSIX）可免去这条

## License

[MIT](LICENSE)
