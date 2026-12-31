#!/usr/bin/env bash
set -x
adb install -r android/OWL-test.apk
adb logcat -c || true
( adb logcat -b all -v time > logcat-full.txt ) &
LOGCAT_PID=$!
adb shell settings put secure immersive_mode_confirmations confirmed || true
adb shell monkey -p com.alialkhalik.openworldlife -c android.intent.category.LAUNCHER 1
sleep 25
adb exec-out screencap -p > shot_menu.png || true
adb shell pidof com.alialkhalik.openworldlife || echo "PROCESS GONE after menu"
adb shell input tap 789 430
sleep 12
adb exec-out screencap -p > shot_game1.png || true
sleep 12
adb exec-out screencap -p > shot_game2.png || true
sleep 12
adb exec-out screencap -p > shot_game3.png || true
adb shell pidof com.alialkhalik.openworldlife || echo "PROCESS GONE after game"
adb shell dumpsys window | grep -E "mCurrentFocus" | head -1 || true
kill $LOGCAT_PID || true
adb logcat -d -b crash > crash.txt || true
adb logcat -d -b all -v time > logcat-tail.txt || true
