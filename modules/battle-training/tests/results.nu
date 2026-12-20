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

# Ladder rows stay in rank order; filters apply before the limit.
let board = {
    entries: [
        {rank: 2, rank_delta: 1, bot: blue, version: v2, agent: codex, model: m2, house: false, score: 2000, rating: 2050, rd: 25, wins: 7, losses: 5, draws: 2, games: 14, active: true}
        {rank: 1, rank_delta: 0, bot: red, version: v1, agent: muse, model: m1, house: false, score: 2100, rating: 2150, rd: 25, wins: 10, losses: 2, draws: 2, games: 14, active: false}
        {rank: 3, rank_delta: -1, bot: house-starter, version: starter-3, agent: null, model: null, house: true, score: 1500, rating: 1550, rd: 40, wins: 0, losses: 0, draws: 0, games: 0, active: false}
    ]
}
let top = $board | battle-training ladder --limit 2
assert equal $top.bot [red blue]
assert equal $top.rank [1 2]
assert equal $top.score_rate [(11 / 14) (8 / 14)]
assert equal (($board | battle-training ladder --agent codex).bot) [blue]
assert equal (($board | battle-training ladder --min-games 1).bot) [red blue]
assert equal (($board | battle-training ladder).2.score_rate) null
assert equal ({entries: []} | battle-training ladder) []
assert error { $board | battle-training ladder --limit 0 }
assert error { $board | battle-training ladder --limit 501 }
assert error { $board | battle-training ladder --min-games -1 }
assert error { {bots: []} | battle-training ladder }

# Ladders index surfaces theater/cup prizes and applies filters cleanly.
let index = {
    ladders: [
        {slug: public, name: 'Public ladder', kind: public, status: open, theater: armor, rules_version: s3.0.1, enrolled: 500, prize: null, starts_at: null, ends_at: null, url: 'https://battle.training/cup/public'}
        {slug: air, name: 'Air', kind: preview, status: open, theater: air, rules_version: air-s1.0.0-proto.6, enrolled: 56, prize: null, starts_at: null, ends_at: null, url: 'https://battle.training/ladders/air'}
        {slug: dec-cup, name: 'December Cup', kind: cup, status: closed, theater: armor, rules_version: s3.0.1, enrolled: 397, prize: {total_usd: 1000, currency: USDC, network: Base}, starts_at: 100, ends_at: 200, url: 'https://battle.training/cup'}
    ]
}
let all_ladders = $index | battle-training ladders
assert equal $all_ladders.slug [public air dec-cup]
assert equal $all_ladders.prize_usd [null null 1000]
assert equal $all_ladders.prize_network [null null Base]
assert equal (($index | battle-training ladders --status open).slug) [public air]
assert equal (($index | battle-training ladders --theater air).slug) [air]
assert equal (($index | battle-training ladders --kind cup).slug) [dec-cup]
assert equal ({ladders: []} | battle-training ladders) []
assert error { {entries: []} | battle-training ladders }

# Meta compositions sort by win rate and apply pick threshold before limit.
let meta_sample = {
    theater: armor
    days: 7
    compositions: [
        {key: 'mbt+mbt+scout+scout', label: '2x mbt + 2x scout', picks: 27000, pick_rate: 0.22, wins: 12900, losses: 13200, draws: 900, win_rate: 0.495}
        {key: 'mbt+mbt+mbt', label: '3x mbt', picks: 28500, pick_rate: 0.24, wins: 14400, losses: 13900, draws: 200, win_rate: 0.509}
        {key: 'drone+drone+drone', picks: 12, pick_rate: 0.01, wins: 9, losses: 3, draws: 0, win_rate: 0.75}
    ]
}
let top_meta = $meta_sample | battle-training meta --min-picks 100 --limit 1
assert equal $top_meta.key ['mbt+mbt+mbt']
assert equal $top_meta.theater [armor]
assert equal $top_meta.days [7]
let fallback_label = $meta_sample | battle-training meta --limit 1
assert equal $fallback_label.label ['drone+drone+drone']
assert equal ({theater: sub, days: 14, compositions: []} | battle-training meta) []
assert error { $meta_sample | battle-training meta --theater space }
assert error { $meta_sample | battle-training meta --days 0 }
assert error { $meta_sample | battle-training meta --days 91 }
assert error { $meta_sample | battle-training meta --min-picks -1 }
assert error { $meta_sample | battle-training meta --limit 0 }
assert error { $meta_sample | battle-training meta --limit 101 }
assert error { {compositions: 'bad'} | battle-training meta }
