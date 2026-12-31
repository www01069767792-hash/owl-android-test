#!/usr/bin/env bash
set -x
adb shell getprop ro.build.version.sdk
adb install -r android/WORLD_OPEN_CITY.apk
adb logcat -c || true
( adb logcat -b all -v time > logcat-full.txt ) &
LOGCAT_PID=$!
adb shell settings put secure immersive_mode_confirmations confirmed || true
adb shell monkey -p com.worldopencity.app -c android.intent.category.LAUNCHER 1
for i in 1 2 3 4 5 6 7 8 9 10; do
  sleep 15
  adb exec-out screencap -p > shot_$i.png || true
  echo "--- shot $i ---"
  adb shell dumpsys window | grep -E "mCurrentFocus" | head -1 || true
  adb shell pidof com.worldopencity.app || echo "process gone"
  adb shell dumpsys meminfo com.worldopencity.app | grep -E "TOTAL|Java Heap" | head -2 || true
done
kill $LOGCAT_PID || true
adb logcat -d -b crash > crash.txt || true
adb logcat -d -b all -v time > logcat-tail.txt || true
adb shell dumpsys meminfo com.worldopencity.app > meminfo.txt 2>&1 || true
