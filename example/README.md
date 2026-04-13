# Example App

This example demonstrates:

1. Launch auto-show config for `LottieSplashscreen`.
2. Manual `show()` and `hide()` controls.
3. Preloading `public/splash.json` for smoother startup.

## Run

```bash
cd example
npm install
npm run cap:add:android   # once
npm run cap:add:ios       # once
npm run cap:sync
```

Then open your platform project:

```bash
npx cap open android
npx cap open ios
```

## Notes

- The source animation is `example/lottie/splash.json`.
- `npm run prepare:lottie` copies it to `example/public/splash.json`.
- Plugin config sets `launchAnimationName: 'public/splash'`, so the same asset works on both iOS and Android after `cap sync`.
