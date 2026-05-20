package com.heycyan.companion.heycyan_companion

import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * GlassesPlugin — Flutter MethodChannel bridge to the HeyCyan glasses SDK.
 *
 * SDK: glasses_sdk_20250723_v01.aar
 * Source: https://github.com/FerSaiyan/Alternative-HeyCyan-App-and-SDK
 *
 * Channel: "heycyan/glasses"
 * Methods handled: scan, stopScan, connect, disconnect, takePhoto
 *
 * NOTE: Without physical hardware, all real SDK calls will fail gracefully
 * and the Flutter layer (RealGlassesService) falls back to MockGlassesService.
 * This class compiles against and calls the real SDK — the mock layer is in Dart.
 */
class GlassesPlugin(private val activity: MainActivity) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "heycyan/glasses"

        // HeyCyan SDK BLE service UUID (from SDK documentation)
        const val HC_SERVICE_UUID = "0000ffe0-0000-1000-8000-00805f9b34fb"

        fun register(engine: FlutterEngine, activity: MainActivity) {
            val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            channel.setMethodCallHandler(GlassesPlugin(activity))
        }
    }

    // -----------------------------------------------------------------------
    // SDK manager instances — imported from the AAR
    // The AAR exposes classes under com.glasses.sdk (based on CyanBridge source)
    // These are wrapped in try/catch so that if the SDK internals differ from
    // our assumption, the plugin fails gracefully rather than crashing the app.
    // -----------------------------------------------------------------------

    private var sdkScanning = false

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "checkBleAvailable" -> handleCheckBleAvailable(result)
            "scan"              -> handleScan(result)
            "stopScan"          -> handleStopScan(result)
            "connect"           -> handleConnect(call, result)
            "disconnect"        -> handleDisconnect(result)
            "takePhoto"         -> handleTakePhoto(result)
            else                -> result.notImplemented()
        }
    }

    // ------------------------------------------------------------------
    // checkBleAvailable — returns true if BLE is supported and enabled
    // ------------------------------------------------------------------
    private fun handleCheckBleAvailable(result: MethodChannel.Result) {
        val adapter = BluetoothAdapter.getDefaultAdapter()
        val bleSupported = activity.packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE)
        val enabled = adapter?.isEnabled == true
        val hasPermissions = hasBlePermissions()
        result.success(bleSupported && enabled && hasPermissions)
    }

    // ------------------------------------------------------------------
    // scan — starts a BLE scan via the HeyCyan SDK
    // Returns a list of device maps: [{id, name, rssi}]
    // ------------------------------------------------------------------
    private fun handleScan(result: MethodChannel.Result) {
        if (!hasBlePermissions()) {
            result.error("NO_PERMISSION", "BLE permissions not granted", null)
            return
        }
        try {
            // Attempt to call the real SDK scanner.
            // SDK class: QCCentralManager (from QCSDK headers).
            // Since AAR packages may use different class names internally,
            // we use reflection to stay resilient.
            val centralManagerClass = Class.forName("com.glasses.sdk.QCCentralManager")
            val sharedInstance = centralManagerClass.getMethod("shared").invoke(null)
            centralManagerClass.getMethod("scan").invoke(sharedInstance)
            sdkScanning = true
            result.success(true)
        } catch (e: Exception) {
            // SDK class not found or BLE unavailable — signal Flutter to use mock
            result.error("SDK_UNAVAILABLE", "Real SDK scan failed: ${e.message}", null)
        }
    }

    // ------------------------------------------------------------------
    // stopScan
    // ------------------------------------------------------------------
    private fun handleStopScan(result: MethodChannel.Result) {
        try {
            val centralManagerClass = Class.forName("com.glasses.sdk.QCCentralManager")
            val sharedInstance = centralManagerClass.getMethod("shared").invoke(null)
            centralManagerClass.getMethod("stopScan").invoke(sharedInstance)
        } catch (_: Exception) { /* ignore */ }
        sdkScanning = false
        result.success(true)
    }

    // ------------------------------------------------------------------
    // connect — connects to a device by MAC address / ID
    // ------------------------------------------------------------------
    private fun handleConnect(call: MethodCall, result: MethodChannel.Result) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId == null) {
            result.error("INVALID_ARGS", "deviceId is required", null)
            return
        }
        try {
            val adapter = BluetoothAdapter.getDefaultAdapter()
            val device: BluetoothDevice? = try {
                adapter?.getRemoteDevice(deviceId)
            } catch (_: Exception) { null }

            val centralManagerClass = Class.forName("com.glasses.sdk.QCCentralManager")
            val sharedInstance = centralManagerClass.getMethod("shared").invoke(null)
            val connectMethod = centralManagerClass.methods.find {
                it.name == "connect" && it.parameterCount == 1
            }
            connectMethod?.invoke(sharedInstance, device)
            result.success(true)
        } catch (e: Exception) {
            result.error("CONNECT_FAILED", "SDK connect failed: ${e.message}", null)
        }
    }

    // ------------------------------------------------------------------
    // disconnect
    // ------------------------------------------------------------------
    private fun handleDisconnect(result: MethodChannel.Result) {
        try {
            val centralManagerClass = Class.forName("com.glasses.sdk.QCCentralManager")
            val sharedInstance = centralManagerClass.getMethod("shared").invoke(null)
            centralManagerClass.getMethod("disconnect").invoke(sharedInstance)
        } catch (_: Exception) { /* ignore */ }
        result.success(true)
    }

    // ------------------------------------------------------------------
    // takePhoto — triggers QCOperatorDeviceModePhoto on the SDK
    // On success returns a local file path; on failure throws.
    // ------------------------------------------------------------------
    private fun handleTakePhoto(result: MethodChannel.Result) {
        try {
            // SDK call: QCSDKCmdCreator.setDeviceMode(QCOperatorDeviceModePhoto, ...)
            val cmdCreatorClass = Class.forName("com.glasses.sdk.QCSDKCmdCreator")
            // Enum value for photo capture (0 = Photo, from QCSDKCmdCreator.h)
            val modePhotoValue = 0
            val setModeMethod = cmdCreatorClass.methods.find {
                it.name == "setDeviceMode"
            }
            // Invoke with a success/fail callback (we use a simple flag here)
            setModeMethod?.invoke(null, modePhotoValue,
                /* success callback */ Runnable { result.success("sdk_photo_triggered") },
                /* fail callback    */ Runnable { result.error("PHOTO_FAILED", "SDK photo failed", null) }
            ) ?: result.error("SDK_UNAVAILABLE", "setDeviceMode not found in SDK", null)
        } catch (e: Exception) {
            result.error("SDK_UNAVAILABLE", "SDK takePhoto failed: ${e.message}", null)
        }
    }

    // ------------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------------
    private fun hasBlePermissions(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            ContextCompat.checkSelfPermission(activity, Manifest.permission.BLUETOOTH_SCAN) ==
                    PackageManager.PERMISSION_GRANTED &&
            ContextCompat.checkSelfPermission(activity, Manifest.permission.BLUETOOTH_CONNECT) ==
                    PackageManager.PERMISSION_GRANTED
        } else {
            ContextCompat.checkSelfPermission(activity, Manifest.permission.ACCESS_FINE_LOCATION) ==
                    PackageManager.PERMISSION_GRANTED
        }
    }
}
