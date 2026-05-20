package com.heycyan.companion.heycyan_companion

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Register the HeyCyan glasses SDK bridge
        GlassesPlugin.register(flutterEngine, this)
    }
}
