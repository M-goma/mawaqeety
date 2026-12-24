package com.mawaqeety.mawaqeety

import android.app.Activity
import android.app.KeyguardManager
import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import org.json.JSONArray
import org.json.JSONObject

/**
 * «شاشة الأذان»: a full screen over the lock screen while the adhan plays (shown by the adhan notification's
 * full-screen intent, so Android opens it only when the phone is locked or its screen is off; in use, the
 * notification stays a banner). It closes when the adhan ends. Texts come from Dart with the adhan item.
 */
class AdhanScreen : Activity() {
    companion object {
        const val DONE = "com.mawaqeety.ADHAN_DONE"
        private const val PRAYED_PREFS = "mawaqeety_prayed"

        /** Android 14+: whether the app may show full-screen notifications (granted to alarm apps; else in settings). */
        fun allowed(ctx: Context): Boolean =
            Build.VERSION.SDK_INT < 34 || ctx.getSystemService(NotificationManager::class.java).canUseFullScreenIntent()

        /** Keeps a «صلّيت» tap on the adhan [o] for the app (also from the animated screen, AdhanScene). */
        fun markPrayed(ctx: Context, o: JSONObject) {
            val p = ctx.getSharedPreferences(PRAYED_PREFS, Context.MODE_PRIVATE)
            val arr = JSONArray(p.getString("items", "[]"))
            arr.put(JSONObject().put("at", o.optLong("at")).put("prayer", o.optString("prayer")))
            p.edit().putString("items", arr.toString()).apply()
        }

        /** «صلّيت» taps not yet seen by the app: [{at, prayer}], cleared once read. */
        fun takePrayed(ctx: Context): String {
            val p = ctx.getSharedPreferences(PRAYED_PREFS, Context.MODE_PRIVATE)
            val s = p.getString("items", "[]") ?: "[]"
            p.edit().remove("items").apply()
            return s
        }
    }

    private val done = object : BroadcastReceiver() {
        override fun onReceive(c: Context, i: Intent) = finish()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        val o = try { JSONObject(intent.getStringExtra(AdhanAlarms.EXTRA) ?: "{}") } catch (_: Exception) { JSONObject() }
        val root = build(o)
        // Edge-to-edge (Android 15+ always draws behind the bars): keep the texts and buttons clear of the status bar,
        // the navigation bar and a display cutout, on top of the layout's own padding.
        val base = intArrayOf(root.paddingLeft, root.paddingTop, root.paddingRight, root.paddingBottom)
        root.setOnApplyWindowInsetsListener { v, insets ->
            val (l, t, r, b) = if (Build.VERSION.SDK_INT >= 30) {
                val i = insets.getInsets(WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout())
                listOf(i.left, i.top, i.right, i.bottom)
            } else {
                @Suppress("DEPRECATION")
                listOf(insets.systemWindowInsetLeft, insets.systemWindowInsetTop, insets.systemWindowInsetRight, insets.systemWindowInsetBottom)
            }
            v.setPadding(base[0] + l, base[1] + t, base[2] + r, base[3] + b)
            insets
        }
        if (Build.VERSION.SDK_INT >= 30) window.setDecorFitsSystemWindows(false)
        setContentView(root)
        val f = IntentFilter(DONE)
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(done, f, RECEIVER_NOT_EXPORTED) else registerReceiver(done, f)
    }

    override fun onDestroy() {
        try { unregisterReceiver(done) } catch (_: Exception) {}
        super.onDestroy()
    }

    private fun dp(v: Float) = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, v, resources.displayMetrics)

    private fun text(s: String, size: Float, color: Int, bold: Boolean = false) = TextView(this).apply {
        text = s
        textSize = size
        setTextColor(color)
        gravity = Gravity.CENTER
        if (bold) setTypeface(typeface, Typeface.BOLD)
        layoutDirection = View.LAYOUT_DIRECTION_RTL
        textDirection = View.TEXT_DIRECTION_RTL
    }

    private fun stopAdhan() {
        startService(Intent(this, AdhanService::class.java).setAction(AdhanService.STOP))
        finish()
    }

    private fun build(o: JSONObject): View {
        val gold = Color.parseColor("#E9C75A")
        val hint = Color.parseColor("#9FB0C8")
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(22f).toInt(), dp(40f).toInt(), dp(22f).toInt(), dp(24f).toInt())
            background = GradientDrawable(GradientDrawable.Orientation.TOP_BOTTOM,
                intArrayOf(Color.parseColor("#123A5A"), Color.parseColor("#07111F")))
            layoutDirection = View.LAYOUT_DIRECTION_RTL
        }
        root.addView(text(o.optString("place"), 15f, hint))
        root.addView(text(o.optString("time"), 52f, Color.WHITE, bold = true))
        val ring = text("🕌", 50f, Color.WHITE).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setStroke(dp(3f).toInt(), gold)
            }
        }
        root.addView(ring, LinearLayout.LayoutParams(dp(120f).toInt(), dp(120f).toInt()).apply {
            topMargin = dp(10f).toInt(); bottomMargin = dp(12f).toInt()
        })
        root.addView(text(o.optString("title"), 24f, gold, bold = true))
        val dua = o.optString("dua")
        if (dua.isNotEmpty()) {
            val card = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(dp(14f).toInt(), dp(12f).toInt(), dp(14f).toInt(), dp(12f).toInt())
                background = GradientDrawable().apply { setColor(Color.parseColor("#14223A")); cornerRadius = dp(18f) }
            }
            card.addView(text(o.optString("duaTitle"), 12f, hint))
            card.addView(text(dua, 16f, Color.WHITE))
            card.addView(text(o.optString("duaSrc"), 11f, hint))
            val scroll = ScrollView(this).apply { addView(card) }
            root.addView(scroll, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f).apply {
                topMargin = dp(18f).toInt()
            })
        } else {
            root.addView(View(this), LinearLayout.LayoutParams(1, 0, 1f))
        }
        fun button(label: String, bg: Int, fg: Int, onTap: () -> Unit) = Button(this).apply {
            text = label
            setTextColor(fg)
            textSize = 17f
            isAllCaps = false
            background = GradientDrawable().apply { setColor(bg); cornerRadius = dp(30f) }
            setOnClickListener { onTap() }
        }
        root.addView(button(o.optString("stop", "إيقاف الأذان"), gold, Color.parseColor("#1A1408")) { stopAdhan() },
            LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(54f).toInt()).apply { topMargin = dp(16f).toInt() })
        val prayed = o.optString("prayedLabel")
        if (prayed.isNotEmpty() && o.optString("prayer").isNotEmpty()) {
            root.addView(button(prayed, Color.parseColor("#1B2A44"), Color.WHITE) {
                val p = getSharedPreferences(PRAYED_PREFS, Context.MODE_PRIVATE)
                val arr = JSONArray(p.getString("items", "[]"))
                arr.put(JSONObject().put("at", o.optLong("at")).put("prayer", o.optString("prayer")))
                p.edit().putString("items", arr.toString()).apply()
                stopAdhan()
            }, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(50f).toInt()).apply { topMargin = dp(10f).toInt() })
        }
        root.addView(text(o.optString("hint"), 12f, hint).apply { setPadding(0, dp(12f).toInt(), 0, 0) })
        return root
    }
}
