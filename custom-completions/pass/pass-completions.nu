# Completions for pass, written in the completion language.
#
# pass is the standard unix password manager. Passwords and folders come from the password store,
# GPG key ids from `gpg --list-keys`. `-c`/`-q` take an optional line number glued with `=`
# (`--clip=2`).

export use nu-complete *

# Show a password, or list the store.
@example "Prompt for an otpauth URI token and create a new pass file" "pass otp insert <path_to_pass>"
@example "Prompt for an otpauth URI token and append to an existing pass file" "pass otp append <path_to_pass>"
@example "Print a 2FA code using the OTP token in a pass file" "pass otp <path_to_pass>"
@example "Copy and don't print a 2FA code using the OTP token in a pass file" "pass otp -c <path_to_pass>"
@example "Display a QR code using the OTP token stored in a pass file" "pass otp uri -q <path_to_pass>"
@example "Prompt for an OTP secret value specifying issuer and account (at least one must be specified) and append to existing pass file" "pass otp append -s -i <issuer_name> -a <account_name> <path_to_pass>"
@example "Copy a password (first line of the data file) to the clipboard" "pass -c <path_to_data>"
@example "Display content of an entry" "pass <path-to-data>"
@example "Copy line n of entry to clipboard (Line 0 if none if specified)" "pass -c <n> <path-to-data>"
export extern pass [
    (
        --clip(-c)[=]: int      # Copy the first (or the given) line to the clipboard
        | --qrcode(-q)[=]: int  # Show the first (or the given) line as a QR code
    )?
    path?: string@pass-entries  # The password to show, or the folder to list
]

# Print help or the version.
export extern pass [
    (
        --help       # Print help
        | --version  # Print the version
    )
]

# Initialize the store, or re-encrypt it for other keys.
@example "Initialize (or re-encrypt) the storage using one or more GPG IDs" "pass init <gpg_id_1> <gpg_id_2>"
@example "Initalize password store using a gpg id" "pass init <gpg-id>"
@example "Reencrypt data in subdirectory" "pass init -p <path-to-directory> <gpg-id-1> <gpg-id-2>"
export extern "pass init" [
    --path(-p): string@pass-directories  # Only re-encrypt this folder
    ...gpg_ids: string@pass-gpg          # GPG keys to encrypt for ("" to deinitialize a folder)
]

# List the passwords.
export extern "pass ls(list)" [
    subfolder?: string@pass-directories  # The folder to list
]

# List the passwords whose names match.
export extern "pass find(search)" [
    ...pass_names: string  # Terms to search for
]

# Show a password, or list a folder.
export extern "pass show" [
    (
        --clip(-c)[=]: int      # Copy the first (or the given) line to the clipboard
        | --qrcode(-q)[=]: int  # Show the first (or the given) line as a QR code
    )?
    name?: string@pass-entries  # The password to show, or the folder to list
]

# Search the decrypted passwords with grep.
export extern "pass grep" [
    (
        --extended-regexp(-E)       # Use extended regular expressions
        | --fixed-strings(-F)       # Match fixed strings
        | --basic-regexp(-G)        # Use basic regular expressions
        | --perl-regexp(-P)         # Use Perl regular expressions
    )?
    --regexp(-e)*: string           # Match this pattern
    --file(-f)*: path               # Match the patterns in this file, one per line
    --ignore-case(-i)               # Ignore case
    --no-ignore-case                # Don't ignore case
    --word-regexp(-w)               # Match whole words
    --line-regexp(-x)               # Match whole lines
    --invert-match(-v)              # Select what doesn't match
    --count(-c)                     # Print how many lines match in each password
    --color[=]: string@[always never auto]  # Color the matches
    --files-with-matches(-l)        # Print only the names of the passwords that match
    --files-without-match(-L)       # Print only the names of the passwords that don't
    --max-count(-m): int            # Stop reading a password after this many matching lines
    --only-matching(-o)             # Print only the matching parts of lines
    --line-number(-n)               # Print the line number of each match
    --after-context(-A): int        # Print this many lines after each match
    --before-context(-B): int       # Print this many lines before each match
    --context(-C): int              # Print this many lines around each match
    search_string?: string          # The string to look for
]

# Insert a new password.
@example "Save a new password and additional information (press `<Ctrl d>` on a new line to complete)" "pass insert -m <path_to_data>"
@example "Insert (Create or overwrite) data into a file" "pass insert [-m|--multiline] <path-to-data>"
export extern "pass insert(add)" [
    (
        --echo(-e)             # Echo what is typed
        | --multiline(-m)      # Read lines until EOF or Ctrl+D
    )?
    --force(-f)                # Overwrite an existing password without asking
    name: string@pass-entries  # Name of the new password
]

# Edit a password with $EDITOR, or create it.
@example "Edit an entry" "pass edit <path_to_data>"
@example "Edit an entry" "pass edit <path-to-data>"
export extern "pass edit" [
    name: string@pass-entries  # The password to edit
]

# Generate a new password.
@example "Generate a new random password with a given length, and copy it to the clipboard" "pass generate -c <path_to_data> <num>"
@example "Automatically generate a password of length n" "pass generate <path-to-data> <n>"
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
export extern "pass rm(remove delete)" [
    --recursive(-r)            # Remove a folder and its contents
    --force(-f)                # Don't ask first
    name: string@pass-entries  # The password or folder to remove
]

# Rename or move a password or folder.
export extern "pass mv(rename)" [
    --force(-f)                   # Overwrite without asking
    oldname: string@pass-entries  # The password or folder to move
    newname: string@pass-entries  # The new name, or the folder to move it into
]

# Copy a password or folder.
export extern "pass cp(copy)" [
    --force(-f)                   # Overwrite without asking
    oldname: string@pass-entries  # The password or folder to copy
    newname: string@pass-entries  # The new name, or the folder to copy it into
]

# Run a git command in the store, if it is a git repository.
@example "Initialize a new Git repository (any changes done by pass will be committed automatically)" "pass git init"
@example "Run a Git command on behalf of the password storage" "pass git <command>"
export extern "pass git" [
    ...git_command: string@(argv-of git)  # The git subcommand and its arguments
]

# Print help.
export extern "pass help" []

# Print the version.
export extern "pass version" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
