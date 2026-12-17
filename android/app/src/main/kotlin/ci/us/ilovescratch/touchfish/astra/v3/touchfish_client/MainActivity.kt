package ci.us.ilovescratch.touchfish.astra.v3.touchfish_client

import android.app.KeyguardManager
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "touchfish/background_notification"
    private val lockScreenChannelName = "touchfish/lock_screen"
    private var channel: MethodChannel? = null
    private var lockScreenChannel: MethodChannel? = null
    private var pendingNotificationRoute: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        BackgroundNotificationService.setAppForeground(true)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        channel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "takePendingNotificationRoute" -> {
                    result.success(pendingNotificationRoute)
                    pendingNotificationRoute = null
                }
                "startBackgroundService" -> {
                    BackgroundNotificationService.start(this)
                    result.success(true)
                }
                "stopBackgroundService" -> {
                    BackgroundNotificationService.stop(this)
                    result.success(true)
                }
                "configureBackgroundService" -> {
                    val uid = call.argument<Number>("uid")?.toLong()
                    val password = call.argument<String>("password")
                    val baseUrl = call.argument<String>("baseUrl")
                    if (uid == null || uid <= 0 || password.isNullOrEmpty() || baseUrl.isNullOrEmpty()) {
                        result.error("BAD_ARG", "uid, password and baseUrl required", null)
                    } else {
                        NativeNotificationConfig.save(this, uid, password, baseUrl)
                        result.success(true)
                    }
                }
                "clearBackgroundServiceConfig" -> {
                    NativeNotificationConfig.clear(this)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
        lockScreenChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            lockScreenChannelName,
        )
        lockScreenChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "setShowWhenLocked" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                        setShowWhenLocked(enabled)
                    } else {
                        if (enabled) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
                        }
                    }
                    result.success(true)
                }
                "isKeyguardLocked" -> {
                    val keyguardManager =
                        getSystemService(KEYGUARD_SERVICE) as KeyguardManager
                    result.success(keyguardManager.isKeyguardLocked)
                }
                else -> result.notImplemented()
            }
        }
        dispatchNotificationIntent(intent)
    }

    override fun onNewIntent(intent: android.content.Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        dispatchNotificationIntent(intent)
    }

    private fun dispatchNotificationIntent(intent: android.content.Intent?) {
        val data = intent?.data ?: return
        if (data.scheme != "touchfish" || data.path?.startsWith("/chat/") != true) return
        val route = data.path ?: return
        pendingNotificationRoute = route
        channel?.invokeMethod("openNotificationRoute", route)
    }

    override fun onStart() {
        super.onStart()
        BackgroundNotificationService.setAppForeground(true)
    }

    override fun onDestroy() {
        channel?.setMethodCallHandler(null)
        channel = null
        lockScreenChannel?.setMethodCallHandler(null)
        lockScreenChannel = null
        BackgroundNotificationService.setAppForeground(false)
        super.onDestroy()
    }
}
