# ScriptBridge

Run pre-selected **Automate** (LlamaLab) scripts on your Android phone from a **Garmin Fenix 3 HR**. The watch shows the list of pre-selected scripts, you pick one, and the script runs on the phone. Phone-to-watch feedback (list updates, script results) is also supported.

## What works with your setup — read this first

Your watch is paired through **Gadgetbridge**. After checking the current Gadgetbridge source and documentation, two hard constraints apply today:

1. **Gadgetbridge has no Connect IQ app-message support.** Its Garmin protocol implementation ([garmin/messages](https://github.com/Freeyourgadget/Gadgetbridge/tree/master/app/src/main/java/nodomain/freeyourgadget/gadgetbridge/service/devices/garmin/messages)) implements music control, notifications, weather, find-phone, FIT sync, etc. — but nothing that routes a Connect IQ app's `Communications.transmit()` payload to another Android app. Those messages are only delivered to a **companion app** through **Garmin Connect Mobile**.
2. **The Fenix 3 HR is not a supported profile** in Gadgetbridge ([supported Garmin devices](https://gadgetbridge.org/gadgets/wearables/garmin/)); the oldest supported Fenix is the Fenix 5.

So with *only* Gadgetbridge installed, a Connect IQ app cannot push triggers to Automate. ScriptBridge is therefore built with the transport isolated so it works today with the official bridge, and will work through Gadgetbridge the day it gains CIQ messaging — without touching the watch app or your Automate fibers.

### Two ways to run it end-to-end

| Path | Transport | Status |
|---|---|---|
| A (recommended) | **Garmin Connect Mobile** + the included **ScriptBridge Companion** app | Works today |
| B | Gadgetbridge | Blocked on Gadgetbridge implementing CIQ app messages (feature request upstream) |

Note: a Garmin watch holds **one** BLE connection. To use path A, let Garmin Connect Mobile own the connection (disable the Gadgetbridge connection for the watch while using ScriptBridge). You can keep Gadgetbridge for everything else it does on other devices; for the watch feedback channel over Gadgetbridge see [04-automate.md](docs/04-automate.md).

## How it works

```
Fenix 3 HR (Connect IQ app)          Phone                                Automate
+-------------------------+   BLE   +--------------------------+         +------------------+
| menu of pre-selected    | ------> | Garmin Connect Mobile    | ------> | Broadcast receive|
| scripts (properties or  |         | (CIQ message transport)  |         | RUN_SCRIPT       |
| pushed from Automate)   |         +--------------------------+         |   | Fiber start  |
|                         |         +--------------------------+         |   v              |
| status + result display | <------ | ScriptBridge Companion   | <-----  | script fibers    |
+-------------------------+         | (rebroadcasts as intents)|         +------------------+
                                    +--------------------------+
```

- **Watch app** (`watchapp/`, Monkey C, API 1.4.0, product `fenix3hr`): home screen → START → scrollable menu of pre-selected scripts → select → trigger sent → status shown ("Sending…", "Sent to phone", phone ack, or error/timeout).
- **Script list**: pre-selected via the `scripts` property (editable in Garmin Connect settings, defaults in `resources/properties/properties.xml`). Automate (or any app) can also push a live list to the watch via the companion (`SET_SCRIPTS` intent).
- **Companion app** (`companion/`, Java, Garmin [ciq-companion-app-sdk](https://github.com/garmin/connectiq-android-sdk)): receives watch messages, broadcasts `org.scriptbridge.RUN_SCRIPT` (extras: `id`, `name`) that Automate listens for; forwards `script_result` broadcasts back to the watch; pushes the script list to the watch.
- **Automate**: one small receiver fiber routes `RUN_SCRIPT` to your script fibers via *Fiber start*. Recipe in [docs/04-automate.md](docs/04-automate.md).

## Repository layout

```
watchapp/      Connect IQ app for the Fenix 3 HR (Monkey C)
companion/     Android companion bridge (Gradle project)
docs/          setup guides, message contract, Gadgetbridge analysis
```

## Quick start

1. Build and install the watch app — [docs/02-watch-app.md](docs/02-watch-app.md)
2. Build and install the companion app (requires Garmin Connect Mobile on the phone) — [docs/03-companion-app.md](docs/03-companion-app.md)
3. Build the Automate receiver fiber — [docs/04-automate.md](docs/04-automate.md)
4. Protocol/contract details and the Gadgetbridge constraint — [docs/01-how-it-works.md](docs/01-how-it-works.md)

## References

- [Connect IQ Communications API](https://developer.garmin.com/connect-iq/api-docs/Toybox/Communications.html) (supported on Fenix 3 HR since API 1.0.0)
- [Connect IQ Mobile SDK for Android](https://github.com/garmin/connectiq-android-sdk)
- [Gadgetbridge Intent API](https://gadgetbridge.org/internals/automations/intents/)
- [Gadgetbridge supported Garmin devices](https://gadgetbridge.org/gadgets/wearables/garmin/)
