// Folds a plugin's review.json into the staged .codex-plugin/plugin.json under
// extensions.com.openai. See the `package` target in the Makefile for why it isn't in the manifest.
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const stage = process.argv[2];
if (!stage) {
  console.error('usage: node scripts/inject-review.mjs <staging-dir>');
  process.exit(1);
}

const manifestPath = join(stage, '.codex-plugin', 'plugin.json');
const manifest = JSON.parse(readFileSync(manifestPath, 'utf8'));
const review = JSON.parse(readFileSync(join(stage, 'review.json'), 'utf8'));

manifest.extensions = { ...manifest.extensions, 'com.openai': review };
writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`);
console.log(`Injected review.json into ${manifestPath}`);
