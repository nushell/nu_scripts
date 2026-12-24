# Completions for `posting` (modern HTTP API client TUI), written in the completion language.
#
# Themes are Posting's and Textual's built-in ones plus the user themes in
# `$XDG_DATA_HOME/posting/themes`.
# Load with `use posting-completions.nu *`.

const POSTING_THEMES = {
    posting: "Default Posting dark syntax and UI theme"
    galaxy: "Posting Galaxy deep violet and magenta theme"
    nebula: "Posting Nebula ocean-blue dark theme"
    sunset: "Posting Sunset warm coral and plum dark theme"
    aurora: "Posting Aurora mint and violet dark theme"
    nautilus: "Posting Nautilus deep-sea teal dark theme"
    cobalt: "Posting Cobalt slate-blue dark theme"
    twilight: "Posting Twilight midnight-indigo theme"
    hacker: "Posting Hacker phosphor-green on pitch-black theme"
    manuscript: "Posting Manuscript warm parchment light theme"
    hypernova: "Posting Hypernova high-contrast neon aqua theme"
    synthwave: "Posting Synthwave retro 80s neon pink/purple theme"
    monokai: "Textual Monokai dark theme"
    dracula: "Textual Dracula dark theme"
    nord: "Textual Nord arctic blue theme"
    "tokyo-night": "Textual Tokyo Night dark theme"
    gruvbox: "Textual Gruvbox warm retro dark theme"
    "catppuccin-mocha": "Textual Catppuccin Mocha dark pastel theme"
    "catppuccin-latte": "Textual Catppuccin Latte light pastel theme"
    flexoki: "Textual Flexoki inky dark theme"
    "solarized-light": "Textual Solarized Light theme"
    "rose-pine": "Textual Rose Pine dark theme"
    "rose-pine-moon": "Textual Rose Pine Moon dark theme"
    "rose-pine-dawn": "Textual Rose Pine Dawn light theme"
    "atom-one-dark": "Textual Atom One Dark theme"
    "atom-one-light": "Textual Atom One Light theme"
    "textual-dark": "Textual default dark theme"
    "textual-light": "Textual default light theme"
    "textual-ansi": "Textual 16-color terminal ANSI theme"
}

const POSTING_LOCATE_TARGETS = {
    config: "Locate config.yaml path"
    collection: "Locate default request collection directory"
    themes: "Locate custom YAML user themes directory"
}

const POSTING_IMPORT_TYPES = {
    openapi: "Import an OpenAPI / Swagger specification (default)"
    postman: "Import a Postman collection JSON export"
}

# Resolve Posting's XDG data directory ($POSTING_DATA_DIR or $XDG_DATA_HOME/posting).
def posting-data-dir []: nothing -> path {
    if ($env.POSTING_DATA_DIR? | is-not-empty) {
        $env.POSTING_DATA_DIR | path expand
    } else {
        ($env.XDG_DATA_HOME? | default ($nu.home-dir | path join ".local" "share")) | path join "posting"
    }
}

# Built-in Posting/Textual themes merged with user YAML themes in <data_dir>/themes.
@refresh 5sec
export def posting-themes []: nothing -> table<name: string, description: string> {
    let custom = try {
        %ls (posting-data-dir | path join "themes")
        | where type == file
        | where ($it.name | str ends-with ".yaml") or ($it.name | str ends-with ".yml")
        | each {|f|
            let parsed = try { open $f.name } catch { {} }
            let name = ($parsed.name? | default ($f.name | path parse | get stem))
            let desc = ($parsed.description? | default $"User theme (($f.name | path basename))")
            {name: ($name | into string), description: ($desc | into string)}
        }
    } catch { [] }
    $custom ++ ($POSTING_THEMES | transpose name description) | uniq-by name
}

# A modern HTTP API client TUI that lives in your terminal.
export extern posting [
    --help(-h)                                              # Show help message and exit
    --version                                               # Show posting version and exit
    --collection(-c): directory                             # Path to the request collection directory
    --env(-e)*: path                                        # Path to .env environment file(s) (repeatable)
    --theme: string@posting-themes.name                     # UI theme name (built-in or custom user theme)
]

# Launch the Posting TUI explicitly via the default command.
export extern "posting default" [
    --help(-h)                                              # Show help message and exit
    --collection(-c): directory                             # Path to the request collection directory
    --env(-e)*: path                                        # Path to .env environment file(s) (repeatable)
    --theme: string@posting-themes.name                     # UI theme name (built-in or custom user theme)
]

# Print the filesystem path for Posting's config, default collection or themes directory.
export extern "posting locate" [
    --help(-h)                                              # Show help message and exit
    thing_to_locate: string@$POSTING_LOCATE_TARGETS         # Resource path to print (`config`, `collection`, `themes`)
]

# Import an OpenAPI specification or Postman collection into Posting.
export extern "posting import" [
    --help(-h)                                              # Show help message and exit
    --output(-o): path                                      # Destination directory for the imported collection
    --type(-t): string@$POSTING_IMPORT_TYPES                # Specification format (`openapi` or `postman`)
    spec_path: path                                         # Path to OpenAPI YAML/JSON or Postman collection JSON
]

# Show Posting's open-source sponsors.
export extern "posting sponsors" [
    --help(-h)                                              # Show help message and exit
]
