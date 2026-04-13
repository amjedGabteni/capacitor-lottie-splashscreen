# iOS Install Help

## 1) Install plugin

```bash
npm install capacitor-lottie-splashscreen
npx cap sync ios
```

## 2) Add Lottie file

Add your animation file (example: `splash.json`) to your iOS app target in Xcode.

Recommended path in app project:

- `ios/App/App/public/splash.json`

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

## 4) Install pods (if needed)

```bash
cd ios/App
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 pod install
```

Open workspace:

```bash
open App.xcworkspace
```

## 5) Runtime control (optional)

```ts
import { LottieSplashscreen } from 'capacitor-lottie-splashscreen';

await LottieSplashscreen.show({ animationName: 'public/splash' });
await LottieSplashscreen.hide({ fadeOutMs: 220 });
```

## Troubleshooting

- Black screen on launch: set `launchAutoHideMs` > 0 and keep `launchSafetyHideMs` enabled.
- CocoaPods UTF-8 error: use `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8` when running `pod install`.
- Not seeing updates: run `npx cap sync ios`, then in Xcode `Product > Clean Build Folder` and rerun.
