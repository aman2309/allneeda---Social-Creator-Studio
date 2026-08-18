package com.allneeda.app

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.amani.group/deeplink",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isLaunchDeepLink" -> {
                    result.success(isDeepLinkIntent(intent))
                }
                "getLaunchDeepLink" -> {
                    val uri = if (isDeepLinkIntent(intent)) intent?.data?.toString() else null
                    result.success(uri)
                }
                "clearInitialDeepLinkIntent" -> {
                    clearInitialDeepLinkIntent()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        flutterEngineOrNull()?.activityControlSurface?.onNewIntent(intent)
    }

    private fun isDeepLinkIntent(intent: Intent?): Boolean {
        if (intent?.action != Intent.ACTION_VIEW) return false
        val data: Uri = intent.data ?: return false
        val scheme = data.scheme ?: return false

        if (scheme == "allneeda") {
            return data.host == "post" || data.host == "live" || data.host == "refer"
        }

        if (scheme == "https" || scheme == "http") {
            val host = data.host ?: return false
            return host == "api-dev.allneeda.com" || host == "www.api-dev.allneeda.com"
        }

        return false
    }

    private fun clearInitialDeepLinkIntent() {
        val cleanIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
            setPackage(packageName)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        setIntent(cleanIntent)
    }

    private fun flutterEngineOrNull(): FlutterEngine? {
        return try {
            flutterEngine
        } catch (_: Throwable) {
            null
        }
    }
}
