# Completions for tspin (tailspin log file highlighter).
# Load with `use custom-completions/tspin/tspin-completions.nu *`.

const TSPIN_HIGHLIGHTERS = {
    numbers: "Highlight integer and floating-point numbers"
    urls: "Highlight HTTP, HTTPS, and other URLs"
    emails: "Highlight email addresses"
    pointers: "Highlight hexadecimal memory pointers (0x...)"
    dates: "Highlight ISO-8601 and common log timestamps"
    durations: "Highlight time durations and latencies"
    paths: "Highlight Unix and file system paths"
    quotes: "Highlight quoted string literals"
    "key-value-pairs": "Highlight key=value pairs"
    uuids: "Highlight standard 8-4-4-4-12 UUIDs"
    ipv4: "Highlight IPv4 network addresses"
    processes: "Highlight process names and [PID] brackets"
    json: "Highlight inline JSON objects and keys"
    keywords: "Highlight severity, HTTP, and boolean keywords"
}

const TSPIN_EXTRAS = {
    ipv6: "Highlight IPv6 network addresses"
    "jvm-stack-trace": "Highlight Java/JVM exception stack traces"
}

const TSPIN_COLORS = {
    black: "ANSI black foreground"
    red: "ANSI red foreground"
    green: "ANSI green foreground"
    yellow: "ANSI yellow foreground"
    blue: "ANSI blue foreground"
    magenta: "ANSI magenta foreground"
    cyan: "ANSI cyan foreground"
    white: "ANSI white foreground"
    bright_black: "ANSI bright black foreground"
    bright_red: "ANSI bright red foreground"
    bright_green: "ANSI bright green foreground"
    bright_yellow: "ANSI bright yellow foreground"
    bright_blue: "ANSI bright blue foreground"
    bright_magenta: "ANSI bright magenta foreground"
    bright_cyan: "ANSI bright cyan foreground"
    bright_white: "ANSI bright white foreground"
}

const TSPIN_SHELLS = {
    bash: "Bourne Again SHell completion script"
    elvish: "Elvish completion script"
    fish: "Friendly Interactive SHell completion script"
    powershell: "PowerShell completion script"
    zsh: "Z shell completion script"
}

# Custom word highlight rule in `color:word1,word2` form.
type tspin-highlight = [
    color: string@$TSPIN_COLORS ":" words: list<string>
]

# Highlight log files or command output and view in a pager or stdout.
@at-most-one [--enable --disable]
@example "View a log file using the default pager (`less`)" "tspin <path_to_file_log>"
@example "Read from a file and print to `stdout` without paging" "tspin <path_to_file_log> -p"
@example "Follow a file (mimics `tail -f`) and highlight new entries" "tspin -f <path_to_file_log>"
@example "Highlight specific groups only (possible values: `numbers`, `urls`, `pointers`, `dates`, `paths`, `quotes`, `key-value-pairs`, `uuids`, `ip-addresses`, `processes`, `json`)" "tspin --enable <urls_ip-addresses> <path_to_file_log>"
@example "Use a custom pager (the `[FILE]` string is a required literal placeholder)" 'tspin --pager "<bat_-p> [FILE]" <path_to_file_log>'
@example "Highlight custom strings with custom colors" "tspin --highlight <red>:<ERROR_WARNING> <path_to_file_log>"
@example "Run the provided command and view the output in `less`" "tspin --exec='<command>'"
export extern tspin [
    --follow(-f)                                        # Follow growing contents of log file
    --print(-p)                                         # Print highlighted output directly to stdout
    --theme: path                                       # Custom TOML theme file path
    --highlight*: tspin-highlight                       # Highlight words as COLOR:word1,word2
    --enable*: list<string@$TSPIN_HIGHLIGHTERS>         # Enable only specified base highlighters
    --disable*: list<string@$TSPIN_HIGHLIGHTERS>        # Disable specified base highlighters
    --extras*: list<string@$TSPIN_EXTRAS>               # Enable optional extra highlighters
    --pager: string                                     # Override pager command (must include [FILE])
    --completions: string@$TSPIN_SHELLS                 # Print shell completions to stdout
    --generate-default-theme                            # Print default theme.toml to stdout
    --help(-h)                                          # Print help information
    --version(-V)                                       # Print version information
    (
        --exec(-e): string@(script sh)                  # Run command and view output in pager
        | file: path                                    # Log file path to highlight and view
    )?
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
