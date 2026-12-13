# 代码签名申请指南

Windows 上未签名的 exe 会触发「未知发布者」和 SmartScreen 警告。本文件记录走通免费签名的路径。

## 现状：只有 SignPath Foundation 还能免费

| 机构 | 现状 |
|---|---|
| **SignPath Foundation** | 对 OSS **完全免费**，云端 HSM 私钥，GitHub Actions 集成 |
| Certum Open Source | **已不再免费**，最低约 €69，附带实体卡 + 读卡器；国内代理页面写的是「Star > 1k 才免费」 |
| 自签名 | 只能消掉本机的「未知发布者」，换台机器依然报错，不适合分发 |

## 申请前提（SignPath 会核）

1. **仓库公开**，且 LICENSE 是 OSI 认可的开源协议（本项目 MIT ✅）
2. **没有专有组件**：所有依赖都必须是开源的。当前依赖：`http`、`crypto`、`file_picker`、`path` —— 全部开源 ✅
3. **二进制必须能从公开仓库构建出来**：它会核对构建产物与源码，所以必须提供 CI 构建（见 `.github/workflows/ci.yml`）
4. 项目要有基本的样子：README、可跑的构建、至少一次 release

## 申请步骤

1. 打开 <https://signpath.org/>，点 **Apply for Free Code Signing**
2. 填写：
   - 仓库地址（GitHub）
   - 许可证：MIT
   - 项目一句话简介（README 开头那段即可）
   - 构建方式：说明用 GitHub Actions（`.github/workflows/ci.yml`）产 Windows 与 Android 产物
   - 需要签名的产物类型：Windows exe / Android apk
3. 审核通过后，安装 **SignPath GitHub App** 到该仓库
4. 在 SignPath 控制台创建 project / signing policy，拿到 `organization-id`、`project-slug`、`policy-slug`
5. 在 release 工作流里加签名步骤（示意，参数以批复后控制台为准）：

```yaml
- name: Sign Windows exe
  uses: signpath/github-action-submit-signing-request@v1
  with:
    api-token: ${{ secrets.SIGNPATH_API_TOKEN }}
    organization-id: ${{ secrets.SIGNPATH_ORGANIZATION_ID }}
    project-slug: tdmc
    signing-policy-slug: release-signing
    artifact-configuration-slug: windows-exe
    github-artifact-id: ${{ steps.upload.outputs.artifact-id }}
    wait-for-completion: true
    output-artifact-directory: signed/
```

## 签完之后能解决什么

| 现象 | 签名后 |
|---|---|
| 「未知发布者」 | ✅ 消失，发布者显示 **SignPath Foundation** |
| SmartScreen「Windows 已保护你的电脑」 | ⚠️ 仍需累积下载信誉，不保证立刻消失 |
| 杀软误报 | ⚠️ 减少，但不保证 |
| 受控文件夹访问 | ⚠️ 可能放行，不保证（本项目遇到的写入问题实际是运行目录限制，与签名无关） |

真正「签完立刻全绿」的只有 EV 证书（¥3000+/年，需企业资质）或上架微软商店。

## 注意

- 证书主体是 **SignPath Foundation** 而不是本项目的名字，这是它的运作方式（它替开源项目做担保）
- 免费签名要求**每次发版都从仓库构建**，不能本地打好包再传上去签
