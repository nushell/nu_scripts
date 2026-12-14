# Compare public ladder snapshots

Read the top rows of a [battle.training status report](https://battle.training/status.md) as a Nushell table, or join two reports by bot ID. A published top list changes membership, so subtracting counters by row number can silently compare two different bots.

Both commands read raw Markdown. They never fetch, write or execute the report. Save two copies at different times, or use snapshots you already have.

```nu
use modules/battle-training

# Capture one snapshot. Repeat later with a different filename.
http get --raw https://battle.training/status.md | save earlier.md

open --raw earlier.md | battle-training ladder | select rank bot score sets
```

Once you have a newer report in `later.md`, compare it with the earlier report.

```nu
let earlier = open --raw earlier.md
let delta = open --raw later.md | battle-training changes $earlier

$delta | select bot status old_rank rank score_delta
$delta | where status == comparable and rank_gain > 0 | sort-by rank
```

A positive `rank_gain` means a move toward first place. A ranking can change even when a bot plays no additional sets. The counts are differences between snapshots, so the module cannot detect a reset followed by a full recovery between observations.

| Status | Interpretation |
| --- | --- |
| `comparable` | Same bot and version, with nondecreasing counters |
| `version` | The version tag changed |
| `reset` | The tag stayed the same but at least one win, loss or draw counter fell |
| `entered`, `left` | Present in just one top list, with no inference about activity outside it |

Only comparable rows get numeric differences. The parser checks the declared top-list size, ranks, unique IDs and W-L-D totals. It ignores separate cup tables. The comparison rejects reversed timestamps and changes of series or season. A missing agent or model becomes `null` when marked with an en dash.

The [source standings](https://battle.training/data) are published by battle.training under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Credit the source if you share transformed data. Tests use invented values.

Run the offline checks from this repository's root.

```nu
nu --no-config-file modules/battle-training/tests/ladder.nu
```
