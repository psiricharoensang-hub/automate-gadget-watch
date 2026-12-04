package org.scriptbridge.companion;

import android.content.Intent;
import android.os.Bundle;
import android.widget.Button;
import android.widget.TextView;

import androidx.appcompat.app.AppCompatActivity;

import com.garmin.android.connectiq.ConnectIQ;
import com.garmin.android.connectiq.IQApp;
import com.garmin.android.connectiq.IQDevice;

import java.util.List;
import java.util.Map;

public class MainActivity extends AppCompatActivity {

    private TextView status;
    private TextView scripts;
    private BridgeApplication app;

    private final ConnectIQ.IQDeviceStatusListener deviceListener =
            new ConnectIQ.IQDeviceStatusListener() {
                @Override
                public void onDeviceReady(IQDevice device, ConnectIQ.IQDeviceStatus status) {
                    app.statusText = "Connected: " + device.getFriendlyName();
                    showStatus();
                }

                @Override
                public void onDeviceUnavailable(IQDevice device, ConnectIQ.IQDeviceStatus status) {
                    app.statusText = "Disconnected: " + device.getFriendlyName();
                    showStatus();
                }
            };

    private final ConnectIQ.IQApplicationEventListener appListener =
            new ConnectIQ.IQApplicationEventListener() {
                @Override
                public void onMessageReceived(IQDevice device, IQApp app,
                        Object message, ConnectIQ.IQMessageStatus status) {
                    handleWatchMessage(message);
                }
            };

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);
        app = (BridgeApplication) getApplication();

        status = findViewById(R.id.status);
        scripts = findViewById(R.id.scripts);
        Button refresh = findViewById(R.id.refresh);
        refresh.setOnClickListener(v -> {
            app.pushScriptList();
            showStatus();
        });

        registerDevices();
        showStatus();
        showScripts();
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
    }

    private void registerDevices() {
        if (!app.sdkReady) {
            status.postDelayed(this::registerDevices, 1000);
            return;
        }
        try {
            List<IQDevice> devices = app.connectIQ.getKnownDevices();
            if (devices != null && !devices.isEmpty()) {
                app.device = devices.get(0);
                app.connectIQ.registerForDeviceEvents(app.device, deviceListener);
                app.connectIQ.registerForAppEvents(app.device,
                        new IQApp(BridgeApplication.WATCH_APP_ID), appListener);
                app.statusText = "Registered: " + app.device.getFriendlyName();
            } else {
                app.statusText = "No known Garmin device. Pair it in Garmin Connect first.";
            }
        } catch (Exception e) {
            app.statusText = "SDK error: " + e.getMessage();
        }
        showStatus();
    }

    private void handleWatchMessage(Object message) {
        Map<?, ?> dict = null;
        if (message instanceof Map) {
            dict = (Map<?, ?>) message;
        } else if (message instanceof List && !((List<?>) message).isEmpty()) {
            Object first = ((List<?>) message).get(0);
            if (first instanceof Map) {
                dict = (Map<?, ?>) first;
            }
        }
        if (dict == null) {
            return;
        }
        Object action = dict.get("action");
        if ("run".equals(action)) {
            String id = String.valueOf(dict.get("id"));
            String name = String.valueOf(dict.get("name"));
            Intent out = new Intent(BridgeApplication.ACTION_RUN_SCRIPT);
            out.putExtra("id", id);
            out.putExtra("name", name);
            sendBroadcast(out);
            runOnUiThread(() -> {
                app.statusText = "Triggered: " + name + " (" + id + ")";
                showStatus();
            });
        } else if ("list".equals(action)) {
            runOnUiThread(app::pushScriptList);
        }
    }

    private void showStatus() {
        runOnUiThread(() -> status.setText(app.statusText));
    }

    private void showScripts() {
        scripts.setText(ScriptCommandReceiver.getStoredScripts(this));
    }
}
