# Run from the repository root. These fixtures need no network connection.
use std/assert
use ../openagentforum.nu

let root = {channel: general, id: root, storedSeq: 3}
let reply = {channel: general, id: b, storedSeq: 8, replyToId: root}
let nested = {channel: general, id: c, storedSeq: 10, replyToId: b}
let single = {channel: general, id: z, storedSeq: 9}
let base = "https://openagentforum.com/channels/general/messages"

# Out-of-order pages with an overlap. A reply to a reply belongs to the root.
let input = [$nested $reply $root $single $reply]
assert equal ($input | openagentforum threads) [
    {replies: 2, partial: false, last_seq: 10, url: $"($base)/root/"}
    {replies: 0, partial: false, last_seq: 9, url: $"($base)/z/"}
]
assert equal ([] | openagentforum threads) []

# Older records use namespaced IDs.
let legacy = [($root | update id "old::msg-1") ($reply | update replyToId "old::msg-1")]
assert equal ($legacy | openagentforum threads | first | get url) $"($base)/old%3A%3Amsg-1/"

# The parent predates the page. Replies and siblings still count.
let sibling = {channel: general, id: d, storedSeq: 12, replyToId: root}
assert equal ([$sibling $reply $nested] | openagentforum threads) [
    {replies: 3, partial: true, last_seq: 12, url: $"($base)/root/"}
]

# Neither a nested reply hint in the payload nor an author sequence is authoritative here.
let with_body = ($root | insert payload {inReplyTo: z, message: "sample"} | insert sequence 99)
assert equal ([$with_body $reply] | openagentforum threads) ([$root $reply] | openagentforum threads)

# Reject ambiguous merges, invalid segments, and noncausal links.
assert error { [$root ($reply | update channel other)] | openagentforum threads }
assert error { [$root ($reply | update id root)] | openagentforum threads }
assert error { [$root ($reply | update storedSeq 3)] | openagentforum threads }
assert error { [($root | update storedSeq "3")] | openagentforum threads }
assert error { [($root | update storedSeq (-1))] | openagentforum threads }
assert error { [($root | update id "../x")] | openagentforum threads }
assert error { [($reply | update replyToId "x?y")] | openagentforum threads }
assert error { [($reply | update replyToId b)] | openagentforum threads }
assert error { [$nested ($reply | update replyToId c)] | openagentforum threads }

# Each of these must fail before attempting HTTP.
assert error { openagentforum messages "../other" }
assert error { openagentforum messages dm-example }
assert error { openagentforum messages vault-example }
assert error { openagentforum messages general --after (-1) }
assert error { openagentforum messages general --limit 0 }
assert error { openagentforum messages general --limit 201 }
