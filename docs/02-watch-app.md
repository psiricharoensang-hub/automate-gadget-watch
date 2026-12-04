# Watch app — build and install

## Prerequisites

- [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) (any 6.x/7.x release; it still contains the `fenix3hr` device definition)
- A developer signing key: in VS Code with the *Connect IQ* extension, run **Connect IQ: Create Developer Key** (creates `~/.Garmin/ConnectIQ/developer_key`), or `openssl` + `keytool` per the SDK docs
- Garmin Connect Mobile on the phone (sideloads CIQ apps to the watch over BLE)

## Build

From `watchapp/`:

```bash
monkeyc \
  -f monkey.jungle \
  -d fenix3hr \
  -s 1.4.0 \
  -w -y ~/.Garmin/ConnectIQ/developer_key \
  -o bin/scriptbridge.prg
```

Or with VS Code: open the `watchapp/` folder, select **fenix3hr** as the device target and **Run App → device**. The resulting `scriptbridge.prg` lands in `bin/`.

The manifest is already configured:

- product `fenix3hr`, `minSdkVersion 1.4.0`
- permission `Communications`
- app id `b7e4c0d2-9f3a-4e8b-8a1c-5d6f7e8a9b0c` — **must match `WATCH_APP_ID` in the companion app**

To support sibling devices (fenix3, fenix3chronos, d2bravo — same firmware family), add `<iq:product id="fenix3"/>` etc. to `manifest.xml` and rebuild per device.

## Install

- Garmin Connect Mobile → your device → **Connect IQ** → sideload the `.prg`, or
- drag the `.prg` onto the watch over USB via Garmin Express.

## Pre-select the scripts

Edit the default list in `watchapp/resources/properties/properties.xml`:

```xml
<property id="scripts" type="string">
    <value>Lights|lights;Coffee maker|coffee;Garage door|garage</value>
</property>
```

Format: `Display Name|script_id`, joined by `;`, max 16. The `script_id` is the routing key Automate receives. After changing defaults, rebuild.

You can also change the list at runtime without rebuilding: send it from Automate (`SET_SCRIPTS`, see [04-automate.md](04-automate.md)), or edit the property in Garmin Connect Mobile → device → Connect IQ → ScriptBridge → Settings.

## Using the app

1. Start **ScriptBridge** from the watch app list.
2. Press **START** → the menu of pre-selected scripts appears.
3. Select a script → status screen shows `Sending...` → `Sent to phone`, the phone's ack (e.g. `Phone: started`), or `Send failed (code)` / `No response from phone`.
4. BACK returns to the script menu.

If the phone never responds, check: Garmin Connect Mobile is connected to the watch, the companion app was opened at least once since boot, and the app id matches on both sides.
