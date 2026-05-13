import React, {useEffect, useMemo, useState} from 'react';
import {ActivityIndicator, StyleSheet, Text, View} from 'react-native';
import {
  Camera,
  runAtTargetFps,
  useCameraDevice,
  useCameraFormat,
  useCameraPermission,
  useFrameProcessor,
} from 'react-native-vision-camera';
import {useRunOnJS, useSharedValue} from 'react-native-worklets-core';
import {heartRateFramePlugin} from '../frameProcessors/HeartRateFramePlugin';

const TOTAL_FRAMES = 350;

function HeartRateMonitor(): JSX.Element {
  const [bpm, setBpm] = useState<number | null>(null);
  const [state, setState] = useState<'BEGIN' | 'RECORDING' | 'END'>('BEGIN');

  const counter = useSharedValue(0);
  const {hasPermission, requestPermission} = useCameraPermission();
  const device = useCameraDevice('back');
  const format = useCameraFormat(device, [{fps: 10}]);
  const fps = useMemo(() => format?.maxFps ?? 10, [format]);

  useEffect(() => {
    if (!hasPermission) {
      requestPermission();
    }
  }, [hasPermission, requestPermission]);

  const onDone = useRunOnJS((reading: number) => {
    setState('END');
    setBpm(reading);
  }, []);

  const onState = useRunOnJS((nextState: 'BEGIN' | 'RECORDING') => {
    setState(nextState);
  }, []);

  const frameProcessor = useFrameProcessor(frame => {
    'worklet';

    const shouldReset = counter.value === 0;
    runAtTargetFps(10, () => {
      'worklet';

      const result = heartRateFramePlugin(frame, {reset: shouldReset});
      counter.value += 1;

      if (!result) {
        return;
      }

      if (result.count >= TOTAL_FRAMES && result.BPM > 0) {
        onDone(result.BPM);
        return;
      }

      if (result.state === 'RECORDING') {
        onState('RECORDING');
      } else {
        onState('BEGIN');
      }
    });
  }, []);

  const statusText = useMemo(() => {
    if (state === 'BEGIN') {
      return 'Cover the back camera with your index finger and keep it still.';
    }
    if (state === 'RECORDING') {
      return 'Measuring...';
    }
    return `Heart Rate: ${bpm ?? '--'} BPM`;
  }, [state, bpm]);

  if (!hasPermission) {
    return <Text style={styles.notice}>Camera permission is required.</Text>;
  }

  if (!device || !device.hasTorch) {
    return (
      <Text style={styles.notice}>
        This device does not support back camera torch for PPG capture.
      </Text>
    );
  }

  return (
    <View style={styles.container}>
      <View style={styles.cameraContainer}>
        <Camera
          style={StyleSheet.absoluteFill}
          device={device}
          isActive={state !== 'END'}
          frameProcessor={frameProcessor}
          format={format}
          fps={fps}
          torch={state === 'RECORDING' ? 'on' : 'off'}
          pixelFormat="yuv"
        />
      </View>
      <View style={styles.resultContainer}>
        <Text style={styles.status}>{statusText}</Text>
        {state === 'RECORDING' && <ActivityIndicator size="large" color="#ef4444" />}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: 'center',
    paddingHorizontal: 20,
  },
  cameraContainer: {
    height: 1,
  },
  resultContainer: {
    alignItems: 'center',
    justifyContent: 'center',
    gap: 12,
  },
  status: {
    fontSize: 22,
    fontWeight: '700',
    color: '#111827',
    textAlign: 'center',
  },
  notice: {
    flex: 1,
    textAlign: 'center',
    textAlignVertical: 'center',
    padding: 20,
    fontSize: 18,
    color: '#111827',
  },
});

export default HeartRateMonitor;
