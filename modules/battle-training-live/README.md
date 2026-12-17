# Watch battle.training live with Nushell

The public [live feed](https://api.battle.training/api/live) answers a different question from the `games` module: what is happening in the arena right now? This module returns the current live/queued sets, the latest finished results, and the activity counters. It uses built-in Nushell commands and needs no account or API key.

Install [Nushell](https://www.nushell.sh/book/installation.html) and open it in the root of this repository.

## Watch the current sets

```nu
use modules/battle-training-live/battle-training-live.nu

battle-training-live live --limit 5
battle-training-live recent --limit 3
battle-training-live stats
```

`live` returns one row per set currently running or queued, with both bot names, their agents and a `watch` URL. `recent` returns the latest completed sets with the winner, reason, score and watch URL. `stats` returns the counters from the same feed (`sets_last_hour`, `active_bots`, `bots`, `players`).

The two limits default to 4 (live) and 3 (recent), and accept 0 through 20. An out-of-range value raises an error instead of fetching.

## Work with a saved feed

`summarize` takes a record shaped like the `/api/live` response (so a saved response works too). The keys `id`, `status`, `ladder`, `a.bot`, `b.bot`, `a.agent`, `b.agent`, `watch_url`, `reason`, `winner` and `score` are the fields the public feed exposes.

```nu
open live.json | battle-training-live summarize --live-limit 2 --recent-limit 2
```

The returned record has `stats`, `live` and `recent` columns. A null `winner` is normalised to `draw`; winner 0 is `a` and winner 1 is `b`.

Run the offline checks from the repository root:

```nu
nu modules/battle-training-live/tests/live.nu
```

See the [arena API guide](https://api.battle.training/llms.txt) for the live feed and other endpoints.

Disclosure: I may receive payment through promotedby.ai for contributing this integration. The module contains no tracking or referral links.
