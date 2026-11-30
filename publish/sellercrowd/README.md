# SellerCrowd

Search SellerCrowd intel on advertisers, agencies, RFPs and org charts from your AI assistant.

The plugin bundles:

- the SellerCrowd MCP server at `https://sellercrowd.com/mcp` (`.mcp.json`). You sign in with your SellerCrowd account the first time you use it; no client ID or secret is needed.
- the `sellercrowd` skill (`skills/sellercrowd/SKILL.md`), which tells the assistant how to search SellerCrowd and present the results.

Access to the SellerCrowd tools must be enabled for your account.

## Example prompts

- "Who handles programmatic for Gilead, and at which agency?"
- "Give me an overview of OMD Chicago: its main accounts and the people on them."
- "Any CTV RFPs or budget news in the last month?"
- "List the OOH buyers on the PepsiCo agency teams, with titles and emails."
- "Share with SellerCrowd that Jane Doe moved from Mindshare to OMD as a programmatic director."

## Troubleshooting

- **The assistant asks you to sign in, or says you have no access.** Reconnect SellerCrowd in your
  assistant's connector settings and sign in with your SellerCrowd account. If access is still
  refused, your account may not have the AI tools enabled: contact support@sellercrowd.com.
- **Searches are paused.** Search access depends on sharing intel. Post something with the
  assistant (or on sellercrowd.com); searches come back once it is approved. Contributing keeps
  working while searches are paused.
- **"SellerCrowd doesn't have intel on that yet."** Nothing matched. Try the parent company of a
  brand, or post the question in the community.

## Support

- Product questions and account access: support@sellercrowd.com
- Security vulnerabilities: techsupport@sellercrowd.com (see [SECURITY.md](https://github.com/sellercrowd/ai-plugin/blob/main/SECURITY.md))
