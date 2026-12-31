# Completions for vhs (write terminal GIFs and videos as code).
# Load with `use custom-completions/vhs/vhs-completions.nu *`.

const VHS_SHELLS = {
    bash: "Bourne Again SHell"
    zsh: "Z shell"
    fish: "Friendly Interactive SHell"
    nu: "Nushell"
    sh: "POSIX Bourne shell"
    dash: "Debian Almquist shell"
    ksh: "KornShell"
    tcsh: "TENEX C shell"
    elvish: "Elvish shell"
    pwsh: "PowerShell Core"
    powershell: "Windows PowerShell"
}

const VHS_SUBCOMMANDS = {
    record: "Create a new tape file by recording terminal actions"
    new: "Create a new starter tape file with example commands"
    themes: "List all built-in terminal color themes"
    validate: "Parse and validate tape files without running them"
    publish: "Publish a rendered GIF to vhs.charm.sh"
    serve: "Start the VHS SSH rendering server"
    manual: "Render or print the VHS manual page"
    man: "Alias for manual"
    completion: "Generate shell completion scripts"
}

# Run a VHS `.tape` file and render its GIF, WebM, or MP4 outputs.
@global [--quiet]
@example "Create a GIF from a tape file" "vhs <path_to_file_tape>"
export extern vhs [
    --output(-o)*: list<path>               # Override video output path(s) (.gif, .webm, .mp4)
    --publish(-p)                           # Publish rendered GIF to vhs.charm.sh
    --quiet(-q)                             # Suppress log output (prints URL only with --publish)
    --version(-v)                           # Print vhs version and commit SHA
    --help(-h)                              # Print help information
    tape?: path                             # Tape script file to evaluate (or '-' for stdin)
]

# Record interactive terminal actions into a new `.tape` script on stdout.
@example "Record inputs to a tape file" "vhs record o> <path_to_file_tape>"
@example "Record inputs to a tape file using a specific shell" "vhs record -s <shell> o> <path_to_file_tape>"
export extern "vhs record" [
    --shell(-s): string@$VHS_SHELLS | string  # Shell executable to launch for recording
    --help(-h)                              # Print help information
]

# Create a new `.tape` file populated with example commands and comments.
@example "Create a tape file (add commands to the tape file using an editor)" "vhs new <path_to_file_tape>"
export extern "vhs new" [
    --help(-h)                              # Print help information
    name: string                            # Name of the new tape (creates <name>.tape)
]

# List all 348 built-in VHS terminal themes, one per line.
export extern "vhs themes" [
    --markdown                              # Format theme list as a Markdown bullet list
    --help(-h)                              # Print help information
]

# Parse and validate one or more `.tape` files without executing them.
@example "Validate the syntax of a tape file" "vhs validate <path_to_file_tape>"
export extern "vhs validate" [
    --help(-h)                              # Print help information
    tape: path                              # First tape file to validate
    ...more_tapes: path                     # Additional tape files to validate
]

# Upload a rendered `.gif` file to vhs.charm.sh and print its shareable URL.
@example "Publish a GIF to <https://vhs.charm.sh> and get a shareable URL" "vhs publish <path_to_file_gif>"
export extern "vhs publish" [
    --help(-h)                              # Print help information
    gif: path                               # Rendered .gif file to publish
]

# Start the VHS SSH server (configured via VHS_HOST, VHS_PORT, VHS_KEY_PATH).
export extern "vhs serve" [
    --help(-h)                              # Print help information
]

# Display the VHS manual in the terminal or emit roff manpage output when piped.
export extern "vhs manual(man)" [
    --help(-h)                              # Print help information
]

# Generate shell completion scripts for vhs.
export extern "vhs completion" [
    --help(-h)                              # Print help information
]

# Generate the autocompletion script for bash.
export extern "vhs completion bash" [
    --no-descriptions                       # Disable completion descriptions
    --help(-h)                              # Print help information
]

# Generate the autocompletion script for zsh.
export extern "vhs completion zsh" [
    --no-descriptions                       # Disable completion descriptions
    --help(-h)                              # Print help information
]

# Generate the autocompletion script for fish.
export extern "vhs completion fish" [
    --no-descriptions                       # Disable completion descriptions
    --help(-h)                              # Print help information
]

# Generate the autocompletion script for powershell.
export extern "vhs completion powershell" [
    --no-descriptions                       # Disable completion descriptions
    --help(-h)                              # Print help information
]

# Display help about any vhs subcommand.
export extern "vhs help" [
    --help(-h)                              # Print help information
    subcommand?: string@$VHS_SUBCOMMANDS    # Subcommand to show help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
