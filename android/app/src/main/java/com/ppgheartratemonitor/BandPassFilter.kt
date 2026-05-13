package com.ppgheartratemonitor

class BandPassFilter {
    companion object {
        private const val NUMBER_OF_ZEROS = 10
        private const val NUMBER_OF_POLES = 10
    }

    private val xv = DoubleArray(NUMBER_OF_ZEROS + 1) { 0.0 }
    private val yv = DoubleArray(NUMBER_OF_POLES + 1) { 0.0 }

    fun processValue(value: Double): Double {
        for (i in 0 until NUMBER_OF_ZEROS) {
            xv[i] = xv[i + 1]
        }
        xv[NUMBER_OF_ZEROS] = value / 1.894427025e+01

        for (i in 0 until NUMBER_OF_POLES) {
            yv[i] = yv[i + 1]
        }

        yv[NUMBER_OF_POLES] = (xv[NUMBER_OF_POLES] - xv[0]) +
            5 * (xv[2] - xv[8]) +
            10 * (xv[6] - xv[4]) +
            (-0.0000000000 * yv[0]) +
            (0.0357796363 * yv[1]) +
            (-0.1476158522 * yv[2]) +
            (0.3992561394 * yv[3]) +
            (-1.1743136181 * yv[4]) +
            (2.4692165842 * yv[5]) +
            (-3.3820859632 * yv[6]) +
            (3.9628972812 * yv[7]) +
            (-4.3832594900 * yv[8]) +
            (3.2101976096 * yv[9])

        return yv[NUMBER_OF_POLES]
    }
}
