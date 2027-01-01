# 夏普 LCD-70UF30A 电视：开启 ADB → 装 Aerial Lite 桌面

> 2027-01-01 ~ 2027-01-02 实测记录。电视 IP `192.168.10.10`，全程用 macOS 上的 adb 37.0.1 操作。

## 设备

| 项 | 值 |
|---|---|
| 型号 | 夏普 LCD-70UF30A（2016-05 产，南京夏普） |
| 平台 | HiSilicon Hi3751（`bigfish`，`init.hi3751.rc` / `fstab.bigfish`） |
| 系统 | Android 4.4.2（SDK 19，`KOT49H release-keys`） |
| 分辨率 | `wm size` 1920x1080；截图帧缓冲 3840x2160（4K 面板） |
| 网络 | 有线 `192.168.10.10`，MAC `24:31:84:29:DC:AA`，mDNS 名 `android-41dd1a10cbc45079` |
| 系统设置 | 夏普定制 `com.sharp.settings`（蓝色菜单，**没有开发者选项**） |

## 一、一开始为什么 adb 连不上

- `adb connect 192.168.10.10:5555` → `Connection refused`（5555 端口没开）
- 端口扫描 22/80/443/445/5037/5555/5556/7547/8080 等全关
- 电视设置里翻不到「开发者选项」：夏普把入口去掉了
- 系统里其实有原生 `com.android.settings`（能看到 `开发者选项 / Settings$DevelopmentSettingsActivity`），但**不允许外部程序启动**
  （QuickShortcutMaker 点「启动」提示"这项活动并没有从这个程序启动的功能"）→ 见 `images/03-*.jpg`
- `com.sharp.settings` 只有 `MainUiActivity`、对比度、WideMode、DeviceAdminAdd 四个页面，也没有开发者入口

## 二、开启 ADB：走 HiSilicon 工厂菜单

1. U 盘装 **QuickShortcutMaker 2.4.0**（`tools/QuickShortcutMaker_2.4.0.apk`，MD5 `513eb93fb7c2a5bec09d24e547b1a516`）
   - 装之前：夏普设置 → 应用管理 → **允许未知来源 = 是**
   - U 盘（FAT32）→ 首页 → 媒体库 → U盘管理 → 点 APK → 安装
2. QuickShortcutMaker → **活动** 页签 → 搜 `Factory` → 点 `FactoryAdjust`（`com.android.FactoryAdjust/.FactoryActivity`）→ **启动**
   - 该 APK 自带 LAUNCHER 图标，所以装完 Aerial Lite 后桌面上也有它的磁贴，平时可以直接进
3. 进入绿色/黄色 **工厂 INFO 页**（`Main Version: HISI_China v1.10`，`PANEL Version: SHARP_UHD`）—— `images/02-*.jpg`
4. 把 **`CTS SETTINGS` 从 OFF 切成 ON**
   - 没开时点 `Android Setting` 会提示：`Please Open CTS Setting First`（`images/05-*.jpg`）
   - 状态提示：`ADB and Google Setting are CLOSED`（`images/04-*.jpg`），开 CTS 后就是 ADB + Google 设置一起打开
   - **遥控器实测顺序**：进工厂/工程菜单后按确认 → 按「频道减」把光标移到 CTS → 按「右键」把它打开 → 再移到 `Android Setting` 确认 → 进入原生设置页
5. `Android Setting` → 原生 **设置 → 开发者选项 → 勾选 USB 调试**（`images/09-*.jpg`）
6. 电脑上：

```bash
adb connect 192.168.10.10:5555
# connected to 192.168.10.10:5555
adb devices -l
# 192.168.10.10:5555  device  product:lcd_uf30a model:LCD_UF30A device:lcd_uf30a
```

实测设备信息：

```
ro.product.model=LCD-UF30A   ro.product.manufacturer=SHARP
ro.build.version.release=4.4.2   ro.build.version.sdk=19
ro.build.display.id=KOT49H release-keys
adb shell id  →  uid=2000(shell)（没有 root）
```

### 注意

- **`CTS SETTINGS` 切回 OFF 会把 ADB 一起关掉**；要留 ADB 就保持 ON。
- 工厂页里的 `BMode`、`LOCK SCREEN`、`Audio Setting`、`AudioSetting` 等**都不要动**。
- 电视重启后 USB 调试一般保持；若断了，重新走 `FactoryAdjust → CTS → Android Setting` 看一眼。

