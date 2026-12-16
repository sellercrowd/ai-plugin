# SellerCrowd for AI assistants

Search SellerCrowd intel on advertisers, agencies, RFPs and org charts from Claude, ChatGPT and
other AI assistants. [SellerCrowd](https://sellercrowd.com) is a market intelligence platform for media sellers: a living org
chart database of advertisers, their agencies, the teams on each account and the people on those
teams, plus anonymous community intel about RFPs, budgets, spending and account moves.

**Prerequisites:** an active SellerCrowd account with a paid subscription or VIP benefits. Access to
the SellerCrowd AI tools must be enabled for that account.

## What it can do

Ask media sales questions in plain language, for example:

- "Who handles programmatic for Gilead, and at which agency?"
- "Give me an overview of OMD Chicago: its main accounts and the people on them."
- "Any CTV RFPs or budget news in the last month?"
- "List the OOH buyers on the PepsiCo agency teams, with titles and emails."
- "Share with SellerCrowd that Jane Doe moved from Mindshare to OMD as a programmatic director."

### Skill

| Skill | What it does |
| --- | --- |
| `sellercrowd` | Teaches the assistant how to answer media sales questions with SellerCrowd: which tools to call, how to follow up until the answer is complete, how to weigh org charts against community posts, how recent intel must be, and how to present overviews, contact lists and landscapes with links back to sellercrowd.com. |

### Tools

The plugin connects the SellerCrowd MCP server at `https://sellercrowd.com/mcp`, which provides:

| Tool | What it does |
| --- | --- |
| `search_org_charts` | Searches advertisers, agencies, teams and people, with titles, emails and duties (channel, audience, brand, geography, planning step). |
| `more_org_charts` | Fetches the rest of an org chart list that `search_org_charts` cut short. |
| `search_sellercrowd` | Searches community posts: RFPs, budgets, spending signals, account moves, hires and departures. |
| `contribute` | Shares your own intel with the SellerCrowd community, under a burner alias unless you ask to post under your own profile. It is the only tool that writes. |
| `access_status` | Shows whether your SellerCrowd access is active, close to a pause or paused, your last counting contribution, contributions waiting for review and your gems. It works even while access is paused. |

## Install

### Claude Code

```sh
/plugin marketplace add sellercrowd/ai-plugin
/plugin install sellercrowd@sellercrowd
```

The first time a SellerCrowd tool runs, sign in with your SellerCrowd account. No client ID or
secret is needed.

### ChatGPT

There is no file to upload. Turn on developer mode under Settings, Apps and Connectors, add a
custom connector pointing at `https://sellercrowd.com/mcp`, and sign in with OAuth. No predefined
client is needed.

### Other assistants

Add `https://sellercrowd.com/mcp` as a remote MCP server and sign in with OAuth. SellerCrowd sign-in
only accepts clients on its allowlist, so not every MCP client can connect.

## Support

Documentation: [help.sellercrowd.com](https://help.sellercrowd.com). Product questions and account access: support@sellercrowd.com. Security vulnerabilities:
techsupport@sellercrowd.com, see [SECURITY.md](SECURITY.md).
