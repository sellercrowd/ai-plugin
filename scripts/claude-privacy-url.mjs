// Keeps privacyPolicyUrl in the committed Claude manifest. Claude's directory reads the manifest
// from the repo and requires the field, but aipm's strict claude schema rejects it, so:
// - `make build` sets it here, copying the Codex manifest's interface.privacyPolicyURL so the URL
//   lives in one place.
// - `make check` strips it from a scratch copy of the repo before running `aipm validate`.
// Drop this once aipm's claude schema accepts privacyPolicyUrl.
//
// usage: node scripts/claude-privacy-url.mjs <plugin-dir> [--strip]
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const [pluginDir, flag] = process.argv.slice(2);
if (!pluginDir || (flag && flag !== '--strip')) {
  console.error('usage: node scripts/claude-privacy-url.mjs <plugin-dir> [--strip]');
  process.exit(1);
}

const readJson = (path) => JSON.parse(readFileSync(path, 'utf8'));
const writeJson = (path, value) => writeFileSync(path, `${JSON.stringify(value, null, 2)}\n`);

const claudePath = join(pluginDir, '.claude-plugin', 'plugin.json');
const claude = readJson(claudePath);

if (flag === '--strip') {
  delete claude.privacyPolicyUrl;
} else {
  const codexPath = join(pluginDir, '.codex-plugin', 'plugin.json');
  const privacyPolicyUrl = readJson(codexPath).interface?.privacyPolicyURL;
  if (!privacyPolicyUrl) {
    console.error(`No interface.privacyPolicyURL in ${codexPath}`);
    process.exit(1);
  }
  claude.privacyPolicyUrl = privacyPolicyUrl;
}
writeJson(claudePath, claude);
