# SocialMediaScraper for Nushell

Search operation metadata, inspect schemas and preview requests using an already installed [SocialMediaScraper](https://socialmediascraper.org/) Node stdio MCP client. This MIT module was prepared with AI assistance.

## Requirements

Linux, Node >=20, Nu 0.117.0 and a trusted `socialmediascraper-mcp` executable on PATH. Other Nu versions and operating systems are unverified. [Client installation](https://github.com/shisan12323/vfox-socialmediascraper-mcp/releases/tag/v0.1.2) is separate; this module installs nothing and needs no API key.

## Usage

From this directory:

```nu
use mod.nu *
socialmediascraper search "instagram profile" --limit 3
socialmediascraper inspect tiktok_profile
socialmediascraper preview tiktok_profile {handle: "synthetic_nu"}
socialmediascraper search --limit 5 | get operations | select operation_id method summary
```

Pass `--server-command /absolute/path/to/socialmediascraper-mcp` if the executable is not on PATH. Search returns an `operations` table; inspect returns a schema and snapshot pricing. Preview validates the synthetic parameters above and returns a request plan with `request_sent: false`, not user data. The client uses its dated 197-operation catalog (archive 0.1.1; serverInfo 0.1.0), which may differ from the current provider API. See the [scenario guides](https://github.com/aistudio12/socialmediascraper-mcp/blob/724ae6103d7f12b5212e3e60ad5399f2b64fd36e/docs/skills/index.md) for parameters.

## Limits

Only search, inspect and preview are exposed. The native Nu transport rejects paid execution before launching the client, clears inherited provider credentials and keeps execution off with process budget zero. The free MIT adapter does not include [paid social-data access](https://socialmediascraper.org/docs/), an account or credits. Preview budgets are not account-level billing caps.

Use foreground commands; `job spawn` and `par-each` are unsupported. Invalid parameters, malformed output, output over 4 MiB and a 15-second response timeout fail explicitly. There is no automatic pagination or retry.

## Validation

[Native Ubuntu verification](https://github.com/shisan12323/nu_scripts/actions/runs/47597270489) passed the repository toolkit, 18 Nu assertions, the separate original 18 MCP assertions and seven transport failure/cleanup cases on Nu 0.117.0 and Node 22.23.5. Runtime code is unchanged by this documentation revision. No live provider, paid request, GUI host or other-platform testing is claimed. This remains a community PR, not an approved upstream integration.
