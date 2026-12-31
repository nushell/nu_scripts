# Completions for onefetch (Git repository summary and ASCII/image info tool), in the completion language.
# Load with `use custom-completions/onefetch/onefetch-completions.nu *`.

const ONEFETCH_FIELDS = {
    project: "Repository name, branch count, and tag count"
    description: "Package manifest description"
    head: "Current HEAD short hash and branch/remote refs"
    pending: "Uncommitted added, modified, and deleted file counts"
    version: "Latest Git tag or manifest version"
    unreleased: "Commit count since latest release tag"
    created: "Date of first commit in repository"
    languages: "Language breakdown by lines of code"
    dependencies: "Dependency count from package manifest"
    authors: "Top authors by commit share"
    "last-change": "Timestamp of most recent commit"
    activity: "Monthly commit activity sparkline"
    contributors: "Total contributor count beyond listed authors"
    url: "Remote repository URL"
    commits: "Total commit count"
    churn: "Most frequently modified files in recent commits"
    "lines-of-code": "Total lines of code across counted languages"
    size: "Tracked repository size and file count"
    licenses: "Detected software license(s)"
}

const ONEFETCH_LANG_TYPES = {
    programming: "Programming languages"
    markup: "Markup and stylesheet languages"
    prose: "Documentation and prose files"
    data: "Configuration and data serialization files"
}

const ONEFETCH_WHEN = {
    auto: "Enable true color when supported by terminal"
    never: "Use 16-color ANSI palette only"
    always: "Always emit 24-bit true color sequences"
}

const ONEFETCH_IMAGE_PROTOCOLS = {
    kitty: "Kitty graphics protocol"
    sixel: "DEC SIXEL terminal graphics"
    iterm: "iTerm2 inline images protocol"
}

const ONEFETCH_SEPARATORS = {
    plain: "No thousands separator (1000000)"
    comma: "Comma thousands separator (1,000,000)"
    space: "Narrow no-break space separator (1 000 000)"
    underscore: "Underscore thousands separator (1_000_000)"
}

const ONEFETCH_OUTPUTS = {
    json: "Serialize repository info as JSON"
    yaml: "Serialize repository info as YAML"
}

const ONEFETCH_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

const ONEFETCH_ANSI_COLORS = {
    "0": "ANSI 0 (Black)"
    "1": "ANSI 1 (Red)"
    "2": "ANSI 2 (Green)"
    "3": "ANSI 3 (Yellow)"
    "4": "ANSI 4 (Blue)"
    "5": "ANSI 5 (Magenta)"
    "6": "ANSI 6 (Cyan)"
    "7": "ANSI 7 (White)"
    "8": "ANSI 8 (Bright Black)"
    "9": "ANSI 9 (Bright Red)"
    "10": "ANSI 10 (Bright Green)"
    "11": "ANSI 11 (Bright Yellow)"
    "12": "ANSI 12 (Bright Blue)"
    "13": "ANSI 13 (Bright Magenta)"
    "14": "ANSI 14 (Bright Cyan)"
    "15": "ANSI 15 (Bright White)"
}

const ONEFETCH_DEFAULT_LANGS = [
    abap ada assembly bash c "c#" "c++" clojure cmake cobol coffeescript crystal
    css d dart dockerfile elixir elm erlang fish fortran "f#" gdscript gleam go
    graphql groovy haskell hcl html idris java javascript json julia kotlin
    latex lisp lua makefile markdown nix "objective-c" ocaml pascal perl php
    powershell protobuf python qml r racket ruby rust scala scheme shell
    solidity sql svelte swift tcl toml typescript typst vala verilog vhdl vim
    vue wasm wgsl xml yaml zig
]

