package org.rattil.app

import android.Manifest
import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat

/**
 * «دعاء الركوب» when the phone connects to the car (owner 2026-11-29; off until the user turns it on in
 * «السفر والعربية»). The user picks which paired Bluetooth devices are the car, so headphones do not start it.
 * When one of them connects, [CarBluetoothReceiver] starts [CarDuaService], a short media foreground service
 * that plays the dua bundled in the app (Flutter asset, «حصن المسلم» recording) and stops at its end. Android
 * lets a foreground service start after a Bluetooth broadcast that needs BLUETOOTH_CONNECT; if a phone still
 * refuses, a notification with the dua opens the app, which plays it (payload 'route|dua:ride').
 * Once per ride: not again within [Config.gapMinutes] of the last time (shared with the app's own player).
 */
object CarDua {
    private const val PREFS = "car_dua"

    data class Config(
        val enabled: Boolean,
        val devices: Set<String>,
        val asset: String,
        val title: String,
        val body: String,
        val stop: String,
        val gapMinutes: Int,
    )

    fun save(ctx: Context, c: Config) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean("enabled", c.enabled)
            .putStringSet("devices", c.devices)
            .putString("asset", c.asset)
            .putString("title", c.title)
            .putString("body", c.body)
            .putString("stop", c.stop)
            .putInt("gap", c.gapMinutes)
            .apply()
    }

    fun load(ctx: Context): Config {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return Config(
            enabled = p.getBoolean("enabled", false),
            devices = p.getStringSet("devices", emptySet()) ?: emptySet(),
            asset = p.getString("asset", "assets/audio/travel/206.mp3") ?: "assets/audio/travel/206.mp3",
            title = p.getString("title", "دعاء الركوب") ?: "دعاء الركوب",
            body = p.getString("body", "") ?: "",
            stop = p.getString("stop", "إيقاف") ?: "إيقاف",
            gapMinutes = p.getInt("gap", 30),
        )
    }

    /** True (and remembered) when the dua may play now: once per ride. */
    fun takeTurn(ctx: Context, gapMinutes: Int): Boolean {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        val last = p.getLong("last", 0L)
        if (now - last < gapMinutes * 60_000L) return false
        p.edit().putLong("last", now).apply()
        return true
    }

    fun canListPaired(ctx: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            ContextCompat.checkSelfPermission(ctx, Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED

    /** The paired devices as «name|address» (null without the permission or Bluetooth). */
    @SuppressLint("MissingPermission")
    fun paired(ctx: Context): List<String>? {
        if (!canListPaired(ctx)) return null
        val adapter = ctx.getSystemService(BluetoothManager::class.java)?.adapter ?: return emptyList()
        return try {
            adapter.bondedDevices.orEmpty()
                .map { "${(it.name ?: it.address).replace("|", " ")}|${it.address}" }
                .sorted()
        } catch (_: SecurityException) {
            null
        }
    }

    /**
     * The bundled recording as a file descriptor of the app's own assets (mp3 is stored uncompressed). Flutter
     * keeps its assets under flutter_assets/; the path is built here because the Flutter loader is not started
     * when a broadcast wakes the app with no screen.
     */
    fun openAsset(ctx: Context, asset: String) = ctx.assets.openFd(flutterAsset(asset))

    fun flutterAsset(asset: String) = "flutter_assets/$asset"

    const val CHANNEL = "car_dua"
    const val NOTIFICATION_ID = 7_100_001

    fun ensureChannel(ctx: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = ctx.getSystemService(NotificationManager::class.java)
        if (nm.getNotificationChannel(CHANNEL) == null) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, "دعاء الركوب · Riding dua", NotificationManager.IMPORTANCE_DEFAULT).apply {
                    setSound(null, null)
                },
            )
        }
    }

    /**
     * Opens the app on [route] when tapped, in flutter_local_notifications' own format so the tap reaches Dart
     * (lib/data/notifications.dart routeTaps): action SELECT_NOTIFICATION, extras notificationId + payload.
     */
    fun openAppIntent(ctx: Context, id: Int, route: String): PendingIntent? {
        val launch = ctx.packageManager.getLaunchIntentForPackage(ctx.packageName) ?: return null
        launch.action = "SELECT_NOTIFICATION"
        launch.putExtra("notificationId", id)
        launch.putExtra("payload", "route|$route")
        launch.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        return PendingIntent.getActivity(ctx, id, launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    /** When the service may not start: a notification that opens the app on the dua. */
    fun postTapToPlay(ctx: Context, c: Config) {
        ensureChannel(ctx)
        val n = NotificationCompat.Builder(ctx, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_rattil)
            .setContentTitle(c.title)
            .setContentText(c.body)
            .setContentIntent(openAppIntent(ctx, NOTIFICATION_ID + 1, "dua:ride"))
            .setAutoCancel(true)
            .build()
        try {
            ctx.getSystemService(NotificationManager::class.java).notify(NOTIFICATION_ID + 1, n)
        } catch (_: SecurityException) {
            // Notifications not allowed.
        }
    }
}

/** A paired device that is the car connected: the dua plays (when on and due). */
class CarBluetoothReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != BluetoothDevice.ACTION_ACL_CONNECTED) return
        val c = CarDua.load(context)
        if (!c.enabled || c.devices.isEmpty()) return
        val device: BluetoothDevice? = if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE, BluetoothDevice::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
        }
        val address = device?.address ?: return
        if (address !in c.devices) return
        if (!CarDua.takeTurn(context, c.gapMinutes)) return
        val start = Intent(context, CarDuaService::class.java)
        try {
            ContextCompat.startForegroundService(context, start)
        } catch (_: Exception) {
            // The phone did not allow a service from the background: the user taps to hear it.
            CarDua.postTapToPlay(context, c)
        }
    }
}

