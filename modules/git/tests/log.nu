use std/assert
use ../git.nu [gl glv]

let repo = mktemp -d
let logs = do {
    cd $repo
    ^git init -q -b main
    ^git config user.name Test
    ^git config user.email test@example.org
    ^git config commit.gpgsign false
    "one\ntwo\n" | save 'a file.txt'
    ^git add .
    ^git commit -qm first
    ^git commit -q --allow-empty -m empty
    "two\n" | save -f 'a file.txt'
    0x[00 01] | save data.bin
    ^git add .
    ^git commit -qm last
    {
        expected: (^git log --reverse --format=%h | lines)
        verbose: (glv)
        recent: (gl --verbose --num 2)
    }
}
rm -r $repo

assert equal $logs.verbose.sha $logs.expected
assert equal $logs.verbose.file [1 0 2]
assert equal $logs.verbose.ins [2 0 0]
assert equal $logs.verbose.del [0 0 1]
assert equal $logs.recent ($logs.verbose | last 2)
