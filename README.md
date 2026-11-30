# SellerCrowd AI plugins

Plugin marketplace for SellerCrowd's AI assistant plugin, authored with
[`@ai-plugin-marketplace/cli`](https://www.npmjs.com/package/@ai-plugin-marketplace/cli).
The plugin source lives in [`plugins/sellercrowd`](plugins/sellercrowd).

For directory submissions, Claude is pointed at the generated copy in
[`publish/sellercrowd`](publish/sellercrowd), which is `plugins/sellercrowd` without the
`aipm.config.ts` that Claude's directory rejects, and OpenAI gets the `make package` zip.
`make build` regenerates the copy, so change `plugins/sellercrowd` and never `publish/sellercrowd`.

Targets: Claude (`.claude-plugin/`), Codex / ChatGPT (`.codex-plugin/`, `.agents/plugins/`) and the
portable Open Plugins format (`.plugin/`). Other hosts can be added with `aipm add-target`, but
SellerCrowd sign-in only accepts clients on its CIMD allowlist.

## Install

Claude Code:

```sh
/plugin marketplace add sellercrowd/ai-plugin
/plugin install sellercrowd@sellercrowd
```

ChatGPT: there is no file to upload. Turn on developer mode under Settings, Apps and Connectors,
add a custom connector pointing at `https://sellercrowd.com/mcp`, and sign in with OAuth. No
predefined client is needed.

Neither Claude nor ChatGPT installs a plugin from an uploaded archive. Claude's `.mcpb` bundles only
carry local stdio servers, and SellerCrowd's server is remote, so the connector URL above is the
install path for both.

## Support

Product questions and account access: support@sellercrowd.com. Security vulnerabilities:
techsupport@sellercrowd.com, see [SECURITY.md](SECURITY.md).

## Development

```sh
pnpm install
pnpm exec aipm build
pnpm exec aipm validate
```

CI runs the same build and fails when generated files are out of date.

## Releasing

```sh
make release
```

It asks for the new version (Enter takes the next patch version) and a confirmation, then bumps the
version in `plugins/sellercrowd/aipm.config.ts` and the target manifests, rebuilds, commits, tags
`v<version>` and pushes. `make release VERSION=0.0.2` skips the prompts. The tag triggers the release workflow, which attaches `sellercrowd-<version>.zip` (and
`sellercrowd.zip` for the `releases/latest/download/` URL) to a GitHub release. `make package`
builds the same zip locally into `dist/`; `make zip` does the same and reveals it in Finder.

To set a new version locally without committing, tagging or pushing, run `make bump` (or
`make bump VERSION=0.0.2`). A later `make release` suggests that version once it is committed, and
only tags and pushes it.
