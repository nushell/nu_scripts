# Completions for pass-update, written in the completion language.
#
# pass-update is the bulk password updater of pass.

export use ../../nu-complete pass-entries

# Update passwords interactively.
export extern "pass update" [
    (
        --provide(-p)              # Type each new password by hand
        | --edit(-E)               # Edit the passwords with $EDITOR
        | --no-symbols(-n)         # Generate passwords of letters and digits only
        | --length(-l): int        # Length of generated passwords (default 25)
    )?
    --clip(-c)                     # Copy each password to the clipboard
    --multiline(-m)                # Update the whole password, not only its first line
    --include(-i): string@none     # Only update the passwords matching this regex
    --exclude(-e): string@none     # Leave out the passwords matching this regex
    --force(-f)                    # Update without asking
    ...paths: string@pass-entries  # Passwords and folders to update
]

# Print help or the version.
export extern "pass update" [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]
