# PPG Heart Rate Monitor (React Native)

The PPG-based heart rate app.

## What is included

- React Native heart-rate monitor screen using `react-native-vision-camera` frame processor.
- JS frame processor bridge (`getHeartRate`).
- Native Android signal pipeline (`BandPassFilter`, `PulseDetector`, `YuvToRgbConverter`, plugin class).
- Native iOS signal pipeline (`HueFilter`, `PulseDetector`, `ConversionUtil`, plugin class).

## Project structure

- `App.tsx`
- `src/components/HeartRateMonitor.tsx`
- `src/frameProcessors/HeartRateFramePlugin.ts`
- `android/src/main/java/com/ppgheartrate/**`
- `ios/PPGHeartRate/**`


## Native integration notes

### Android

1. Register plugin name `getHeartRate` in `MainApplication.kt`.
2. Add camera permissions and torch/camera capability in manifest.

Registration reference: `android/src/main/java/com/ppgheartrate/MainApplication.kt`

### iOS

1. Add `NSCameraUsageDescription` in `Info.plist`.
2. Ensure VisionCamera frame processor plugin registration uses the same plugin name: `getHeartRate`.
