import fs from 'node:fs';
import path from 'node:path';

const rootDir = process.cwd();
const sourcePath = path.resolve(rootDir, 'lottie/splash.json');
const publicDir = path.resolve(rootDir, 'public');
const outputPath = path.resolve(publicDir, 'splash.json');

if (!fs.existsSync(sourcePath)) {
  throw new Error(`Missing source animation: ${sourcePath}`);
}

fs.mkdirSync(publicDir, { recursive: true });
fs.copyFileSync(sourcePath, outputPath);
console.log(`Prepared Lottie asset: ${outputPath}`);
