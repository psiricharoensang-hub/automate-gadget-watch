using Toybox.Lang;
using Toybox.WatchUi;

class ScriptMenuDelegate extends WatchUi.MenuInputDelegate {

    public static const SYMS = [
        :s0, :s1, :s2, :s3, :s4, :s5, :s6, :s7,
        :s8, :s9, :s10, :s11, :s12, :s13, :s14, :s15
    ];

    function initialize() {
        MenuInputDelegate.initialize();
    }

    function onMenuItem(item as Lang.Symbol) as Void {
        var idx = -1;
        for (var i = 0; i < SYMS.size(); i += 1) {
            if (item == SYMS[i]) {
                idx = i;
                break;
            }
        }
        if (idx < 0 || idx >= ScriptStore.ids.size()) {
            return;
        }
        var name = ScriptStore.names[idx] as String;
        var id = ScriptStore.ids[idx] as String;
        var statusView = new StatusView(name);
        WatchUi.pushView(statusView, new StatusDelegate(), WatchUi.SLIDE_IMMEDIATE);
        PhoneLink.sendRun(id, name, statusView);
    }
}
