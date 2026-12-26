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

# Identical display text does not make different types equal. A column
# named items must also work with group-by's table output.
let mixed = [[items]; [1] ['1'] [1B] [1] [true] ['true']]
assert equal ($mixed | duplicates items --count) [[items count]; [1 2] [1 2]]
