# GlassBili

针对 B 站 iOS 9.22.0（`tv.danmaku.bilianime`）制作的底部导航栏玻璃材质原型。它挂钩 `BBPhoneTabBar` 的布局，只替换背景材质，不改动按钮的点击区域、图标、角标或发布入口。iOS 26 及以上动态使用系统 `UIGlassEffect`；较低版本使用超薄模糊材质。

当前状态：**实验性源码，尚未编译或实机验证。** 本仓库不包含 B 站 IPA、签名材料或任何第三方应用二进制。

## 构建

在装有 [Theos](https://theos.dev/docs/installation) 和 iOS SDK 的 macOS 上运行：

```sh
cd GlassBili
make package
```

每次推送到 `main` 也会通过 GitHub Actions 在 macOS 上编译，并把 `.deb` 上传为 workflow artifact。可在仓库的 Actions → Build 页面手动重新运行。

生成的是 tweak 包，**不是已修改或已签名的 IPA**。在越狱设备上安装该包后，过滤器只会把它加载进 B 站。若要用于侧载 IPA，需要另行将编译所得 dylib 注入 IPA 并用自己的证书重签；本项目没有执行或验证这一过程。

## 验证范围

- 静态确认：IPA 版本 9.22.0，bundle ID `tv.danmaku.bilianime`，主二进制包含 `BBPhoneTabBar` 与 `BBPhoneTabBarControllerV2`。
- 尚未在 iPhone 上运行；B 站可能有其他页面或灰度布局采用不同底栏。下一步需要在设备上检查底栏背景、浅色/深色模式、首页与播放页的布局，并按结果调整挂钩范围。
- 先前参考的 WCDuoGlass 通过修改微信自己的实验缓存启用现成界面。B 站 9.22.0 的主二进制未发现同类 Liquid Glass 开关，因此这里采用界面材质挂钩，不移植微信的私有缓存写入或沙盒漏洞。
