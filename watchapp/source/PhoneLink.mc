using Toybox.Communications;
using Toybox.Lang;
using Toybox.Timer;

class SendListener extends Communications.ConnectionListener {

    public var mOwner as Object or Null;

    function initialize(owner as Object or Null) {
        ConnectionListener.initialize();
        mOwner = owner;
    }

    function onComplete(data as Lang.Object or Null, responseCode as Lang.Number or Null) as Void {
        if (mOwner != null) {
            mOwner.onSent();
        }
    }

    function onError(data as Lang.Object or Null, responseCode as Lang.Number or Null) as Void {
        if (mOwner != null) {
            mOwner.onSendFailed(responseCode);
        }
    }
}

class PhoneLink {

    public static const REQUEST_TIMEOUT_MS = 10000;

    private static var timer = null;
    private static var callback as Object or Null = null;

    public static function initialize() as Void {
        Communications.registerForPhoneAppMessages(method(:onPhoneMessage));
        timer = new Timer.Timer();
    }

    public static function shutdown() as Void {
        if (timer != null) {
            timer.stop();
        }
        callback = null;
    }

    public static function sendRun(id as String, name as String, cb as Object or Null) as Void {
        callback = cb;
        var payload = {
            "action" => "run",
            "id" => id,
            "name" => name
        };
        Communications.transmit(payload, null, new SendListener(null));
        armTimeout();
    }

    public static function requestScriptList() as Void {
        Communications.transmit({"action" => "list"}, null, new SendListener(null));
    }

    public static function sendToPhone(payload as Dictionary) as Void {
        Communications.transmit(payload, null, new SendListener(null));
    }

    private static function armTimeout() as Void {
        if (timer == null) {
            timer = new Timer.Timer();
        }
        timer.stop();
        timer.start(method(:onTimeout), REQUEST_TIMEOUT_MS, false);
    }

    private static function onTimeout(params) as Void {
        if (callback != null) {
            callback.onStatus("No response from phone");
            callback = null;
        }
    }

    private static function onPhoneMessage(msg) as Void {
        var data = null;
        if (msg instanceof Lang.Dictionary) {
            data = msg;
        } else if (msg instanceof Communications.PhoneAppMessage) {
            data = msg.data;
        } else if (msg has :data) {
            data = msg.data;
        }
        if (data == null || !(data instanceof Lang.Dictionary)) {
            return;
        }
        var action = data.get("action");
        if (action == null || !(action instanceof Lang.String)) {
            return;
        }
        if (action.equals("list")) {
            var scripts = data.get("scripts");
            if (scripts instanceof Lang.String) {
                ScriptStore.parse(scripts);
            }
        } else if (action.equals("script_result")) {
            handleScriptResult(data);
        }
    }

    private static function handleScriptResult(data as Dictionary) as Void {
        var status = data.get("status");
        var message = data.get("message");
        var text = "Phone: " + (status instanceof Lang.String ? status : "unknown");
        if (message instanceof Lang.String) {
            text = text + " " + message;
        }
        ScriptBridgeApp.lastStatus = text;
        if (callback != null) {
            callback.onStatus(text);
            callback = null;
        }
    }
}
