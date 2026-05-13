import Foundation
import VisionCamera

@objc(HeartRateFrameProcessorPlugin)
public class HeartRateFrameProcessorPlugin: FrameProcessorPlugin {

  var pulseDetector = PulseDetector()
  var hueFilter = HueFilter()

  var bpm: Int = 0
  var state: String = "RECORDING"
  var validFrameCounter = 0

  @objc
  public override func callback(_ frame: Frame, withArguments arguments: [AnyHashable: Any]?) -> Any? {
    var redmean: CGFloat = 0.0
    var greenmean: CGFloat = 0.0
    var bluemean: CGFloat = 0.0

    guard let pixelBuffer = CMSampleBufferGetImageBuffer(frame.buffer) else {
      return nil
    }
    let cameraImage = CIImage(cvPixelBuffer: pixelBuffer)

    if let arguments = arguments,
       let shouldReset = arguments["reset"] as? Bool,
       shouldReset {
      validFrameCounter = 0
      pulseDetector.reset()
      state = "BEGIN"
      bpm = 0
    }

    let extent = cameraImage.extent
    let inputExtent = CIVector(
      x: extent.origin.x,
      y: extent.origin.y,
      z: extent.size.width,
      w: extent.size.height
    )
    let averageFilter = CIFilter(
      name: "CIAreaAverage",
      parameters: [kCIInputImageKey: cameraImage, kCIInputExtentKey: inputExtent]
    )!
    let outputImage = averageFilter.outputImage!

    let ctx = CIContext(options: nil)
    let cgImage = ctx.createCGImage(outputImage, from: outputImage.extent)!

    let rawData: NSData = cgImage.dataProvider!.data!
    let pixels = rawData.bytes.assumingMemoryBound(to: UInt8.self)
    let bytes = UnsafeBufferPointer<UInt8>(start: pixels, count: rawData.length)
    var bgraIndex = 0
    for pixel in UnsafeBufferPointer(start: bytes.baseAddress, count: bytes.count) {
      switch bgraIndex {
      case 0:
        bluemean = CGFloat(pixel)
      case 1:
        greenmean = CGFloat(pixel)
      case 2:
        redmean = CGFloat(pixel)
      default:
        break
      }
      bgraIndex += 1
    }

    let hsv = rgb2hsv((red: redmean, green: greenmean, blue: bluemean, alpha: 1.0))
    if hsv.saturation > 0.5 && hsv.brightness > 0.5 {
      state = "RECORDING"
      bpm = lroundf(60.0 / pulseDetector.getAverage())
      validFrameCounter += 1

      if validFrameCounter > 60 {
        let filtered = hueFilter.processValue(value: Double(hsv.hue))
        pulseDetector.addNewValue(newVal: filtered, atTime: CACurrentMediaTime())
      }
    } else {
      validFrameCounter = 0
      pulseDetector.reset()
      state = "BEGIN"
      bpm = 0
    }

    return [
      "BPM": bpm,
      "state": state,
      "count": validFrameCounter,
    ]
  }
}
