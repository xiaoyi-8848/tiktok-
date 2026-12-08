# TikTok商家版（iOS 外壳工程）

这是一个轻量级原生 SwiftUI + `WKWebView` iOS 应用工程，包含底部双 Tab：
- **TikTok**：加载 `https://www.tiktok.com/`（自动拦截 `tiktok://` 等跳外部 App 协议，支持内联播放与 Cookie 持久化）
- **商城**：加载 `https://mesh.tikshop7.com/home`（支持返回、刷新、JS 弹窗与外部支付协议跳转）

两个 Tab 独立保活，切换时不会重新加载页面。

## 1. 修改配置

- **修改网址 / User-Agent / 拦截协议**：编辑 `Sources/AppConfig.swift`
- **修改 App 名称 / Bundle ID**：编辑 `project.yml`
- **替换 App 图标**：将 `1024x1024` 的 PNG 图标放到 `Resources/Assets.xcassets/AppIcon.appiconset/`，并在 `Contents.json` 中加上 `"filename": "icon.png"`。

## 2. 在 Windows 上自动打包 `.ipa`（推荐）

由于编译 iOS 需要 macOS，本项目已内置 GitHub Actions 自动构建配置（`.github/workflows/build-ipa.yml`）：

1. 在 GitHub 新建一个仓库（公开或私有均可）。
2. 将本目录代码推送到 `main` 分支：
   ```bash
   git init
   git add .
   git commit -m "init TikTok商家版 iOS"
   git branch -M main
   git remote add origin <你的仓库地址>
   git push -u origin main
   ```
3. 打开 GitHub 仓库的 **Actions** 页面，等待 `Build Unsigned iOS IPA` 运行完成（约 2~3 分钟）。
4. 在构建结果页面的 **Artifacts** 中下载 `TikTokMerchant-unsigned-ipa`，解压得到 `TikTokMerchant-unsigned.ipa`。

## 3. 签名并安装到 iPhone

下载得到的是**未签名的 `.ipa`**，需要签名后才能安装到 iPhone：
- **个人自测**：使用 AltStore / SideStore / Sideloadly（免费 Apple ID 需每 7 天续签一次）。
- **团队/客户分发**：使用你们自己的企业签、超级签或付费 Apple 开发者账号（Ad-Hoc / 重签工具）签名后分发。
