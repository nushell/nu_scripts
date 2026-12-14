# Convert the public ladder at https://battle.training/status.md (CC BY 4.0).
# Parse only the standings. Cup, agent and match tables use different units.
def snapshot []: string -> record {
    let lines = $in | lines | str trim
    let stamp = $lines | parse -r '^Generated (?<when>\d{4}-\d\d-\d\dT[0-9:.]+Z)\.'
    let section = $lines | skip until {|s| $s starts-with '## Public ladder (' }
    let header = $section | first 1 | parse -r '^## Public ladder \((?<series>[^)]+)\): top (?<n>\d+) of (?<total>\d+)$'
    if ($header | is-empty) or ($stamp | length) != 1 {
        error make {msg: 'Expected one timestamp and a public ladder heading in status.md'}
    }

    let info = $header.0
    let count = $info.n | into int
    let table = $section | skip 1 | take while {|s| $s starts-with '|' }
    if $count < 1 or $count > ($info.total | into int) or ($table | length) != $count + 2 {
        error make {msg: 'Ladder size differs from the heading or is empty'}
    }
    if ($table.0 | str replace -ar '\s' '') != '|#|Bot|Version|Codingagent|Model|Score|W-L-D|Sets|' {
        error make {msg: 'Unexpected ladder columns'}
    }

    let rows = $table | skip 2 | enumerate | each {|entry|
        let c = $entry.item | str trim --char '|' | split row '|' | str trim
        if ($c | length) != 8 or ($c.0 | into int) != ($entry.index + 1) {
            error make {msg: 'Expected eight cells and consecutive ranks'}
        }
        let link = $c.1 | parse -r '^\[[^\]]+\]\(https://battle\.training/bots/(?<id>[a-zA-Z0-9_-]+)\)$'
        let wld = $c.6 | parse -r '^(?<w>\d+)-(?<l>\d+)-(?<d>\d+)$'
        if ($link | is-empty) or ($wld | is-empty) or ($c.2 | is-empty) {
            error make {msg: $'Invalid bot, version or W-L-D at rank ($c.0)'}
        }
        let wins = $wld.0.w | into int
        let losses = $wld.0.l | into int
        let draws = $wld.0.d | into int
        let sets = $c.7 | into int
        if ($wins + $losses + $draws) != $sets {
            error make {msg: $'W-L-D does not sum to sets at rank ($c.0)'}
        }
        {
            rank: ($c.0 | into int)
            bot: $link.0.id
            version: $c.2
            agent: (if $c.3 != '–' { $c.3 })
            model: (if $c.4 != '–' { $c.4 })
            score: ($c.5 | into int)
            wins: $wins
            losses: $losses
            draws: $draws
            sets: $sets
        }
    }
    if ($rows.bot | uniq | length) != $count {
        error make {msg: 'Repeated bot in public ladder'}
    }
    {at: ($stamp.0.when | into datetime), series: $info.series, rows: $rows}
}

# Read the ranked rows from a battle.training status.md snapshot.
@example 'Read a saved snapshot' { open --raw status.md | battle-training ladder }
export def ladder []: string -> table {
    snapshot | get rows
}

# Join two snapshots by bot. A positive rank_gain means a move toward rank one.
# Only subtract counters when the same version was observed and all counts grew or held.
@example 'Look for rank changes' { open -r later.md | battle-training changes (open -r earlier.md) }
export def changes [
    previous: string # Entire earlier status.md document
]: string -> table {
    let now = $in | snapshot
    let then = $previous | snapshot
    if $now.series != $then.series {
        error make {msg: 'Cannot compare different ladders or seasons'}
    }
    if $now.at <= $then.at {
        error make {msg: 'The piped snapshot must be newer'}
    }

    $now.rows
    | join --outer --prefix old_ $then.rows bot
    | each {|r|
        let status = if $r.old_rank == null {
            'entered'
        } else if $r.rank == null {
            'left'
        } else if $r.version != $r.old_version {
            'version'
        } else if $r.wins < $r.old_wins or $r.losses < $r.old_losses or $r.draws < $r.old_draws {
            'reset'
        } else {
            'comparable'
        }
        let comparable = $status == 'comparable'
        {
            bot: $r.bot
            status: $status
            old_version: $r.old_version
            version: $r.version
            old_rank: $r.old_rank
            rank: $r.rank
            rank_gain: (if $comparable { $r.old_rank - $r.rank })
            score_delta: (if $comparable { $r.score - $r.old_score })
            sets_delta: (if $comparable { $r.sets - $r.old_sets })
            wins_delta: (if $comparable { $r.wins - $r.old_wins })
            losses_delta: (if $comparable { $r.losses - $r.old_losses })
            draws_delta: (if $comparable { $r.draws - $r.old_draws })
        }
    }
}
