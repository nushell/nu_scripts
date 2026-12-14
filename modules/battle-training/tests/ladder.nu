use std/assert
use ../mod.nu [ladder changes]

# Synthetic snapshots. The second table has a different schema.
let before = 'Generated 2026-12-04T12:05:00.000Z. Snapshot.

## Public ladder (Armor, Season 3): top 4 of 500
| # | Bot | Version | Coding agent | Model | Score | W-L-D | Sets |
|---|---|---|---|---|---|---|---|
| 1 | [a](https://battle.training/bots/a) | v1 | – | – | 80 | 4-1-1 | 6 |
| 2 | [b](https://battle.training/bots/b) | v2 | agent | model | 61 | 1-3-1 | 5 |
| 3 | [c](https://battle.training/bots/c) | v3 | agent | – | 50 | 3-2-2 | 7 |
| 4 | [d](https://battle.training/bots/d) | v4 | – | model | 41 | 5-2-2 | 9 |
Full ladder
## Cup
| # | Bot | Score |
|---|---|---|
| 1 | [b](https://battle.training/bots/b) | 800 |'

let after = 'Generated 2026-12-04T13:05:00.000Z.
## Public ladder (Armor, Season 3): top 4 of 501
| # | Bot | Version | Coding agent | Model | Score | W-L-D | Sets |
|---|---|---|---|---|---|---|---|
| 1 | [b](https://battle.training/bots/b) | v2 | agent | model | 88 | 4-4-2 | 10 |
| 2 | [a](https://battle.training/bots/a) | v5 | – | – | 83 | 2-0-0 | 2 |
| 3 | [d](https://battle.training/bots/d) | v4 | – | model | 50 | 4-6-1 | 11 |
| 4 | [e](https://battle.training/bots/e) | v4 | – | – | 42 | 0-0-0 | 0 |'

let table = $before | ladder
assert equal ($table | length) 4
assert equal $table.0.agent null
assert equal $table.1.model 'model'
assert equal $table.1.losses 3
assert equal ($before | str replace -a (char nl) (char crlf) | ladder) $table

let diff = $after | changes $before | sort-by bot
assert equal $diff.bot [a b c d e]
assert equal $diff.status [version comparable left reset entered]
assert equal $diff.rank_gain [null 1 null null null]
assert equal $diff.score_delta [null 27 null null null]
assert equal $diff.sets_delta [null 5 null null null]
assert equal [$diff.1.wins_delta $diff.1.losses_delta $diff.1.draws_delta] [3 1 1]
assert equal $diff.2.rank null
assert equal $diff.4.old_rank null

assert error { $before | changes $after }
assert error { $before | changes $before }
assert error { $after | str replace 'Season 3' 'Season 4' | changes $before }
assert error { $before | str replace '4-1-1' '3-1-1' | ladder }
assert error { $before | str replace 'top 4' 'top 5' | ladder }
assert error { $before | str replace 'bots/a' 'bots/b' | ladder }
assert error { $before | str replace '| 2 |' '| 1 |' | ladder }
assert error { $before | str replace 'W-L-D' 'D-L-W' | ladder }
assert error { $before | str replace 'https://battle.training' 'https://example.com' | ladder }
assert error { 'No standings' | ladder }
