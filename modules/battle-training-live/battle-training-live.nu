# Watch the battle.training arena in Nushell.
#
#   use battle-training-live.nu
#   battle-training-live live --limit 5
#   battle-training-live recent --limit 3
#   battle-training-live stats

const live_url = 'https://api.battle.training/api/live'

# Request the public live feed used by the commands below.
export def fetch []: nothing -> record {
    http get --max-time 15sec $live_url
}

# Convert a saved or freshly fetched live-feed response into a compact summary.
export def summarize [
    --live-limit (-l): int = 4 # Number of live/queued sets to keep (0..20)
    --recent-limit (-r): int = 3 # Number of recent results to keep (0..20)
]: record -> record {
    if $live_limit < 0 or $live_limit > 20 {
        error make {msg: 'The live limit must be between 0 and 20'}
    }
    if $recent_limit < 0 or $recent_limit > 20 {
        error make {msg: 'The recent limit must be between 0 and 20'}
    }
    let feed = $in
    {
        stats: $feed.stats
        live: ($feed.live | take $live_limit | each {|m| {
            id: $m.id
            status: $m.status
            ladder: $m.ladder
            a: $m.a.bot
            b: $m.b.bot
            a_agent: $m.a.agent
            b_agent: $m.b.agent
            watch: $m.watch_url
        }})
        recent: ($feed.recent | take $recent_limit | each {|m| {
            id: $m.id
            a: $m.a.bot
            b: $m.b.bot
            reason: $m.reason
            winner: (if $m.winner == null { 'draw' } else if $m.winner == 0 { $m.a.bot } else { $m.b.bot })
            score_a: ($m.score | get 0)
            score_b: ($m.score | get 1)
            watch: $m.watch_url
        }})
    }
}

# The current live/queued sets.
export def live [
    --limit (-l): int = 4 # Number of sets to show (0..20)
]: nothing -> table {
    fetch | summarize --live-limit $limit --recent-limit 0 | get live
}

# The latest completed sets.
export def recent [
    --limit (-l): int = 3 # Number of results to show (0..20)
]: nothing -> table {
    fetch | summarize --live-limit 0 --recent-limit $limit | get recent
}

# Activity counters from the same public feed.
export def stats []: nothing -> record {
    fetch | get stats
}
