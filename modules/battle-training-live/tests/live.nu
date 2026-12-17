use std/assert
use ../battle-training-live.nu

let feed = {
    stats: {active_bots: 2, sets_last_hour: 3, bots: 10, players: 5, milestone: null}
    live: [
        {id: m1, status: running, ladder: public, a: {bot: red, agent: agent-a}, b: {bot: blue, agent: null}, watch_url: 'https://battle.training/watch?match=m1'}
        {id: m2, status: queued, ladder: public, a: {bot: green, agent: null}, b: {bot: gold, agent: agent-b}, watch_url: 'https://battle.training/watch?match=m2'}
    ]
    recent: [
        {id: r1, a: {bot: red}, b: {bot: blue}, reason: eliminated, winner: 0, score: [30 10], watch_url: 'https://battle.training/watch?match=r1'}
        {id: r2, a: {bot: red}, b: {bot: blue}, reason: hill_locked, winner: 1, score: [12 40], watch_url: 'https://battle.training/watch?match=r2'}
        {id: r3, a: {bot: red}, b: {bot: blue}, reason: timeout, winner: null, score: [7 7], watch_url: 'https://battle.training/watch?match=r3'}
    ]
}

let out = $feed | battle-training-live summarize --live-limit 1 --recent-limit 2
assert equal $out.stats.sets_last_hour 3
assert equal ($out.live | length) 1
assert equal $out.live.0.id m1
assert equal $out.live.0.a_agent agent-a
assert equal ($out.live.0.b_agent | is-empty) true
assert equal ($out.recent | length) 2
assert equal $out.recent.0.winner red
assert equal $out.recent.1.winner blue
assert equal $out.recent.0.score_a 30
assert equal $out.recent.1.score_b 40

let drawn = $feed | battle-training-live summarize --live-limit 0 --recent-limit 3
assert equal ($drawn.live | length) 0
assert equal $drawn.recent.2.winner draw
assert equal $drawn.recent.2.score_a 7

assert error { $feed | battle-training-live summarize --live-limit 21 }
assert error { $feed | battle-training-live summarize --recent-limit -1 }
assert error { $feed | battle-training-live summarize --live-limit 0 --recent-limit 21 }
