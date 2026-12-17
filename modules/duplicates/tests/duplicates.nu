use std/assert
use ../mod.nu duplicates

let rows = [
    {key: a, tags: [one two]}
    {key: a, tags: []}
    {key: b, tags: [three four]}
]
let expected = $rows | first 2
assert equal ($rows | duplicates key) $expected
assert equal ($rows | duplicates key --count) ($expected | insert count 2)
assert equal ([] | duplicates key) []
