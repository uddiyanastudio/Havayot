package com.satya.hevayot

import android.app.WallpaperManager
import android.graphics.BitmapFactory
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val executor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hevayot/wallpaper")
            .setMethodCallHandler { call, result ->
                if (call.method == "setWallpaper") {
                    val bytes = call.arguments as ByteArray
                    executor.execute {
                        var ok = false
                        try {
                            val bmp = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                            val wm = WallpaperManager.getInstance(applicationContext)
                            wm.setBitmap(bmp, null, true, WallpaperManager.FLAG_SYSTEM)
                            ok = true
                        } catch (e: Exception) {
                            e.printStackTrace()
                        }
                        Handler(Looper.getMainLooper()).post { result.success(ok) }
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
