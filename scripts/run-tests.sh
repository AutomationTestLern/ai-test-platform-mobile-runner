#!/usr/bin/env bash
# Запускается внутри android-emulator-runner: эмулятор уже загружен.
set -euo pipefail

cd "$GITHUB_WORKSPACE"
APK="$GITHUB_WORKSPACE/mobile/android/app/build/outputs/apk/release/app-release.apk"
ls -lh "$APK"

appium --log-level warn > appium.log 2>&1 &
APPIUM_PID=$!

for _ in $(seq 1 30); do
  curl -sf http://127.0.0.1:4723/status > /dev/null && break
  sleep 2
done
curl -sf http://127.0.0.1:4723/status > /dev/null || { echo "Appium не поднялся"; cat appium.log; exit 1; }

cd tests
export API_BASE_URL="$API_URL"
export APPIUM_SERVER_URL="http://127.0.0.1:4723"
export MOBILE_APP_PATH="$APK"

set +e
# shellcheck disable=SC2086
pytest -m mobile tests/mobile $PYTEST_ARGS
code=$?
set -e

kill "$APPIUM_PID" 2>/dev/null || true
exit "$code"

