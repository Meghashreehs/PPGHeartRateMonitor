import Foundation
import QuartzCore

private let maxPeriodsToStore = 40
private let averageSize = 40
private let invalidPulsePeriod = -1
private let maxPeriod = 1.5
private let minPeriod = 0.1
private let invalidEntry: Double = -100

public class PulseDetector: NSObject {
  private var upVals = [Double](repeating: 0.0, count: averageSize)
  private var downVals = [Double](repeating: 0.0, count: averageSize)
  private var upValIndex = 0
  private var downValIndex = 0
  private var periods = [Double](repeating: 0.0, count: maxPeriodsToStore)
  private var periodTimes = [Double](repeating: 0.0, count: maxPeriodsToStore)
  private var periodIndex = 0
  private var wasDown = false
  private var periodStart: Double = 0.0

  override init() {
    super.init()
    reset()
  }

  func addNewValue(newVal: Double, atTime time: Double) -> Float {
    if newVal > 0 {
      upVals[upValIndex] = newVal
      upValIndex = (upValIndex + 1) % averageSize
    }

    if newVal < 0 {
      downVals[downValIndex] = -newVal
      downValIndex = (downValIndex + 1) % averageSize
    }

    var count: Double = 0
    var total: Double = 0
    for i in 0..<averageSize where upVals[i] != invalidEntry {
      count += 1
      total += upVals[i]
    }
    let averageUp: Double = count > 0 ? total / count : 0

    count = 0
    total = 0
    for i in 0..<averageSize where downVals[i] != invalidEntry {
      count += 1
      total += downVals[i]
    }
    let averageDown: Double = count > 0 ? total / count : 0

    if newVal < -0.5 * averageDown {
      wasDown = true
    }

    if newVal >= 0.5 * averageUp && wasDown {
      wasDown = false
      if time - periodStart < maxPeriod && time - periodStart > minPeriod {
        periods[periodIndex] = time - periodStart
        periodTimes[periodIndex] = time
        periodIndex = (periodIndex + 1) % maxPeriodsToStore
      }
      periodStart = time
    }

    if newVal < -0.5 * averageDown {
      return -1
    } else if newVal > 0.5 * averageUp {
      return 1
    }
    return 0
  }

  func getAverage() -> Float {
    let time = CACurrentMediaTime()
    var total: Double = 0
    var count: Double = 0
    for i in 0..<maxPeriodsToStore {
      if periods[i] != invalidEntry && time - periodTimes[i] < 20 {
        count += 1
        total += periods[i]
      }
    }
    if count > 2 {
      return Float(total / count)
    }
    return Float(invalidPulsePeriod)
  }

  func reset() {
    for i in 0..<maxPeriodsToStore {
      periods[i] = invalidEntry
      periodTimes[i] = 0
    }
    for i in 0..<averageSize {
      upVals[i] = invalidEntry
      downVals[i] = invalidEntry
    }
    periodIndex = 0
    downValIndex = 0
    upValIndex = 0
  }
}
