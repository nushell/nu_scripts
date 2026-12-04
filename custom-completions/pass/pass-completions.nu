# Completions for pass, written in the completion language.
#
# pass is the standard unix password manager. Passwords and folders come from the password store,
# GPG key ids from `gpg --list-keys`. `-c`/`-q` take an optional line number glued with `=`
# (`--clip=2`).

export use nu-complete *

# Show a password, or list the store.
export extern pass [
    (
        --clip(-c)[=]: int      # Copy the first (or the given) line to the clipboard
        | --qrcode(-q)[=]: int  # Show the first (or the given) line as a QR code
    )?
    path?: string@pass-entries  # The password to show, or the folder to list
]

# Initialize the store, or re-encrypt it for other keys.
export extern "pass init" [
    --path(-p): string@pass-directories  # Only re-encrypt this folder
    ...gpg_ids: string@pass-gpg          # GPG keys to encrypt for ("" to deinitialize a folder)
]

# List the passwords.
@alias [list]
export extern "pass ls" [
    subfolder?: string@pass-directories  # The folder to list
]

# List the passwords whose names match.
@alias [search]
export extern "pass find" [
    ...pass_names: string@none  # Terms to search for
]

# Show a password.
export extern "pass show" [
    (
        --clip(-c)[=]: int      # Copy the first (or the given) line to the clipboard
        | --qrcode(-q)[=]: int  # Show the first (or the given) line as a QR code
    )?
    name?: string@pass-files    # The password to show
]

# Search the decrypted passwords for a string.
export extern "pass grep" [
    --ignore-case(-i)           # Ignore case
    --word-regexp(-w)           # Match whole words
    --extended-regexp(-E)       # Use extended regular expressions
    --fixed-strings(-F)         # Match fixed strings
    --invert-match(-v)          # Select what doesn't match
    search_string: string@none  # The string to look for
]

# Insert a new password.
@alias [add]
export extern "pass insert" [
    (
        --echo(-e)             # Echo what is typed
        | --multiline(-m)      # Read lines until EOF or Ctrl+D
    )?
    --force(-f)                # Overwrite an existing password without asking
    name: string@pass-entries  # Name of the new password
]

# Edit a password with $EDITOR.
export extern "pass edit" [
    name: string@pass-files  # The password to edit
]

# Generate a new password.
export extern "pass generate" [
    (
        --in-place(-i)         # Replace only the first line of an existing password
        | --force(-f)          # Overwrite an existing password without asking
    )?
    (
        --clip(-c)             # Copy the password to the clipboard
        | --qrcode(-q)         # Show the password as a QR code
    )?
    --no-symbols(-n)           # Use only letters and digits
    name: string@pass-entries  # Name of the password
    length?: int               # Length of the password (default 25)
]

# Remove a password or folder.
@alias [remove delete]
export extern "pass rm" [
    --recursive(-r)            # Remove a folder and its contents
    --force(-f)                # Don't ask first
    name: string@pass-entries  # The password or folder to remove
]

# Rename or move a password or folder.
@alias [rename]
export extern "pass mv" [
    --force(-f)                       # Overwrite without asking
    oldname: string@pass-entries      # The password or folder to move
    newname: string@pass-directories  # Where to move it
]

# Copy a password or folder.
@alias [copy]
export extern "pass cp" [
    --force(-f)                       # Overwrite without asking
    oldname: string@pass-entries      # The password or folder to copy
    newname: string@pass-directories  # Where to copy it
]

# Run a git command in the store, if it is a git repository.
export extern "pass git" [
    subcommand?: string@[init status log diff add commit push pull fetch remote branch checkout reset show]  # The git subcommand
    ...git_arguments: string@none  # Its arguments
]

# Print help.
export extern "pass help" []

# Print the version.
export extern "pass version" []
