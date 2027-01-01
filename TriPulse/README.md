# TriPulse 0.1 — iPhone 三合一状态指示器（原生 App 内原型）

本项目尚未真机验证。

## 这是什么
独立原创胶囊布局：电量环 + Wi-Fi 路径节点 + 蜂窝数据路径节点。公开 SDK 实现，不修改系统。电量低时变色，充电时有呼吸效果，自动跟随深浅色和减少动态效果设置。包含紧凑及放大预览。

- UIDevice: 实际电量与充电状态（无法获取时显示未知）。
- NWPathMonitor: 当前可用网络路径所使用的接口类型。接口不用于当前路径不代表接口被关闭或无信号。
- Wi-Fi/蜂窝信号格数: 公开监测接口不可用，本版不生成假数据。
- 全局状态栏: 尚不支持。项目没有越狱、注入、系统设置修改、私有权限或虚构的适配开关。
- 数据不上传、不访问外部服务；不需要账号或额外依赖来运行 App 内功能。

## 在 Mac 上尝试
1. 解压并用支持 iOS 27.4 Beta 真机调试的 Xcode 打开 TriPulse.xcodeproj。
2. 选 TriPulse target，在 Signing & Capabilities 选择自己的 Apple ID / Personal Team。若默认 bundle identifier 冲突，改成唯一的标识符。
3. 连接自己的 iPhone，按系统和 Xcode 正常流程信任设备；若系统要求开发者模式，请自行决定是否启用。不需要刷机或越狱。
4. 先选模拟器 Build 检查，再选择真机 Run。免费个人签名具有效期限制，不能视为永久安装。

## 验收
- App 启动后比对系统显示的电量；模拟器电池读数可能不可用，必须真机检查。
- 插入和拔出充电器，观察电量环状态变化。
- 切换 Wi-Fi 和蜂窝数据；确认显示的是当前数据路径而不是信号强度。两者皆不可用时不伪造连接。
- 切换深浅色、减少动态效果；测试放大和紧凑两种布局。
- 切到其他 App：系统状态栏将保持原样，这是已知范围限制，而非故障。
- 关闭 App 或卸载它即可退出原型，不需要恢复系统文件。

## 后续系统集成
StatusSnapshot 将数据与界面解耦。若未来出现经验证、兼容精确构建和机型的免越狱原生宿主，可以在获得用户明确授权后另行评估系统层数据源与安装/恢复方式，再接入此界面。暂无该宿主；没有安装配置、IPA 或私有注入实现。

## 公开 API 文档
https://developer.apple.com/documentation/uikit/uidevice/isbatterymonitoringenabled
https://developer.apple.com/documentation/uikit/uidevice/batterylevel
https://developer.apple.com/documentation/network/nwpathmonitor
https://developer.apple.com/documentation/network/nwpath/usesinterfacetype(_:)

## 验证范围
当前工作环境为 Linux，无 Xcode、iOS SDK 或 iPhone 真机。此包进行了项目文件结构、资源清单、文件引用及压缩包完整性检查，未进行 Swift/iOS 编译、签名或真机运行测试。
