# How it works — message contract and transport

## Message contract (watch ↔ companion)

All payloads are Monkey C dictionaries serialized over the Connect IQ app-message channel.

### Watch → phone

Run a script:

```
{ "action" => "run", "id" => "lights", "name" => "Lights" }
```

Request the script list:

```
{ "action" => "list" }
```

### Phone → watch

Deliver the script list (`scripts` format below):

```
{ "action" => "list", "scripts" => "Lights|lights;Coffee maker|coffee" }
```

Report a script result:

```
{ "action" => "script_result", "id" => "lights", "status" => "started", "message" => "optional text" }
```

## Script list format

`Display Name|script_id` pairs joined by `;`, max 16 entries (Connect IQ `Menu.MAX_SIZE`):

```
Lights|lights;Coffee maker|coffee;Garage door|garage
```

The `script_id` is what Automate receives in the `id` extra and what you use to route to the right fiber.

Sources of the list, in order of precedence while the app runs:

1. A `list` message pushed from the phone (Automate → companion → watch).
2. The `scripts` app property (set in Garmin Connect, defaults baked in `watchapp/resources/properties/properties.xml`).
3. The hardcoded fallback in `ScriptStore.mc`.

## Android broadcast contract (companion ↔ Automate)

| Direction | Action | Extras |
|---|---|---|
| companion → Automate | `org.scriptbridge.RUN_SCRIPT` | `id` (String), `name` (String) |
| Automate → companion | `org.scriptbridge.SET_SCRIPTS` | `scripts` (String, list format above) |
| Automate → companion | `org.scriptbridge.SCRIPT_RESULT` | `id` (String), `status` (String), `message` (String) |

## Transport reality check: Gadgetbridge

Verified against the Gadgetbridge codebase (2026-12):

- The Garmin protocol layer (`app/src/main/java/nodomain/freeyourgadget/gadgetbridge/service/devices/garmin/messages/`) contains only these GFDI message types: auth, configuration, time, file transfer, FIT data, music control, notifications, weather, find phone, device settings, protobuf, system events. **There is no Connect IQ app-message handler**, so `Communications.transmit()` from any CIQ app has no receiver in Gadgetbridge.
- There is no Fenix 3 HR coordinator (`devices/garmin/watches/fenix/` starts at Fenix 5); the [device list](https://gadgetbridge.org/gadgets/wearables/garmin/) confirms it.

What Gadgetbridge **can** do on supported devices, and what this project uses it for:

- **Intent API (incoming)**: other apps can trigger Gadgetbridge actions via broadcasts ([docs](https://gadgetbridge.org/internals/automations/intents/)). Used as an optional watch feedback channel: Automate can send `nodomain.freeyourgadget.gadgetbridge.command.DEBUG_SEND_NOTIFICATION` (enable *Intent API → Allow debug commands* in Gadgetbridge settings) to show a status notification on the watch.
- **Intent API (outgoing)**: Gadgetbridge broadcasts device events that Automate can listen to (Bluetooth connect/disconnect, notifications, etc.).

When Gadgetbridge gains CIQ app messaging, only the companion's role changes (Gadgetbridge would broadcast `RUN_SCRIPT` directly); the watch app and Automate fibers stay unchanged, because `PhoneLink.mc` wraps all transport calls.

## Fenix 3 HR notes

- Connect IQ support was added by firmware update; update the watch to the latest firmware before sideloading.
- The Communications module is supported on this device since API 1.0.0 ([device reference](https://developer.garmin.com/connect-iq/api-docs/Toybox/Communications.html)); `PhoneAppMessage` requires API 1.4.0, which is this app's `minSdkVersion`.
- The classic `WatchUi.Menu` / `MenuInputDelegate` API is used (supported since 1.0.0), because newer `Menu2` is not available on this device.
