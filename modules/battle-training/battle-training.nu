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
            }
        }
    } | flatten
}
