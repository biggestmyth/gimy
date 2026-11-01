package com.gymbro.app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingResult: MethodChannel.Result? = null
    private var pendingContents: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gimy/system")
            .setMethodCallHandler { call, result ->
                if (pendingResult != null) {
                    result.error("busy", "A file operation is already active.", null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "getAppVersion" -> {
                        val packageInfo = packageManager.getPackageInfo(packageName, 0)
                        val versionCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                            packageInfo.longVersionCode
                        } else {
                            @Suppress("DEPRECATION")
                            packageInfo.versionCode.toLong()
                        }
                        result.success("${packageInfo.versionName}+$versionCode")
                    }
                    "saveTextFile" -> {
                        pendingResult = result
                        pendingContents = call.argument<String>("contents") ?: ""
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = call.argument<String>("mimeType") ?: "application/json"
                            putExtra(
                                Intent.EXTRA_TITLE,
                                call.argument<String>("fileName") ?: "gimy-backup.json",
                            )
                        }
                        startActivityForResult(intent, REQUEST_SAVE)
                    }
                    "pickDataFile" -> {
                        pendingResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                            putExtra(
                                Intent.EXTRA_MIME_TYPES,
                                arrayOf(
                                    "text/csv",
                                    "text/comma-separated-values",
                                    "text/plain",
                                    "application/json",
                                ),
                            )
                        }
                        startActivityForResult(intent, REQUEST_OPEN)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_SAVE && requestCode != REQUEST_OPEN) return
        val result = pendingResult ?: return
        pendingResult = null
        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            pendingContents = null
            result.success(if (requestCode == REQUEST_SAVE) false else null)
            return
        }
        try {
            if (requestCode == REQUEST_SAVE) {
                writeText(data.data!!, pendingContents ?: "")
                pendingContents = null
                result.success(true)
            } else {
                result.success(readText(data.data!!))
            }
        } catch (error: Exception) {
            pendingContents = null
            result.error("file_io", error.message, null)
        }
    }

    private fun writeText(uri: Uri, contents: String) {
        contentResolver.openOutputStream(uri, "w").use { stream ->
            checkNotNull(stream) { "Unable to open the selected file." }
            stream.writer(Charsets.UTF_8).use { it.write(contents) }
        }
    }

    private fun readText(uri: Uri): String =
        contentResolver.openInputStream(uri).use { stream ->
            checkNotNull(stream) { "Unable to open the selected file." }
            stream.reader(Charsets.UTF_8).use { it.readText() }
        }

    companion object {
        private const val REQUEST_SAVE = 9201
        private const val REQUEST_OPEN = 9202
    }
}
