package com.ppgheartratemonitor

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Color
import android.media.Image
import com.mrousavy.camera.frameprocessors.Frame
import com.mrousavy.camera.frameprocessors.FrameProcessorPlugin
import com.ppgheartratemonitor.utils.YuvToRgbConverter

class HeartRateFrameProcessorPlugin(context: Context) : FrameProcessorPlugin() {

    private val yuvToRgbConverter = YuvToRgbConverter(context)
    private val hueFilter = BandPassFilter()
    private val pulseDetector = PulseDetector()

    private var bpm = 0
    private var state = "RECORDING"
    private var validFrameCounter = 0

    private fun calculateAverageColor(bitmap: Bitmap): Int {
        var red = 0
        var green = 0
        var blue = 0
        val width = bitmap.width
        val height = bitmap.height
        val pixelCount = width * height
        val pixels = IntArray(pixelCount)
        bitmap.getPixels(pixels, 0, width, 0, 0, width, height)
        for (color in pixels) {
            red += Color.red(color)
            green += Color.green(color)
            blue += Color.blue(color)
        }
        return Color.rgb(red / pixelCount, green / pixelCount, blue / pixelCount)
    }

    private fun reset() {
        pulseDetector.reset()
        validFrameCounter = 0
        state = "BEGIN"
        bpm = 0
    }

    @SuppressLint("UnsafeOptInUsageError")
    @Throws(Throwable::class)
    override fun callback(frame: Frame, params: Map<String, Any>?): Any? {
        val image: Image = frame.image ?: return null

        if (params?.get("reset") == true) {
            reset()
        }

        val bitmap = Bitmap.createBitmap(image.width, image.height, Bitmap.Config.ARGB_8888)
        yuvToRgbConverter.yuvToRgb(image, bitmap)

        val higher = maxOf(bitmap.width, bitmap.height)
        val lower = minOf(bitmap.width, bitmap.height)
        val resizedHeight = 100
        val resizedWidth = ((lower.toFloat() / higher.toFloat()) * resizedHeight).toInt()
        val resized = Bitmap.createScaledBitmap(bitmap, resizedWidth, resizedHeight, false)
        val average = calculateAverageColor(resized)

        val hsv = FloatArray(3)
        Color.colorToHSV(average, hsv)
        val hue = hsv[0]
        val saturation = hsv[1]
        val brightness = hsv[2]

        if (saturation > 0.5 && brightness > 0.5) {
            state = "RECORDING"
            bpm = (60.0f / pulseDetector.getAverage()).toInt()
            validFrameCounter++

            if (validFrameCounter > 60) {
                val filtered = hueFilter.processValue(hue.toDouble())
                pulseDetector.addNewValue(filtered, System.currentTimeMillis() / 1000.0)
            }
        } else {
            reset()
        }

        return hashMapOf(
            "BPM" to bpm,
            "state" to state,
            "count" to validFrameCounter,
        )
    }
}
