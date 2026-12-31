# Completions for csvlens (https://github.com/YS-L/csvlens).

const CSVLENS_WRAP_MODES = {
    chars: "Wrap lines by character count"
    words: "Wrap lines by word boundaries"
}

@refresh once
def csvlens-delimiters []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ["," "Comma (default)"]
        ["auto" "Auto-detect delimiter from file content"]
        ["\t" "Tab"]
        [";" "Semicolon"]
        ["|" "Pipe"]
        [":" "Colon"]
        [" " "Space"]
    ]
}

def csvlens-headers [
    filename?: path
    --delimiter(-d): string
    --tab-separated(-t)
    --comma-separated(-c)
    --no-headers
]: nothing -> table<name: string, description: string> {
    if $no_headers or ($filename == null) { return [] }
    let raw = ($filename | into string)
    if ($raw == "-") or ($raw | is-empty) { return [] }
    let p = ($raw | path expand)
    if not ($p | path exists) or (($p | path type) != "file") { return [] }
    let hdr = (try { open --raw $p | lines | first } catch { return [] })
    if ($hdr | is-empty) { return [] }

    let sep = if $tab_separated {
        "\t"
    } else if $comma_separated {
        ","
    } else if ($delimiter != null) and ($delimiter != "auto") {
        $delimiter | str replace -a '\t' "\t"
    } else if ($raw | str ends-with ".tsv") or (($hdr | str contains "\t") and not ($hdr | str contains ",")) {
        "\t"
    } else if ($hdr | str contains ";") and not ($hdr | str contains ",") {
        ";"
    } else {
        ","
    }

    $hdr | split row $sep | enumerate | each {|it|
        let clean = ($it.item | str trim | str trim -c '"')
        {name: $clean, description: $"Column (($it.index + 1))"}
    } | where ($it.name | is-not-empty)
}

# Column regex or `|`-joined header names (`col1|col2`)
type csvlens-column-regex = [col: string@csvlens-headers.name ("|" more: string@csvlens-headers.name)*]

# Command-line CSV viewer TUI with regex search, filtering, and column selection
@at-most-one [--delimiter --tab-separated --comma-separated]
@at-most-one [--wrap -S -W]
export extern csvlens [
    --delimiter(-d): string@csvlens-delimiters.value              # Delimiter character (comma default) or "auto"
    --tab-separated(-t)                                           # Use tab separation (shortcut for -d '\t')
    --comma-separated(-c)                                         # Use comma separation (shortcut for -d ',')
    --no-headers                                                  # Do not interpret the first row as headers
    --columns: csvlens-column-regex                               # Regex to select columns displayed by default
    --filter: string                                              # Regex to filter rows displayed by default
    --find: string                                                # Regex to find and highlight matches by default
    --ignore-case(-i)                                             # Ignore case in searches (smart-case when uppercase used)
    --echo-column: string@csvlens-headers.name                    # Print selected row's value in this column to stdout
    --color-columns(--colorful)                                   # Display each column in a distinct color
    --prompt: string                                              # Custom prompt message in the status bar
    --wrap: string@$CSVLENS_WRAP_MODES                            # Set cell line-wrapping mode
    -S                                                            # Wrap cells by character count (shortcut for --wrap=chars)
    -W                                                            # Wrap cells by word boundaries (shortcut for --wrap=words)
    --auto-reload                                                 # Reload file automatically when modified on disk
    --debug                                                       # Display internal performance and debug stats
    --no-streaming-stdin                                          # Buffer entire stdin input before displaying
    --help(-h)                                                    # Print help information
    --version(-V)                                                 # Print version information
    filename?: path                                               # CSV/TSV file to view (reads stdin if omitted)
]
