# Completions for rare (https://github.com/zix99/rare), from main.go, profiling.go, cmd/, and cmd/helpers/.

# Sort keys for --sort, --sort-rows, and --sort-cols
const RARE_SORT_KEYS = {
    value: "Sort by aggregated count/value (descending by default)"
    val: "Alias for value"
    v: "Short alias for value"
    text: "Sort lexicographically by key text"
    t: "Short alias for text"
    smart: "Sort naturally with embedded numbers and text"
    s: "Short alias for smart"
    numeric: "Sort strictly by numeric key value"
    n: "Short alias for numeric"
    contextual: "Sort using contextual token comparison"
    context: "Alias for contextual"
    c: "Short alias for contextual"
    date: "Sort chronologically by parsed date/time"
    d: "Short alias for date"
}

# Sort order modifiers after ':' in --sort, --sort-rows, and --sort-cols
const RARE_SORT_ORDERS = {
    ascending: "Sort from lowest to highest"
    asc: "Short alias for ascending"
    a: "Single-letter alias for ascending"
    descending: "Sort from highest to lowest"
    desc: "Short alias for descending"
    d: "Single-letter alias for descending"
    reverse: "Invert the key's default sort direction"
    rev: "Short alias for reverse"
    r: "Single-letter alias for reverse"
}

# Visualization scaling modes for --scale
const RARE_SCALES = {
    linear: "Linear proportional scaling (default)"
    lin: "Short alias for linear"
    log10: "Base-10 logarithmic scaling"
    log: "Alias for log10"
    log2: "Base-2 logarithmic scaling"
}

# Embedded documentation topics for rare docs
const RARE_DOCS = {
    list: "List all available documentation topics"
    overview: "High-level overview of rare"
    aggregators: "Histograms, tables, heatmaps, bargraphs, sparklines, and reduce"
    dissect: "Dissect pattern-matching syntax"
    examples: "End-to-end command examples"
    expressions: "Handlebars-like extraction expression syntax"
    extractor: "Line matching, extraction, and ignore expressions"
    funcsfile: "Custom user expression function files"
    input: "Directory walking, globbing, decompression, and tailing"
    json: "Extracting and formatting JSON records"
    math: "Arithmetic and statistical expression functions"
    regexp: "Regular expression syntax and capture groups"
}

# Structured sort specification: key[:order]
type rare-sort = [
    key: string@$RARE_SORT_KEYS
    (":" order: string@$RARE_SORT_ORDERS)?
]

# Directory traversal flags shared across extractor commands and rare walk
type rare-walker-flags = (
    --recursive(-R)                             # Recursively walk directories for plain files
    --include*: glob                            # Glob file patterns to include (e.g. *.log)
    --exclude*: glob                            # Glob file patterns to exclude
    --exclude-dir*: glob                        # Glob directory patterns to exclude
    --follow-symlinks(-L)                       # Follow symbolic directory links
    --read-symlinks                             # Read files that are symbolic links (default true)
    --mount                                     # Stay on the same mounted filesystem
)

# Input reading, regex/dissect matching, extraction, and worker flags
type rare-extractor-flags = (
    ...rare-walker-flags
    --follow(-f)                                # Tail appended data as files grow
    --reopen(-F)                                # Follow files and reopen recreated/rotated files
    --poll                                      # Poll files for changes instead of using inotify (requires -f/-F)
    --tail(-t)                                  # Start following from end of file (requires -f/-F)
    --gunzip(-z)                                # Decompress gzip inputs while reading
    --posix(-p)                                 # Compile regular expressions in POSIX ERE mode
    (
        --match(-m): string                     # Regular expression with capture groups to match lines
        | --dissect(-d): string                 # Dissect pattern expression to match lines
    )?
    --extract(-e)*: string                      # Extraction expression generating keys/values (e.g. {1})
    --ignore(-i)*: string                       # Truthy expression to ignore matched lines
    --ignore-case(-I)                           # Make regex or dissect matching case-insensitive
    --batch: int                                # I/O line batch size per worker batch
    --batch-buffer: int                         # Number of batches to read ahead
    --workers(-w): int                          # Number of concurrent extraction workers
    --readers(--wr): int                        # Number of concurrent file readers
    --readers-buffer(--wrb): int                # Per-reader buffer size in bytes
)

# Output flags shared by live terminal aggregators
type rare-agg-output-flags = (
    --snapshot                                  # Print final output once instead of progressive live updates
    --noout                                     # Suppress terminal aggregation output to stdout
    --csv(-o): path                             # Write final aggregated results to CSV file (or '-' for stdout)
)

# Format flag shared by visualizers
type rare-format-flag = (
    --format(--fmt): string                 # Expression to format displayed values
)

