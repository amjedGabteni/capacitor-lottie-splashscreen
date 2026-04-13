# Android Install Help

## 1) Install plugin

```bash
npm install capacitor-lottie-splashscreen
npx cap sync android
```

## 2) Add Lottie file

Place your animation file in:

- `android/app/src/main/assets/public/splash.json`

(Using `public/splash` keeps iOS and Android config aligned.)

## 3) Configure plugin

In `capacitor.config.ts`:

```ts
plugins: {
  LottieSplashscreen: {
    launchAutoShow: true,
    launchAnimationName: 'public/splash',
    launchLoop: true,
    launchSpeed: 1,
    launchBackgroundColor: '#000000',
    launchAutoHideMs: 2500,
    launchSafetyHideMs: 7000,
  },
}
```

## 4) Open Android Studio

```bash
npx cap open android
```

Let Gradle sync complete before first run.

## 5) Runtime control (optional)

```ts
import { LottieSplashscreen } from 'capacitor-lottie-splashscreen';

await LottieSplashscreen.show({ animationName: 'public/splash' });
await LottieSplashscreen.hide({ fadeOutMs: 220 });
```

## Troubleshooting

- Black screen on launch: keep `launchAutoHideMs` and `launchSafetyHideMs` enabled.
- Asset not found: verify file path and name exactly (`public/splash.json`).
- Gradle permission/cache errors: rerun sync and open from Android Studio to finish sync.
