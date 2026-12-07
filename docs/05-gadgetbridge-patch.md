# Running ScriptBridge with Gadgetbridge (no Garmin Connect Mobile)

A small patch to Gadgetbridge makes it forward messages from the ScriptBridge
watch app to Android broadcasts, which Automate can catch. With it, the full
loop works with **no Garmin Connect Mobile and no companion app**:

```
Fenix 3 HR (Connect IQ app)            Phone                                    Automate
+--------------------------+          +----------------------------------+     +--------------------+
| menu of pre-selected     |   BLE    | Patched Gadgetbridge             |     | Receive broadcast  |
| scripts -> pick one      | -------> |  watch app message decrypted     | --> | WATCH_APP_MESSAGE  |
|                          |          |  -> broadcast WATCH_APP_MESSAGE  |     |  | jsonParse       |
| status / result display  | <------- |  <- SEND_WATCH_APP_MESSAGE       | <-- |  v Fiber start     |
+--------------------------+          +----------------------------------+     +--------------------+
```

* **Watch → phone**: the watch app's `Communications.transmit()` payload is
  decrypted by Gadgetbridge's `GarminWatchAppCommunicator` and re-broadcast as
  `org.scriptbridge.WATCH_APP_MESSAGE` (extras: `app` = watch app UUID,
  `payload` = JSON string).
* **Phone → watch (replies/status)**: uses *stock* Gadgetbridge — the
  `SEND_WATCH_APP_MESSAGE` Intent API action (Extras: `device`, `appId`,
  `payload`). Enable it per device: *Device specific settings → Developer
  settings → Intent API → Allow messages to watch apps*.

## 1. The patch

`gadgetbridge-patch/0001-Garmin-Forward-ScriptBridge-watch-app-messages-as-br.patch`

Two changes against current Gadgetbridge master (tested against commit
`87c7c32a6a4aa63b61d88aa817d1063eef656ea7`):

1. **New file** `service/devices/garmin/watchapps/ScriptBridgeApp.java` — a
   `GarminWatchApp` subclass for the ScriptBridge app UUID
   (`b7e4c0d2-9f3a-4e8b-8a1c-5d6f7e8a9b0c`) whose `onMessage()` broadcasts the
   payload.
2. **`GarminSupport.java`** — registers it in the `watchApps` map (the map that
   previously only contained Gadgetbridge's built-in Navigation and Loyalty
   Cards companion apps; messages from unregistered UUIDs were dropped).

Why this works: Gadgetbridge already fully implements the watch→phone CIQ
app-message channel (session open initiated by the watch, XXTEA key exchange,
chunked transfer, CRC, JSON decode). The only reason messages were lost was the
two-UUID whitelist.

> If Gadgetbridge's master has moved on, the same two edits apply by hand in
> minutes: create the `ScriptBridgeApp` class and add it to the `watchApps`
> map in `GarminSupport.java`.

## 2. Build the patched Gadgetbridge

Prerequisites: Android Studio (or Android SDK + JDK 17), Git.

```bash
git clone https://codeberg.org/Freeyourgadget/Gadgetbridge.git
cd Gadgetbridge
git apply /path/to/0001-Garmin-Forward-ScriptBridge-watch-app-messages-as-br.patch
```

Then either open the project in Android Studio and press *Run*, or:

```bash
./gradlew assembleMainlineDebug
# APK: app/build/outputs/apk/mainline/debug/app-mainline-debug.apk
```

**Important — replacing your installed Gadgetbridge.** The debug build uses the
same package name (`nodomain.freeyourgadget.gadgetbridge`) as the F-Droid
mainline release, so it *replaces* it and device pairings/preferences are lost.
Before installing, back up your Gadgetbridge data (sidebar → *Export
preferences* / *Database export*). If you would rather keep both, rename the
`applicationId` in `app/build.gradle` (e.g. to
`nodomain.freeyourgadget.gadgetbridge.scriptbridge`) and re-pair the watch in
the new app.

Re-pair the watch if needed (the Fenix 3 HR profile now exists in Gadgetbridge;
it is marked experimental — enable *Settings → Developer options → untested
features* if pairing refuses).

## 3. Gadgetbridge settings

1. Connect the Fenix 3 HR to the patched Gadgetbridge (and make sure Garmin
   Connect Mobile is **not** holding the connection — force-stop it if in
   doubt; a watch serves one BLE client at a time).
2. For watch feedback (status/results back to the watch): *Device specific
   settings → Developer settings → Intent API → Allow messages to watch apps*.
3. Optionally enable the global *Settings → Developer options → Intent API*.

## 4. Automate fiber

1. **Receive broadcast** block — set *Action* to expression mode and enter
   `"org.scriptbridge.WATCH_APP_MESSAGE"` (with quotes).
2. The broadcast extra `payload` is available as a variable. Parse it:
   `jsonParse(payload)` → dictionary with `action`, `id`, `name`.
3. *Expression true?* `action = "run"` → **Fiber start** your script fiber,
   passing `id`/`name` (same dispatch pattern as `docs/04-automate.md`).
4. Optional — send status back to the watch with a **Send broadcast** block:
   * Action: `nodomain.freeyourgadget.gadgetbridge.command.SEND_WATCH_APP_MESSAGE`
   * Extras: `device` = your watch's MAC, `appId` = `b7e4c0d2-9f3a-4e8b-8a1c-5d6f7e8a9b0c`,
     `payload` = e.g.
     `{"action":"script_result","id":"lights","status":"ok","message":"Done"}`

## 5. Testing without the watch

Fire the broadcast by hand (Automate fiber should trigger):

```bash
adb shell am broadcast \
  -a org.scriptbridge.WATCH_APP_MESSAGE \
  --es app "b7e4c0d2-9f3a-4e8b-8a1c-5d6f7e8a9b0c" \
  --es payload '{"action":"run","id":"lights","name":"Lights"}'
```

And test the reply channel to the watch (status should appear in the app):

```bash
adb shell am broadcast \
  -a nodomain.freeyourgadget.gadgetbridge.command.SEND_WATCH_APP_MESSAGE \
  --es device "XX:XX:XX:XX:XX:XX" \
  --es appId "b7e4c0d2-9f3a-4e8b-8a1c-5d6f7e8a9b0c" \
  --es payload '{"action":"script_result","id":"lights","status":"ok","message":"Done"}' \
  -p nodomain.freeyourgadget.gadgetbridge
```

## 6. Troubleshooting

Watch the Gadgetbridge logs while pressing a button in the watch app:

```bash
adb logcat | grep -E "ScriptBridge|WatchApp|onWatchAppMessage"
```

| Symptom | Meaning / fix |
|---|---|
| `Message from unknown watch app` | Patch not applied / app UUID mismatch — check the UUID in `manifest.xml` matches `ScriptBridgeApp.SCRIPT_BRIDGE_APP_UUID` |
| `Watch App service not found` | The CIQ GATT service was not discovered — reconnect the watch; on the Fenix 3 HR this is the same service Garmin Connect used, so it should appear |
| Watch shows "Sending…" then timeout | Another app (Garmin Connect Mobile) holds the BLE link — disconnect it and reconnect in Gadgetbridge |
| Broadcast arrives, Automate silent | Action string must match exactly, including quotes in expression mode; keep Automate's background restriction off |
| Pairing/connection drops | Fenix 3 HR support is experimental (Gadgetbridge issue #4480) — reconnect; reports upstream help |
