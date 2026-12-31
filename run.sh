#!/usr/bin/env bash
set -x
adb shell getprop ro.build.version.sdk
adb install -r android/OWL-test.apk
adb logcat -c || true
( adb logcat -b all -v time > logcat-full.txt ) &
LOGCAT_PID=$!
adb shell settings put secure immersive_mode_confirmations confirmed || true
adb shell monkey -p com.alialkhalik.openworldlife -c android.intent.category.LAUNCHER 1
sleep 20
adb shell input tap 789 430
sleep 20
for i in 1 2 3 4 5 6 7 8; do
  sleep 15
  adb exec-out screencap -p > shot_$i.png || true
  echo "--- shot $i ---"
  adb shell dumpsys window | grep -E "mCurrentFocus|mFocusedApp" | head -2 || true
  adb shell pidof com.alialkhalik.openworldlife || echo "process gone"
done
kill $LOGCAT_PID || true
adb logcat -d -b crash > crash.txt || true
adb logcat -d -b all -v time > logcat-tail.txt || true
adb shell dumpsys meminfo com.alialkhalik.openworldlife > meminfo.txt 2>&1 || true
