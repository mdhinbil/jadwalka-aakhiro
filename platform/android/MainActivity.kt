package com.mareegtech.jadwalka_aakhiro

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Jadwalka Aakhiro - the home-screen name follows the app's language.
///
/// The manifest carries one launcher alias per language (patched in by
/// tools/patch_android.py in CI). Switching language enables that alias and
/// disables the other two, so the icon under the user's thumb reads
/// "Jadwalka Aakhiro", "Akhirah Schedule" or "جدول الآخرة".
class MainActivity : FlutterActivity() {
    private val aliases = mapOf("so" to "LauncherSo", "en" to "LauncherEn", "ar" to "LauncherAr")

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "jadwalka/launcher")
            .setMethodCallHandler { call, result ->
                if (call.method == "setName") {
                    val lang = call.argument<String>("lang") ?: "so"
                    setLauncher(aliases[lang] ?: "LauncherSo")
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun setLauncher(wanted: String) {
        val pm = packageManager
        // Enable the new one first, so there is never a moment with no icon.
        val order = aliases.values.sortedBy { if (it == wanted) 0 else 1 }
        for (alias in order) {
            val component = ComponentName(this, "$packageName.$alias")
            val state = if (alias == wanted) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                        else PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            if (pm.getComponentEnabledSetting(component) != state) {
                pm.setComponentEnabledSetting(component, state, PackageManager.DONT_KILL_APP)
            }
        }
    }
}