# Fast regex parser, extractor, and real-time terminal aggregator
@global [
    --nocolor --color --noformat --nounicode --noload
    --funcs --notrim --profile --metrics --metrics-memory
]
@at-most-one [--nocolor --color]
export extern rare [
    --nocolor(--nc)                             # Disable colored output
    --color                                     # Force colored output
    --noformat(--nf)                            # Disable human-readable number formatting
    --nounicode(--nu)                           # Disable Unicode drawing characters
    --noload(--nl)                              # Disable external file loading inside expressions
    --funcs*: path                              # Load custom expression functions from file
    --notrim                                    # Disable line width trimming during live updates
    --profile: path                             # Write CPU and heap pprof profiles using basename
    --metrics                                   # Print runtime and GC metrics on exit
    --metrics-memory                            # Sample peak and average heap/stack memory every 100ms
    --version(-v)                               # Print rare version
    --help(-h)                                  # Show command help
]

# Filter lines by regex or dissect pattern and print raw or extracted matches
@requires [--poll --tail] [--follow --reopen]
@at-most-one [--nocolor --color]
export extern "rare filter(f)" [
    ...rare-extractor-flags
    --line(-l)                                  # Prefix each match with source file and line number
    --num(-n): int                              # Stop after printing NUM matched lines
    --text(-a)                                  # Only output lines containing valid UTF-8 text
    --summary(-s)                               # Print file and match summary to stderr when done
    --help(-h)                                  # Show command help
    ...files: glob                              # Input files or globs (or '-' for stdin)
]

# Search directory recursively for a regex match (filter -IRla -m)
@requires [--poll --tail] [--follow --reopen]
@at-most-one [--nocolor --color]
export extern "rare search" [
    ...rare-extractor-flags
    --line(-l)                                  # Prefix each match with source file and line number (default true)
    --num(-n): int                              # Stop after printing NUM matched lines
    --text(-a)                                  # Only output lines containing valid UTF-8 text (default true)
    --summary(-s)                               # Print file and match summary to stderr when done (default true)
    --help(-h)                                  # Show command help
    pattern?: string                            # Search regex (when -m / -d is not given)
    ...files: glob                              # Input files, directories, or globs
]

# Summarize extracted keys into a live-updating frequency histogram
@requires [--poll --tail] [--follow --reopen]
@at-most-one [--nocolor --color]
export extern "rare histogram(histo h)" [
    ...rare-extractor-flags
    ...rare-agg-output-flags
    ...rare-format-flag
    --all(-a)                                   # Print all histogram buckets after completion
    --bars(-b)                                  # Display horizontal bars beside bucket counts
    --percentage                                # Display percentage of total beside each count
    --extra(-x)                                 # Enable both --bars and --percentage
    --num(-n): int                              # Number of top buckets to display (default 5)
    --atleast: int                              # Only show buckets with at least N samples
    --sort: rare-sort                           # Bucket sort key and optional :order (default value)
    --scale: string@$RARE_SCALES                # Bar scaling mode
    --help(-h)                                  # Show command help
    ...files: glob                              # Input files or globs (or '-' for stdin)
]

# Summarize extracted 2D keys into a live-updating data table
@requires [--poll --tail] [--follow --reopen]
@at-most-one [--nocolor --color]
export extern "rare tabulate(table t)" [
    ...rare-extractor-flags
    ...rare-agg-output-flags
    ...rare-format-flag
    --delim: string                             # Field delimiter separating column, row, and increment
    --num(-n --rows): int                       # Number of rows to display (default 20)
    --cols: int                                 # Number of columns to display (default 10)
    --rowtotal                                  # Show row totals column
    --coltotal                                  # Show column totals row
    --extra(-x)                                 # Show both row and column totals
    --sort-rows: rare-sort                      # Row sorting key and optional :order
    --sort-cols: rare-sort                      # Column sorting key and optional :order
    --help(-h)                                  # Show command help
    ...files: glob                              # Input files or globs (or '-' for stdin)
]

# Render 1D or 2D extracted data as grouped or stacked horizontal bar graphs
@requires [--poll --tail] [--follow --reopen]
@at-most-one [--stacked --scale]
@at-most-one [--stacked --inline-key]
@at-most-one [--nocolor --color]
export extern "rare bargraph(bars bar b)" [
    ...rare-extractor-flags
    ...rare-agg-output-flags
    ...rare-format-flag
    --stacked(-s)                               # Stack sub-key bars horizontally (incompatible with --scale and -k)
    --inline-key(-k)                            # Display sub-key label on each unstacked bar
    --sort: rare-sort                           # Row sort key and optional :order
    --scale: string@$RARE_SCALES                # Bar scaling mode (unstacked graphs only)
    --help(-h)                                  # Show command help
    ...files: glob                              # Input files or globs (or '-' for stdin)
]

