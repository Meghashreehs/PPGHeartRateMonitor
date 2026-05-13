import UIKit

typealias RGB = (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat)
typealias HSV = (hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat)

func rgb2hsv(_ rgb: RGB) -> HSV {
  let rd: CGFloat = rgb.red
  let gd: CGFloat = rgb.green
  let bd: CGFloat = rgb.blue

  let maxV: CGFloat = max(rd, max(gd, bd))
  let minV: CGFloat = min(rd, min(gd, bd))
  var h: CGFloat = 0
  let d: CGFloat = maxV - minV
  let s: CGFloat = maxV == 0 ? 0 : d / minV

  if maxV == minV {
    h = 0
  } else {
    if maxV == rd {
      h = (gd - bd) / d + (gd < bd ? 6 : 0)
    } else if maxV == gd {
      h = (bd - rd) / d + 2
    } else if maxV == bd {
      h = (rd - gd) / d + 4
    }
    h /= 6
  }

  return (hue: h, saturation: s, brightness: maxV, alpha: rgb.alpha)
}