/** Plays the bundled dua once, with a notification that has a Stop button, then stops. */
class CarDuaService : Service() {
    private var player: MediaPlayer? = null
    private var focus: AudioFocusRequest? = null
    private val handler = Handler(Looper.getMainLooper())

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }
        val c = CarDua.load(this)
        // ACTION_PLAY: another dua (the travel dua after «نعم» on «هل أنت مسافر؟») with its own title and text.
        val custom = intent?.action == ACTION_PLAY
        val asset = (if (custom) intent?.getStringExtra(EXTRA_ASSET) else null) ?: c.asset
        val title = (if (custom) intent?.getStringExtra(EXTRA_TITLE) else null) ?: c.title
        val text = (if (custom) intent?.getStringExtra(EXTRA_TEXT) else null) ?: c.body
        val route = (if (custom) intent?.getStringExtra(EXTRA_ROUTE) else null) ?: "dua:ride"
        if (custom) {
            val cancel = intent?.getIntExtra(EXTRA_CANCEL, 0) ?: 0
            if (cancel != 0) getSystemService(NotificationManager::class.java).cancel(cancel)
        }
        CarDua.ensureChannel(this)
        val n = notification(title, text, route, c.stop)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(CarDua.NOTIFICATION_ID, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
            } else {
                startForeground(CarDua.NOTIFICATION_ID, n)
            }
        } catch (_: Exception) {
            if (!custom) CarDua.postTapToPlay(this, c)
            stopSelf()
            return START_NOT_STICKY
        }
        handler.removeCallbacksAndMessages(null)
        releasePlayer()
        try {
            play(asset)
        } catch (_: Exception) {
            stopSelf()
            return START_NOT_STICKY
        }
        handler.postDelayed({ stopSelf() }, MAX_PLAY_MS)
        return START_NOT_STICKY
    }

    private fun play(asset: String) {
        val audio = getSystemService(AudioManager::class.java)
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                .setAudioAttributes(attrs)
                .setOnAudioFocusChangeListener { change ->
                    if (change == AudioManager.AUDIOFOCUS_LOSS) stopSelf()
                }
                .build()
            focus = req
            audio.requestAudioFocus(req)
        }
        val fd = CarDua.openAsset(this, asset)
        player = MediaPlayer().apply {
            setAudioAttributes(attrs)
            setDataSource(fd.fileDescriptor, fd.startOffset, fd.length)
            fd.close()
            setWakeMode(this@CarDuaService, PowerManager.PARTIAL_WAKE_LOCK)
            setOnCompletionListener { stopSelf() }
            setOnErrorListener { _, _, _ -> stopSelf(); true }
            prepare()
            start()
        }
    }

    private fun notification(title: String, text: String, route: String, stopLabel: String): Notification {
        val stop = PendingIntent.getService(
            this, 0, Intent(this, CarDuaService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return NotificationCompat.Builder(this, CarDua.CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_rattil)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text))
            .setCategory(NotificationCompat.CATEGORY_TRANSPORT)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setContentIntent(CarDua.openAppIntent(this, CarDua.NOTIFICATION_ID, route))
            .setDeleteIntent(stop)
            // The Stop button «إيقاف», on the notification and the lock screen.
            .addAction(android.R.drawable.ic_media_pause, stopLabel, stop)
            .setOngoing(true)
            .build()
    }

    private fun releasePlayer() {
        player?.run {
            try { stop() } catch (_: IllegalStateException) {}
            release()
        }
        player = null
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        releasePlayer()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let { getSystemService(AudioManager::class.java).abandonAudioFocusRequest(it) }
        }
        super.onDestroy()
    }

    companion object {
        const val ACTION_STOP = "org.rattil.app.CAR_DUA_STOP"
        const val ACTION_PLAY = "org.rattil.app.CAR_DUA_PLAY"
        const val EXTRA_ASSET = "asset"
        const val EXTRA_TITLE = "title"
        const val EXTRA_TEXT = "text"
        const val EXTRA_ROUTE = "route"
        const val EXTRA_CANCEL = "cancel"
        private const val MAX_PLAY_MS = 3 * 60 * 1000L
    }
}