# Render 2D extracted data as a dense Unicode character heatmap
@requires [--poll --tail] [--follow --reopen]
@at-most-one [--nocolor --color]
export extern "rare heatmap(heat hm)" [
    ...rare-extractor-flags
    ...rare-agg-output-flags
    ...rare-format-flag
    --delim: string                             # Field delimiter separating column and row keys
    --num(-n --rows): int                       # Number of rows to display (default 20)
    --cols: int                                 # Number of columns to display
    --min: int                                  # Fixed lower value bound for heatmap intensity
    --max: int                                  # Fixed upper value bound for heatmap intensity
    --sort-rows: rare-sort                      # Row sorting key and optional :order
    --sort-cols: rare-sort                      # Column sorting key and optional :order
    --scale: string@$RARE_SCALES                # Intensity scaling mode
    --help(-h)                                  # Show command help
    ...files: glob                              # Input files or globs (or '-' for stdin)
]

# Render 2D extracted data as rows of sparkline graphs
@requires [--poll --tail] [--follow --reopen]
@at-most-one [--nocolor --color]
export extern "rare spark(sparkline s)" [
    ...rare-extractor-flags
    ...rare-agg-output-flags
    ...rare-format-flag
    --delim: string                             # Field delimiter separating row and column keys
    --num(-n --rows): int                       # Number of sparkline rows to display (default 20)
    --cols: int                                 # Number of sparkline columns to display
    --notruncate                                # Keep off-screen column history in memory
    --sort-rows: rare-sort                      # Row sorting key and optional :order
    --sort-cols: rare-sort                      # Column sorting key and optional :order
    --scale: string@$RARE_SCALES                # Sparkline vertical scaling mode
    --help(-h)                                  # Show command help
    ...files: glob                              # Input files or globs (or '-' for stdin)
]

# Compute numerical statistics (mean, stddev, min, max, median, mode, quantiles)
@requires [--poll --tail] [--follow --reopen]
@requires [--quantile] [--extra]
@at-most-one [--nocolor --color]
export extern "rare analyze(a)" [
    ...rare-extractor-flags
    --snapshot                                  # Print final output once instead of live updates
    --extra(-x)                                 # Compute median, mode, and quantiles
    --reverse(-r)                               # Reverse numerical ordering for quantile calculation
    --quantile(-q)*: float                      # Quantile percentages to report (requires --extra)
    --help(-h)                                  # Show command help
    ...files: glob                              # Input files or globs (or '-' for stdin)
]

# Aggregate extracted data with custom accumulator and group-by expressions
@requires [--poll --tail] [--follow --reopen]
@at-most-one [--nocolor --color]
export extern "rare reduce(r)" [
    ...rare-extractor-flags
    ...rare-agg-output-flags
    --accumulator(-a)*: string                  # Accumulator expression: [name[:initial]=]expr
    --group(-g)*: string                        # Grouping expression: [name=]expr
    --initial: string                           # Default initial accumulator value (default "0")
    --table                                     # Force table layout even without --group
    --num(-n --rows): int                       # Number of rows to display (default 20)
    --cols: int                                 # Number of columns to display (default 10)
    --sort: string                              # Expression to sort groups by
    --sort-reverse                              # Reverse group sort order
    --format(--fmt)*: string                    # Display format expression: [name=]expr
    --help(-h)                                  # Show command help
    ...files: glob                              # Input files or globs (or '-' for stdin)
]

# List file paths discovered by rare's directory traversal rules
@at-most-one [--nocolor --color]
export extern "rare walk" [
    ...rare-walker-flags
    --help(-h)                                  # Show command help
    ...paths: glob                              # Root directories, files, or globs to walk
]

# View embedded rare documentation topics
@at-most-one [--nocolor --color]
export extern "rare docs" [
    --no-pager(-n)                              # Print documentation directly without a pager
    --help(-h)                                  # Show command help
    topic?: string@$RARE_DOCS                   # Documentation topic name
]

# Evaluate, inspect, and benchmark rare extraction expressions
@at-most-one [--nocolor --color]
export extern "rare expression(exp expr)" [
    --listfuncs                                 # List all built-in and loaded expression functions
    --skip-newline(-n)                          # Omit trailing newline when printing plain output
    --raw(-r)                                   # Output array results raw with NUL separators
    --benchmark(-b)                             # Benchmark expression evaluation throughput
    --stats(-s)                                 # Show stage and lookup statistics for expression
    --data(-d)*: string                         # Positional match data value ({0}, {1}, ...)
    --key(-k)*: [name: text "=" value: string]  # Named key=value context entry
    --no-optimize                               # Disable compile-time static optimization
    --help(-h)                                  # Show command help
    expression?: string                         # Expression to evaluate (or '-' for stdin)
]
