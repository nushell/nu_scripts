use std/assert
use ../battle-training.nu

let series = {
    id: m_test
    status: done
    a: {bot: red, version: v1}
    b: {bot: blue, version: v2}
    games: [
        {winner: 0, swap: false, reason: eliminated, score: [30 10], ticks: 105, watch_url: 'https://battle.training/watch?match=m_test&game=1'}
        {winner: 1, swap: true, reason: hill_locked, score: [12 40], ticks: 207, watch_url: 'https://battle.training/watch?match=m_test&game=2'}
        {winner: null, swap: false, reason: timeout, score: [7 7], ticks: 500, watch_url: 'https://battle.training/watch?match=m_test&game=3'}
    ]
}
let red = [$series] | battle-training results red
let blue = [{status: running} $series] | battle-training results blue
assert equal $red.outcome [win loss draw]
assert equal $blue.outcome [loss win draw]
assert equal $blue.score [10 40 7]
assert equal $blue.opponent_score $red.score
assert equal $blue.1.version v2
assert equal $blue.1.opponent red
assert equal $blue.1.reason hill_locked
assert equal $blue.1.replay $series.games.1.watch_url
assert equal ([] | battle-training results red) []
assert error { [$series] | battle-training results green }
assert error { battle-training games red --limit 51 }
assert error { battle-training games red --limit 0 }
assert error { battle-training games ' ' }
assert error { [($series | update games.0.winner 2)] | battle-training results blue }

# Set counters are in A/B order and already aggregate the swapped games.
assert equal $blue.match_id [m_test m_test m_test]
let a = {
    fires: 8, hits: 5, damageDealt: 70, damageTaken: 53, unitsLost: 1
    refused: 3, blocked: 0, sandbox: {timeouts: 0, exceptions: 1}
}
let b = {
    fires: 4, hits: 3, damageDealt: 53, damageTaken: 70, unitsLost: 2
    refused: 0, blocked: 11, sandbox: null
}
let detail = $series | insert stats [$a $b]
let sides = $detail | battle-training stats
assert equal ($sides | length) 2
assert equal $sides.match_id [m_test m_test]
assert equal $sides.bot [red blue]
assert equal $sides.version [v1 v2]
assert equal $sides.fires [8 4]
assert equal $sides.hits [5 3]
assert equal $sides.damage_dealt [70 53]
assert equal $sides.damage_taken [53 70]
assert equal $sides.units_lost [1 2]
assert equal $sides.blocked [0 11]
assert equal $sides.refused [3 0]
assert equal $sides.timeouts [0 null]
assert equal $sides.exceptions [1 null]
assert error { $series | battle-training stats }
assert error { $detail | update stats [$a] | battle-training stats }
assert error { $detail | update stats [$a $b $a] | battle-training stats }
assert error { $detail | update status running | battle-training stats }
assert error { $detail | battle-training stats m_test }
assert error { battle-training stats }
assert error { battle-training stats '../matches' }
assert error { battle-training stats 'm_test?bot=blue' }


# Head-to-head rows sort by games and count a draw as half a win.
let h2h = {
    bot: red
    version: v1
    opponents: [
        {bot: blue, house: false, agent: codex, versions: [v2], wins: 7, losses: 5, draws: 2, games: 14, won: 57}
        {bot: green, house: true, agent: starter, versions: [starter-3], wins: 0, losses: 0, draws: 23, games: 23, won: 50}
        {bot: gold, house: false, agent: muse, versions: [v1 v3], wins: 1, losses: 0, draws: 0, games: 1, won: 100}
    ]
}
let faced = $h2h | battle-training opponents
assert equal $faced.opponent [green blue gold]
assert equal $faced.bot [red red red]
assert equal $faced.versions ['starter-3' 'v2' 'v1,v3']
assert equal $faced.house [true false false]
assert equal $faced.score_rate [0.5 (8 / 14) 1.0]
assert equal (($h2h | battle-training opponents --min-games 10).opponent) [green blue]
assert equal ({bot: red, opponents: []} | battle-training opponents) []
assert error { $h2h | battle-training opponents red }
assert error { battle-training opponents }
assert error { {bot: red} | battle-training opponents }
assert error { $h2h | battle-training opponents --min-games 0 }
