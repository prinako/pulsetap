package online.prinako.pulsetap.app.service

import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.PixelFormat
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import online.prinako.pulsetap.app.R
import java.io.File
import java.io.FileOutputStream

class ScreenCaptureService : Service() {

    private var mediaProjection: MediaProjection? = null
    private var projectionCallback: MediaProjection.Callback? = null
    private var virtualDisplay: VirtualDisplay? = null
    private var imageReader: ImageReader? = null
    private val frameLock = Any()

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            teardownProjection()
            instance = null
            stopSelf()
            return START_NOT_STICKY
        }

        val resultCode = intent?.getIntExtra(EXTRA_RESULT_CODE, Activity.RESULT_CANCELED)
            ?: Activity.RESULT_CANCELED
        val resultData: Intent? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent?.getParcelableExtra(EXTRA_RESULT_DATA, Intent::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent?.getParcelableExtra(EXTRA_RESULT_DATA)
        }

        if (resultCode != Activity.RESULT_OK || resultData == null) {
            stopSelf()
            return START_NOT_STICKY
        }

        startForegroundWithNotification()
        setupProjection(resultCode, resultData)
        instance = this
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        teardownProjection()
        instance = null
        super.onDestroy()
    }

    private fun startForegroundWithNotification() {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                getString(R.string.capture_notification_title),
                NotificationManager.IMPORTANCE_LOW
            )
            nm.createNotificationChannel(channel)
        }

        val notification: Notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(getString(R.string.capture_notification_title))
            .setContentText(getString(R.string.capture_notification_body))
            .setSmallIcon(R.mipmap.ic_launcher)
            .setOngoing(true)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun setupProjection(resultCode: Int, data: Intent) {
        teardownProjection()
        val mgr = getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
        val projection = mgr.getMediaProjection(resultCode, data) ?: return

        val callback = object : MediaProjection.Callback() {
            override fun onStop() {
                teardownProjection()
                stopSelf()
            }
        }
        projection.registerCallback(callback, Handler(Looper.getMainLooper()))

        val metrics = resources.displayMetrics
        val width = metrics.widthPixels.coerceAtLeast(1)
        val height = metrics.heightPixels.coerceAtLeast(1)
        val density = metrics.densityDpi

        val reader = ImageReader.newInstance(width, height, PixelFormat.RGBA_8888, 2)
        val display = projection.createVirtualDisplay(
            "PulseTapCapture",
            width,
            height,
            density,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            reader.surface,
            null,
            null
        )

        mediaProjection = projection
        projectionCallback = callback
        imageReader = reader
        virtualDisplay = display
    }

    fun captureLatestFrame(): Bitmap? {
        synchronized(frameLock) {
            val reader = imageReader ?: return null
            val image = reader.acquireLatestImage() ?: return null
            return try {
                val plane = image.planes[0]
                val buffer = plane.buffer
                val pixelStride = plane.pixelStride
                val rowStride = plane.rowStride
                val rowPadding = rowStride - pixelStride * image.width
                val padded = Bitmap.createBitmap(
                    image.width + rowPadding / pixelStride,
                    image.height,
                    Bitmap.Config.ARGB_8888
                )
                padded.copyPixelsFromBuffer(buffer)
                if (padded.width == image.width) {
                    padded
                } else {
                    val cropped = Bitmap.createBitmap(padded, 0, 0, image.width, image.height)
                    padded.recycle()
                    cropped
                }
            } catch (_: Exception) {
                null
            } finally {
                image.close()
            }
        }
    }

    fun captureRegionToFile(x: Int, y: Int, w: Int, h: Int, outPath: String): Boolean {
        val frame = captureLatestFrame() ?: return false
        return try {
            val sx = x.coerceIn(0, (frame.width - 1).coerceAtLeast(0))
            val sy = y.coerceIn(0, (frame.height - 1).coerceAtLeast(0))
            val sw = w.coerceIn(1, (frame.width - sx).coerceAtLeast(1))
            val sh = h.coerceIn(1, (frame.height - sy).coerceAtLeast(1))
            val crop = Bitmap.createBitmap(frame, sx, sy, sw, sh)
            val file = File(outPath)
            file.parentFile?.mkdirs()
            FileOutputStream(file).use { fos ->
                crop.compress(Bitmap.CompressFormat.PNG, 100, fos)
            }
            crop.recycle()
            true
        } catch (_: Exception) {
            false
        } finally {
            frame.recycle()
        }
    }

    private fun teardownProjection() {
        synchronized(frameLock) {
            try {
                virtualDisplay?.release()
            } catch (_: Exception) {
            }
            virtualDisplay = null
            try {
                imageReader?.close()
            } catch (_: Exception) {
            }
            imageReader = null
            try {
                projectionCallback?.let { mediaProjection?.unregisterCallback(it) }
            } catch (_: Exception) {
            }
            projectionCallback = null
            try {
                mediaProjection?.stop()
            } catch (_: Exception) {
            }
            mediaProjection = null
        }
    }

    companion object {
        const val ACTION_STOP = "online.prinako.pulsetap.app.STOP_CAPTURE"
        const val EXTRA_RESULT_CODE = "result_code"
        const val EXTRA_RESULT_DATA = "result_data"
        private const val CHANNEL_ID = "pulsetap_capture"
        private const val NOTIFICATION_ID = 2001

        @Volatile
        var instance: ScreenCaptureService? = null
            private set

        val isRunning: Boolean
            get() = instance != null
    }
}
