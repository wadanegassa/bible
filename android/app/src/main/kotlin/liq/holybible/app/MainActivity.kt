package liq.holybible.app

import android.os.Handler
import android.os.Looper
import com.google.android.play.core.appupdate.AppUpdateManager
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.assetpacks.AssetPackException
import com.google.android.play.core.assetpacks.AssetPackManager
import com.google.android.play.core.assetpacks.AssetPackManagerFactory
import com.google.android.play.core.assetpacks.AssetPackStateUpdateListener
import com.google.android.play.core.assetpacks.model.AssetPackErrorCode
import com.google.android.play.core.assetpacks.model.AssetPackStatus
import com.google.android.play.core.install.InstallStateUpdatedListener
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.InstallStatus
import com.google.android.play.core.install.model.UpdateAvailability
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val UPDATE_CHANNEL = "liq.holybible.app/play_update"
        private const val ASSET_PACK_CHANNEL = "liq.holybible.app/asset_packs"
        private const val DATA_PROTECTION_CHANNEL = "liq.holybible.app/data_protection"
        private const val REQUEST_CODE_UPDATE = 4109
    }

    private data class PendingPackRequest(
        val packName: String,
        val assetRelativePath: String,
        val result: MethodChannel.Result,
        var wifiDialogShown: Boolean = false,
    )

    private val mainHandler = Handler(Looper.getMainLooper())
    private var appUpdateManager: AppUpdateManager? = null
    private var installStateListener: InstallStateUpdatedListener? = null
    private var assetPackManager: AssetPackManager? = null
    private var assetPackChannel: MethodChannel? = null
    private var assetPackListener: AssetPackStateUpdateListener? = null
    private var pendingPackRequest: PendingPackRequest? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        appUpdateManager = AppUpdateManagerFactory.create(applicationContext)
        assetPackManager = AssetPackManagerFactory.getInstance(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATE_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "checkAndTriggerUpdate") {
                    checkPlayUpdate()
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DATA_PROTECTION_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "excludeFromBackup" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "path is required", null)
                        } else {
                            // Cloud/device backup is disabled in the manifest; this is a
                            // no-op success so Dart can share one API with iOS.
                            result.success(File(path).exists() || File(path).isDirectory)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        val packChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ASSET_PACK_CHANNEL)
        assetPackChannel = packChannel
        packChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "fetchPack" -> {
                    val packName = call.argument<String>("packName")
                    val assetPath = call.argument<String>("assetPath")
                    if (packName.isNullOrBlank() || assetPath.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "packName and assetPath are required", null)
                    } else {
                        fetchAssetPack(packName, assetPath, result)
                    }
                }
                "removePack" -> {
                    val packName = call.argument<String>("packName")
                    if (packName.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "packName is required", null)
                    } else {
                        assetPackManager?.removePack(packName)
                            ?.addOnSuccessListener { result.success(true) }
                            ?.addOnFailureListener { result.success(false) }
                            ?: result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onResume() {
        super.onResume()
        val manager = appUpdateManager ?: return
        manager.appUpdateInfo
            .addOnSuccessListener { info ->
                if (info.installStatus() == InstallStatus.DOWNLOADED) {
                    manager.completeUpdate()
                } else if (info.updateAvailability() == UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS) {
                    try {
                        manager.startUpdateFlowForResult(
                            info,
                            this,
                            AppUpdateOptions.newBuilder(AppUpdateType.IMMEDIATE).build(),
                            REQUEST_CODE_UPDATE,
                        )
                    } catch (_: Exception) {
                    }
                }
            }
            .addOnFailureListener { }
    }

    override fun onDestroy() {
        installStateListener?.let { listener ->
            appUpdateManager?.unregisterListener(listener)
        }
        installStateListener = null
        assetPackListener?.let { listener ->
            assetPackManager?.unregisterListener(listener)
        }
        assetPackListener = null
        pendingPackRequest = null
        super.onDestroy()
    }

    private fun checkPlayUpdate() {
        val manager = appUpdateManager ?: return
        if (installStateListener == null) {
            val listener = InstallStateUpdatedListener { state ->
                if (state.installStatus() == InstallStatus.DOWNLOADED) {
                    manager.completeUpdate()
                }
            }
            installStateListener = listener
            manager.registerListener(listener)
        }

        manager.appUpdateInfo
            .addOnSuccessListener { info ->
                if (info.updateAvailability() != UpdateAvailability.UPDATE_AVAILABLE) {
                    return@addOnSuccessListener
                }
                val updateType = when {
                    info.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE) -> AppUpdateType.FLEXIBLE
                    info.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE) -> AppUpdateType.IMMEDIATE
                    else -> null
                } ?: return@addOnSuccessListener

                try {
                    manager.startUpdateFlowForResult(
                        info,
                        this,
                        AppUpdateOptions.newBuilder(updateType).build(),
                        REQUEST_CODE_UPDATE,
                    )
                } catch (_: Exception) {
                }
            }
            .addOnFailureListener {
                // Offline, sideloaded build, or Play Store unavailable: stay silent.
            }
    }

    private fun resolveAssetFilePath(packName: String, assetRelativePath: String): String? {
        val loc = assetPackManager?.getPackLocation(packName) ?: return null
        val assetsRoot = loc.assetsPath() ?: return null
        val file = File(assetsRoot, assetRelativePath)
        return if (file.exists()) file.absolutePath else null
    }

    private fun mapAssetErrorCode(code: Int): Pair<String, String> {
        return when (code) {
            AssetPackErrorCode.NETWORK_ERROR ->
                "OFFLINE" to "No internet connection. Connect to the internet and try again."
            AssetPackErrorCode.INSUFFICIENT_STORAGE ->
                "LOW_STORAGE" to "Not enough storage space available on this device."
            AssetPackErrorCode.APP_UNAVAILABLE,
            AssetPackErrorCode.PACK_UNAVAILABLE,
            AssetPackErrorCode.API_NOT_AVAILABLE,
            AssetPackErrorCode.APP_NOT_OWNED,
            AssetPackErrorCode.UNRECOGNIZED_INSTALLATION ->
                "PLAY_STORE_REQUIRED" to "Google Play Store installation and internet access are required to download."
            AssetPackErrorCode.ACCESS_DENIED ->
                "ACCESS_DENIED" to "Download permission denied by device or Play Store."
            else ->
                "PACK_FAILED" to "Download failed (code $code). Please check your internet connection."
        }
    }

    private fun failPendingPack(request: PendingPackRequest, code: String, message: String) {
        if (pendingPackRequest !== request) return
        pendingPackRequest = null
        mainHandler.post {
            try {
                request.result.error(code, message, null)
            } catch (_: IllegalStateException) {
            }
        }
    }

    private fun completePendingPack(request: PendingPackRequest, path: String) {
        if (pendingPackRequest !== request) return
        pendingPackRequest = null
        mainHandler.post {
            try {
                request.result.success(path)
            } catch (_: IllegalStateException) {
            }
        }
    }

    private fun fetchAssetPack(
        packName: String,
        assetRelativePath: String,
        result: MethodChannel.Result,
    ) {
        val manager = assetPackManager
        if (manager == null) {
            result.error("PLAY_STORE_REQUIRED", "Play Asset Delivery is unavailable", null)
            return
        }

        val existingPath = resolveAssetFilePath(packName, assetRelativePath)
        if (existingPath != null) {
            result.success(existingPath)
            return
        }

        if (pendingPackRequest != null) {
            result.error("BUSY", "Another Bible download is already in progress", null)
            return
        }

        val request = PendingPackRequest(
            packName = packName,
            assetRelativePath = assetRelativePath,
            result = result,
        )
        pendingPackRequest = request

        if (assetPackListener == null) {
            val listener = AssetPackStateUpdateListener { state ->
                val current = pendingPackRequest ?: return@AssetPackStateUpdateListener
                if (state.name() != current.packName) return@AssetPackStateUpdateListener

                when (state.status()) {
                    AssetPackStatus.DOWNLOADING,
                    AssetPackStatus.TRANSFERRING -> {
                        val total = state.totalBytesToDownload()
                        val progress = if (total > 0) {
                            (state.bytesDownloaded().toDouble() / total.toDouble()).coerceIn(0.0, 1.0)
                        } else {
                            0.0
                        }
                        mainHandler.post {
                            assetPackChannel?.invokeMethod(
                                "onProgress",
                                mapOf("packName" to current.packName, "progress" to progress),
                            )
                        }
                    }
                    AssetPackStatus.COMPLETED -> {
                        val path = resolveAssetFilePath(current.packName, current.assetRelativePath)
                        if (path != null) {
                            completePendingPack(current, path)
                        } else {
                            failPendingPack(
                                current,
                                "ASSET_NOT_FOUND",
                                "Downloaded pack is missing ${current.assetRelativePath}",
                            )
                        }
                    }
                    AssetPackStatus.WAITING_FOR_WIFI -> {
                        if (!current.wifiDialogShown) {
                            current.wifiDialogShown = true
                            try {
                                @Suppress("DEPRECATION")
                                manager.showConfirmationDialog(this)
                            } catch (_: Exception) {
                            }
                        }
                    }
                    AssetPackStatus.FAILED -> {
                        val (code, msg) = mapAssetErrorCode(state.errorCode())
                        failPendingPack(current, code, msg)
                    }
                    AssetPackStatus.CANCELED -> {
                        failPendingPack(current, "PACK_CANCELED", "Download was canceled")
                    }
                    else -> {}
                }
            }
            assetPackListener = listener
            manager.registerListener(listener)
        }

        manager.fetch(listOf(packName))
            .addOnSuccessListener { states ->
                val current = pendingPackRequest ?: return@addOnSuccessListener
                if (current.packName != packName) return@addOnSuccessListener
                val state = states.packStates()[packName]
                if (state?.status() == AssetPackStatus.COMPLETED) {
                    val path = resolveAssetFilePath(packName, assetRelativePath)
                    if (path != null) {
                        completePendingPack(current, path)
                    }
                }
            }
            .addOnFailureListener { error ->
                val current = pendingPackRequest ?: return@addOnFailureListener
                if (error is AssetPackException) {
                    val (code, msg) = mapAssetErrorCode(error.errorCode)
                    failPendingPack(current, code, msg)
                } else {
                    failPendingPack(
                        current,
                        "PLAY_STORE_REQUIRED",
                        error.localizedMessage
                            ?: "This build cannot download Play Asset packs. Install from Google Play (or Internal App Sharing) and try again.",
                    )
                }
            }
    }
}
