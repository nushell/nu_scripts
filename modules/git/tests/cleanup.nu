use std/assert
use ../git_branch_cleanup.nu "git branch-cleanup"

# Exercise cleanup only against a disposable local remote.
let repo = mktemp -d
let remaining = do {
    cd $repo
    ^git init -q --bare -b main remote.git
    ^git init -q -b main local
    cd local
    ^git -c user.name=Test -c user.email=test@example.org commit -q --allow-empty --no-gpg-sign -m initial
    ^git remote add origin ../remote.git
    ^git push -q origin main
    ^git remote set-head origin main
    ^git branch releases/one
    ^git branch stable
    ^git branch archives/two
    ^git branch disposable
    ^git config --local branch-cleanup.keep 'releases/.* stable archives/.*'
    git branch-cleanup
    let multiple = (^git branch --format='%(refname:short)' | lines | sort)
    ^git config --local branch-cleanup.keep 'releases/.*'
    git branch-cleanup
    let single = (^git branch --format='%(refname:short)' | lines | sort)
    {multiple: $multiple, single: $single}
}
rm -r $repo
assert equal $remaining.multiple [archives/two main releases/one stable]
assert equal $remaining.single [main releases/one]
