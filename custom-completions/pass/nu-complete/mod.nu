# The providers `pass` and its extensions share: the entries and folders of the password store
# ($PASSWORD_STORE_DIR, else ~/.password-store) and the GPG keys it can encrypt for.

# The password store.
def store []: nothing -> path {
    $env.PASSWORD_STORE_DIR? | default ($nu.home-dir | path join .password-store) | path expand
}

# The passwords of the store, as names relative to it without `.gpg`.
@refresh 10sec
export def pass-files []: nothing -> table<value: string, description: string> {
    let dir = store
    try {
        glob ($dir | path join '**' '*.gpg')
        | each {|f| {value: ($f | path relative-to $dir | str replace --regex '\.gpg$' ''), description: 'Password'} }
        | sort-by value
    } catch { [] }
}

# The folders of the store, ending in `/` so a name can follow.
@refresh 10sec
export def pass-directories []: nothing -> table<value: string, description: string> {
    let dir = store
    try {
        glob ($dir | path join '**') --no-file --exclude ['**/.git/**' '**/.git' '**/.extensions/**' '**/.extensions']
        | where $it != $dir
        | each {|d| {value: $"($d | path relative-to $dir)/", description: 'Folder'} }
        | sort-by value
    } catch { [] }
}

# Folders and passwords, for commands that take either.
@refresh 10sec
export def pass-entries []: nothing -> table<value: string, description: string> {
    pass-directories | append (pass-files)
}

# The GPG public keys, by key id with their first user id.
@refresh 1min --watch [~/.gnupg/pubring.kbx]
export def pass-gpg []: nothing -> table<value: string, description: string> {
    let out = try { ^gpg --list-keys --with-colons | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | split column ':' | reduce --fold [] {|row, keys|
        if $row.column1 == 'pub' {
            $keys | append {value: $row.column5, description: ''}
        } else if $row.column1 == 'uid' and ($keys | is-not-empty) and ($keys | last).description == '' {
            $keys | drop | append (($keys | last) | update description $row.column10)
        } else { $keys }
    }
}
