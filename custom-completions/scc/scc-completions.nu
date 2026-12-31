# Completions for scc (Sloc, Cloc and Code counter with complexity/COCOMO), in the completion language.
# Load with `use custom-completions/scc/scc-completions.nu *`.

const SCC_FORMATS = {
    tabular: "Unicode box-drawn summary table"
    wide: "Wide summary table with complexity/max-mean metrics"
    json: "JSON array of per-language summaries"
    json2: "JSON object with language summaries and COCOMO totals"
    csv: "Comma-separated values report"
    "csv-stream": "Streaming per-file CSV output"
    "cloc-yaml": "cloc-compatible YAML output"
    html: "Standalone HTML page with summary table"
    "html-table": "HTML <table> fragment without wrapper page"
    sql: "SQL schema and INSERT statements"
    "sql-insert": "SQL INSERT statements only"
    openmetrics: "Prometheus / OpenMetrics exposition format"
}

const SCC_SORTS = {
    files: "Sort by number of files"
    name: "Sort alphabetically by language or file name"
    lines: "Sort by total line count"
    blanks: "Sort by blank line count"
    code: "Sort by code line count"
    comments: "Sort by comment line count"
    complexity: "Sort by cyclomatic or cognitive complexity"
    cognitive: "Sort by nesting-weighted cognitive complexity"
}

const SCC_COCOMO_TYPES = {
    organic: "Small-to-medium familiar team model (default)"
    "semi-detached": "Intermediate mixed-experience team model"
    embedded: "Tight hardware/regulatory constraint model"
}

const SCC_LOCOMO_PRESETS = {
    large: "Frontier large LLM cost and speed preset"
    medium: "Balanced mid-tier LLM preset (default)"
    small: "Fast small LLM preset"
    local: "Self-hosted local model preset"
}

const SCC_SIZE_UNITS = {
    si: "Decimal SI units (1000^n: kB, MB, GB)"
    binary: "IEC binary units (1024^n: KiB, MiB, GiB)"
    mixed: "Binary multiples with kB/MB labels"
    "xkcd-kb": "xkcd kilobyte definition"
    "xkcd-kelly": "xkcd Kelly-Bootle standard units"
    "xkcd-imaginary": "xkcd imaginary-number kilobytes"
    "xkcd-intel": "xkcd Intel marketing kilobytes"
    "xkcd-drive": "xkcd hard-drive manufacturer kilobytes"
    "xkcd-bakers": "xkcd baker's kilobyte (1089 bytes)"
}

const SCC_REPORT_SECTIONS = {
    cocomo: "COCOMO cost and schedule section"
    locomo: "LLM LOCOMO cost estimate section"
    hotspots: "Git complexity x churn hotspots section"
    coupling: "Git change-coupling section"
    authors: "Git author rollup and bus-factor section"
    timeline: "Git historical timeline charts"
    files: "Per-file breakdown table"
    uloc: "Unique lines of code (ULOC) section"
    linelength: "Character line-length statistics"
    card: "Repository summary card"
}

const SCC_SHELLS = {
    bash: "Bash completion script"
    zsh: "Zsh completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
}

const SCC_DEFAULT_LANGS = [
    ABAP ActionScript Ada Assembly Autoconf Awk Bash Batch C "C Header" "C#"
    "C++" "C++ Header" Clojure CMake COBOL CoffeeScript Crystal CSS CUDA D
    Dart DeviceTree Dockerfile Elixir Elm "Emacs Lisp" Erlang Fish Fortran
    "F#" GDScript Gleam GLSL Go GraphQL Groovy Haskell HCL HTML Idris Ini
    Janet Java JavaScript JSON JSX Julia Justfile Kotlin LaTeX Less Lisp LLVM
    Lua Makefile Markdown Meson MSBuild Nim Nix Nushell "Objective-C" OCaml
    Pascal Perl PHP "Plain Text" PowerShell Prolog Protobuf PureScript Python
    QML R Racket Razor ReScript Ruby Rust Sass Scala Scheme Shell Solidity SQL
    Svelte SVG Swift SystemVerilog TCL TeX Thrift TOML TSX TypeScript Typst
    Vala Verilog VHDL VimScript Vue WebAssembly WGSL XML YAML Zig Zsh
]

