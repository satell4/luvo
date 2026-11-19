package com.example.luvo

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "luvo/maps")
            .setMethodCallHandler { call, result ->
                if (call.method != "openLaundryLocation") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val query = call.argument<String>("query")
                if (query.isNullOrBlank()) {
                    result.error("INVALID_QUERY", "Lokasi laundry kosong.", null)
                    return@setMethodCallHandler
                }

                val uri = Uri.Builder()
                    .scheme("https")
                    .authority("www.google.com")
                    .path("/maps/search/")
                    .appendQueryParameter("api", "1")
                    .appendQueryParameter("query", query)
                    .build()

                try {
                    startActivity(Intent(Intent.ACTION_VIEW, uri))
                    result.success(null)
                } catch (_: ActivityNotFoundException) {
                    result.error("MAPS_UNAVAILABLE", "Google Maps tidak dapat dibuka.", null)
                }
            }
    }
}
