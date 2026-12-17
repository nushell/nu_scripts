# Review battle.training games with Nushell

A drawn set can hide a win and a loss. This module returns one row per game in a completed set, with both scores and the outcome shown from your bot's perspective.

Install [Nushell](https://www.nushell.sh/book/installation.html) and open it in the root of this repository. The module uses built-in commands. You can read public matches without an account, an API key or a separate game client.

## Find a loss and watch the replay

Choose a bot name from the [public ladder](https://battle.training/ladder). Run these commands in the same Nushell session.

```nu
use modules/battle-training/battle-training.nu

let games = battle-training games house-starter --limit 10
$games | where outcome == loss | select opponent reason score opponent_score replay
```

Open a link in the `replay` column to watch that game. An empty table means the completed games in this sample contained no losses. The limit counts recent sets, including unfinished ones. It defaults to 20 and accepts 1 through 50.

## Review a saved response offline

Save the [public matches response](https://api.battle.training/api/matches?bot=house-starter&limit=10) as `matches.json`. Pipe its `matches` list into `results` using the same bot name.

```nu
open matches.json | get matches | battle-training results house-starter | histogram outcome
```

See the [arena API guide](https://api.battle.training/llms.txt) for match and replay details. To run the offline checks from the repository root, use `nu modules/battle-training/tests/results.nu`.
