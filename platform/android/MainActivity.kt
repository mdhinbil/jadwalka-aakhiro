package com.mareegtech.jadwalka_aakhiro

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Jadwalka Aakhiro - the home-screen name follows the app's language.
///
/// The manifest carries one launcher alias per language (patched in by
/// tools/patch_android.py in CI). Switching aliases while the app is on screen
/// makes Android close it, so the change is only remembered here and applied
/// when the person leaves the app (onStop). They never see it close.
class MainActivity : FlutterActivity() {
    private val aliases = mapOf("so" to "LauncherSo", "en" to "LauncherEn", "ar" to "LauncherAr")
    private var pending: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "jadwalka/launcher")
            .setMethodCallHandler { call, result ->
                if (call.method == "setName") {
                    val lang = call.argument<String>("lang") ?: "so"
                    pending = aliases[lang] ?: "LauncherSo"
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun onStop() {
        super.onStop()
        pending?.let {
            pending = null
            try { setLauncher(it) } catch (e: Exception) {}
        }
    }

    private fun setLauncher(wanted: String) {
        val pm = packageManager
        // Nothing to do if the right name is already showing.
        val current = ComponentName(this, "$packageName.$wanted")
        val defaultOn = wanted == "LauncherSo"
        val state = pm.getComponentEnabledSetting(current)
        val alreadyOn = state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED ||
            (state == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT && defaultOn)
        var othersOff = true
        for (alias in aliases.values) {
            if (alias == wanted) continue
            val s = pm.getComponentEnabledSetting(ComponentName(this, "$packageName.$alias"))
            val on = s == PackageManager.COMPONENT_ENABLED_STATE_ENABLED ||
                (s == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT && alias == "LauncherSo")
            if (on) othersOff = false
        }
        if (alreadyOn && othersOff) return

        // Enable the new one first, so there is never a moment with no icon.
        pm.setComponentEnabledSetting(current,
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP)
        for (alias in aliases.values) {
            if (alias == wanted) continue
            pm.setComponentEnabledSetting(ComponentName(this, "$packageName.$alias"),
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
        }
    }
}
