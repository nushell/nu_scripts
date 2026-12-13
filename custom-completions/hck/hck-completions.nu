# Completions for hck (https://github.com/sstadick/hck).

const HCK_COMPRESSION_LEVELS = {
    "0": "No compression"
    "1": "Fastest compression"
    "2": "Fast compression (level 2)"
    "3": "Fast compression (level 3)"
    "4": "Balanced compression (level 4)"
    "5": "Balanced compression (level 5)"
    "6": "Default compression (level 6)"
    "7": "High compression (level 7)"
    "8": "High compression (level 8)"
    "9": "Best compression (slowest)"
}

@refresh once
def hck-delimiters []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ['\s+' "Runs of whitespace (default regex)"]
        ["," "Comma"]
        ["\t" "Tab"]
        [";" "Semicolon"]
        ["|" "Pipe (use -L for literal, or \\| in regex mode)"]
        [":" "Colon"]
        [" " "Single space"]
    ]
}

@refresh once
def hck-output-delimiters []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ["\t" "Tab (default)"]
        ["," "Comma"]
        [" " "Single space"]
        [";" "Semicolon"]
        ["|" "Pipe"]
        [":" "Colon"]
    ]
}

def hck-headers [
    inputs?: any
    --delimiter(-d): string
    --delim-is-literal(-L)
]: nothing -> table<name: string, description: string> {
    if ($inputs == null) { return [] }
    let first_in = (
        if (($inputs | describe) =~ '^list') {
            if ($inputs | is-empty) { return [] }
            $inputs | first
        } else {
            $inputs
        }
    )
    let raw_path = ($first_in | into string)
    if ($raw_path == "-") or ($raw_path | is-empty) { return [] }
    let p = ($raw_path | path expand)
    if not ($p | path exists) or (($p | path type) != "file") { return [] }
    let hdr = (try { open --raw $p | lines | first } catch { return [] })
    if ($hdr | is-empty) { return [] }

    let cols = if ($delimiter != null) {
        let unescaped = ($delimiter | str replace -a '\t' "\t")
        if $delim_is_literal {
            $hdr | split row $unescaped
        } else {
            try { $hdr | split row -r $delimiter } catch { $hdr | split row $unescaped }
        }
    } else if ($hdr =~ '\s') {
        $hdr | split row -r '\s+'
    } else if ($hdr | str contains ",") {
        $hdr | split row ","
    } else {
        [$hdr]
    }

    $cols | enumerate | each {|it|
        let clean = ($it.item | str trim | str trim -c '"')
        {name: $clean, description: $"Column (($it.index + 1))"}
    } | where ($it.name | is-not-empty)
}

# 1-based inclusive column index or range (`1`, `2-5`, `-4`, `3-`)
type hck-field-range = [start: int ("-" (end: int)?)?] | ["-" end: int]

# Sharp, drop-in close-to-cut replacement supporting regex delimiters and header selection
@requires [--use-input-delim] [--delim-is-literal]
@at-most-one [--use-input-delim --output-delimiter]
export extern hck [
    --output(-o): path                                            # Output file to write to (defaults to stdout)
    --delimiter(-d): string@hck-delimiters.value                  # Input delimiter (regex by default, literal with -L)
    --delim-is-literal(-L)                                        # Treat input delimiter as a fixed string literal
    --use-input-delim(-I)                                         # Use literal input delimiter as output delimiter
    --output-delimiter(-D): string@hck-output-delimiters.value    # Output field delimiter string (defaults to tab)
    --fields(-f)*: list<hck-field-range>                          # 1-based fields or ranges to keep (e.g. 1,2-,-5,2-5)
    --exclude(-e)*: list<hck-field-range>                         # 1-based fields or ranges to exclude
    --header-field(-F)*: list<string@hck-headers.name>            # Header literal or regex (-r) to select
    --exclude-header(-E)*: list<string@hck-headers.name>          # Header literal or regex (-r) to exclude
    --header-is-regex(-r)                                         # Treat -F and -E values as regular expressions
    --try-decompress(-z)                                          # Decompress input files by extension
    --try-compress(-Z)                                            # Gzip-compress output (BGZF)
    --compression-threads(-t): int                                # Threads to use for output compression
    --compression-level(-l): string@$HCK_COMPRESSION_LEVELS       # Output gzip compression level (0-9)
    --no-mmap                                                     # Disallow memory-mapped file I/O
    --crlf                                                        # Use CRLF as line terminator
    --help(-h)                                                    # Print help information
    --version(-V)                                                 # Print version information
    ...inputs: path                                               # Input files to parse (defaults to stdin)
]
