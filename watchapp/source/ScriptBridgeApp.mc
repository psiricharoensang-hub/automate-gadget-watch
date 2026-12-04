using Toybox.Application;
using Toybox.Lang;
using Toybox.WatchUi;

class ScriptBridgeApp extends Application.AppBase {

    public static var lastStatus = "Ready";

    function initialize() {
        AppBase.initialize();
        ScriptStore.load();
    }

    function getInitialView() {
        return [new HomeView(), new HomeDelegate()];
    }

    function onStart(state as Dictionary or Null) as Void {
        PhoneLink.initialize();
        PhoneLink.requestScriptList();
    }

    function onStop(state as Dictionary or Null) as Void {
        PhoneLink.shutdown();
    }
}
