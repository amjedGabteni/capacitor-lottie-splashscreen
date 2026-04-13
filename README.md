# capacitor-lottie-splashscreen

Capacitor plugin to show a native full-screen Lottie splash overlay on iOS and Android.

## Install

```bash
npm install capacitor-lottie-splashscreen
npx cap sync
```

## Platform install help

- [Install overview](./docs/install.md)
- [iOS install help](./docs/install-ios.md)
- [Android install help](./docs/install-android.md)

## Project files

- [Contributing guide](./CONTRIBUTING.md)
- [Code of conduct](./CODE_OF_CONDUCT.md)
- [Security policy](./SECURITY.md)
- [License](./LICENSE)
- [GitHub setup](./docs/github-setup.md)

## iOS setup

1. Add your animation JSON file to your iOS app bundle (for example `splash.json`).
2. Ensure it is copied into the app target.

## Android setup

1. Place your animation JSON file in `android/app/src/main/assets/` (for example `splash.json`).
2. Rebuild and sync Capacitor.

## Launch config

Configure launch behavior in `capacitor.config.ts`:

```ts
plugins: {
  LottieSplashscreen: {
    launchAutoShow: true,
    launchAnimationName: 'splash',
    launchLoop: true,
    launchSpeed: 1,
    launchBackgroundColor: '#000000',
    launchAutoHideMs: 2500,
    launchSafetyHideMs: 7000,
  },
}
```

Notes:

- `launchAutoShow`: enables automatic splash on app launch.
- `launchAutoHideMs`: set `0` to keep the splash visible until `hide()` is called.
- `launchSafetyHideMs`: force-hide safety timeout to avoid stuck overlays.
- `launchAnimationName`: accepts either `splash`, `splash.json`, or bundle paths like `public/splash`.

## API

<docgen-index>

* [`show(...)`](#show)
* [`hide(...)`](#hide)
* [`preload(...)`](#preload)
* [`setAnimation(...)`](#setanimation)
* [Interfaces](#interfaces)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

### show(...)

```typescript
show(options?: ShowOptions | undefined) => any
```

Show the native Lottie splash overlay.

| Param         | Type                                                |
| ------------- | --------------------------------------------------- |
| **`options`** | <code><a href="#showoptions">ShowOptions</a></code> |

**Returns:** <code>any</code>

--------------------


### hide(...)

```typescript
hide(options?: HideOptions | undefined) => any
```

Hide the native Lottie splash overlay.

| Param         | Type                                                |
| ------------- | --------------------------------------------------- |
| **`options`** | <code><a href="#hideoptions">HideOptions</a></code> |

**Returns:** <code>any</code>

--------------------


### preload(...)

```typescript
preload(options: PreloadOptions) => any
```

Preload an animation composition for faster startup display.

| Param         | Type                                                      |
| ------------- | --------------------------------------------------------- |
| **`options`** | <code><a href="#preloadoptions">PreloadOptions</a></code> |

**Returns:** <code>any</code>

--------------------


### setAnimation(...)

```typescript
setAnimation(options: SetAnimationOptions) => any
```

Update the default animation used by future `show()` calls.

| Param         | Type                                                                |
| ------------- | ------------------------------------------------------------------- |
| **`options`** | <code><a href="#setanimationoptions">SetAnimationOptions</a></code> |

**Returns:** <code>any</code>

--------------------


### Interfaces


#### ShowOptions

| Prop                  | Type                 | Description                                                                                           |
| --------------------- | -------------------- | ----------------------------------------------------------------------------------------------------- |
| **`animationName`**   | <code>string</code>  | Animation file name from the native app bundle/assets. You can pass either `splash` or `splash.json`. |
| **`loop`**            | <code>boolean</code> | Whether the animation should loop forever.                                                            |
| **`speed`**           | <code>number</code>  | Playback speed where 1 is normal speed.                                                               |
| **`backgroundColor`** | <code>string</code>  | Background color as CSS hex (for example `#0f172a`).                                                  |
| **`autoHideMs`**      | <code>number</code>  | Auto-hide timeout in milliseconds. Set 0 or omit to keep splash visible until `hide()` is called.     |


#### HideOptions

| Prop            | Type                | Description                        |
| --------------- | ------------------- | ---------------------------------- |
| **`fadeOutMs`** | <code>number</code> | Fade out duration in milliseconds. |


#### PreloadOptions

| Prop                | Type                | Description                             |
| ------------------- | ------------------- | --------------------------------------- |
| **`animationName`** | <code>string</code> | Animation file name from native assets. |


#### SetAnimationOptions

| Prop                | Type                | Description                             |
| ------------------- | ------------------- | --------------------------------------- |
| **`animationName`** | <code>string</code> | Animation file name from native assets. |

</docgen-api>

## Usage

```ts
import { LottieSplashscreen } from 'capacitor-lottie-splashscreen';

await LottieSplashscreen.preload({ animationName: 'splash' });
await LottieSplashscreen.show({
  animationName: 'splash',
  loop: true,
  speed: 1,
  backgroundColor: '#020617',
});

// after app bootstrap
await LottieSplashscreen.hide({ fadeOutMs: 220 });
```
