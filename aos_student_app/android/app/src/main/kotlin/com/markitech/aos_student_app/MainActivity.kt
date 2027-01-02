package com.markitech.aos_student_app

import android.app.NotificationManager
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    /** From a pressed login link, until the app takes it. */
    private var loginKey: String? = null
    private var loginChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Android starts a closed app again with the old intent. If an alert opened it
        // the first time, Firebase would report that alert as pressed once more.
        val fromHistory = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (fromHistory || savedInstanceState != null) {
            intent.replaceExtras(null as Bundle?)
            intent.data = null // a login link was used then
        }
        takeLoginKey(intent)
        super.onCreate(savedInstanceState)
    }

    /** The app was open already. */
    override fun onNewIntent(intent: Intent) {
        takeLoginKey(intent)
        super.onNewIntent(intent)
        if (loginKey != null) loginChannel?.invokeMethod("pressed", null)
    }

    /** aos26student://login?key=... (AndroidManifest.xml) */
    private fun takeLoginKey(intent: Intent) {
        val link = intent.data ?: return
        if (link.scheme != "aos26student" || link.host != "login") return
        loginKey = link.getQueryParameter("key")
        intent.data = null
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Called by lib/data/services/phone_alert_service.dart. Firebase can't do this.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aos26/alerts")
            .setMethodCallHandler { call, result ->
                if (call.method == "clearShown") {
                    getSystemService(NotificationManager::class.java).cancelAll()
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        // Called by lib/data/services/login_link_service.dart.
        loginChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aos26/login").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "takeKey") {
                    result.success(loginKey)
                    loginKey = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }
}
