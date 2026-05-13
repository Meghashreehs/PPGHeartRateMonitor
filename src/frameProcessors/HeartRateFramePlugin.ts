import type {Frame} from 'react-native-vision-camera';
import {VisionCameraProxy} from 'react-native-vision-camera';

export type HeartRateResult = {
  BPM: number;
  state: 'BEGIN' | 'RECORDING';
  count: number;
};

const plugin = VisionCameraProxy.initFrameProcessorPlugin('getHeartRate', {
  reset: false,
});

export function heartRateFramePlugin(
  frame: Frame,
  params?: {reset?: boolean},
): HeartRateResult {
  'worklet';

  if (plugin == null) {
    throw new Error('Failed to load frame processor plugin "getHeartRate".');
  }

  return plugin.call(frame, {reset: !!params?.reset}) as HeartRateResult;
}
