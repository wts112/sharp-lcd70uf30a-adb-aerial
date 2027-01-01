#!/usr/bin/env bash
# 安装/重开 Aerial Lite 并设为默认主屏幕的辅助脚本
set -euo pipefail
TV="${TV:-192.168.10.10}"
S="$TV:5555"
APK="$(cd "$(dirname "$0")/.." && pwd)/apps/aerial-lite.apk"
adb -s "$S" install -r "$APK"
adb -s "$S" shell pm grant app.orchard.tv.lite android.permission.WRITE_SECURE_SETTINGS || true
adb -s "$S" shell am start -n app.orchard.tv.lite/.HomeActivity
echo "若要设为默认桌面：打开原生设置 → 主屏幕 → 选 Aerial Lite"
echo "  adb -s $S shell am start -n com.android.settings/.Settings"
