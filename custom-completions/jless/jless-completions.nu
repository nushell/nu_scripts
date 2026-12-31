# Completions for jless (https://github.com/PaulJuliusMartinez/jless), from src/options.rs.

# Initial viewing modes for -m / --mode
const JLESS_MODES = {
    data: "Elide closing delimiters, commas, and object key quotes (default)"
    line: "Display full pretty-printed delimiters and quoted keys"
}

# Print jless help or version
@example "Open a JSON file" "jless <path_to_file_json>"
@example "Force YAML parsing regardless of file extension" "jless --yaml <path_to_file>"
@example "Start in line mode (show braces, commas, and quoted object keys)" "jless -m line <path_to_file_json>"
@example "Hide line numbers" "jless -N <path_to_file_json>"
@example "Show relative line numbers" "jless -r <path_to_file_json>"
export extern jless [
    (
        --help(-h)                                  # Print help information
        | --version(-V)                             # Print version information
    )
]

# Command-line pager for JSON and YAML data
export extern jless [
    --mode(-m): string@$JLESS_MODES                 # Initial viewing mode
    (
        --line-numbers(-n)                          # Show pretty-printed document line numbers (default)
        | --no-line-numbers(-N)                     # Hide document line numbers
    )*
    (
        --relative-line-numbers(-r)                 # Show line numbers relative to focused line
        | --no-relative-line-numbers(-R)            # Disable relative line numbers (default)
    )*
    --scrolloff: int                                # Context padding lines kept above and below focused row
    (
        --json                                      # Parse input as JSON regardless of file extension
        | --yaml                                    # Parse input as YAML regardless of file extension
    )?
    input?: path                                    # Input JSON or YAML file (or '-' for stdin)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
