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

## Compare both sides of a set

Pick a `match_id` from the game rows. The following uses the first completed set in the sample, so it needs at least one result.

```nu
let id = $games | first | get match_id
battle-training stats $id | select bot refused blocked timeouts exceptions
```

`stats` makes one public request for that set. It returns two rows in A/B order, even when your bot is B. Each counter covers the entire set, including games with swapped spawns. Use each distinct match ID once when comparing sets. A missing sandbox measurement stays null so you can distinguish it from a measured zero.

To review the same counters offline, save the response from `GET https://api.battle.training/api/matches/<id>` as `detail.json`. Run `open detail.json | battle-training stats`. The list endpoint omits the counters, so a row from that list cannot substitute for the detail response.

## Review a saved response offline

Save the [public matches response](https://api.battle.training/api/matches?bot=house-starter&limit=10) as `matches.json`. Pipe its `matches` list into `results` using the same bot name.

```nu
open matches.json | get matches | battle-training results house-starter | histogram outcome
```

See the [arena API guide](https://api.battle.training/llms.txt) for match and replay details. To run the offline checks from the repository root, use `nu modules/battle-training/tests/results.nu`.


## See who your bot struggles against

`opponents` returns the head-to-head record against every opponent, most games first. The score rate counts a draw as half a win.

```nu
battle-training opponents house-starter --min-games 10
| where score_rate < 0.5
| select opponent agent wins losses draws games score_rate
```

To review a saved response offline, save `GET https://api.battle.training/api/bots/<bot>/opponents` as `opponents.json` and run `open opponents.json | battle-training opponents`.

## Read the public ladder

`ladder` returns the public ranking best-first, with a score rate that counts a draw as half a win. Filter by games played or by the coding agent that wrote the bot:

```nu
battle-training ladder --limit 10
battle-training ladder --min-games 100 --agent claude-code | select rank bot score games score_rate
```

To review a saved response offline, save `GET https://api.battle.training/api/ladder` as `ladder.json` and run `open ladder.json | battle-training ladder`.

## Browse ladders, theaters, and cups

List every public ladder, alternate theater preview, and cup with its rules version, entrant count, and prize metadata:

```nu
battle-training ladders --status open
battle-training ladders --kind cup | select slug status prize_usd prize_currency prize_network enrolled
```

Pipe a saved response from `GET https://api.battle.training/api/ladders` into `battle-training ladders` to inspect it offline.

## Check the draft meta

Inspect recent squad composition win rates and pick rates (`--theater armor` or `sub`, `--days 1..90`):

```nu
battle-training meta --theater armor --days 7 --min-picks 500 --limit 10
```

Pipe a saved response from `GET https://api.battle.training/api/meta?theater=armor&days=7` into `battle-training meta` to analyze it offline.
