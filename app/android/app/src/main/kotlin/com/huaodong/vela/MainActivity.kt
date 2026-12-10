package com.huaodong.vela

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vela/journal")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "timeZone" -> result.success(TimeZone.getDefault().id)
                    "openSupport" -> openSupport(call.arguments as? String, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun openSupport(address: String?, result: MethodChannel.Result) {
        val uri = address?.let(Uri::parse)
        val action = when {
            uri?.scheme == "tel" && uri.isOpaque && uri.fragment == null &&
                phoneNumber.matches(uri.schemeSpecificPart) -> Intent.ACTION_DIAL
            address == "https://findahelpline.com" -> Intent.ACTION_VIEW
            else -> {
                result.error("invalid_contact", "Invalid support contact", null)
                return
            }
        }
        try {
            startActivity(Intent(action, uri))
            result.success(true)
        } catch (_: ActivityNotFoundException) {
            result.success(false)
        }
    }

    private companion object {
        val phoneNumber = Regex("""\+?(?=[0-9 ()-]*[0-9])[0-9 ()-]+""")
    }
}
