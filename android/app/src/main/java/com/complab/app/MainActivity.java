package com.complab.app;

import android.graphics.Color;
import android.os.Bundle;
import androidx.activity.EdgeToEdge;
import androidx.activity.SystemBarStyle;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        registerPlugin(SystemTintPlugin.class);
        super.onCreate(savedInstanceState);
        // The bars are see-through; Capacitor keeps the page clear of them, and the window's colour shows behind them.
        EdgeToEdge.enable(this, SystemBarStyle.dark(Color.TRANSPARENT), SystemBarStyle.dark(Color.TRANSPARENT));
        // The page is laid out to the screen's own measures, so it keeps its drawn text sizes, as it does in a browser.
        if (getBridge() != null) getBridge().getWebView().getSettings().setTextZoom(100);
    }
}
