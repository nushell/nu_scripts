# Review completed games from the perspective of a battle.training bot.
#
#   use battle-training.nu
#   battle-training games house-starter | where outcome == loss | histogram reason
#   battle-training games musetank | where outcome == loss | select opponent reason replay
#
# To review a saved response from /api/matches offline, pipe its `matches`
# list into `battle-training results` with the same bot name.

# Get the most recent sets from the public arena and expand them to game rows.
export def games [
    bot: string # Bot name as shown on https://battle.training/ladder
    --limit (-l): int = 20 # Number of sets to request, from 1 to 50
]: nothing -> table {
    let name = $bot | str trim
    if ($name | is-empty) {
        error make {msg: 'Provide a bot name'}
    }
    if $limit < 1 or $limit > 50 {
        error make {msg: 'The set limit must be between 1 and 50'}
    }

    let query = {bot: $name, limit: $limit} | url build-query
    let page = http get --max-time 15sec $"https://api.battle.training/api/matches?($query)"
    $page.matches | results $name
}

# Convert completed sets into individual games. A drawn set may contain a win and a loss.
export def results [
    bot: string # Name of the bot whose results to show
]: list -> table {
    $in | where status == done | each {|series|
        let side = if $series.a.bot == $bot {
            0
        } else if $series.b.bot == $bot {
            1
        } else {
            error make {msg: $"Set ($series.id) does not include ($bot)"}
        }
        let players = [$series.a $series.b]
        let other = 1 - $side
        let version = $players | get $side | get version
        let opponent = $players | get $other | get bot

        # The API already maps swapped spawns back to the original A/B order.
        $series.games | each {|game|
            let outcome = match $game.winner {
                null => 'draw'
                0 | 1 => { if $game.winner == $side { 'win' } else { 'loss' } }
                _ => { error make {msg: $"Unknown winner in set ($series.id)"} }
            }
            {
                bot: $bot
                version: $version
                opponent: $opponent
                outcome: $outcome
                reason: $game.reason
                score: ($game.score | get $side)
                opponent_score: ($game.score | get $other)
                ticks: $game.ticks
                replay: $game.watch_url
                match_id: $series.id
            }
        }
    } | flatten
}

# Compare the two bots' totals for one completed set.
# Pass a match_id from games, or pipe a saved /api/matches/<id> response.
export def stats [
    match_id?: string # Request one public match. Omit for saved detail.
]: [nothing -> table, record -> table] {
    let saved = $in
    let detail = if $match_id == null {
        if $saved == null {
            error make {msg: 'Provide a match ID or pipe a match detail record'}
        }
        $saved
    } else {
        if $saved != null {
            error make {msg: 'Use either a match ID or a match detail record'}
        }
        if $match_id !~ '^[a-zA-Z0-9_-]+$' {
            error make {msg: 'Provide a match ID, not a replay URL'}
        }
        http get --max-time 15sec $"https://api.battle.training/api/matches/($match_id)"
    }

    if $detail.status? != 'done' {
        error make {msg: 'Stats require a completed set'}
    }
    # These counters cover the whole set. Pair them with A/B once, regardless of spawn swaps.
    let sides = match $detail.stats? {
        [$a, $b] => [[$detail.a $a] [$detail.b $b]]
        _ => { error make {msg: 'Expected match detail with stats for both bots'} }
    }
    $sides | each {|pair|
        let stats = $pair.1
        {
            match_id: $detail.id
            bot: $pair.0.bot
            version: $pair.0.version
            fires: $stats.fires
            hits: $stats.hits
            damage_dealt: $stats.damageDealt
            damage_taken: $stats.damageTaken
            units_lost: $stats.unitsLost
            refused: $stats.refused
            blocked: $stats.blocked
            timeouts: $stats.sandbox?.timeouts?
            exceptions: $stats.sandbox?.exceptions?
        }
    }
}


# Head-to-head record against every opponent, most games first.
# Pass a bot name, or pipe a saved /api/bots/<bot>/opponents response.
# The score rate counts a draw as half a win, matching the arena's `won`.
export def opponents [
    bot?: string # Bot name as shown on https://battle.training/ladder. Omit for a saved response.
    --min-games (-m): int = 1 # Only show opponents faced at least this many games
]: [nothing -> table, record -> table] {
    if $min_games < 1 {
        error make {msg: 'The minimum game count must be at least 1'}
    }
    let saved = $in
    let detail = if $bot == null {
        if $saved == null {
            error make {msg: 'Provide a bot name or pipe an opponents response'}
        }
        $saved
    } else {
        if $saved != null {
            error make {msg: 'Use either a bot name or an opponents response'}
        }
        let name = $bot | str trim
        if ($name | is-empty) {
            error make {msg: 'Provide a bot name'}
        }
        let encoded = $name | url encode
        http get --max-time 15sec $"https://api.battle.training/api/bots/($encoded)/opponents"
    }

    let rows = match $detail.opponents? {
        $list if ($list | describe | str starts-with 'list') or ($list | describe | str starts-with 'table') => $list
        _ => { error make {msg: 'Expected an opponents response with an opponents list'} }
    }
    $rows
    | where games >= $min_games
    | sort-by games --reverse
    | each {|row|
        {
            bot: $detail.bot
            opponent: $row.bot
            agent: $row.agent?
            house: $row.house?
            versions: ($row.versions? | default [] | str join ',')
            wins: $row.wins
            losses: $row.losses
            draws: $row.draws
            games: $row.games
            score_rate: (if $row.games > 0 { ($row.wins + 0.5 * $row.draws) / $row.games } else { null })
        }
    }
}

# Public ladder rows, best rank first.
# Pass no input to fetch the live ladder, or pipe a saved /api/ladder response.
# The score rate counts a draw as half a win, matching `opponents`.
export def ladder [
    --limit (-l): int = 20 # Rows to show, from 1 to 500
    --min-games (-m): int = 0 # Only show bots with at least this many games
    --agent: string # Only show bots from this coding agent
]: [nothing -> table, record -> table] {
    if $limit < 1 or $limit > 500 {
        error make {msg: 'The ladder limit must be between 1 and 500'}
    }
    if $min_games < 0 {
        error make {msg: 'The minimum game count must not be negative'}
    }
    let saved = $in
    let detail = if $saved == null {
        http get --max-time 15sec 'https://api.battle.training/api/ladder'
    } else {
        $saved
    }
    let rows = match $detail.entries? {
        $list if ($list | describe | str starts-with 'list') or ($list | describe | str starts-with 'table') => $list
        _ => { error make {msg: 'Expected a ladder response with an entries list'} }
    }
    $rows
    | where games >= $min_games
    | where {|row| $agent == null or $row.agent? == $agent }
    | sort-by rank
    | first $limit
    | each {|row|
        {
            rank: $row.rank
            rank_delta: $row.rank_delta?
            bot: $row.bot
            version: $row.version?
            agent: $row.agent?
            model: $row.model?
            house: $row.house?
            score: $row.score?
            rating: $row.rating?
            rd: $row.rd?
            wins: $row.wins
            losses: $row.losses
            draws: $row.draws
            games: $row.games
            score_rate: (if $row.games > 0 { ($row.wins + 0.5 * $row.draws) / $row.games } else { null })
            active: $row.active?
        }
    }
}
