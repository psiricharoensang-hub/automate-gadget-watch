# Companion app — build and install

The companion app is the bridge between the Connect IQ message channel (transported by **Garmin Connect Mobile**) and Android broadcasts consumed by Automate.

## Prerequisites

- Android Studio (or Gradle 8+ with the Android SDK, API 34)
- **Garmin Connect Mobile installed and signed in** — it is the transport for CIQ app messages; the companion talks to it through Garmin's [ciq-companion-app-sdk](https://github.com/garmin/connectiq-android-sdk) (pulled from Maven Central by the build)
- The watch paired to Garmin Connect Mobile (see the BLE single-connection note in the README)

## Build

```bash
cd companion
gradle assembleDebug
```

Output: `app/build/outputs/apk/debug/app-debug.apk`. Install and open it once so it registers with the SDK:

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

The app shows the connection status (`Registered: <watch name>`) and the current script list.

## What it does

- Registers for app messages from watch app id `b7e4c0d2-9f3a-4e8b-8a1c-5d6f7e8a9b0c` (`WATCH_APP_ID` in `BridgeApplication.java` — keep in sync with `watchapp/manifest.xml`).
- On `{action: run, id, name}` from the watch -> broadcasts **`org.scriptbridge.RUN_SCRIPT`** with extras `id` and `name` (Automate listens for this).
- On **`org.scriptbridge.SET_SCRIPTS`** broadcast (from Automate) with extra `scripts` -> stores the list and pushes it to the watch.
- On **`org.scriptbridge.SCRIPT_RESULT`** broadcast (from Automate) with extras `id`, `status`, `message` -> forwards it to the watch as `{action: script_result, ...}`.
- On `{action: list}` from the watch -> replies with the stored list.

## Changing the script list from Automate

Send a broadcast (Automate block *Broadcast send* / `adb shell am broadcast`):

```bash
adb shell am broadcast -a org.scriptbridge.SET_SCRIPTS \
  -e scripts "Lights|lights;Coffee maker|coffee;Garage door|garage"
```

The watch menu updates the next time it opens the menu (it also refreshes on app start by asking the phone for the list).

## Keep-alive note

Android may kill background apps. For reliability, open the companion app after reboot, or set it to *unrestricted* battery (Android 8+: Settings -> App -> Battery). Garmin Connect Mobile must also stay connected to the watch.
