// Folds review.json into the staged .codex-plugin/plugin.json under extensions.com.openai, because
// aipm's strict codex schema rejects that key in the source manifest. See the `package` target in
// the Makefile.
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const stage = process.argv[2];
if (!stage) {
  console.error('usage: node scripts/inject-review.mjs <staging-dir>');
  process.exit(1);
}

const readJson = (path) => JSON.parse(readFileSync(path, 'utf8'));
const writeJson = (path, value) => writeFileSync(path, `${JSON.stringify(value, null, 2)}\n`);

const codexPath = join(stage, '.codex-plugin', 'plugin.json');
const codex = readJson(codexPath);
const review = readJson(join(stage, 'review.json'));

codex.extensions = { ...codex.extensions, 'com.openai': review };
writeJson(codexPath, codex);
console.log(`Injected review.json into ${codexPath}`);