# Languages recognized by scc (`scc --languages`).
@refresh once
def scc-languages []: nothing -> table<name: string, description: string> {
    let out = try {
        '' | ^scc --languages | complete
    } catch { {exit_code: 1, stdout: ''} }
    if $out.exit_code != 0 or ($out.stdout | str trim | is-empty) {
        return ($SCC_DEFAULT_LANGS | each {|name| {name: $name, description: "scc language"} })
    }
    $out.stdout
    | ansi strip
    | lines
    | where $it != ''
    | each {|line|
        let m = ($line | parse --regex '^(?<name>.+?)\s+\((?<exts>[^)]*)\)\s*$')
        if ($m | is-not-empty) {
            {name: ($m.0.name | str trim), description: ($m.0.exts | str trim)}
        } else {
            {name: ($line | str trim), description: "scc language"}
        }
    }
    | uniq-by name
}

# `--format-multi` item: `FORMAT:TARGET` (e.g. `tabular:stdout`, `json:counts.json`).
const SCC_STDOUT = {stdout: "Write formatted report to standard output"}

type scc-format-target = [
    format: string@$SCC_FORMATS ":" target: [string@$SCC_STDOUT | path]
]

# `--count-as` item: `EXT:LANG` (e.g. `jsp:HTML`, `chead:C Header`).
type scc-ext-lang = [
    ext: string ":" lang: string@scc-languages.name
]

# `--count-as-pattern` value: `[re:]PATTERN:CATEGORY:LANG`.
type scc-pattern-lang = [
    ("re:")? pattern: string ":" category: string ":" lang: string@scc-languages.name
]

# `--remap-all` / `--remap-unknown` item: `HEADER_STRING:LANG`.
type scc-remap-rule = [
    marker: string ":" lang: string@scc-languages.name
]

# `--cocomo-project-type`: preset name or `custom,a,b,c,d` coefficients.
type scc-cocomo-type = [
    preset: string@$SCC_COCOMO_TYPES
    | "custom," a: float "," b: float "," c: float "," d: float
]

# Load CLI flags from a response file (`scc @flags.txt`).
@example "Print lines of code in the target directory" "scc <path_to_directory>"
@example "Display output for every file" "scc --by-file"
@example "Display output using a specific output format (defaults to `tabular`)" "scc -f <tabular_wide_json_csv_cloc-yaml_html_html-table>"
@example "Only count files with specific file extensions" "scc -i <go_java_js>"
@example "Exclude directories from being counted" "scc --exclude-dir <git_hg>"
@example "Display output and sort by column (defaults to by files)" "scc -s <files_name_lines_blanks_code_comments_complexity>"
@example "Display help" "scc -h"
export extern scc [
    response_file: ["@" file: path] # Read scc flags from @file
]

