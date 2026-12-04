# Automate — receiver fiber recipe

One small fiber receives the trigger from the watch (via the companion's broadcast) and starts the matching script fiber. Automate blocks referenced by their palette names.

## 1. Receiver fiber ("ScriptBridge Receiver")

1. Add block **Connectivity > Broadcast receive**.
   - *Allow manual launch*: yes
   - *Categories*: none
   - *Actions*: `org.scriptbridge.RUN_SCRIPT`
2. Add block **Flow > Expression true?** with expression that reads the extra (the broadcast is available as the incoming Bundle; in Automate the extras are exposed as `bundle()` or via the *Variables* of the block — simplest is to add **Connectivity > Broadcast receive** with *Include bundle* and read `bundle!id`):

   ```
   bundle!id != null
   ```
3. Route by script id. Two options:

   **Option A — one Fiber start per script** (clear, no naming convention):
   - **App > Fiber start** with *Fiber name* = `Lights Script`, gated by an *Expression true?* `bundle!id == "lights"`
   - Repeat per script id.

   **Option B — naming convention** (no per-script blocks):
   - **App > Fiber start** with *Fiber name* = `"script_" + bundle!id`
   - Name your Automate fibers `script_lights`, `script_coffee`, `script_garage`, ...

4. (Optional) After each script fiber starts, send the ack back to the watch:
   - **Connectivity > Broadcast send**:
     - *Action*: `org.scriptbridge.SCRIPT_RESULT`
     - *Extras*: `id` = `bundle!id`, `status` = `started`, `message` = `""`

## 2. Push the pre-selected script list to the watch

In any fiber (or a one-tap "sync" fiber):

- **Connectivity > Broadcast send**:
  - *Action*: `org.scriptbridge.SET_SCRIPTS`
  - *Extras*: `scripts` = `Lights|lights;Coffee maker|coffee;Garage door|garage`

The companion stores it and pushes it to the watch; the watch menu then shows exactly the scripts you pre-selected in Automate.

## 3. Optional: watch feedback through Gadgetbridge (supported devices only)

If the watch is connected via Gadgetbridge (not possible for the Fenix 3 HR today) or you want phone-side status on another Gadgetbridge-connected device, enable in Gadgetbridge: *Settings -> Intent API -> Allow debug commands*, then:

- **Connectivity > Broadcast send**:
  - *Action*: `nodomain.freeyourgadget.gadgetbridge.command.DEBUG_SEND_NOTIFICATION`
  - *Extras*: `sender` = `ScriptBridge`, `subject` = `Script triggered`, `body` = `bundle!name`
  - Target package: your Gadgetbridge package (e.g. `nodomain.freeyourgadget.gadgetbridge`)

Reference: [Gadgetbridge Intent API](https://gadgetbridge.org/internals/automations/intents/).

## 4. Testing without the watch

```bash
adb shell am broadcast -a org.scriptbridge.RUN_SCRIPT -e id lights -e name Lights
```

The receiver fiber should fire exactly as if the watch had sent it.
