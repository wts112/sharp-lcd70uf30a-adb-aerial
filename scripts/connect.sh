#!/usr/bin/env bash
# 夏普 LCD-70UF30A: 连接电视并打印设备信息
set -euo pipefail
TV="${TV:-192.168.10.10}"
adb connect "$TV:5555"
adb devices -l
adb -s "$TV:5555" shell 'getprop ro.product.model; getprop ro.build.version.release; getprop ro.build.version.sdk; getprop ro.build.display.id'
