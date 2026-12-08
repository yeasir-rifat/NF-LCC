package com.dlcc.dlcc

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

class MainActivity : FlutterActivity() {
    private var onPermission: ((Boolean) -> Unit)? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dlcc/files")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveToDownloads" -> {
                        val name = call.argument<String>("name")!!
                        val mime = call.argument<String>("mime")!!
                        val bytes = call.argument<ByteArray>("bytes")!!
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            try {
                                result.success(saveWithMediaStore(name, mime, bytes))
                            } catch (e: Exception) {
                                result.error("save", e.message, null)
                            }
                        } else {
                            withStoragePermission { granted ->
                                if (!granted) {
                                    result.error("permission", "Storage permission denied", null)
                                } else {
                                    try {
                                        saveLegacy(name, mime, bytes) { uri -> result.success(uri) }
                                    } catch (e: Exception) {
                                        result.error("save", e.message, null)
                                    }
                                }
                            }
                        }
                    }
                    "open" -> {
                        val intent = Intent(Intent.ACTION_VIEW)
                            .setDataAndType(Uri.parse(call.argument<String>("uri")), call.argument<String>("mime"))
                            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                        try {
                            startActivity(intent)
                            result.success(true)
                        } catch (e: ActivityNotFoundException) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** Android 10+: no permission needed, the file goes to Downloads via MediaStore. */
    private fun saveWithMediaStore(name: String, mime: String, bytes: ByteArray): String {
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, mime)
            put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
            ?: throw IOException("MediaStore insert failed")
        contentResolver.openOutputStream(uri)?.use { it.write(bytes) }
            ?: throw IOException("Cannot write $uri")
        values.clear()
        values.put(MediaStore.MediaColumns.IS_PENDING, 0)
        contentResolver.update(uri, values, null, null)
        return uri.toString()
    }

    /** Android 7–9: write to the public Downloads folder, then index it. */
    @Suppress("DEPRECATION")
    private fun saveLegacy(name: String, mime: String, bytes: ByteArray, done: (String?) -> Unit) {
        val dir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        dir.mkdirs()
        val base = name.substringBeforeLast('.')
        val ext = name.substringAfterLast('.', "")
        var file = File(dir, name)
        var n = 1
        while (file.exists()) file = File(dir, "$base ($n).$ext").also { n++ }
        file.writeBytes(bytes)
        MediaScannerConnection.scanFile(this, arrayOf(file.path), arrayOf(mime)) { _, uri ->
            runOnUiThread { done(uri?.toString()) }
        }
    }

    private fun withStoragePermission(then: (Boolean) -> Unit) {
        val p = Manifest.permission.WRITE_EXTERNAL_STORAGE
        if (checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED) return then(true)
        onPermission = then
        requestPermissions(arrayOf(p), STORAGE_REQUEST)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == STORAGE_REQUEST) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            onPermission?.invoke(granted)
            onPermission = null
        }
    }

    companion object {
        private const val STORAGE_REQUEST = 4101
    }
}
