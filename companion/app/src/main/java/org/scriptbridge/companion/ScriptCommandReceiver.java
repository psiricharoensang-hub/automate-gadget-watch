package org.scriptbridge.companion;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.util.Log;

import java.util.HashMap;
import java.util.Map;

public class ScriptCommandReceiver extends BroadcastReceiver {

    private static final String TAG = "ScriptBridge";
    public static final String ACTION_SET_SCRIPTS = "org.scriptbridge.SET_SCRIPTS";
    public static final String ACTION_SCRIPT_RESULT = "org.scriptbridge.SCRIPT_RESULT";
    private static final String PREFS = "scriptbridge";
    private static final String KEY_SCRIPTS = "scripts";

    public static String getStoredScripts(Context context) {
        SharedPreferences prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        return prefs.getString(KEY_SCRIPTS, "Lights|lights;Coffee maker|coffee;Garage door|garage;Radio|radio");
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        String action = intent.getAction();
        if (action == null) {
            return;
        }
        BridgeApplication app = (BridgeApplication) context.getApplicationContext();

        if (ACTION_SET_SCRIPTS.equals(action)) {
            String scripts = intent.getStringExtra("scripts");
            if (scripts == null || scripts.isEmpty()) {
                return;
            }
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                    .edit().putString(KEY_SCRIPTS, scripts).apply();
            Log.i(TAG, "Stored script list: " + scripts);
            app.pushScriptList();
        } else if (ACTION_SCRIPT_RESULT.equals(action)) {
            Map<String, Object> payload = new HashMap<String, Object>();
            payload.put("action", "script_result");
            payload.put("id", intent.getStringExtra("id"));
            payload.put("status", intent.getStringExtra("status"));
            payload.put("message", intent.getStringExtra("message"));
            app.sendToWatch(payload);
        }
    }
}
