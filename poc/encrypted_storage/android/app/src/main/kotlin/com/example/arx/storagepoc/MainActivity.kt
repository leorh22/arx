package com.example.arx.storagepoc

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val storage = EncryptedStoragePoc(applicationContext)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                if (call.method != "runTests" && call.method != "clearArtifacts") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (call.arguments != null) {
                    result.error("INVALID_ARGUMENTS", "Experimental methods take no arguments.", null)
                    return@setMethodCallHandler
                }
                if (!busy.compareAndSet(false, true)) {
                    result.error("BUSY", "An experimental operation is already running.", null)
                    return@setMethodCallHandler
                }
                worker.execute {
                    var response: Map<String, Any?>? = null
                    var failure: Pair<String, String>? = null
                    try {
                        if (call.method == "runTests") {
                            response = storage.runTests()
                        } else {
                            storage.clearArtifacts()
                        }
                    } catch (_: Exception) {
                        failure = "OPERATION_FAILED" to "Experimental operation failed."
                    } catch (_: LinkageError) {
                        failure = "NATIVE_UNAVAILABLE" to "Native library is unavailable."
                    } finally {
                        busy.set(false)
                    }
                    if (failure == null) {
                        result.success(response)
                    } else {
                        result.error(failure.first, failure.second, null)
                    }
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    companion object {
        private const val CHANNEL = "com.example.arx.storagepoc/storage"
        // Shared across activity recreation so cleanup and test runs cannot overlap.
        private val busy = AtomicBoolean(false)
        private val worker = Executors.newSingleThreadExecutor()
    }
}
