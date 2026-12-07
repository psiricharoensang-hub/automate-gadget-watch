# ScriptBridge

Run pre-selected **Automate** (LlamaLab) scripts on your Android phone from a **Garmin Fenix 3 HR**. The watch shows the list of pre-selected scripts, you pick one, and the script runs on the phone. Phone-to-watch feedback (list updates, script results) is also supported.

## What works with your setup — read this first

There are now **two working paths**, and the recommended one no longer needs Garmin Connect Mobile:

| Path | Transport | Status |
|---|---|---|
| **A (recommended)** | **Patched Gadgetbridge** — small patch forwards watch app messages as broadcasts | Works today, no Garmin Connect, no companion app — see [docs/05-gadgetbridge-patch.md](docs/05-gadgetbridge-patch.md) |
| B | **Garmin Connect Mobile** + the included **ScriptBridge Companion** app | Works today |
| C | Stock Gadgetbridge, unpatched | Blocked — Gadgetbridge receives CIQ app messages but only routes them to its two built-in companion apps; messages from other app UUIDs are dropped |

Notes from checking the **current** Gadgetbridge source (master `87c7c32`):

* The **Fenix 3 HR is now an official (experimental) profile** — `GarminFenix3HrCoordinator` (older docs listing only Fenix 5+ are outdated).
* Gadgetbridge **fully implements the watch→phone CIQ app-message channel** (session open, XXTEA key exchange, chunked transfer, JSON decode) via `GarminWatchAppCommunicator` — the messages are not lost at the transport level.
* They are dropped only by a hard-coded two-entry whitelist (`watchApps` map in `GarminSupport.java`). The patch in `gadgetbridge-patch/` registers ScriptBridge's UUID and re-broadcasts the payload to Automate (~30 lines).
* Replies to the watch (status/results) use the **stock** `SEND_WATCH_APP_MESSAGE` Intent API — no patch needed, just the per-device toggle.
* A Garmin watch holds **one** BLE connection: let exactly one app own it. With path A, keep Garmin Connect Mobile installed but disconnected (force-stop it if it grabs the link back).

So with *only* the patched Gadgetbridge installed, a Connect IQ app can push triggers to Automate. ScriptBridge keeps the transport isolated, so both paths work with the same watch app and the same Automate fibers.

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
watchapp/           Connect IQ app for the Fenix 3 HR (Monkey C)
companion/          Android companion bridge for the Garmin Connect path (Gradle project)
gadgetbridge-patch/ Patch that makes Gadgetbridge forward watch app messages to Automate
docs/               setup guides, message contract, Gadgetbridge analysis
```

## Quick start

1. Build and install the watch app — [docs/02-watch-app.md](docs/02-watch-app.md)
2. Pick a transport:
   * **Patched Gadgetbridge (recommended, no Garmin Connect)** — [docs/05-gadgetbridge-patch.md](docs/05-gadgetbridge-patch.md)
   * *Garmin Connect Mobile + companion app* — [docs/03-companion-app.md](docs/03-companion-app.md)
3. Build the Automate receiver fiber — [docs/04-automate.md](docs/04-automate.md) (for the Gadgetbridge path, see the fiber recipe in [docs/05-gadgetbridge-patch.md](docs/05-gadgetbridge-patch.md))
4. Protocol/contract details — [docs/01-how-it-works.md](docs/01-how-it-works.md)

## References

- [Connect IQ Communications API](https://developer.garmin.com/connect-iq/api-docs/Toybox/Communications.html) (supported on Fenix 3 HR since API 1.0.0)
- [Connect IQ Mobile SDK for Android](https://github.com/garmin/connectiq-android-sdk)
- [Gadgetbridge Intent API](https://gadgetbridge.org/internals/automations/intents/)
- [Gadgetbridge supported Garmin devices](https://gadgetbridge.org/gadgets/wearables/garmin/)
