# SellerCrowd AI plugins

Plugin marketplace for SellerCrowd's AI assistant plugin, authored with
[`@ai-plugin-marketplace/cli`](https://www.npmjs.com/package/@ai-plugin-marketplace/cli).
The plugin source lives in [`plugins/sellercrowd`](plugins/sellercrowd).

Targets: Claude (`.claude-plugin/`), Codex / ChatGPT (`.codex-plugin/`, `.agents/plugins/`) and the
portable Open Plugins format (`.plugin/`). Other hosts can be added with `aipm add-target`, but
SellerCrowd sign-in only accepts clients on its CIMD allowlist.

## Install

Claude Code:

```sh
/plugin marketplace add sellercrowd/ai_plugin
/plugin install sellercrowd@sellercrowd
```

ChatGPT: upload the plugin through the OpenAI plugin portal and register the MCP server URL
`https://sellercrowd.com/mcp` there with OAuth and no predefined client.

## Development

```sh
pnpm install
pnpm exec aipm build
pnpm exec aipm validate
```

CI runs the same build and fails when generated files are out of date.
