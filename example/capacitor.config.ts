import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.example.lottiesplash',
  appName: 'Lottie Splash Example',
  webDir: 'dist',
  plugins: {
    LottieSplashscreen: {
      launchAutoShow: true,
      launchAnimationName: 'public/splash',
      launchLoop: true,
      launchSpeed: 1,
      launchBackgroundColor: '#020617',
      launchAutoHideMs: 2500,
      launchSafetyHideMs: 7000,
    },
  },
};

export default config;