## 三、装 Aerial Lite（tvOS 风格桌面）

项目：[pengchujin/aerial-tv](https://github.com/pengchujin/aerial-tv)

- 主程序 `app` 模块 `minSdk = 21`（Android 5.0+），**这台 4.4.2 装不上**
- `lite` 模块 `minSdk = 14`：**Aerial Lite**，就是 4.0–4.4 的版本（release v2.41 里的 `aerial-lite.apk`，包名 `app.orchard.tv.lite`，versionName 1.59 / versionCode 61）
- 官方安装脚本 `tools/install.sh` 检测到 SDK < 21 也会自动改走 Lite

手动手动安装（实际做法）：

```bash
# 下载（官网，1,026,919 字节）
curl -fL -o aerial-lite.apk https://aerial.qust.me/download/aerial-lite.apk
# 或者：https://github.com/pengchujin/aerial-tv/releases/latest/download/aerial-lite.apk
# sha256: bd9d61d4164f4f31c842e7a07d0228cfedd190c24253f367cda8e267ff03afb9

adb -s 192.168.10.10:5555 install -r aerial-lite.apk
adb -s 192.168.10.10:5555 shell pm grant app.orchard.tv.lite android.permission.WRITE_SECURE_SETTINGS
adb -s 192.168.10.10:5555 shell am start -n app.orchard.tv.lite/.HomeActivity
```

实测 `dumpsys window`：`mCurrentFocus=... app.orchard.tv.lite.HomeActivity`，画面见 `images/07-*.jpg`。

### 设为默认桌面

夏普固件把 HOME 钉死在 `com.sharp.launcher/.ui.SharpLauncher`（`mAlways=true`），直接按 Home 不会弹选择框，只会回夏普桌面。可行做法：

```bash
# 打开原生设置（adb shell 有权限直接起）
adb -s 192.168.10.10:5555 shell am start -n com.android.settings/.Settings
```

遥控器：`主屏幕` → 选中 **Aerial Lite** 的圆圈 → 确认（`images/08-*.jpg`）。
之后按 Home 实测落在 `app.orchard.tv.lite/.HomeActivity`。

> 坑：列表里第一项是夏普 Launcher，第二项是「轻桌面」，第三项才是 Aerial Lite；多按/少按一下就会选成轻桌面。

## 四、本地环境（macOS）

- `adb`：`/opt/homebrew/bin/adb`（37.0.1）
- Android SDK：`~/Library/Android/sdk`（`platforms/android-36`、`build-tools/36.0.0`、platform-tools、ndk、cmake）
- JDK：机器上只有 **JDK 26**；要从源码编译本项目还需要 **JDK 17**（Gradle 8.14.3 + AGP 8.12 + Kotlin 2.2.10）—— 本次没从源码编，用的是 release 包
- 这台机器 `git clone github.com` 很慢/卡住，源码文件是用 GitHub API 拉的；Release/官网 APK 走 `aerial.qust.me` 更快

## 五、文件

```
apps/aerial-lite.apk                  Aerial Lite 1.59（来自 release v2.41 官网副本）
tools/QuickShortcutMaker_2.4.0.apk    用来拉起工厂菜单的快捷方式工具
images/01-tv-network-info.jpg         电视 网络信息 页（改之前的状态）
images/02-factory-info-yellow.jpg     FactoryAdjust 工厂 INFO 页
images/03-quickshortcutmaker-launch-denied.jpg  外部启动开发者选项被拒
images/04-cts-off-toast.jpg           CTS 关着时的提示
images/05-please-open-cts-first.jpg   点 Android Setting 提示先开 CTS
images/06-native-settings-main.jpg    原生设置主界面（adb shell 拉起）
images/07-aerial-lite-home.jpg        Aerial Lite 桌面截图
images/08-home-chooser.jpg            主屏幕 选择列表
images/09-developer-options-usb-debug.jpg  开发者选项 / USB 调试
scripts/connect.sh                    一键 connect + 设备信息
scripts/install-aerial-lite.sh        一键安装/重启 Aerial Lite
```

## 参考

- https://github.com/pengchujin/aerial-tv （`docs/LITE.md` 讲 Lite 的能力边界：不支持航拍动态壁纸，但屏保支持 Apple 航拍）
- https://aerial.qust.me/download/aerial-lite.apk
- 夏普同代机型开 ADB 的社区记录（ASettings.apk / 工厂菜单等）：ZNDS 论坛相关帖
