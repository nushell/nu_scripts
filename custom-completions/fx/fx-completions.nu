# Completions for fx (https://github.com/antonmedv/fx), from main.go, utils.go, and internal/format/format.go.

# Shells supported by fx --comp
const FX_SHELLS = {
    bash: "Bash completion script"
    zsh: "Zsh completion script"
    fish: "Fish completion script"
}

#Standalone actions and shell completion generation for fx
@example "View a JSON file interactively" "fx <path_to_file_json>"
@example "Filter JSON using JavaScript-like expressions" "fx <path_to_file_json> <name>"
@example "Parse a TOML input file into JSON" "fx --toml <path_to_file_toml>"
@example "Parse a YAML input file into JSON" "fx --yaml <path_to_file_yaml>"
export extern fx [
    (
        --help(-h)                              # Print usage help
        | --version(-v)                         # Print fx version
        | -V                                    # Print fx version
        | --themes                              # Launch interactive theme previewer
        | --export-themes                       # Export built-in color themes as JSON
        | --dungeon                             # Launch built-in dungeon easter egg
        | --comp: string@$FX_SHELLS             # Print shell completion script
    )
]

# Terminal JSON/YAML/TOML/XML viewer and JavaScript stream processor
export extern fx [
    (
        --raw(-r)                               # Treat input as raw lines of strings instead of JSON
        | --yaml                                # Parse input as YAML
        | --toml                                # Parse input as TOML
        | --edn                                 # Parse input as Clojure EDN
        | --maml                                # Parse input as MAML
        | --xml                                 # Parse input as XML
        | --html                                # Parse input as HTML
    )?
    --slurp(-s)                                 # Read stream of inputs into a single array
    --strict                                    # Require strict RFC 8259 JSON parsing
    --no-inline                                 # Disable single-line inlining of short arrays and objects
    --no-tui                                    # Print formatted output directly instead of opening TUI
    file?: path                                 # Input data file (or first JS reducer when reading stdin)
    ...expressions: string                      # JavaScript expressions or transformations to apply
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
