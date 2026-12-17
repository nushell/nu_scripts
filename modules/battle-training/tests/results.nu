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
