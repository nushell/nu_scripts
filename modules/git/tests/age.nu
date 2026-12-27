use std/assert
use ../git_branch_age.nu "git age"

let repo = mktemp -d
let branches = do {
    cd $repo
    ^git init -q -b main
    with-env { GIT_AUTHOR_DATE: "2024-01-01T12:00:00Z" } {
        ^git -c user.name=Test -c user.email=test@example.org commit -q --allow-empty --no-gpg-sign -m first
    }
    ^git branch topic/one
    with-env { GIT_AUTHOR_DATE: "2024-02-01T12:00:00Z" } {
        ^git -c user.name=Test -c user.email=test@example.org commit -q --allow-empty --no-gpg-sign -m second
    }
    # Short names are ambiguous here. Detached HEAD is not a branch.
    ^git tag topic/one
    ^git checkout -q --detach
    git age
}
rm -r $repo
assert equal $branches.name [topic/one main]
assert equal ($branches.last_commit | format date '%F') ['2024-01-01' '2024-02-01']
