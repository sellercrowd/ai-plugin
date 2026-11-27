// Adds submission-only fields to the staged manifests, because aipm's strict schemas reject them in
// the source manifests. See the `package` target in the Makefile.
// - review.json goes into .codex-plugin/plugin.json under extensions.com.openai.
// - The privacy policy URL is copied from the Codex manifest (interface.privacyPolicyURL) into
//   .claude-plugin/plugin.json as privacyPolicyUrl, which Claude's directory submission reads, so
//   the URL lives in one place.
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

const privacyPolicyUrl = codex.interface?.privacyPolicyURL;
if (!privacyPolicyUrl) {
  console.error(`No interface.privacyPolicyURL in ${codexPath}`);
  process.exit(1);
}
const claudePath = join(stage, '.claude-plugin', 'plugin.json');
const claude = readJson(claudePath);
claude.privacyPolicyUrl = privacyPolicyUrl;
writeJson(claudePath, claude);
console.log(`Set privacyPolicyUrl in ${claudePath}`);
