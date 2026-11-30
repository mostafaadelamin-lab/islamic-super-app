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
import org.json.JSONObject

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
 *
 * «دعاء السفر» at the airport (owner 2026-11-30, its own switch): each position is also looked up in the bundled
 * airport list (assets/content/airports.v1.json, OurAirports); inside an airport's circle → the travel dua as a
 * notification, once per airport a day. While it is on, positions come every 10 minutes after a 1 km move.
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
        /** «دعاء السفر» when the phone is at an airport (owner 2026-11-30). */
        val airport: Boolean = false,
        val airportTitle: String = "",
        val airportBody: String = "",
        val airportAsset: String = "assets/content/airports.v1.json",
        /** «هل أنت مسافر؟» (owner 2026-11-30): bus/microbus stations and ports too, then Yes / No. */
        val stationsAsset: String = "assets/content/stations.v1.json",
        val askBody: String = "",
        val placeAirport: String = "",
        val placeStation: String = "",
        val placePort: String = "",
        val yes: String = "",
        val no: String = "",
        val travelAsset: String = "assets/audio/travel/207.mp3",
        val travelTitle: String = "",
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
            .putBoolean("airport", c.airport)
            .putString("airportTitle", c.airportTitle)
            .putString("airportBody", c.airportBody)
            .putString("airportAsset", c.airportAsset)
            .putString("stationsAsset", c.stationsAsset)
            .putString("askBody", c.askBody)
            .putString("placeAirport", c.placeAirport)
            .putString("placeStation", c.placeStation)
            .putString("placePort", c.placePort)
            .putString("yes", c.yes)
            .putString("no", c.no)
            .putString("travelAsset", c.travelAsset)
            .putString("travelTitle", c.travelTitle)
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
            airport = p.getBoolean("airport", false),
            airportTitle = p.getString("airportTitle", "") ?: "",
            airportBody = p.getString("airportBody", "") ?: "",
            airportAsset = p.getString("airportAsset", null) ?: "assets/content/airports.v1.json",
            stationsAsset = p.getString("stationsAsset", null) ?: "assets/content/stations.v1.json",
            askBody = p.getString("askBody", "") ?: "",
            placeAirport = p.getString("placeAirport", "") ?: "",
            placeStation = p.getString("placeStation", "") ?: "",
            placePort = p.getString("placePort", "") ?: "",
            yes = p.getString("yes", "") ?: "",
            no = p.getString("no", "") ?: "",
            travelAsset = p.getString("travelAsset", null) ?: "assets/audio/travel/207.mp3",
            travelTitle = p.getString("travelTitle", "") ?: "",
        )
    }

    private fun hasLocation(ctx: Context) =
        ContextCompat.checkSelfPermission(ctx, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED

    private fun hasPrecise(ctx: Context) =
        ContextCompat.checkSelfPermission(ctx, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED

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
        if (!(c.enabled || c.airport) || !hasLocation(ctx)) return
        // At an airport the phone must notice a shorter move (home → airport is often under 30 km).
        // A bus station is a few hundred metres across: with «precise» allowed, Wi-Fi/cell positions (no GPS)
        // every 5 minutes after a 200 m move; with «approximate» only, airports are still found.
        val req = if (c.airport && hasPrecise(ctx)) {
            LocationRequest.Builder(Priority.PRIORITY_BALANCED_POWER_ACCURACY, 5 * 60_000L)
                .setMinUpdateIntervalMillis(3 * 60_000L)
                .setMinUpdateDistanceMeters(200f)
                .build()
        } else if (c.airport) {
            LocationRequest.Builder(Priority.PRIORITY_LOW_POWER, 10 * 60_000L)
                .setMinUpdateIntervalMillis(5 * 60_000L)
                .setMinUpdateDistanceMeters(1_000f)
                .build()
        } else {
            LocationRequest.Builder(Priority.PRIORITY_LOW_POWER, 15 * 60_000L)
                .setMinUpdateIntervalMillis(10 * 60_000L)
                .setMinUpdateDistanceMeters(5_000f)
                .build()
        }
        try {
            client.requestLocationUpdates(req, updatesIntent(ctx))
        } catch (_: SecurityException) {
            // Permission taken back meanwhile.
        }
    }

    /** One position: notice once per trip (see the rule above), and the travel dua at an airport. */
    fun onPosition(ctx: Context, lat: Double, lng: Double, accuracyM: Float = 0f) {
        val c = load(ctx)
        if (c.airport) checkPlace(ctx, c, lat, lng, accuracyM)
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

    /** A travel place: airport ('a'), bus / microbus station ('b'), port ('p'). */
    class Place(val id: String, val lat: Double, val lng: Double, val km: Double, val kind: Char)

    private var places: List<Place>? = null

    /** airports.v1.json (OurAirports) and stations.v1.json (OpenStreetMap): [id, lat, lng, radius km, kind?]. */
    private fun loadPlaces(ctx: Context, c: Config): List<Place> {
        places?.let { return it }
        val list = ArrayList<Place>(8000)
        for ((asset, key) in listOf(c.airportAsset to "airports", c.stationsAsset to "stations")) {
            try {
                val raw = ctx.assets.open(CarDua.flutterAsset(asset)).bufferedReader().use { it.readText() }
                val arr = JSONObject(raw).getJSONArray(key)
                for (i in 0 until arr.length()) {
                    val a = arr.getJSONArray(i)
                    val kind = if (a.length() > 4) a.getString(4).firstOrNull() ?: 'a' else 'a'
                    list.add(Place(a.getString(0), a.getDouble(1), a.getDouble(2), a.getDouble(3), kind))
                }
            } catch (_: Exception) {
                // a missing list: the others still work
            }
        }
        places = list
        return list
    }

    /** The travel place at [lat], [lng] (same rule as lib/domain/travel.dart placeAt), or null. */
    fun placeAt(ctx: Context, c: Config, lat: Double, lng: Double, accuracyM: Float): Place? {
        val out = FloatArray(1)
        for (a in loadPlaces(ctx, c)) {
            if (Math.abs(a.lat - lat) > 0.2 || Math.abs(a.lng - lng) > 0.3) continue
            // An approximate position can only tell an airport; a station needs a position within ~300 m.
            if (a.kind != 'a' && (accuracyM > MAX_STATION_ACCURACY_M || !hasPrecise(ctx))) continue
            Location.distanceBetween(a.lat, a.lng, lat, lng, out)
            if (out[0] / 1000.0 <= a.km) return a
        }
        return null
    }

    /** At a travel place: «هل أنت مسافر؟» once per place a day, and not again for a while after «لا». */
    private fun checkPlace(ctx: Context, c: Config, lat: Double, lng: Double, accuracyM: Float) {
        if (accuracyM > MAX_AIRPORT_ACCURACY_M) return
        val place = placeAt(ctx, c, lat, lng, accuracyM) ?: return
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        if (now < p.getLong("quietUntil", 0L)) return
        if (p.getString("airportLast", null) == place.id && now - p.getLong("airportAt", 0L) < PLACE_GAP_MS) return
        p.edit().putString("airportLast", place.id).putLong("airportAt", now).apply()
        ask(ctx, c, place)
    }

    /** «هل أنت مسافر؟» with «نعم» (the travel dua plays, its text shows) and «لا». */
    private fun ask(ctx: Context, c: Config, place: Place) {
        val nm = ctx.getSystemService(NotificationManager::class.java)
        ensureChannel(ctx, c)
        val where = when (place.kind) {
            'b' -> c.placeStation
            'p' -> c.placePort
            else -> c.placeAirport
        }
        val body = c.askBody.replace("{place}", where)
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val yes = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            PendingIntent.getForegroundService(ctx, ASK_NOTIFICATION_ID, travelDuaIntent(ctx, c), flags)
        } else {
            PendingIntent.getService(ctx, ASK_NOTIFICATION_ID, travelDuaIntent(ctx, c), flags)
        }
        val no = PendingIntent.getBroadcast(
            ctx, ASK_NOTIFICATION_ID + 1,
            Intent(ctx, TravelLocationReceiver::class.java).setAction(ACTION_NO),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val n = NotificationCompat.Builder(ctx, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_rattil)
            .setContentTitle(c.airportTitle)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(yes)
            .addAction(0, c.yes, yes)
            .addAction(0, c.no, no)
            .setAutoCancel(true)
            .build()
        try {
            nm.notify(ASK_NOTIFICATION_ID, n)
        } catch (_: SecurityException) {
            // Notifications not allowed.
        }
    }

    /** CarDuaService playing the travel dua, its notification showing the dua's text and «إيقاف». */
    fun travelDuaIntent(ctx: Context, c: Config): Intent = Intent(ctx, CarDuaService::class.java)
        .setAction(CarDuaService.ACTION_PLAY)
        .putExtra(CarDuaService.EXTRA_ASSET, c.travelAsset)
        .putExtra(CarDuaService.EXTRA_TITLE, c.travelTitle)
        .putExtra(CarDuaService.EXTRA_TEXT, c.airportBody)
        .putExtra(CarDuaService.EXTRA_ROUTE, "dua:travel")
        .putExtra(CarDuaService.EXTRA_CANCEL, ASK_NOTIFICATION_ID)

    /** «لا»: not asked again for a few hours. */
    fun onNo(ctx: Context) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putLong("quietUntil", System.currentTimeMillis() + QUIET_AFTER_NO_MS).apply()
        ctx.getSystemService(NotificationManager::class.java).cancel(ASK_NOTIFICATION_ID)
    }

    private fun ensureChannel(ctx: Context, c: Config) {
        val nm = ctx.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && nm.getNotificationChannel(CHANNEL) == null) {
            nm.createNotificationChannel(NotificationChannel(CHANNEL, c.channel, NotificationManager.IMPORTANCE_DEFAULT))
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
        val body = c.body.replace("{km}", digits(Math.round(km), c.arabicDigits))
        post(ctx, c, NOTIFICATION_ID, c.title, body, "traveler")
    }

    private fun post(ctx: Context, c: Config, id: Int, title: String, body: String, route: String) {
        val nm = ctx.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && nm.getNotificationChannel(CHANNEL) == null) {
            nm.createNotificationChannel(NotificationChannel(CHANNEL, c.channel, NotificationManager.IMPORTANCE_DEFAULT))
        }
        val n = NotificationCompat.Builder(ctx, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_rattil)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(CarDua.openAppIntent(ctx, id, route))
            .setAutoCancel(true)
            .build()
        try {
            nm.notify(id, n)
        } catch (_: SecurityException) {
            // Notifications not allowed.
        }
    }

    const val ASK_NOTIFICATION_ID = 7_200_002
    private const val PLACE_GAP_MS = 24 * 60 * 60 * 1000L
    private const val QUIET_AFTER_NO_MS = 6 * 60 * 60 * 1000L
    private const val MAX_AIRPORT_ACCURACY_M = 3_000f
    private const val MAX_STATION_ACCURACY_M = 300f
    const val ACTION_NO = "org.rattil.app.TRAVEL_NO"
    const val ACTION_LOCATION = "org.rattil.app.TRAVEL_LOCATION"
    private const val CHANNEL = "travel_notice"
}

/** Background positions, and starting them again after a restart or an app update. */
class TravelLocationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            TravelAlert.ACTION_LOCATION -> {
                val loc = LocationResult.extractResult(intent)?.lastLocation ?: return
                TravelAlert.onPosition(context, loc.latitude, loc.longitude, if (loc.hasAccuracy()) loc.accuracy else 0f)
            }
            TravelAlert.ACTION_NO -> TravelAlert.onNo(context)
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> TravelAlert.apply(context)
        }
    }
}
