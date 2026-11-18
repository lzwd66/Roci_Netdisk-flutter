package com.proj_roci.netdisk.net_disk

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import androidx.core.content.IntentCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "net_disk/share"
    }

    private var channel: MethodChannel? = null
    private var dartReady = false
    private var pending: List<Map<String, String>> = emptyList()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // 冷启动只处理一次；Activity 重建时避免重复上传。
        if (savedInstanceState == null) {
            handleShare(intent)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "ready" -> {
                        // Dart 就绪，把冷启动期间暂存的文件交给它。
                        dartReady = true
                        result.success(pending)
                        pending = emptyList()
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleShare(intent)
    }

    /// 复制放后台线程，避免分享大文件时阻塞 Flutter 首帧。
    private fun handleShare(intent: Intent?) {
        if (intent == null) return

        val uris = when (intent.action) {
            Intent.ACTION_SEND -> listOfNotNull(
                IntentCompat.getParcelableExtra(
                    intent,
                    Intent.EXTRA_STREAM,
                    Uri::class.java,
                ),
            )
            Intent.ACTION_SEND_MULTIPLE ->
                IntentCompat.getParcelableArrayListExtra(
                    intent,
                    Intent.EXTRA_STREAM,
                    Uri::class.java,
                ).orEmpty()
            Intent.ACTION_VIEW -> listOfNotNull(intent.data)
            else -> return
        }
        if (uris.isEmpty()) return

        thread {
            val files = uris.mapNotNull { copyToCache(it) }
            if (files.isEmpty()) return@thread

            runOnUiThread {
                if (isFinishing || isDestroyed) return@runOnUiThread
                if (dartReady) {
                    channel?.invokeMethod("shareFiles", files)
                } else {
                    pending = pending + files
                }
            }
        }
    }

    /// 拷到 cacheDir/file_picker/ 下：主页“清理上传缓存”按钮会连带清掉这里。
    /// 磁盘文件名随机，原始文件名只作为上传名交给 Dart，不参与文件系统路径。
    private fun copyToCache(uri: Uri): Map<String, String>? {
        val name = queryDisplayName(uri)
            ?: uri.lastPathSegment?.substringAfterLast('/')
            ?: "shared"

        val dir = File(cacheDir, "file_picker").apply { mkdirs() }
        val target = try {
            File.createTempFile("share_", null, dir)
        } catch (_: Exception) {
            return null
        }

        return try {
            val input = contentResolver.openInputStream(uri) ?: error("no stream")
            input.use { source ->
                target.outputStream().use { sink -> source.copyTo(sink) }
            }
            mapOf("path" to target.absolutePath, "name" to name)
        } catch (_: Exception) {
            target.delete()
            null
        }
    }

    private fun queryDisplayName(uri: Uri): String? = try {
        contentResolver.query(
            uri,
            arrayOf(OpenableColumns.DISPLAY_NAME),
            null,
            null,
            null,
        )?.use { cursor ->
            val index = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
            if (index >= 0 && cursor.moveToFirst()) cursor.getString(index) else null
        }?.takeIf { it.isNotBlank() }
    } catch (_: Exception) {
        null
    }
}