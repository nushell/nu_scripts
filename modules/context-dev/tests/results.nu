use std/assert
use ../context-dev.nu

let response = {
    results: [
        {url: 'https://www.example.org/one', title: 'One', description: 'First result', published_at: '2026-10-01T00:00:00Z'}
        {url: 'javascript:alert(1)', title: 'Unsupported link'}
        {url: 'https://user:pass@example.org/private', title: 'Credentials'}
        {url: 'https://www.example.org/two', title: ((ansi red) + "Two\nlines" + (ansi reset)), description: false}
        {url: "https://example.org/invalid\nname", title: 'Control character'}
        {title: 'Missing URL'}
        {url: 'HTTPS://EXAMPLE.NET/blog', title: 'Other host', published_at: null}
    ]
    next_cursor: null
}
let rows = $response | context-dev rows
assert equal ($rows | columns) [rank host title url description published_at]
assert equal $rows.rank [1 4 7]
assert equal $rows.host ['www.example.org' 'www.example.org' 'example.net']
assert equal $rows.title ['One' 'Two lines' 'Other host']
assert equal $rows.0.description 'First result'
assert equal $rows.0.published_at '2026-10-01T00:00:00Z'
assert equal $rows.1.description null
assert equal $rows.2.url 'HTTPS://EXAMPLE.NET/blog'
assert equal ($rows | where host == 'www.example.org' | get rank) [1 4]
assert equal ({results: []} | context-dev rows) []
assert equal ({results: [null 'text' 1 {}]} | context-dev rows) []
assert error { {} | context-dev rows }
assert error { {results: 'not a list'} | context-dev rows }

def assert-search-error [code: closure, message: string] {
    let actual = try {
        do $code | ignore
        null
    } catch {|err| $err.msg }
    assert equal $actual $message
}

let key_error = 'Set CONTEXT_DEV_API_KEY to a valid key before searching'
with-env {CONTEXT_DEV_API_KEY: ''} {
    let query_error = 'Provide a query of 1 to 500 characters'
    let limit_error = 'The result limit must be between 1 and 10'
    let japanese = 1..500 | each { 'あ' } | str join

    assert-search-error { context-dev search 'offline query' } $key_error
    assert-search-error { context-dev search ' ' } $query_error
    assert-search-error { context-dev search (1..501 | each { 'x' } | str join) } $query_error
    assert-search-error { context-dev search $japanese } $key_error
    assert-search-error { context-dev search ($japanese + 'あ') } $query_error
    assert-search-error { context-dev search 'offline query' --limit 0 } $limit_error
    assert-search-error { context-dev search 'offline query' --limit 11 } $limit_error
}
with-env {CONTEXT_DEV_API_KEY: "not-a-key\ninvalid"} {
    assert-search-error { context-dev search 'offline query' } $key_error
}

print 'Offline assertions passed'
