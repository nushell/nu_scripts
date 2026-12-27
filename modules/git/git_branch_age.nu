# Creates a table listing the branches of a git repository and the day of the last commit
export def "git age" [] {
    # Read the full local refs in one call. Branch names cannot contain tabs.
    ^git for-each-ref '--format=%(refname:lstrip=2)%09%(authordate:short)' refs/heads/
    | lines
    | split column (char tab) name last_commit
    | update last_commit { into datetime }
    | sort-by last_commit
}
