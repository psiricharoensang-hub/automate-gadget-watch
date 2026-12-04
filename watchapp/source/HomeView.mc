using Toybox.Graphics;
using Toybox.Lang;
using Toybox.WatchUi;

class HomeView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        View.onUpdate(dc);
        dc.clear();
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.drawText(w / 2, h / 2 - 40, Graphics.FONT_MEDIUM, "ScriptBridge", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(w / 2, h / 2 + 10, Graphics.FONT_SMALL, "START: scripts", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(w / 2, h / 2 + 45, Graphics.FONT_TINY, ScriptBridgeApp.lastStatus, Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class HomeDelegate extends WatchUi.InputDelegate {

    function initialize() {
        InputDelegate.initialize();
    }

    function onKey(keyEvent as WatchUi.KeyEvent) as Boolean {
        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_ENTER) {
            openMenu();
            return true;
        }
        return false;
    }

    private function openMenu() as Void {
        var menu = new WatchUi.Menu();
        menu.setTitle("Automate");
        var names = ScriptStore.names;
        var count = names.size();
        if (count > WatchUi.Menu.MAX_SIZE) {
            count = WatchUi.Menu.MAX_SIZE;
        }
        for (var i = 0; i < count; i += 1) {
            menu.addItem(names[i], ScriptMenuDelegate.SYMS[i]);
        }
        WatchUi.pushView(menu, new ScriptMenuDelegate(), WatchUi.SLIDE_IMMEDIATE);
    }
}
