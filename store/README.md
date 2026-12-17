# 微软商店（Microsoft Store）提交指南

目标：把 Windows 版以 **MSIX** 形式上架微软商店。
好处：不需要自己买代码签名证书（认证通过后由微软重新签名）、用户从商店安装**不会弹 SmartScreen 蓝窗**、自动更新，商店页面显示你的发布者显示名。

## 文件清单

| 文件 | 用途 |
|---|---|
| `../dist/tdmc_app-store.msix` | 可直接提交的 MSIX（身份已匹配 Partner Center） |
| `screenshots/01-intro.png` | 商店截图：简介页 |
| `poster-9x16.png` | 9:16 招贴画（720×1080，商店主徽标） |
| `cool-1x1.png` | 1:1 酷图（1080×1080，可选） |
| `screenshots/03-sync.png` | 商店截图：mod 同步页 |
| `screenshots/04-help.png` | 商店截图：帮助页 |
| `../assets/store-logo-300.png` | 商店列表用 300×300 图标 |
| 隐私政策 | <https://www.td-mc.cn/privacy/>（已上线） |
| 打包脚本 | `../windows/installer.iss` 是 exe 安装包；商店用 `msix`，配置在 `pubspec.yaml` 的 `msix_config` |

## 一、注册 / 创建应用

1. 打开 Partner Center（<https://partner.microsoft.com/dashboard>），用微软账号登录
2. 注册 **Microsoft Store 开发者账号**（个人或公司都行，目前注册免费）
3. 创建新应用 → 名称填 `TDMC`；如果被占用，用 `TDMC 土豆MC 客户端`
4. 在 **Product management → Product identity** 里记下三个值：
   - `Package/Identity/Name`（形状如 `12345Publisher.TDMC`）
   - `Package/Properties/Publisher`（形状如 `CN=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`）
   - `Package/Properties/PublisherDisplayName`（商店显示给你看的发布者名）

> 已注册的产品身份：TDMC.TDMC / CN=198867C1-B9CB-46CC-9ACE-EEFA712559F7 / 显示名 TDMC，Store ID 9NX4GNSJTPMW。发布者显示名是账号级别的，以后换账号需要同步改这里。

## 二、把身份填进项目

编辑 `pubspec.yaml` 的 `msix_config`，把占位的三个值换成上面三个：

```yaml
msix_config:
  display_name: TDMC
  publisher_display_name: <PublisherDisplayName>
  identity_name: <Package/Identity/Name>
  publisher: "<Package/Properties/Publisher>"
  msix_version: 1.0.10.0
  logo_path: assets/logo.png
  capabilities: runFullTrust
  store: true
  build_windows: false
```

说明：
- `store: true` 表示按商店要求打包（不自己签名，商店认证时会重新签名）
- `msix_version` 必须和 `version:` 一致（1.0.10+11 → 1.0.10.0）
- `identity_name` / `publisher` 必须和 Partner Center **逐字符一致**，否则上传会被拒

## 三、重新打包 MSIX

**不要在中文路径下直接 `flutter build windows`**（之前踩过 MSBuild 读 .dill 失败）。用项目里的脚本，它会复制到 `C:\TDMC\build-msix` 再构建：

```powershell
powershell -ExecutionPolicy Bypass -File store\build_msix.ps1
```

或者手动：

```powershell
# 在 ASCII 路径的副本里
flutter pub get
flutter build windows --release
flutter pub run msix:create
# 产物：build\windows\x64\runner\Release\tdmc_app.msix
```

## 四、提交商店

1. Partner Center → 你的应用 → **Start a submission**
2. **Packages**：上传 `tdmc_app.msix`（不需要签名）
3. **Store listing**（照抄下面的文案）：
   - 产品名称：`TDMC`
   - 简短描述：`土豆MC 服务器助手：查状态、看帮助、同步 mod。`
   - 系统需求：Windows 10 1809（10.0.17763）或更高、x64
   - 截图：上传 `store/screenshots/` 下 3 张 PNG
   - 商店图标：`assets/store-logo-300.png`（300×300）
   - 支持邮箱：`support@mail.td-mc.cn`
   - 隐私政策 URL：`https://www.td-mc.cn/privacy/`
4. **Pricing**：免费
5. **Age rating**：按问卷如实填（无用户生成内容、无广告、无内购、无账号、无暴力 / 性 / 赌博内容，一般会被判为 3+ / Everyone）
6. **提交认证**，等待审核（通常几天）

## 五、商店文案

**简短描述**

> 土豆MC 服务器助手：查状态、看帮助、同步 mod。

**详细描述**

> TDMC 是土豆MC（td-mc.cn）服务器的 Windows 客户端。
>
> · 简介：一键复制进服地址 p.td-mc.cn，查看版本、规则与进服步骤
> · 帮助：进不去、版本不匹配、存档坏了等常见问题
> · 状态：实时查看 Minecraft 服务器在线状态与人数
> · mod 同步：选择自己的 mods 文件夹，自动比对服务端清单，缺的补齐、改过的重下、多余的移入备份
>
> 服务器是小型免费服，不设白名单、不验证正版，装好 JDK 25 输入地址即可进服。

**功能列表**

- 服务器地址一键复制
- 服务器状态 30 秒刷新
- 常见问题速查
- mod 一键同步（SHA-256 校验、下载前备份多余文件）

**Release notes（1.0.10）**

> 状态页加载时显示进度圈；更换应用图标；新增 mod 外链支持；改进状态页。

## 六、常见问题

| 问题 | 原因 |
|---|---|
| 上传报 0x80073CF9 / 身份不匹配 | `identity_name` 或 `publisher` 与 Partner Center 不一致 |
| 提示包版本重复 | `msix_version` 没升值，商店里已有同版本 |
| 认证要求隐私政策 | 隐私政策已放在 `https://www.td-mc.cn/privacy/` |
| 想同时发 exe 安装包 | 继续用 `dist/tdmc_app-setup-v1.0.10.exe`；但它仍然会触发 SmartScreen，不享受商店的信任 |

## 备注

- 每次发新版本：改 `pubspec.yaml` 的 `version` 和 `msix_version` → 重跑 `store\build_msix.ps1` → 上传新 MSIX → 提交认证
- 商店版不需要也不应该使用 exe 安装包；用户从 Microsoft Store 直接安装
- 当前 MSIX 已按正式身份打包（TDMC.TDMC / CN=198867C1-...），可直接上传
