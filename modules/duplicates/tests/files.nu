use std/assert
use ../mod.nu *

let root = mktemp -d
let found = do {
    cd $root
    mkdir first second
    'same' | save first/a.txt
    'same' | save second/b.txt
    'other' | save unique.txt
    # Both render as 10.0 kB in a default shell, but differ by one byte.
    ("a" | fill -c a -w 10001) | save large-a.txt
    ("b" | fill -c b -w 10002) | save large-b.txt
    duplicates files | get name | path basename | sort
}
rm -r $root
assert equal $found [a.txt b.txt]
