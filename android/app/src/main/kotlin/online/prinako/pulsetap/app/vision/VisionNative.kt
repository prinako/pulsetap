package online.prinako.pulsetap.app.vision

import android.graphics.Bitmap
import android.graphics.Color
import kotlin.math.abs

data class TemplateMatchResult(
    val centerX: Float,
    val centerY: Float,
    val score: Float
)

object VisionNative {
    @Volatile
    private var nativeLoaded: Boolean = false

    init {
        try {
            System.loadLibrary("pulsetap_vision")
            nativeLoaded = true
        } catch (_: UnsatisfiedLinkError) {
            nativeLoaded = false
        }
    }

    private external fun nativeMatchColor(
        screenBitmap: Bitmap,
        x: Int,
        y: Int,
        targetArgb: Int,
        tolerance: Int
    ): Boolean

    private external fun nativeFindTemplate(
        screenBitmap: Bitmap,
        templateBitmap: Bitmap,
        threshold: Float,
        coarseStride: Int
    ): FloatArray?

    fun matchColor(
        screenBitmap: Bitmap,
        x: Int,
        y: Int,
        targetArgb: Int,
        tolerance: Int
    ): Boolean {
        val rgba = ensureArgb8888(screenBitmap)
        return if (nativeLoaded) {
            nativeMatchColor(rgba, x, y, targetArgb, tolerance)
        } else {
            kotlinFallbackMatchColor(rgba, x, y, targetArgb, tolerance)
        }
    }

    fun findTemplate(
        screenBitmap: Bitmap,
        templateBitmap: Bitmap,
        threshold: Float,
        coarseStride: Int = 4
    ): TemplateMatchResult? {
        val sRgba = ensureArgb8888(screenBitmap)
        val tRgba = ensureArgb8888(templateBitmap)
        if (!nativeLoaded) return null
        val res = nativeFindTemplate(sRgba, tRgba, threshold, coarseStride) ?: return null
        if (res.size < 3) return null
        return TemplateMatchResult(res[0], res[1], res[2])
    }

    private fun ensureArgb8888(bitmap: Bitmap): Bitmap {
        return if (bitmap.config == Bitmap.Config.ARGB_8888) {
            bitmap
        } else {
            bitmap.copy(Bitmap.Config.ARGB_8888, false)
        }
    }

    private fun kotlinFallbackMatchColor(
        bitmap: Bitmap,
        x: Int,
        y: Int,
        targetArgb: Int,
        tolerance: Int
    ): Boolean {
        if (x < 0 || y < 0 || x >= bitmap.width || y >= bitmap.height) return false
        val px = bitmap.getPixel(x, y)
        return abs(Color.red(px) - Color.red(targetArgb)) <= tolerance &&
            abs(Color.green(px) - Color.green(targetArgb)) <= tolerance &&
            abs(Color.blue(px) - Color.blue(targetArgb)) <= tolerance
    }
}
