name: Build Bedrock LAN Relay
on:
  workflow_dispatch:
  push:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: 21
      - uses: actions/setup-go@v5
        with:
          go-version: "1.25"
      - uses: gradle/actions/setup-gradle@v4
      - name: Preparar o Android SDK
        run: |
          yes | "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" --licenses > /dev/null || true
          "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" "platforms;android-37" || true
      - name: Compilar o binario NetherNetProxy
        run: |
          export ANDROID_NDK_ROOT="${ANDROID_NDK_ROOT:-$ANDROID_NDK_LATEST_HOME}"
          export ANDROID_NDK_HOME="$ANDROID_NDK_ROOT"
          bash native/build.sh
      - name: Compilar o APK
        run: |
          if [ -f gradlew ]; then chmod +x gradlew && ./gradlew assembleRelease; else gradle assembleRelease; fi
      - uses: actions/upload-artifact@v4
        with:
          name: bedrock-lan-relay-apk
          path: app/build/outputs/apk/release/*.apk
