package com.ppgheartratemonitor

class PulseDetector {
    companion object {
        private const val MAX_PERIODS_TO_STORE = 40
        private const val AVERAGE_SIZE = 40
        private const val MAX_PERIOD = 1.5
        private const val MIN_PERIOD = 0.1
        private const val INVALID_ENTRY = -100.0
    }

    private val upVals = DoubleArray(AVERAGE_SIZE) { INVALID_ENTRY }
    private val downVals = DoubleArray(AVERAGE_SIZE) { INVALID_ENTRY }
    private var downValIndex = 0
    private var upValIndex = 0

    private val periods = DoubleArray(MAX_PERIODS_TO_STORE) { INVALID_ENTRY }
    private val periodTimes = DoubleArray(MAX_PERIODS_TO_STORE) { 0.0 }
    private var periodIndex = 0

    private var wasDown = false
    private var periodStart = 0.0

    fun addNewValue(newVal: Double, time: Double): Float {
        if (newVal > 0) {
            upVals[upValIndex] = newVal
            upValIndex = (upValIndex + 1) % AVERAGE_SIZE
        }

        if (newVal < 0) {
            downVals[downValIndex] = -newVal
            downValIndex = (downValIndex + 1) % AVERAGE_SIZE
        }

        val averageUp = upVals.filter { it != INVALID_ENTRY }.average().takeIf { !it.isNaN() } ?: 0.0
        val averageDown = downVals.filter { it != INVALID_ENTRY }.average().takeIf { !it.isNaN() } ?: 0.0

        if (newVal < -0.5 * averageDown) {
            wasDown = true
        }

        if (newVal >= 0.5 * averageUp && wasDown) {
            wasDown = false
            val period = time - periodStart
            if (period in MIN_PERIOD..MAX_PERIOD) {
                periods[periodIndex] = period
                periodTimes[periodIndex] = time
                periodIndex = (periodIndex + 1) % MAX_PERIODS_TO_STORE
            }
            periodStart = time
        }

        return when {
            newVal < -0.5 * averageDown -> -1f
            newVal > 0.5 * averageUp -> 1f
            else -> 0f
        }
    }

    fun getAverage(): Float {
        val currentTime = System.currentTimeMillis() / 1000.0
        val recentPeriods = periods.zip(periodTimes).filter { (period, time) ->
            period != INVALID_ENTRY && (currentTime - time) < 30.0
        }.map { it.first }

        return if (recentPeriods.size > 2) {
            recentPeriods.average().toFloat()
        } else {
            -1f
        }
    }

    fun reset() {
        for (i in 0 until MAX_PERIODS_TO_STORE) {
            periods[i] = INVALID_ENTRY
            periodTimes[i] = 0.0
        }
        for (i in 0 until AVERAGE_SIZE) {
            upVals[i] = INVALID_ENTRY
            downVals[i] = INVALID_ENTRY
        }
        periodIndex = 0
        downValIndex = 0
        upValIndex = 0
        wasDown = false
        periodStart = 0.0
    }
}
