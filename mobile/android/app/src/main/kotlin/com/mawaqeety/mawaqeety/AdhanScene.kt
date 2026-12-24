package com.mawaqeety.mawaqeety

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/**
 * The animated adhan screen over the lock screen: scenes of mosques and the words of the adhan in time with the
 * muezzin, drawn by Flutter (lib/ui/adhan_scene.dart, entry point adhanScreenMain in lib/main.dart).
 *
 * It runs its own Flutter engine without the app's plugins (the app's engine keeps those), and talks to the adhan
 * service through "mawaqeety/adhanScreen": the adhan item, the playing position, stop, «صلّيت», close. When the
 * adhan ends it shows the dua after the adhan for a while, then closes. The plain screen (AdhanScreen) is used when
 * the animated one is turned off in the settings.
 */
class AdhanScene : FlutterActivity() {
    private var payload = "{}"
    private var channel: MethodChannel? = null
    private val main = Handler(Looper.getMainLooper())
    private val closeLater = Runnable { finish() }

    private val done = object : BroadcastReceiver() {
        override fun onReceive(c: Context, i: Intent) {
            // The adhan has ended: the dua after it, then the screen closes by itself.
            val ch = channel
            if (ch == null) finish() else {
                ch.invokeMethod("done", null)
                main.removeCallbacks(closeLater)
                main.postDelayed(closeLater, 90_000L)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        payload = intent.getStringExtra(AdhanAlarms.EXTRA) ?: "{}"
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        val f = IntentFilter(AdhanScreen.DONE)
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(done, f, RECEIVER_NOT_EXPORTED) else registerReceiver(done, f)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // Another adhan while the screen is open: start over with its texts.
        setIntent(intent)
        payload = intent.getStringExtra(AdhanAlarms.EXTRA) ?: payload
        recreate()
    }

    override fun getDartEntrypointFunctionName(): String = "adhanScreenMain"

    // An engine of its own, without the app's plugins.
    override fun provideFlutterEngine(context: Context): FlutterEngine = FlutterEngine(context, null, false)

    override fun shouldDestroyEngineWithHost(): Boolean = true

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // No super: it would register the app's plugins on this engine too.
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mawaqeety/adhanScreen").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "payload" -> result.success(payload)
                    "position" -> result.success(AdhanService.position())
                    "stop" -> { stopAdhan(); result.success(null) }
                    "prayed" -> {
                        AdhanScreen.markPrayed(this@AdhanScene, try { JSONObject(payload) } catch (_: Exception) { JSONObject() })
                        stopAdhan()
                        result.success(null)
                    }
                    "close" -> { finish(); result.success(null) }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun stopAdhan() {
        if (AdhanService.position()[0] >= 0) startService(Intent(this, AdhanService::class.java).setAction(AdhanService.STOP))
        finish()
    }

    override fun onDestroy() {
        main.removeCallbacks(closeLater)
        try { unregisterReceiver(done) } catch (_: Exception) {}
        channel?.setMethodCallHandler(null)
        channel = null
        super.onDestroy()
    }
}
