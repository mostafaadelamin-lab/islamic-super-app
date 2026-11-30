package org.rattil.app

import android.Manifest
import android.os.Build
import androidx.core.app.ActivityCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

// AudioServiceActivity (a FlutterActivity) lets the recitation keep playing with the screen off.
class MainActivity : AudioServiceActivity() {
    // «دعاء الركوب»: the list of paired devices waits for the Bluetooth permission answer.
    private var pairedResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // Qibla compass: the system heading (rotation-vector sensor), see HeadingStream.kt.
        EventChannel(messenger, "org.rattil.app/heading").setStreamHandler(HeadingStream(this))
        // Full adhan at prayer time: exact alarm + foreground service, see AdhanAlarms.kt.
        MethodChannel(messenger, "org.rattil.app/adhan").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "schedule" -> {
                        AdhanAlarms.schedule(
                            applicationContext,
                            AdhanAlarms.Alarm(
                                id = call.argument<Int>("id")!!,
                                atMillis = call.argument<Number>("atMillis")!!.toLong(),
                                title = call.argument<String>("title") ?: "",
                                body = call.argument<String>("body") ?: "",
                                stopLabel = call.argument<String>("stopLabel") ?: "Stop",
                                voice = call.argument<String>("voice") ?: "adhan",
                                playOnSilent = call.argument<Boolean>("playOnSilent") ?: false,
                            ),
                        )
                        result.success(null)
                    }
                    "cancelAll" -> {
                        AdhanAlarms.cancelAll(applicationContext)
                        result.success(null)
                    }
                    "pending" -> result.success(AdhanAlarms.load(applicationContext).size)
                    "canScheduleExact" -> result.success(AdhanAlarms.canScheduleExact(applicationContext))
                    // First-run setup and Settings > "Permissions and background" (DeviceSetup.kt).
                    "notificationsEnabled" -> result.success(DeviceSetup.notificationsEnabled(this))
                    "ignoringBatteryOptimizations" -> result.success(DeviceSetup.ignoringBatteryOptimizations(this))
                    "openBatterySettings" -> result.success(DeviceSetup.openBatterySettings(this))
                    "openExactAlarmSettings" -> result.success(DeviceSetup.openExactAlarmSettings(this))
                    "openAppSettings" -> result.success(DeviceSetup.openAppSettings(this))
                    "openNotificationSettings" -> result.success(DeviceSetup.openNotificationSettings(this))
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("adhan", e.message, null)
            }
        }
        // «دعاء الركوب» when the car's Bluetooth connects (CarDua.kt).
        MethodChannel(messenger, "org.rattil.app/car_dua").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "config" -> {
                        CarDua.save(
                            applicationContext,
                            CarDua.Config(
                                enabled = call.argument<Boolean>("enabled") ?: false,
                                devices = (call.argument<List<String>>("devices") ?: emptyList()).toSet(),
                                asset = call.argument<String>("asset") ?: "assets/audio/travel/206.mp3",
                                title = call.argument<String>("title") ?: "",
                                body = call.argument<String>("body") ?: "",
                                stop = call.argument<String>("stop") ?: "",
                                gapMinutes = call.argument<Int>("gapMinutes") ?: 30,
                            ),
                        )
                        result.success(null)
                    }
                    "paired" -> {
                        if (CarDua.canListPaired(this)) {
                            result.success(CarDua.paired(this))
                        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            pairedResult?.success(null)
                            pairedResult = result
                            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.BLUETOOTH_CONNECT), BT_REQUEST)
                        } else {
                            result.success(null)
                        }
                    }
                    "takeTurn" -> result.success(CarDua.takeTurn(applicationContext, call.argument<Int>("gapMinutes") ?: 30))
                    "openShortcuts" -> result.success(false)
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("car_dua", e.message, null)
            }
        }
        // The traveller's notice (TravelAlert.kt).
        MethodChannel(messenger, "org.rattil.app/travel").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "config" -> {
                        val before = TravelAlert.load(applicationContext)
                        val c = TravelAlert.Config(
                            enabled = call.argument<Boolean>("enabled") ?: false,
                            lat = call.argument<Number>("lat")?.toDouble() ?: 0.0,
                            lng = call.argument<Number>("lng")?.toDouble() ?: 0.0,
                            limitKm = call.argument<Int>("limitKm") ?: 80,
                            resetKm = call.argument<Int>("resetKm") ?: 25,
                            title = call.argument<String>("title") ?: "",
                            body = call.argument<String>("body") ?: "",
                            arabicDigits = call.argument<Boolean>("arabicDigits") ?: true,
                            channel = call.argument<String>("channel") ?: "Traveller notice",
                            airport = call.argument<Boolean>("airport") ?: false,
                            airportTitle = call.argument<String>("airportTitle") ?: "",
                            airportBody = call.argument<String>("airportBody") ?: "",
                            airportAsset = call.argument<String>("airportAsset") ?: "assets/content/airports.v1.json",
                            stationsAsset = call.argument<String>("stationsAsset") ?: "assets/content/stations.v1.json",
                            askBody = call.argument<String>("askBody") ?: "",
                            placeAirport = call.argument<String>("placeAirport") ?: "",
                            placeStation = call.argument<String>("placeStation") ?: "",
                            placePort = call.argument<String>("placePort") ?: "",
                            yes = call.argument<String>("yes") ?: "",
                            no = call.argument<String>("no") ?: "",
                            travelAsset = call.argument<String>("travelAsset") ?: "assets/audio/travel/207.mp3",
                            travelTitle = call.argument<String>("travelTitle") ?: "",
                        )
                        TravelAlert.save(applicationContext, c)
                        if (before.lat != c.lat || before.lng != c.lng || !c.enabled) TravelAlert.resetTrip(applicationContext)
                        TravelAlert.apply(applicationContext)
                        result.success(null)
                    }
                    "position" -> {
                        TravelAlert.onPosition(
                            applicationContext,
                            call.argument<Number>("lat")!!.toDouble(),
                            call.argument<Number>("lng")!!.toDouble(),
                        )
                        // The location permission may have just been given: start the background checks too.
                        TravelAlert.apply(applicationContext)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("travel", e.message, null)
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != BT_REQUEST) return
        val r = pairedResult ?: return
        pairedResult = null
        r.success(CarDua.paired(this))
    }

    companion object {
        private const val BT_REQUEST = 7_100
    }
}