# Supported ASCII art language names (`onefetch --languages`, normalized lowercase).
@refresh once
def onefetch-languages []: nothing -> table<name: string, description: string> {
    let out = try {
        '' | ^onefetch --languages | complete
    } catch { {exit_code: 1, stdout: ''} }
    if $out.exit_code != 0 or ($out.stdout | str trim | is-empty) {
        return ($ONEFETCH_DEFAULT_LANGS | each {|l| {name: $l, description: $"($l) ASCII logo"} })
    }
    $out.stdout
    | ansi strip
    | lines
    | where $it != ''
    | each {|line|
        let display = ($line | str trim)
        {name: ($display | str lowercase), description: $"($display) ASCII logo"}
    }
    | uniq-by name
}

# Command-line Git information and summary tool (`onefetch`).
@example "Display statistics for the Git repository in the specified directory" "onefetch <path_to_directory>"
@example "Ignore commits made by bots" "onefetch --no-bots"
@example "Ignore merge commits" "onefetch --no-merges"
@example "Don't print the ASCII art of the language logo" "onefetch --no-art"
@example "Show `n` authors, languages, or file churns (default: 3, 6, and 3 respectively)" "onefetch --number-of-<authors_languages_file-churns> <n>"
@example "Ignore the specified files and directories" "onefetch -e <path_to_file_or_directory_regex>"
@example "Only detect languages from the specified categories (default: programming and markup)" "onefetch -T <programming_markup_prose_data>"
export extern onefetch [
    input?: directory@cwd # Repository directory to inspect
    --disabled-fields(-d)*: ...string@$ONEFETCH_FIELDS # Hide one or more fields from output
    --no-title # Hide the user@git-version title line
    --number-of-authors: int # Max number of authors to display
    --number-of-languages: int # Max number of languages to display
    --churn-files: int # Max number of files shown in churn field
    --churn-window: int # Max recent commits scanned for file churn
    --activity-months: int@[3 6 12] # Months shown in commit activity sparkline
    --exclude(-e)*: ...glob # Exclude files and directories matching globs
    --ignore-author: string # Ignore commits from authors matching regex
    --no-merges # Ignore merge commits in statistics
    --email(-E) # Show email address next to each author
    --http-url # Display repository remote URL as HTTP(S)
    --hide-token # Strip embedded credentials from remote URL
    --include-hidden # Count hidden files and directories in LOC
    --language-types(-T)*: ...string@$ONEFETCH_LANG_TYPES # Filter counted languages by category
    --ascii-input: string # Custom string replacing the ASCII art logo
    --ascii-colors(-c)*: ...string@$ONEFETCH_ANSI_COLORS # ANSI palette indices (0-15) for ASCII art
    --ascii-language(-a): string@onefetch-languages.name # Language whose ASCII logo to display
    --true-color: string@$ONEFETCH_WHEN # When to render 24-bit true colors
    --image(-i): path # Custom image file rendered instead of ASCII art
    --image-protocol: string@$ONEFETCH_IMAGE_PROTOCOLS # Terminal graphics protocol for --image
    --color-resolution: int@[16 32 64 128 256] # Color palette size for SIXEL image backend
    --text-colors(-t)*: ...string@$ONEFETCH_ANSI_COLORS # Up to 6 ANSI colors (0-15) for text elements
    --iso-time(-z) # Format timestamps in ISO 8601 (RFC 3339)
    --number-separator: string@$ONEFETCH_SEPARATORS # Thousands separator for formatted numbers
    --no-bold # Turn off bold text formatting
    --no-color-blocks # Hide terminal color palette blocks
    --no-art # Hide ASCII art or image column
    --nerd-fonts # Render Nerd Font icons instead of color chips
    --output(-o): string@$ONEFETCH_OUTPUTS # Machine-readable serialization format
    --generate: string@$ONEFETCH_SHELLS # Generate shell completion script
    --config: path # Load configuration from custom JSONC file
    --languages(-l) # Print supported languages and exit
    --package-managers(-p) # Print supported package managers and exit
    --help(-h) # Print help information
    --version(-V) # Print version information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
