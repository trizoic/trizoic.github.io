# 贴纸邮局（Posticker）

**贴纸邮局** 是一款原生 iOS 照片装裱应用。把照片放进邮票、票根、拍立得、花边贴纸、复古拱门、35mm 胶片和波浪贴纸等造型里，调整位置与滤镜后，导出高清图片并保存或分享。

本仓库面向**没有 Mac** 的开发方式：用 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 的 `project.yml` 作为工程源文件，在 GitHub Actions 或 Codemagic 的云端 macOS 机器上生成工程并编译。

- 显示名称：`贴纸邮局`
- 工程 / Target / Scheme：`Posticker`
- Bundle ID：`com.posticker.app`
- 系统要求：iOS 17.0+，Swift 5.9+，iPhone 与 iPad（竖屏优先）
- 界面语言：简体中文
- 第三方依赖：无

## 功能

- 启动即显示程序生成的示例风景照，可立刻看到装裱效果
- 通过系统照片选择器（`PhotosUI`）导入照片
- 单指拖动、双指缩放调整照片在相框中的位置，双击复位
- 七种相框：
  1. **经典邮票**：程序绘制齿孔边，可换纸色、内边框、面值 / 题字 / 日期，以及圆形波浪邮戳
  2. **复古票根**：两侧半圆缺口与虚线撕口
  3. **拍立得**：经典宽底边与底部题字
  4. **花边贴纸**：扇贝花边徽章
  5. **复古拱门**：拱顶画框
  6. **胶片边框**：两侧齿孔、片边编号与 `POSTICKER 400` 字样
  7. **波浪贴纸**：平滑波浪刀模、白色描边与轻阴影
- 纸张颜色与画布背景预设
- 复古滤镜（Core Image，预览与导出一致）：原图、暖调胶片、复古褪色、黑白纪实、拍立得暖色、轻柔颗粒 / 暗角
- `ImageRenderer` 以 3x 导出，保存到相册，并用系统分享面板分享
- 界面遵循 Apple 原生设计：`NavigationStack` 工具栏、分段工具切换、缩放滑杆；在 iOS 26 上使用系统 Liquid Glass（`GlassEffectContainer`、`.glassEffect`、`.buttonStyle(.glass)`），iOS 17–18 回退到材质与 bordered 按钮

## 项目结构

```text
Posticker/                 应用源码
  Models/                  相框、纸色、滤镜、编辑状态
  Shapes/                  邮票齿孔、票根、拱门、胶片、波浪等 Shape
  Views/                   画布、底部编辑栏、主界面
  Services/                示例图、滤镜、导出、相册保存
  Assets.xcassets/         官方应用图标（1024×1024 不透明 PNG）与强调色
  Info.plist               显示名、相册权限、竖屏配置
Tests/PostickerTests/      单元测试
project.yml                XcodeGen 工程定义（请改这里，不要手改 .xcodeproj）
.github/workflows/ios-build.yml
codemagic.yaml
scripts/package-unsigned-ipa.sh
```

`.xcodeproj` 由 XcodeGen 生成，已加入 `.gitignore`。

## 没有 Mac 时如何云端构建

未签名 IPA **不能直接装到 iPhone**。云构建用来确认工程能编译、测试能通过，并产出可供后续签名的产物。真正装到手机需要 Apple 开发者签名，或用自己的 Apple ID 通过 AltStore / SideStore 重签名。

### 方案 A：GitHub Actions（推荐）

1. 把本仓库放到 GitHub（或已连接 GitHub 的镜像）。
2. 打开仓库的 **Actions** 页面，启用工作流。
3. 推送到 `main`，或手动运行 **iOS Build**。
4. 工作流会在 `macos-15` 上：
   - 安装 XcodeGen 并执行 `xcodegen generate`
   - 在 iPhone 模拟器上 `build test`（`CODE_SIGNING_ALLOWED=NO`）
   - 编译真机 Release 包并打包 `Posticker-unsigned.ipa`
5. 在该次运行的 **Artifacts** 里下载 `Posticker-unsigned-ipa`。

GitHub 的 macOS 运行器会计入账户的 Actions 额度。

### 方案 B：Codemagic

1. 注册 [Codemagic](https://codemagic.io/) 并连接本仓库。
2. 选择使用仓库根目录的 `codemagic.yaml`。
3. 启动工作流 **贴纸邮局 Posticker iOS**。
4. 构建结束后下载产物 `Posticker-unsigned.ipa`。

### 本地有 Mac 时

```bash
brew install xcodegen
xcodegen generate
open Posticker.xcodeproj
```

在 Xcode 中选择 `Posticker` scheme，用模拟器运行即可。

## 签名、TestFlight 与侧载

默认云构建**不读取**证书，因此产物是未签名 IPA。

若要上架 TestFlight / App Store，或安装到自己的设备：

1. 准备 Apple Developer 账号、App ID（`com.posticker.app`）、发布或开发证书（`.p12`）以及对应的 Provisioning Profile。
2. 在 GitHub Actions 中可自行增加签名步骤，常用密钥包括：
   - `BUILD_CERTIFICATE_BASE64`：`.p12` 的 Base64
   - `P12_PASSWORD`：证书密码
   - `PROVISIONING_PROFILE_BASE64`：描述文件的 Base64
   - `KEYCHAIN_PASSWORD`：临时钥匙串密码
   - `APPLE_TEAM_ID`：Team ID
3. 在 Codemagic 中改用官方的 iOS 代码签名集成，上传证书与描述文件后导出已签名 IPA，再提交 TestFlight。
4. **AltStore / SideStore**：用你自己的 Apple ID 对 IPA 重签名后侧载。免费 Apple ID 的侧载有效期和设备数量受 Apple 限制。未签名的 `Posticker-unsigned.ipa` 需要先完成这一步才能安装。

不要把 `.p12`、密码或描述文件提交进 Git。

## 权限说明

`Info.plist` 包含：

- `NSPhotoLibraryAddUsageDescription`：保存作品到相册
- `NSPhotoLibraryUsageDescription`：选择要装裱的照片

首次保存时，系统会请求“添加照片”权限。

## 许可

按仓库后续补充的许可证使用。当前为应用源码与云构建配置。
