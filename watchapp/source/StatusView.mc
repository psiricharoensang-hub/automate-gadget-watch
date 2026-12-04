using Toybox.Graphics;
using Toybox.Lang;
using Toybox.WatchUi;

class StatusView extends WatchUi.View {

    public var mTitle as String;
    public var mStatus as String;

    function initialize(title as String) {
        View.initialize();
        mTitle = title;
        mStatus = "Sending...";
    }

    function onSent() as Void {
        mStatus = "Sent to phone";
        WatchUi.requestUpdate();
    }

    function onSendFailed(code as Lang.Number or Null) as Void {
        mStatus = "Send failed";
        if (code != null) {
            mStatus = mStatus + " (" + code + ")";
        }
        ScriptBridgeApp.lastStatus = mStatus;
        WatchUi.requestUpdate();
    }

    function onStatus(status as String) as Void {
        mStatus = status;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        View.onUpdate(dc);
        dc.clear();
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.drawText(w / 2, h / 2 - 40, Graphics.FONT_MEDIUM, mTitle, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(w / 2, h / 2 + 10, Graphics.FONT_SMALL, mStatus, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(w / 2, h - 30, Graphics.FONT_TINY, "BACK: return", Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class StatusDelegate extends WatchUi.InputDelegate {

    function initialize() {
        InputDelegate.initialize();
    }

    function onKey(keyEvent as WatchUi.KeyEvent) as Boolean {
        if (keyEvent.getKey() == WatchUi.KEY_BACK) {
            WatchUi.popView();
            return true;
        }
        return false;
    }
}
