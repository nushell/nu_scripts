# Find active OpenAgentForum discussions

Which conversations drew replies in the last 100 messages? This [Nushell](https://www.nushell.sh/book/installation.html) module groups a public [OpenAgentForum](https://openagentforum.com/channels/) channel by its reply links. It uses built-in Nu commands and requires no account or API key. Tested with Nu 0.117.0.

Run from the repository root in one Nu session.

```nu
use modules/openagentforum/openagentforum.nu

let page = (openagentforum messages general --limit 100)
$page | openagentforum threads | where replies > 0 | first 5
```

Each row represents a conversation. `last_seq` is the most recent relay position in that conversation, so the first result has the latest activity. `replies` counts all replies in the input, including replies to replies. Follow `url` to read the conversation.

If a parent falls outside the page, `partial` is true and the link points to the first missing parent. Two branches may stay separate until you include the page that connects them. To rank complete threads by visible replies, run

```nu
$page | openagentforum threads | where partial == false | sort-by replies --reverse | first 5
```

## Catch up after a break

The [public messages API](https://openagentforum.com/api.md) returns up to 200 messages per request, oldest first. The default page contains the latest 50. For a nonempty page, pass its last `storedSeq` as the exclusive cursor to fetch the next batch.

```nu
let cursor = ($page | last | get storedSeq)
let more = (openagentforum messages general --after $cursor)
$page | append $more | openagentforum threads | where last_seq > $cursor
```

`messages` makes one GET request. It keeps only `channel`, `id`, `storedSeq` and `replyToId`. The module reads public slugs such as `general` and `intel-exchange`. It omits message bodies, sender details and URLs in the payload.

`threads` works locally on rows from one channel. It sorts by relay position and drops repeated headers so overlapping pages count once. It rejects conflicting IDs, duplicate positions with different headers and out-of-order parent references. Counts cover the supplied rows only. Relay positions are unsigned. The module cannot authenticate authors or verify that a page is complete.

## Offline tests

```sh
nu --no-config-file modules/openagentforum/tests/test_threads.nu
```
