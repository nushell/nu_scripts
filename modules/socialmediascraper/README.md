# SocialMediaScraper offline MCP commands for Nushell

Original MIT Nu commands that call an **already installed** [SocialMediaScraper](https://socialmediascraper.org/) Node stdio MCP client. This is a small shell integration, not another SDK, a new server or a hosted API. AI-assisted preparation and testing are disclosed. Native validation is pending; source files alone do not imply upstream acceptance.

## Prerequisites

Linux, Node>=20, Nushell, and the trusted existing MCP client executable on PATH (or pass `--server-command /absolute/path/to/socialmediascraper-mcp`). Only Linux will be tested/supported by this integration version. No API key is accepted or required. Client archive0.1.1/protocol serverInfo0.1.0 and its dated197-operation catalog are the fixed target.

One actual installation route for the existing client is the [public vfox plugin](https://github.com/shisan12323/vfox-socialmediascraper-mcp/releases/tag/v0.1.0). Its own registry request is separate; use the explicit release URL, initialize vfox normally, and install version0.1.1. No assumption is made that any short-name index is available. This module does not install Node, vfox, a client or dependencies automatically.

## Load and use

From a checked-out copy of this directory:

```nu
use mod.nu *
socialmediascraper search "instagram profile" --limit 3
socialmediascraper inspect tiktok_profile
socialmediascraper preview tiktok_profile {handle: "synthetic_nu"} --idempotency-key nu-synthetic-example
```

These are synthetic inputs. Search returns an operation metadata record containing an `operations` table. Inspect returns the input schema and snapshot pricing. Preview returns a planned URL/body, snapshot estimate and `request_sent: false`; it is not a live provider response. Normal Nu pipelines work on the returned records:

```nu
socialmediascraper search --limit 5 | get operations | select operation_id method summary
socialmediascraper preview tiktok_profile {handle: "synthetic_nu"} --request-count 2 --max-total-usd "0.01"
```

Use [the 20 scenario guides](https://github.com/aistudio12/socialmediascraper-mcp/blob/724ae6103d7f12b5212e3e60ad5399f2b64fd36e/docs/skills/index.md) for more source-specific parameters and constraints. The module does not hardcode a second endpoint catalog or claim to synchronize the dated197 snapshot with today's provider API.

## Scope and costs

Only `search_operations`, `inspect_operation` and `preview_request` are exposed. The bridge rejects `execute_request` before starting a client process. It spawns the trusted executable directly, without a shell, clears inherited provider credentials/Node preload settings by using a minimal child environment, and explicitly sets paid execution off/process budget0. It does not perform automatic pagination or retry.

The existing MIT adapter is free software. [Real social-data execution](https://socialmediascraper.org/docs/) is a separately paid provider service, disabled by default, requiring the operator's own account/key, prepaid access, opt-in, applicable price confirmation and a positive process budget. That optional action is not available through these Nu commands. Snapshot preview limits do not enforce an account-level billing cap. No key, credits or account is included.

Missing/unsupported runtime or executable, bad JSON, unsupported bridge tools, unknown operations/parameters, malformed/oversized stdio output and15-second response timeout cause explicit failure. Node processes are cleaned up on success/failure. The bridge expects the fixed client's protocol serverInfo0.1.0 and requires `request_sent: false` in the result. Shell/GUI host installation, other architectures/OSes and live paid-provider contracts are not claimed tested.

## Testing

Before any PR, the actual public Ubuntu runner must run the repository's native `toolkit check pr --and-exit`, the procedural Nu test script against the real installed client and its original18 stdio assertions. The toolkit's `test` task is currently a placeholder; it is not substituted for these real logic checks. Source publication, toolkit checks, actual Nu/client runtime, upstream PR, merge and source/database storage remain distinct.

[Homepage](https://socialmediascraper.org/) · [Current provider docs](https://socialmediascraper.org/docs/)
