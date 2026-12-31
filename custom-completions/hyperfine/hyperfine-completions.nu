# Completions for hyperfine (sharkdp/hyperfine: src/cli.rs).

const HYPERFINE_STYLES = {
    auto: "Interactive progress and colors when attached to a TTY (default)"
    basic: "Plain output without interactive progress bars or colors"
    full: "Enable full colors and progress bars even without a TTY"
    nocolor: "Interactive progress bars without ANSI colors"
    color: "ANSI colors without interactive progress bars"
    none: "Suppress all console output"
}

const HYPERFINE_PRESETS = {
    default: "Wall-clock time and peak resident memory"
    time: "Wall-clock, CPU, user, and system time"
    all: "All time, memory, and hardware performance counter metrics"
}

const HYPERFINE_METRICS = {
    time_wall_clock: "Elapsed wall-clock time"
    time_cpu: "Total user + system CPU time"
    time_user: "User-space CPU time"
    time_system: "Kernel-space CPU time"
    memory_peak_resident: "Peak resident set size (RSS)"
    cpu_cycles: "Hardware CPU cycles"
    instructions: "Retired CPU instructions"
    cache_references: "CPU cache references"
    cache_misses: "CPU cache misses"
    branch_misses: "Mispredicted CPU branches"
}

const HYPERFINE_UNITS = {
    ns: "Nanoseconds"
    us: "Microseconds"
    ms: "Milliseconds"
    s: "Seconds"
    min: "Minutes"
    h: "Hours"
    B: "Bytes (or billions for counters)"
    kB: "Kilobytes (10^3)"
    MB: "Megabytes (10^6)"
    GB: "Gigabytes (10^9)"
    TB: "Terabytes (10^12)"
    KiB: "Kibibytes (2^10)"
    MiB: "Mebibytes (2^20)"
    GiB: "Gibibytes (2^30)"
    TiB: "Tebibytes (2^40)"
    count: "Raw hardware event count"
    k: "Thousands of events"
    M: "Millions of events"
}

const HYPERFINE_OUTPUT_DESTS = {
    null: "Discard benchmark output to /dev/null (default)"
    pipe: "Read output through a pipe before discarding"
    inherit: "Print benchmark stdout/stderr directly"
}

type hyperfine-metric-item = [
    metric: string@$HYPERFINE_METRICS (":" unit: string@$HYPERFINE_UNITS)?
]

type hyperfine-metrics-spec = [
    preset: string@$HYPERFINE_PRESETS
    | items: list<hyperfine-metric-item>
]

type hyperfine-output-where = [
    mode: string@$HYPERFINE_OUTPUT_DESTS
    | file: path
]

type hyperfine-input-where = [
    "null"
    | file: path
]

# Statistical command-line benchmarking tool
@at-most-one [--runs --min-runs]
@at-most-one [--runs --max-runs]
@requires [--parameter-step-size] [--parameter-scan]
@at-most-one [--parameter-list --parameter-scan]
@at-most-one [--parameter-list --parameter-step-size]
@at-most-one [--shell -S -N]
@at-most-one [-S --debug-mode]
@at-most-one [-N --debug-mode]
@at-most-one [--show-output --style]
@at-most-one [--show-output --output]
@example "Run a basic benchmark, performing at least 10 runs" "hyperfine '<make>'"
@example "Run a comparative benchmark" "hyperfine '<make_target1>' '<make_target2>'"
@example "Change minimum number of benchmarking runs" "hyperfine -m <7> '<make>'"
@example "Perform benchmark with warmup" "hyperfine -w <5> '<make>'"
@example "Run a command before each benchmark run (to clear caches, etc.)" "hyperfine -p '<make_clean>' '<make>'"
@example "Run a benchmark where a single parameter changes for each run" "hyperfine -p '<make_clean>' -P <num_threads> <1> <10> '<make_--jobs_num_threads>}'"
export extern hyperfine [
    --warmup(-w): int                                             # Warmup runs before actual benchmark
    --min-runs(-m): int                                           # Minimum benchmark runs per command (default: 10)
    --max-runs(-M): int                                           # Maximum benchmark runs per command
    --runs(-r): int                                               # Exact number of runs per command
    --setup(-s): string@(script sh)                               # Command executed once before each run batch
    --prepare(-p)*: string@(script sh)                            # Command executed before every individual timing run
    --conclude(-C)*: string@(script sh)                           # Command executed after every individual timing run
    --cleanup(-c): string@(script sh)                             # Command executed once after all runs of a command
    --parameter-scan(-P): (var: string, min: float, max: float)   # Sweep {var} across numeric range min..max
    --parameter-step-size(-D): float                              # Step increment for --parameter-scan
    --parameter-list(-L)*: (var: string, values: string)          # Sweep {var} over comma-separated value list
    --env*: string                                                # Space-separated KEY=VAL environment overrides
    --shell: string                                               # Shell executable or command (`default` or `none`)
    -S                                                            # Use platform default shell (`--shell=default`)
    -N                                                            # Execute directly without a shell (`--shell=none`)
    --ignore-failure(-i)[=]: string                               # Ignore non-zero exits (`all-non-zero` or `1,2`)
    --style: string@$HYPERFINE_STYLES                             # Console output and progress bar style
    --metrics: hyperfine-metrics-spec                             # Metrics preset or comma-separated metric[:unit] list
    --export-asciidoc: path                                       # Export summary table as AsciiDoc
    --export-csv: path                                            # Export summary statistics as CSV
    --export-json: path                                           # Export all metrics and individual timings as JSON
    --export-markdown: path                                       # Export summary table as Markdown
    --export-orgmode: path                                        # Export summary table as Emacs Org-mode
    --show-output                                                 # Print benchmarked command stdout and stderr
    --output*: hyperfine-output-where                             # Redirect benchmark output (`null`, `pipe`, `inherit`, or file)
    --input: hyperfine-input-where                                # Read benchmark stdin from `null` or a file
    --command-name(-n)*: string                                   # Display label for the corresponding benchmark command
    --min-benchmarking-time: float                                # Minimum benchmark duration in seconds
    --debug-mode                                                  # Dry-run mode with synthetic sleep timings
    --help(-h)                                                    # Print help
    --version(-V)                                                 # Print version
    ...commands: string@(script sh)                               # Commands to benchmark
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
