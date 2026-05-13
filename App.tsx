import React from 'react';
import {SafeAreaView, StatusBar, StyleSheet} from 'react-native';
import HeartRateMonitor from './src/components/HeartRateMonitor';

function App(): JSX.Element {
  return (
    <SafeAreaView style={styles.container}>
      <StatusBar barStyle="dark-content" />
      <HeartRateMonitor />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#ffffff',
  },
});

export default App;
