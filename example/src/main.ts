import './style.css';
import { LottieSplashscreen } from 'capacitor-lottie-splashscreen';

const app = document.querySelector<HTMLDivElement>('#app');

if (!app) {
  throw new Error('App root not found');
}

app.innerHTML = `
  <main class="shell">
    <h1>Lottie Splashscreen Plugin Demo</h1>
    <p>
      This example uses launch config in <code>capacitor.config.ts</code> and
      also lets you control splash visibility at runtime.
    </p>

    <div class="actions">
      <button id="show-btn" type="button">Show Splash</button>
      <button id="hide-btn" type="button">Hide Splash</button>
    </div>

    <pre id="log" class="log"></pre>
  </main>
`;

const logElement = document.querySelector<HTMLPreElement>('#log');
const showButton = document.querySelector<HTMLButtonElement>('#show-btn');
const hideButton = document.querySelector<HTMLButtonElement>('#hide-btn');

const log = (message: string): void => {
  const timestamp = new Date().toLocaleTimeString();
  const line = `[${timestamp}] ${message}`;
  if (logElement) {
    logElement.textContent = `${line}\n${logElement.textContent}`.trim();
  }
};

const showSplash = async (): Promise<void> => {
  await LottieSplashscreen.show({
    animationName: 'public/splash',
    loop: true,
    speed: 1,
    backgroundColor: '#020617',
  });
};

const hideSplash = async (): Promise<void> => {
  await LottieSplashscreen.hide({ fadeOutMs: 220 });
};

showButton?.addEventListener('click', async () => {
  try {
    await showSplash();
    log('Splash shown manually');
  } catch (error) {
    log(`Show failed: ${String(error)}`);
  }
});

hideButton?.addEventListener('click', async () => {
  try {
    await hideSplash();
    log('Splash hidden');
  } catch (error) {
    log(`Hide failed: ${String(error)}`);
  }
});

(async () => {
  try {
    await LottieSplashscreen.preload({ animationName: 'public/splash' });
    log('Animation preloaded');
  } catch (error) {
    log(`Preload failed (expected on web): ${String(error)}`);
  }

  const hideDelays = [1800, 3200, 5000];
  for (const delayMs of hideDelays) {
    setTimeout(async () => {
      try {
        await hideSplash();
        log(`Launch splash hide attempt at ${delayMs}ms`);
      } catch (error) {
        log(`Hide attempt at ${delayMs}ms failed: ${String(error)}`);
      }
    }, delayMs);
  }
})();