# Fast accurate code, comment, complexity, and COCOMO/LOCOMO counter (`scc`).
export extern scc [
    --avg-wage: int # Annual average wage for COCOMO cost estimate
    --binary # Disable binary file detection
    --buckets: int # Time-bucket count for git timeline reports
    --by-author # Render git author rollup and bus-factor report
    --by-file # Display statistics row for every file
    --character(-m) # Calculate max and mean characters per line
    --ci # Use ASCII borders suitable for CI logs
    --cocomo-project-type: scc-cocomo-type # COCOMO model preset or custom,a,b,c,d
    --cognitive # Calculate nesting-weighted cognitive complexity
    --config: path # Load global scc config from specified file
    --cost-comparison # Show COCOMO and LOCOMO estimates side by side
    --count-as: list<scc-ext-lang> # Map extension(s) to language (ext:lang,...)
    --count-as-pattern*: scc-pattern-lang # Map glob/re:pattern to category:base-language
    --count-ignore # Count .gitignore and .ignore files
    --count-unsupported # Count unrecognized files under Unknown category
    --coupling # Render git change-coupling file-pair report
    --coupling-for: path # Show git blast-radius coupling for given file
    --coupling-weighted # Weight change-coupling pairs by complexity
    --currency-symbol: string # Currency symbol for cost estimates
    --debug # Enable debug logging output
    --depth: int # Commit window size for git history reports
    --directory-walker-job-workers: int # Max directory tree walker workers
    --dryness(-a) # Calculate project DRYness metric (implies --uloc)
    --eaf: float # COCOMO effort adjustment factor
    --exclude-dir*: list<string> # Directories to exclude from scanning
    --exclude-ext(-x)*: list<string> # Comma-separated file extensions to ignore
    --exclude-file(-n)*: list<string> # File basenames to exclude from scanning
    --expand-globs # Expand shell globs in positional arguments
    --file-gc-count: int # File count threshold before enabling Go GC
    --file-list-job-workers: int # Workers converting walked paths to jobs
    --file-list-queue-size: int # Queue capacity for discovered files
    --file-process-job-workers: int # Workers counting file statistics
    --file-summary-job-queue-size: int # Queue capacity for processed file stats
    --find-root-config # Walk up to repo root for .sccconfig
    --format(-f): string@$SCC_FORMATS # Output report format
    --format-multi: list<scc-format-target> # Write multiple format:target outputs at once
    --gen # Identify generated files
    --generated-markers*: list<string> # Header markers identifying generated files
    --hotspots # Render complexity x churn git hotspots report
    --ignore-file*: path # Additional gitignore-format file to apply
    --ignore-header-comments # Omit leading license/header comments
    --include-ext(-i)*: list<string> # Limit counting to comma-separated extensions
    --include-symlinks # Follow and count symlinked files
    --languages(-l) # Print supported languages and extensions
    --large-byte-count: int # Max bytes before --no-large skips file
    --large-line-count: int # Max lines before --no-large skips file
    --list-counters # Print languages with dedicated custom scanners
    --locomo # Enable LLM Output Cost Model (LOCOMO) estimate
    --locomo-config: string # Custom LOCOMO 5-tuple parameters
    --locomo-cycles: float # Override estimated LLM iteration cycles
    --locomo-input-price: float # LOCOMO USD price per 1M input tokens
    --locomo-output-price: float # LOCOMO USD price per 1M output tokens
    --locomo-preset: string@$SCC_LOCOMO_PRESETS # LOCOMO LLM size preset
    --locomo-review: float # Human review minutes per line of code
    --locomo-tps: float # Override LOCOMO output tokens per second
    --mcp # Run scc as an MCP server over stdio
    --min # Identify minified files
    --min-gen(-z) # Identify minified or generated files
    --min-gen-line-length: int # Average bytes/line threshold for minified files
    --no-cocomo # Omit COCOMO cost and effort estimate
    --no-complexity(-c) # Skip code complexity calculation
    --no-config # Disable auto-discovery of .sccconfig files
    --no-duplicates(-d) # Deduplicate identical files by content hash
    --no-fold-authors # Disable author identity folding in git reports
    --no-gen # Exclude generated files from counts
    --no-gitignore # Ignore .gitignore rules
    --no-gitmodule # Ignore .gitmodules exclusions
    --no-hborder # Omit horizontal table border lines
    --no-ignore # Ignore .ignore files
    --no-large # Skip files exceeding large line/byte limits
    --no-min # Exclude minified files from counts
    --no-min-gen # Exclude minified and generated files
    --no-per-language-counters # Use generic state-machine counter for all files
    --no-scc-ignore # Ignore .sccignore files
    --no-size # Omit byte size total from output
    --not-match(-M)*: string # Ignore files/directories matching regex
    --output(-o): path # Write output report to file path
    --overhead: float # Corporate overhead multiplier for COCOMO
    --percent(-p) # Show percentage columns in output
    --remap-all: list<scc-remap-rule> # Remap language for any file matching header text
    --remap-unknown: list<scc-remap-rule> # Remap language for unknown files matching text
    --report[=]: path # Generate self-contained HTML infographic report
    --report-skip: list<string@$SCC_REPORT_SECTIONS> # Sections to omit from HTML --report
    --report-title: string # Custom repository title in HTML report banner
    --size-unit: string@$SCC_SIZE_UNITS # Byte size unit system
    --sloccount-format # Print SLOCCount-style COCOMO summary
    --sort(-s): string@$SCC_SORTS # Column used to sort results
    --sql-project: string # Project identifier for --format sql/sql-insert
    --timeline # Render git historical timeline report
    --trace(-t) # Enable per-file trace logging
    --uloc(-u) # Count unique lines of code (ULOC)
    --verbose(-v) # Enable verbose diagnostic output
    --wide(-w) # Show wider table with extra statistics
    --help(-h) # Print help information
    --version # Print version information
    ...files_or_directories: path # Files or directories to count
]

# Print shell completion script (`scc completion --shell <shell>`).
export extern "scc completion" [
    --shell: string@$SCC_SHELLS # Target shell for generated completions
    --help(-h) # Print help for completion subcommand
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
