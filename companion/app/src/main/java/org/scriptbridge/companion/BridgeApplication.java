package org.scriptbridge.companion;

import android.app.Application;

import com.garmin.android.connectiq.ConnectIQ;
import com.garmin.android.connectiq.IQApp;
import com.garmin.android.connectiq.IQDevice;
import com.garmin.android.connectiq.exception.InvalidStateException;
import com.garmin.android.connectiq.exception.ServiceUnavailableException;

import java.util.HashMap;
import java.util.Map;

public class BridgeApplication extends Application {

    public static final String WATCH_APP_ID = "b7e4c0d2-9f3a-4e8b-8a1c-5d6f7e8a9b0c";

    public static final String ACTION_RUN_SCRIPT = "org.scriptbridge.RUN_SCRIPT";

    public ConnectIQ connectIQ;
    public IQDevice device;
    public boolean sdkReady = false;
    public String statusText = "Starting...";

    private final ConnectIQ.ConnectIQListener sdkListener = new ConnectIQ.ConnectIQListener() {
        @Override
        public void onInitializeError(ConnectIQ.IQSdkErrorStatus errStatus) {
            sdkReady = false;
            statusText = "SDK error: " + errStatus.name();
        }

        @Override
        public void onSdkReady() {
            sdkReady = true;
            statusText = "SDK ready";
        }

        @Override
        public void onSdkShutDown() {
            sdkReady = false;
            statusText = "SDK shut down";
        }
    };

    @Override
    public void onCreate() {
        super.onCreate();
        connectIQ = ConnectIQ.getInstance(this, ConnectIQ.IQConnectType.WIRELESS);
        connectIQ.initialize(this, true, sdkListener);
    }

    public boolean sendToWatch(Map<String, Object> payload) {
        if (!sdkReady || device == null) {
            return false;
        }
        try {
            connectIQ.sendMessage(device, new IQApp(WATCH_APP_ID), payload,
                    new ConnectIQ.IQSendMessageListener() {
                        @Override
                        public void onMessageStatus(IQDevice device, IQApp app,
                                ConnectIQ.IQMessageStatus status) {
                        }
                    });
            return true;
        } catch (InvalidStateException e) {
            return false;
        } catch (ServiceUnavailableException e) {
            return false;
        }
    }

    public void pushScriptList() {
        Map<String, Object> payload = new HashMap<String, Object>();
        payload.put("action", "list");
        payload.put("scripts", ScriptCommandReceiver.getStoredScripts(this));
        sendToWatch(payload);
    }
}
