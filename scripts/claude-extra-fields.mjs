// Keeps fields in the committed Claude manifest that Claude's directory reads but aipm's strict
// claude schema rejects (each one listed in FIELDS below), so:
// - `make build` sets them here, copying each value from the Codex manifest so it lives in one place.
// - `make check` and `make build` strip them before running aipm, which validates the manifest.
// Drop a field from FIELDS once aipm's claude schema accepts it, and this script once it is empty.
//
// usage: node scripts/claude-extra-fields.mjs <plugin-dir> [--strip]
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

// Claude manifest key -> where to read its value in the Codex manifest, and the Claude key it
// follows, to keep the manifest in a readable order. A field the Codex manifest has no counterpart
// for reads a fixed value instead.
const FIELDS = {
  displayName: { from: (codex) => codex.interface?.displayName, source: 'interface.displayName', after: 'name' },
  privacyPolicyUrl: { from: (codex) => codex.interface?.privacyPolicyURL, source: 'interface.privacyPolicyURL' },
  termsOfServiceUrl: { from: (codex) => codex.interface?.termsOfServiceURL, source: 'interface.termsOfServiceURL' },
  supportUrl: { from: (codex) => codex.interface?.supportURL, source: 'interface.supportURL' },
  documentationUrl: { from: () => 'https://help.sellercrowd.com', source: 'documentationUrl' },
};

const [pluginDir, flag] = process.argv.slice(2);
if (!pluginDir || (flag && flag !== '--strip')) {
  console.error('usage: node scripts/claude-extra-fields.mjs <plugin-dir> [--strip]');
  process.exit(1);
}

const readJson = (path) => JSON.parse(readFileSync(path, 'utf8'));
const writeJson = (path, value) => writeFileSync(path, `${JSON.stringify(value, null, 2)}\n`);

// Returns a copy of obj with key set to value right after the key `after` (or at the end).
const insertAfter = (obj, key, value, after) => {
  if (!after || !(after in obj)) return { ...obj, [key]: value };
  const out = {};
  for (const [k, v] of Object.entries(obj)) {
    out[k] = v;
    if (k === after) out[key] = value;
  }
  return out;
};

const claudePath = join(pluginDir, '.claude-plugin', 'plugin.json');
let claude = readJson(claudePath);
for (const key of Object.keys(FIELDS)) delete claude[key];

if (flag !== '--strip') {
  const codexPath = join(pluginDir, '.codex-plugin', 'plugin.json');
  const codex = readJson(codexPath);
  for (const [key, { from, source, after }] of Object.entries(FIELDS)) {
    const value = from(codex);
    if (!value) {
      console.error(`No ${source} in ${codexPath}`);
      process.exit(1);
    }
    claude = insertAfter(claude, key, value, after);
  }
}
writeJson(claudePath, claude);
