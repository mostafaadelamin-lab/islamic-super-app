package org.rattil.app

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.location.LocationRequest
import com.google.android.gms.location.LocationResult
import com.google.android.gms.location.LocationServices
import com.google.android.gms.location.Priority

/**
 * The traveller's notice (owner 2026-11-29; off until the user turns it on in «السفر والعربية»).
 *
 * Battery and privacy: no GPS tracking. The system's low-power position (city level, from the network) is
 * delivered at most every 15 minutes and only after moving 5 km, to [TravelLocationReceiver], even when the app
 * is closed (needs location «Allow all the time»). Each position is compared on the phone with the home city;
 * nothing is stored except whether this trip was already notified, and nothing is sent anywhere.
 *
 * Rule (same as lib/domain/travel.dart tripStep): the first time the phone is [Config.limitKm] km or more from
 * home on a trip → one notice; back within [Config.resetKm] km → the next trip may notify again.
 */
object TravelAlert {
    private const val PREFS = "travel_alert"
    private const val REQUEST = 7_200_000
    const val NOTIFICATION_ID = 7_200_001

    data class Config(
        val enabled: Boolean,
        val lat: Double,
        val lng: Double,
        val limitKm: Int,
        val resetKm: Int,
        val title: String,
        val body: String,
        val arabicDigits: Boolean,
        val channel: String,
    )

    fun save(ctx: Context, c: Config) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean("enabled", c.enabled)
            .putString("lat", c.lat.toString())
            .putString("lng", c.lng.toString())
            .putInt("limit", c.limitKm)
            .putInt("reset", c.resetKm)
            .putString("title", c.title)
            .putString("body", c.body)
            .putBoolean("arDigits", c.arabicDigits)
            .putString("channel", c.channel)
            .apply()
    }

    fun load(ctx: Context): Config {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return Config(
            enabled = p.getBoolean("enabled", false),
            lat = p.getString("lat", null)?.toDoubleOrNull() ?: 0.0,
            lng = p.getString("lng", null)?.toDoubleOrNull() ?: 0.0,
            limitKm = p.getInt("limit", 80),
            resetKm = p.getInt("reset", 25),
            title = p.getString("title", "") ?: "",
            body = p.getString("body", "") ?: "",
            arabicDigits = p.getBoolean("arDigits", true),
            channel = p.getString("channel", "Traveller notice") ?: "Traveller notice",
        )
    }

    private fun hasLocation(ctx: Context) =
        ContextCompat.checkSelfPermission(ctx, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED

    private fun updatesIntent(ctx: Context): PendingIntent {
        val i = Intent(ctx, TravelLocationReceiver::class.java).setAction(ACTION_LOCATION)
        // Mutable: the system adds the location to it.
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or
            (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0)
        return PendingIntent.getBroadcast(ctx, REQUEST, i, flags)
    }

    /** Starts or stops the background positions to match the setting. */
    fun apply(ctx: Context) {
        val c = load(ctx)
        val client = LocationServices.getFusedLocationProviderClient(ctx)
        try {
            client.removeLocationUpdates(updatesIntent(ctx))
        } catch (_: Exception) {
        }
        if (!c.enabled || !hasLocation(ctx)) return
        val req = LocationRequest.Builder(Priority.PRIORITY_LOW_POWER, 15 * 60_000L)
            .setMinUpdateIntervalMillis(10 * 60_000L)
            .setMinUpdateDistanceMeters(5_000f)
            .build()
        try {
            client.requestLocationUpdates(req, updatesIntent(ctx))
        } catch (_: SecurityException) {
            // Permission taken back meanwhile.
        }
    }

    /** One position: notice once per trip (see the rule above). */
    fun onPosition(ctx: Context, lat: Double, lng: Double) {
        val c = load(ctx)
        if (!c.enabled) return
        val out = FloatArray(1)
        Location.distanceBetween(c.lat, c.lng, lat, lng, out)
        val km = out[0] / 1000.0
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val notified = p.getBoolean("notified", false)
        if (!notified && km >= c.limitKm) {
            p.edit().putBoolean("notified", true).apply()
            notify(ctx, c, km)
        } else if (notified && km <= c.resetKm) {
            p.edit().putBoolean("notified", false).apply()
        }
    }

    /** A new home: the trip starts over. */
    fun resetTrip(ctx: Context) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean("notified", false).apply()
    }

    private fun digits(n: Long, arabic: Boolean): String {
        val s = n.toString()
        if (!arabic) return s
        return s.map { if (it in '0'..'9') '٠' + (it - '0') else it }.joinToString("")
    }

    private fun notify(ctx: Context, c: Config, km: Double) {
        val nm = ctx.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && nm.getNotificationChannel(CHANNEL) == null) {
            nm.createNotificationChannel(NotificationChannel(CHANNEL, c.channel, NotificationManager.IMPORTANCE_DEFAULT))
        }
        val body = c.body.replace("{km}", digits(Math.round(km), c.arabicDigits))
        val n = NotificationCompat.Builder(ctx, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_rattil)
            .setContentTitle(c.title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(CarDua.openAppIntent(ctx, NOTIFICATION_ID, "traveler"))
            .setAutoCancel(true)
            .build()
        try {
            nm.notify(NOTIFICATION_ID, n)
        } catch (_: SecurityException) {
            // Notifications not allowed.
        }
    }

    const val ACTION_LOCATION = "org.rattil.app.TRAVEL_LOCATION"
    private const val CHANNEL = "travel_notice"
}

/** Background positions, and starting them again after a restart or an app update. */
class TravelLocationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            TravelAlert.ACTION_LOCATION -> {
                val loc = LocationResult.extractResult(intent)?.lastLocation ?: return
                TravelAlert.onPosition(context, loc.latitude, loc.longitude)
            }
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> TravelAlert.apply(context)
        }
    }
}
