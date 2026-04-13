import { WebPlugin } from '@capacitor/core';

import type {
  HideOptions,
  LottieSplashscreenPlugin,
  PreloadOptions,
  SetAnimationOptions,
  ShowOptions,
} from './definitions';

export class LottieSplashscreenWeb extends WebPlugin implements LottieSplashscreenPlugin {
  async show(_options?: ShowOptions): Promise<void> {
    this.warnNoop('show');
  }

  async hide(_options?: HideOptions): Promise<void> {
    this.warnNoop('hide');
  }

  async preload(_options: PreloadOptions): Promise<void> {
    this.warnNoop('preload');
  }

  async setAnimation(_options: SetAnimationOptions): Promise<void> {
    this.warnNoop('setAnimation');
  }

  private warnNoop(methodName: string): void {
    console.warn(`[LottieSplashscreen] ${methodName}() is a no-op on web.`);
  }
}
