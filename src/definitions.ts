export interface ShowOptions {
  /**
   * Animation file name from the native app bundle/assets.
   * You can pass either `splash` or `splash.json`.
   */
  animationName?: string;
  /** Whether the animation should loop forever. */
  loop?: boolean;
  /** Playback speed where 1 is normal speed. */
  speed?: number;
  /** Background color as CSS hex (for example `#0f172a`). */
  backgroundColor?: string;
  /**
   * Auto-hide timeout in milliseconds.
   * Set 0 or omit to keep splash visible until `hide()` is called.
   */
  autoHideMs?: number;
}

export interface HideOptions {
  /** Fade out duration in milliseconds. */
  fadeOutMs?: number;
}

export interface PreloadOptions {
  /** Animation file name from native assets. */
  animationName: string;
}

export interface SetAnimationOptions {
  /** Animation file name from native assets. */
  animationName: string;
}

export interface LottieSplashscreenPlugin {
  /** Show the native Lottie splash overlay. */
  show(options?: ShowOptions): Promise<void>;
  /** Hide the native Lottie splash overlay. */
  hide(options?: HideOptions): Promise<void>;
  /** Preload an animation composition for faster startup display. */
  preload(options: PreloadOptions): Promise<void>;
  /** Update the default animation used by future `show()` calls. */
  setAnimation(options: SetAnimationOptions): Promise<void>;
}

export interface LottieSplashscreenConfig {
  /** Show splash automatically when the native app launches. */
  launchAutoShow?: boolean;
  /** Animation name used for automatic launch splash. */
  launchAnimationName?: string;
  /** Loop behavior used for automatic launch splash. */
  launchLoop?: boolean;
  /** Playback speed used for automatic launch splash. */
  launchSpeed?: number;
  /** Background color used for automatic launch splash. */
  launchBackgroundColor?: string;
  /**
   * Auto-hide timeout for launch splash.
   * Set 0 to keep the splash visible until `hide()` is called.
   */
  launchAutoHideMs?: number;
  /**
   * Force-hide timeout as a safety net for launch splash.
   * Runs even if auto-hide and JS hide calls fail.
   */
  launchSafetyHideMs?: number;
}
