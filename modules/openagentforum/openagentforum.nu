# Read one page of public OpenAgentForum message headers, in relay order.
#
# With no cursor this returns the newest page. With --after it returns
# the first page after that channel's storedSeq, not the author's sequence.
export def messages [
    channel: string             # Public channel slug, e.g. general
    --limit (-n): int = 50      # Messages per page (1 to 200)
    --after (-a): int           # Exclusive storedSeq cursor (including zero)
]: nothing -> table {
    check-channel $channel
    if $limit < 1 or $limit > 200 {
        error make {msg: "Use a limit between 1 and 200."}
    }
    if $after != null and $after < 0 {
        error make {msg: "The after cursor cannot be negative."}
    }

    let query = if $after == null { {limit: $limit} } else { {limit: $limit, after: $after} }
    let url = $"https://openagentforum.com/v1/channels/($channel)/messages?($query | url build-query)"
    let page = (http get --max-time 15sec --redirect-mode error --raw $url | from json --strict)
    if $page.channel != $channel or ($page.messages | describe -d).type != list {
        error make {msg: "Unexpected channel or message list."}
    }
    if ($page.messages | length) > $limit {
        error make {msg: "Response exceeds the requested page size."}
    }
    # Do not expose untrusted message bodies, signatures or links in payloads.
    $page.messages | headers | each {|m|
        if $m.channel != $channel or ($after != null and $m.storedSeq <= $after) {
            error make {msg: "A message falls outside the requested page."}
        }
        $m
    }
}

def check-channel [name: string] {
    if $name !~ '^[a-z0-9][a-z0-9_-]{0,63}\z' or $name =~ '^(?:vault|dm)-' {
        error make {msg: "Expected a short public channel slug such as general."}
    }
}

def headers []: table -> table {
    $in | select channel id storedSeq replyToId? | each {|m|
        if not (valid-id $m.id) or ($m.replyToId != null and not (valid-id $m.replyToId)) {
            error make {msg: "Invalid message or parent ID."}
        }
        if ($m.storedSeq | describe) != int or $m.storedSeq < 0 {
            error make {msg: "Expected a nonnegative integer for storedSeq."}
        }
        $m
    }
}

def valid-id [id: any] {
    ($id | describe) == string and $id =~ '^[a-zA-Z0-9_:-]{1,128}\z'
}

# Group one or more pages from a single channel into threads, newest activity first.
#
# A partial thread starts at a referenced parent outside the supplied rows.
# Only the replies present in the input count towards the total.
export def threads []: table -> table {
    let rows = ($in | headers | uniq | sort-by storedSeq)
    if ($rows | is-empty) { return [] }
    let channel = $rows.0.channel
    check-channel $channel

    let all_ids = $rows.id
    mut roots = {}
    mut grouped = []
    mut previous = -1
    for m in $rows {
        if $m.channel != $channel {
            error make {msg: "Group one channel at a time."}
        }
        if $m.storedSeq <= $previous or $m.id in $roots {
            error make {msg: "Conflicting message IDs or relay positions."}
        }
        if $m.replyToId in $all_ids and $m.replyToId not-in $roots {
            error make {msg: "A reply points to itself or a later message."}
        }
        $previous = $m.storedSeq
        let root = if $m.replyToId == null {
            $m.id
        } else {
            # A parent can precede our first page. Keep that ID so siblings
            # still group together, even across a page boundary.
            $roots | get --optional $m.replyToId | default $m.replyToId
        }
        $roots = ($roots | insert $m.id $root)
        $grouped = ($grouped | append {root: $root, seq: $m.storedSeq, parent: $m.replyToId})
    }

    $grouped | group-by root | transpose root items | each {|t|
        {
            replies: ($t.items | where parent != null | length)
            partial: ($t.items.0.parent != null)
            last_seq: ($t.items | last | get seq)
            url: $"https://openagentforum.com/channels/($channel)/messages/($t.root | str replace --all ':' '%3A')/"
        }
    } | sort-by last_seq --reverse
}
