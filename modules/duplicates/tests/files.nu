use std/assert
use ../mod.nu *

let root = mktemp -d
let found = do {
    cd $root
    mkdir first second
    'same' | save first/a.txt
    'same' | save second/b.txt
    'other' | save unique.txt
    duplicates files | get name | path basename | sort
}
rm -r $root
assert equal $found [a.txt b.txt]
