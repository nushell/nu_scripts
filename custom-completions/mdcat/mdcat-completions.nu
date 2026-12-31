# Completions for mdcat and mdless (CommonMark terminal renderer).
# Load with `use custom-completions/mdcat/mdcat-completions.nu *`.

const MDCAT_SHELLS = {
    bash: "Bourne Again SHell completion script"
    elvish: "Elvish completion script"
    fish: "Friendly Interactive SHell completion script"
    powershell: "PowerShell completion script"
    zsh: "Z shell completion script"
}

# Shared rendering options for mdcat and mdless
type mdcat-common-flags = (
    (
        --paginate(-p)                      # Paginate output with a pager like less
        | --no-pager(-P)                    # Do not paginate output
    )*
    --no-colour(-c)                         # Disable all colours and text styles
    --nocolour                              # Disable all colours (alias of --no-colour)
    --no-color                              # Disable all colors (alias of --no-colour)
    --nocolor                               # Disable all colors (alias of --no-colour)
    --ansi                                  # Skip terminal detection and use ANSI formatting only
    --columns: int                          # Maximum number of text columns for output
    --local(-l)                             # Do not load remote images or resources
    --fail                                  # Exit immediately on first file processing error
    --detect-terminal                       # Print detected terminal program name and exit
    --completions: string@$MDCAT_SHELLS     # Generate shell completions to stdout and exit
    --help(-h)                              # Print help information
    --version(-V)                           # Print version and built-in feature information
)

# Render CommonMark Markdown documents on terminals without pagination by default.
@at-most-one [--no-colour --nocolour --no-color --nocolor --ansi]
export extern mdcat [
    ...mdcat-common-flags
    ...files: path                          # Markdown files to render (default: '-' for stdin)
]

# Render CommonMark Markdown documents in a pager by default.
@at-most-one [--no-colour --nocolour --no-color --nocolor --ansi]
export extern mdless [
    ...mdcat-common-flags
    ...files: path                          # Markdown files to render in pager (default: '-')
]
