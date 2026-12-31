# Completions for `thefuck` and its shell alias `fuck` (correct previous console commands),
# written in the completion language.
# Load with `use thefuck-completions.nu *`.

# Shared CLI options for `thefuck` and `fuck`.
type thefuck-flags = (
    --version(-v)                         # Show program version number and exit
    --alias(-a)?: string                  # Print shell alias with optional custom alias name
    --shell-logger(-l): path              # Log shell output to the specified file
    --enable-experimental-instant-mode    # Enable experimental instant mode
    --help(-h)                            # Show help message and exit
    (
        --yes(-y)                         # Execute fixed command without confirmation
        | --yeah                          # Execute fixed command without confirmation
        | --hard                          # Execute fixed command without confirmation
        | --repeat(-r)                    # Repeat on failure
    )?
    --debug(-d)                           # Enable debug output
    --force-command: string               # Force specific command string to be fixed
)

# Magnificent app which corrects your previous console command.
@options-first
export extern thefuck [
    ...thefuck-flags
    ...command: string                    # Command that should be fixed
]

# Correct and re-run your previous console command via `thefuck`.
@options-first
@example "Confirm the first choice immediately (correct argument depends on level of annoyance)" "fuck --<yes_yeah_hard>"
export extern fuck [
    ...thefuck-flags
    ...command: string                    # Command that should be fixed
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
