package io.github.ahhska.kyedae

import android.app.Activity
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

private const val SAVE_REQUEST = 4101
private const val OPEN_REQUEST = 4102

/** Backup files and the haptics/tap-sound switch, without extra plugins. */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var pendingText = ""
    private var pendingName = ""

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kyedae/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveToDownloads" -> save(
                        call.argument<String>("name")!!,
                        call.argument<String>("text")!!,
                        result,
                    )
                    "pickFile" -> pick(result)
                    "share" -> {
                        val send = Intent(Intent.ACTION_SEND)
                            .setType("text/plain")
                            .putExtra(Intent.EXTRA_TEXT, call.argument<String>("text")!!)
                        startActivity(Intent.createChooser(send, "Share Kyedae"))
                        result.success(null)
                    }
                    "setFeedback" -> {
                        val enabled = call.argument<Boolean>("enabled")!!
                        window.decorView.isHapticFeedbackEnabled = enabled
                        window.decorView.isSoundEffectsEnabled = enabled
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun save(name: String, text: String, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // Writes straight into Downloads; no permission needed.
            try {
                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, name)
                    put(MediaStore.MediaColumns.MIME_TYPE, "application/json")
                    put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                }
                val uri = contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                    ?: throw IllegalStateException("Could not create the file")
                write(uri, text)
                result.success("Downloads")
            } catch (e: Exception) {
                result.error("save", e.message, null)
            }
            return
        }
        // Android 9 and older: let the person choose where to save.
        if (busy(result)) return
        pendingName = name
        pendingText = text
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/json")
            .putExtra(Intent.EXTRA_TITLE, name)
        startActivityForResult(intent, SAVE_REQUEST)
    }

    private fun pick(result: MethodChannel.Result) {
        if (busy(result)) return
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        startActivityForResult(intent, OPEN_REQUEST)
    }

    private fun busy(result: MethodChannel.Result): Boolean {
        if (pending != null) {
            result.error("busy", "A file window is already open", null)
            return true
        }
        pending = result
        return false
    }

    private fun write(uri: Uri, text: String) {
        val stream = contentResolver.openOutputStream(uri)
            ?: throw IllegalStateException("Could not open the file")
        stream.use { it.write(text.toByteArray()) }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != SAVE_REQUEST && requestCode != OPEN_REQUEST) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null) // cancelled
            return
        }
        try {
            if (requestCode == SAVE_REQUEST) {
                write(uri, pendingText)
                result.success(pendingName)
            } else {
                val stream = contentResolver.openInputStream(uri)
                    ?: throw IllegalStateException("Could not open the file")
                result.success(stream.bufferedReader().use { it.readText() })
            }
        } catch (e: Exception) {
            result.error("file", e.message, null)
        }
    }
}
