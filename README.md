# KeyboardCornerRadius (Rootless)

轻量级 iOS 越狱插件，专门为键盘外层容器（含候选字/预测栏顶部区域、Safari 及第三方输入法外框）提供独立圆角调节，无额外复杂依赖。

## 编译方法（需要 Theos 环境）

1. 解压后进入 `KeyboardCornerRadius` 目录：
   ```bash
   cd KeyboardCornerRadius
   ```
2. 执行 rootless 打包：
   ```bash
   make package THEOS_PACKAGE_SCHEME=rootless
   ```
3. 编译完成后，在 `packages/` 目录下即可拿到 `.deb` 安装包，用 Sileo / Filza 安装并注销（Respring）即可。
