# Completions for mlr / Miller v6 (https://github.com/johnkerl/miller).

const MLR_FORMATS = {
    asv: "ASCII-separated values (0x1f / 0x1e)"
    box: "Unicode box-drawing aligned table"
    csv: "Comma-separated values (RFC 4180)"
    csvlite: "Simple comma-separated values without RFC quoting"
    dcf: "Debian control file stanza format"
    dkvp: "Delimited key=value pairs"
    dkvpx: "Extended delimited key=value pairs with quoting"
    gen: "Synthetic sequence generator format"
    json: "JSON objects or top-level JSON array"
    jsonl: "JSON Lines (newline-delimited JSON objects)"
    markdown: "GitHub-flavored Markdown table"
    md: "GitHub-flavored Markdown table (shorthand)"
    nidx: "Implicitly integer-indexed whitespace/delimited fields"
    pprint: "Pretty-printed whitespace-aligned table"
    recutils: "GNU Recutils plain-text database (.rec)"
    tsv: "Tab-separated values (RFC quoting)"
    tsvlite: "Simple tab-separated values without RFC quoting"
    usv: "Unicode-separated values (U+241F / U+241E)"
    xtab: "Vertical key-value transposed tabular blocks"
    yaml: "YAML documents or top-level YAML sequence"
}

const MLR_REGEX_SEPARATORS = {
    spaces: "One or more space characters `( )+`"
    tabs: "One or more tab characters `(\t)+`"
    whitespace: "One or more spaces or tabs `([ \t])+`"
}

const MLR_STATS1_ACCS = {
    antimode: "Least-frequently occurring value"
    count: "Count of field instances"
    distinct_count: "Count of distinct values"
    kurtosis: "Sample kurtosis"
    mad: "Mean absolute deviation"
    max: "Maximum value"
    maxlen: "Maximum string length"
    mean: "Sample arithmetic mean"
    meaneb: "Error bar estimate for sample mean"
    median: "Sample median (50th percentile)"
    min: "Minimum value"
    minlen: "Minimum string length"
    mode: "Most-frequently occurring value"
    null_count: "Count of empty-string or null instances"
    skewness: "Sample skewness"
    stddev: "Sample standard deviation"
    sum: "Arithmetic sum"
    var: "Sample variance"
}

const MLR_STATS2_ACCS = {
    corr: "Sample Pearson correlation"
    cov: "Sample covariance"
    covx: "Sample covariance matrix"
    "linreg-ols": "Ordinary least-squares linear regression"
    "linreg-pca": "Principal-component linear regression"
    logireg: "Logistic regression"
    r2: "Coefficient of determination (R^2) for linreg-ols"
}

const MLR_STEPPERS = {
    counter: "Running count of records per group"
    delta: "Difference from previous record (`delta` or `delta_N`)"
    ewma: "Exponentially weighted moving average"
    "from-first": "Difference from first record in stream/group"
    ratio: "Ratio to previous record (`ratio` or `ratio_N`)"
    rprod: "Running product across records"
    rsum: "Running sum across records"
    shift: "Value from previous record (`shift` or `shift_N`)"
    shift_lag: "Lagged value from N records back (`shift_lag` or `shift_lag_N`)"
    shift_lead: "Lead value from N records ahead (`shift_lead` or `shift_lead_N`)"
    slwin: "Sliding-window average (`slwin_BACK_FWD`)"
}

const MLR_SUMMARY_ACCS = {
    count: "Non-null value count"
    distinct_count: "Distinct value count"
    field_type: "Inferred column data type"
    iqr: "Interquartile range (p75 - p25)"
    lif: "Lower inner fence"
    lof: "Lower outer fence"
    max: "Maximum value"
    maxlen: "Maximum string length"
    mean: "Sample mean"
    median: "Sample median"
    min: "Minimum value"
    minlen: "Minimum string length"
    mode: "Most frequent value"
    null_count: "Null or empty count"
    p25: "25th percentile"
    p75: "75th percentile"
    skewness: "Sample skewness"
    stddev: "Sample standard deviation"
    sum: "Arithmetic sum"
    uif: "Upper inner fence"
    uof: "Upper outer fence"
    var: "Sample variance"
}

const MLR_HELP_TOPICS = {
    topics: "List all help topics"
    "basic-examples": "Show common Miller usage examples"
    "file-formats": "Describe all supported file formats"
    flags: "Show all main command-line flags"
    flag: "Show help for a specific command-line flag"
    "list-separator-aliases": "List named separator aliases"
    "list-separator-regex-aliases": "List named regex separator aliases"
    verbs: "Show detailed usage for all verbs"
    "list-verbs": "List all verb names"
    "usage-verbs": "Print usage blocks for every verb"
    verb: "Show detailed help for a specific verb"
    functions: "Show all DSL built-in functions"
    "list-functions": "List all DSL function names"
    function: "Show help for a specific DSL function"
    keywords: "Show all DSL keywords"
    "list-keywords": "List all DSL keyword names"
    keyword: "Show help for a specific DSL keyword"
    auxents: "List auxiliary subcommands (hex, unhex, lecat, termcvt)"
}

@refresh once
def mlr-separators []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ["," "Comma"]
        ["\t" "Tab"]
        ["|" "Pipe"]
        [";" "Semicolon"]
        [" " "Space"]
        [":" "Colon"]
        ["=" "Equals"]
        ["/" "Slash"]
        ["comma" "Named alias for `,`"]
        ["tab" "Named alias for `\t`"]
        ["pipe" "Named alias for `|`"]
        ["semicolon" "Named alias for `;`"]
        ["space" "Named alias for ` `"]
        ["colon" "Named alias for `:`"]
        ["equals" "Named alias for `=`"]
        ["slash" "Named alias for `/`"]
        ["newline" "Named alias for `\n`"]
        ["lf" "Named alias for `\n`"]
        ["crlf" "Named alias for `\r\n`"]
        ["asv_fs" "ASCII unit separator (0x1f)"]
        ["asv_rs" "ASCII record separator (0x1e)"]
        ["usv_fs" "Unicode unit separator (U+241F)"]
        ["usv_rs" "Unicode record separator (U+241E)"]
    ]
}

def mlr-extract-fields-from-file [
    raw_path: string
    fmt?: string
    fs?: string
    ps?: string
]: nothing -> table<name: string, description: string> {
    if ($raw_path | is-empty) or ($raw_path == "-") { return [] }
    let p = ($raw_path | path expand)
    if not ($p | path exists) or (($p | path type) != "file") { return [] }

    let first_lines = (try { open --raw $p | lines | where ($it | str trim | is-not-empty) | first 20 } catch { return [] })
    if ($first_lines | is-empty) { return [] }
    let line1 = ($first_lines | first | str trim)

    let eff_fmt = if ($fmt != null) and ($fmt | is-not-empty) {
        $fmt
    } else if ($raw_path | str ends-with ".jsonl") or ($raw_path | str ends-with ".ndjson") {
        "jsonl"
    } else if ($raw_path | str ends-with ".json") or ($line1 | str starts-with "[") {
        "json"
    } else if ($line1 | str starts-with "{") {
        "jsonl"
    } else if ($raw_path | str ends-with ".dkvp") {
        "dkvp"
    } else if ($raw_path | str ends-with ".tsv") or ($raw_path | str ends-with ".tab") {
        "tsv"
    } else {
        "csv"
    }

    let names = if $eff_fmt == "jsonl" {
        try { $line1 | from json | columns } catch { [] }
    } else if $eff_fmt == "json" {
        try {
            let parsed = (open --raw $p | from json)
            if (($parsed | describe) =~ '^(list|table)') {
                $parsed | first | columns
            } else {
                $parsed | columns
            }
        } catch {
            try { $line1 | from json | columns } catch { [] }
        }
    } else if $eff_fmt == "dkvp" {
        let fsep = ($fs | default ",")
        let psep = ($ps | default "=")
        $line1 | split row $fsep | each {|kv| $kv | split row $psep | first | str trim }
    } else if $eff_fmt == "tsv" {
        ($first_lines | first) | split row "\t" | each {|c| $c | str trim | str trim -c '"' }
    } else {
        let sep = if ($fs != null) {
            if $fs == "tab" { "\t" } else if $fs == "pipe" { "|" } else if $fs == "semicolon" { ";" } else if $fs == "space" { " " } else if $fs == "comma" { "," } else { $fs | str replace -a '\t' "\t" }
        } else if (($first_lines | first) | str contains "\t") and not (($first_lines | first) | str contains ",") {
            "\t"
        } else {
            ","
        }
        ($first_lines | first) | split row $sep | each {|c| $c | str trim | str trim -c '"' }
    }

    $names | enumerate | each {|it|
        {name: ($it.item | into string), description: $"Field (($it.index + 1))"}
    } | where ($it.name | is-not-empty)
}

def mlr-fields [
    --from: path
    --mfrom: any
    files?: any
    -i: string
    --io: string
    --icsv
    --csv(-c)
    --icsvlite
    --csvlite
    --itsv
    --tsv(-t)
    --itsvlite
    --tsvlite
    --ijson
    --json(-j)
    --ijsonl
    --jsonl
    --idkvp
    --dkvp
    --fs: string
    --ifs: string
    --ps: string
    --ips: string
    --implicit-csv-header
    -N
]: nothing -> table<name: string, description: string> {
    if $implicit_csv_header or $N { return [] }
    let target = if ($from != null) {
        $from | into string
    } else if ($mfrom != null) {
        let lst = (if (($mfrom | describe) =~ '^list') { $mfrom } else { [$mfrom] })
        if ($lst | is-empty) { "" } else { $lst | first | into string }
    } else if ($files != null) {
        let lst = (if (($files | describe) =~ '^list') { $files } else { [$files] })
        let clean = ($lst | each {|x| $x | into string } | where {|s| ($s != "then") and ($s != "+") and not ($s | str starts-with "-") })
        if ($clean | is-empty) { "" } else { $clean | first }
    } else {
        ""
    }
    if ($target | is-empty) { return [] }

    let fmt = if ($i != null) {
        $i
    } else if ($io != null) {
        $io
    } else if $ijsonl or $jsonl {
        "jsonl"
    } else if $ijson or $json {
        "json"
    } else if $idkvp or $dkvp {
        "dkvp"
    } else if $itsv or $tsv or $itsvlite or $tsvlite {
        "tsv"
    } else if $icsv or $csv or $icsvlite or $csvlite {
        "csv"
    } else {
        null
    }

    let eff_fs = if ($ifs != null) { $ifs } else { $fs }
    let eff_ps = if ($ips != null) { $ips } else { $ps }
    mlr-extract-fields-from-file $target $fmt $eff_fs $eff_ps
}

def mlr-join-left-fields [
    -f: path
    -i: string
    --io: string
    --icsv
    --csv(-c)
    --itsv
    --tsv(-t)
    --ijson
    --json(-j)
    --ijsonl
    --jsonl
    --idkvp
    --dkvp
    --fs: string
    --ifs: string
    --ps: string
    --ips: string
]: nothing -> table<name: string, description: string> {
    if ($f == null) { return [] }
    let fmt = if ($i != null) { $i } else if ($io != null) { $io } else if $ijsonl or $jsonl { "jsonl" } else if $ijson or $json { "json" } else if $idkvp or $dkvp { "dkvp" } else if $itsv or $tsv { "tsv" } else if $icsv or $csv { "csv" } else { null }
    let eff_fs = if ($ifs != null) { $ifs } else { $fs }
    let eff_ps = if ($ips != null) { $ips } else { $ps }
    mlr-extract-fields-from-file ($f | into string) $fmt $eff_fs $eff_ps
}

# Stats1 accumulator name or percentile (`sum`, `mean`, `median`, `p95`, `p99.9`)
type mlr-stats1-acc = string@$MLR_STATS1_ACCS | ["p" pct: float]

# Step accumulator name or parameterized window/lag (`delta`, `delta_2`, `rsum`, `ewma`, `slwin_7_2`)
type mlr-stepper = string@$MLR_STEPPERS | [("delta_" | "ratio_" | "shift_" | "shift_lag_" | "shift_lead_") lag: int] | ["slwin_" back: int "_" fwd: int]

# Output format flags shared by `mlr`, `mlr tee`, and `mlr split`
type mlr-output-format-flags = (
    -o: string@$MLR_FORMATS                                       # Output file format
    --ocsv                                                        # Use CSV format for output data
    --ocsvlite                                                    # Use CSV-lite format for output data
    --otsv                                                        # Use TSV format for output data
    --otsvlite                                                    # Use TSV-lite format for output data
    --oasv(--oasvlite)                                            # Use ASV format for output data
    --ousv(--ousvlite)                                            # Use USV format for output data
    --odkvp                                                       # Use DKVP format for output data
    --ojson                                                       # Use JSON format for output data
    --ojsonl                                                      # Use JSON Lines format for output data
    --oyaml                                                       # Use YAML format for output data
    --odcf                                                        # Use Debian control file format for output data
    --orecutils                                                   # Use GNU Recutils format for output data
    --onidx                                                       # Use NIDX format for output data
    --oxtab                                                       # Use XTAB format for output data
    --opprint                                                     # Use pretty-printed aligned table format for output
    --omd(--omarkdown)                                            # Use Markdown table format for output data
    --omarkdown-aligned                                           # Use padded/aligned Markdown table format for output
    --obox                                                        # Use Unicode box-drawing table format for output
    --ofs: string@mlr-separators.value                            # Output field separator
    --ors: string@mlr-separators.value                            # Output record separator
    --ops: string@mlr-separators.value                            # Output pair separator
    --jvstack                                                     # Multi-line pretty-printed JSON output (default)
    --no-jvstack                                                  # Single-line JSON object/array output
    --jlistwrap(--jl)                                             # Wrap JSON output in top-level `[ ... ]` array
    --no-jlistwrap                                                # Emit newline-delimited JSON objects without `[ ... ]`
    --yarray(--ya)                                                # Wrap YAML output in a single top-level sequence
    --no-yarray                                                   # Emit multi-document YAML records
    --jvquoteall                                                  # Quote all scalar values as strings in JSON output
    --barred(--barred-output)                                     # Draw borders around PPRINT output tables
    --barred-unicode                                              # Use Unicode box characters for --barred PPRINT output
    --right-align-numeric                                         # Right-justify numeric fields in PPRINT output
    --headerless-csv-output(--headerless-tsv-output)              # Omit header row in CSV/TSV output
    --ho                                                          # Shorthand for --headerless-csv-output
    --quote-all                                                   # Wrap every CSV output field in double quotes
)

# Input and bidirectional format flags shared by `mlr` and `mlr join`
type mlr-format-flags = (
    ...mlr-output-format-flags
    -i: string@$MLR_FORMATS                                       # Input file format
    --io: string@$MLR_FORMATS                                     # Input and output file format
    --icsv                                                        # Use CSV format for input data
    --icsvlite                                                    # Use CSV-lite format for input data
    --itsv                                                        # Use TSV format for input data
    --itsvlite                                                    # Use TSV-lite format for input data
    --iasv(--iasvlite)                                            # Use ASV format for input data
    --iusv(--iusvlite)                                            # Use USV format for input data
    --idkvp                                                       # Use DKVP format for input data
    --ijson                                                       # Use JSON format for input data
    --ijsonl                                                      # Use JSON Lines format for input data
    --iyaml                                                       # Use YAML format for input data
    --idcf                                                        # Use Debian control file format for input data
    --irecutils                                                   # Use GNU Recutils format for input data
    --recutils-arrays                                             # Parse repeated keys in Recutils stanzas as arrays
    --inidx                                                       # Use NIDX format for input data
    --ixtab                                                       # Use XTAB format for input data
    --ipprint                                                     # Use PPRINT whitespace-aligned format for input
    --imd(--imarkdown)                                            # Use Markdown table format for input data
    --ibox                                                        # Use Unicode box-drawing table format for input
    --igen                                                        # Generate synthetic input stream instead of reading files
    --gen-field-name: string                                      # Field name for --igen synthetic records (default `i`)
    --gen-start: int                                              # Start integer for --igen (default 1)
    --gen-step: int                                               # Step increment for --igen (default 1)
    --gen-stop: int                                               # Stop integer for --igen (default 100)
    --csv(-c)                                                     # Use CSV format for both input and output
    --csvlite                                                     # Use CSV-lite format for both input and output
    --tsv(-t)                                                     # Use TSV format for both input and output
    --tsvlite                                                     # Use TSV-lite format for both input and output
    -T                                                            # Tab-separated input and output without header inference changes
    --asv(--asvlite)                                              # Use ASV format for both input and output
    --usv(--usvlite)                                              # Use USV format for both input and output
    --dkvp                                                        # Use DKVP format for both input and output
    --dkvpx                                                       # Use extended DKVPX format for both input and output
    --json(-j)                                                    # Use JSON format for both input and output
    --jsonl                                                       # Use JSON Lines format for both input and output
    --yaml                                                        # Use YAML format for both input and output
    --dcf                                                         # Use Debian control file format for both input and output
    --recutils                                                    # Use GNU Recutils format for both input and output
    --nidx                                                        # Use NIDX format for both input and output
    --xtab                                                        # Use XTAB format for both input and output
    --xvright                                                     # Right-justify values in XTAB format
    --pprint                                                      # Use PPRINT aligned table format for both input and output
    --md(--markdown)                                              # Use Markdown table format for both input and output
    --md-aligned(--markdown-aligned)                              # Use padded Markdown table format for input and output
    --box                                                         # Use Unicode box-drawing format for input and output
    --barred-input                                                # Parse bordered PPRINT tables on input
    --fixed: string                                               # Fixed-width column specification
    --fw: string                                                  # Shorthand for fixed-width multi-word column spec
    --fs: string@mlr-separators.value                             # Field separator for both input and output
    --ifs: string@mlr-separators.value                            # Input field separator
    --ifs-regex: string@$MLR_REGEX_SEPARATORS                     # Input field separator regular expression or alias
    --rs: string@mlr-separators.value                             # Record separator for both input and output
    --irs: string@mlr-separators.value                            # Input record separator
    --ps: string@mlr-separators.value                             # Key-value pair separator for both input and output
    --ips: string@mlr-separators.value                            # Input pair separator
    --ips-regex: string@$MLR_REGEX_SEPARATORS                     # Input pair separator regular expression or alias
    --repifs                                                      # Collapse repeated input field separators
    --implicit-csv-header(--headerless-csv-input --implicit-tsv-header)  # Synthesize 1,2,3,... field names for headerless CSV/TSV input
    --hi                                                          # Shorthand for --implicit-csv-header
    --no-implicit-csv-header(--no-implicit-tsv-header)            # Require explicit first-row header on CSV/TSV input
    -N                                                            # Headerless CSV/TSV on both input and output (--hi --ho)
    --allow-ragged-csv-input(--allow-ragged-tsv-input)            # Pad or extend CSV rows with fewer/more fields than header
    --ragged                                                      # Shorthand for --allow-ragged-csv-input
    --lazy-quotes                                                 # Accept bare/unquoted quotes inside CSV fields
    --csv-trim-leading-space                                      # Trim leading spaces after delimiters in CSV input
)

# Format-conversion keystroke-saver flags (`--c2j`, `--j2c`, `--c2p`, `--t2c`, ...)
type mlr-conversion-flags = (
    --c2b                    # Use CSV for input, PPRINT with `--barred` for output
    --c2d                    # Use CSV for input, DKVP for output
    --c2j                    # Use CSV for input, JSON for output
    --c2l                    # Use CSV for input, JSON Lines for output
    --c2m                    # Use CSV for input, markdown-tabular for output
    --c2n                    # Use CSV for input, NIDX for output
    --c2p                    # Use CSV for input, PPRINT for output
    --c2t                    # Use CSV for input, TSV for output
    --c2u                    # Use CSV for input, box-drawing-tabular for output
    --c2x                    # Use CSV for input, XTAB for output
    --c2y                    # Use CSV for input, YAML for output
    --d2b                    # Use DKVP for input, PPRINT with `--barred` for output
    --d2c                    # Use DKVP for input, CSV for output
    --d2j                    # Use DKVP for input, JSON for output
    --d2l                    # Use DKVP for input, JSON Lines for output
    --d2m                    # Use DKVP for input, markdown tabular for output
    --d2n                    # Use DKVP for input, NIDX for output
    --d2p                    # Use DKVP for input, PPRINT for output
    --d2t                    # Use DKVP for input, TSV for output
    --d2u                    # Use DKVP for input, box-drawing-tabular for output
    --d2x                    # Use DKVP for input, XTAB for output
    --d2y                    # Use DKVP for input, YAML for output
    --j2b                    # Use JSON for input, PPRINT with --barred for output
    --j2c                    # Use JSON for input, CSV for output
    --j2d                    # Use JSON for input, DKVP for output
    --j2l                    # Use JSON for input, JSONL for output
    --j2m                    # Use JSON for input, markdown-tabular for output
    --j2n                    # Use JSON for input, NIDX for output
    --j2p                    # Use JSON for input, PPRINT for output
    --j2t                    # Use JSON for input, TSV for output
    --j2u                    # Use JSON for input, box-drawing-tabular for output
    --j2x                    # Use JSON for input, XTAB for output
    --j2y                    # Use JSON for input, YAML for output
    --l2b                    # Use JSON Lines for input, PPRINT with --barred for output
    --l2c                    # Use JSON Lines for input, CSV for output
    --l2d                    # Use JSON Lines for input, DKVP for output
    --l2j                    # Use JSONL for input, JSON for output
    --l2m                    # Use JSON Lines for input, markdown-tabular for output
    --l2n                    # Use JSON Lines for input, NIDX for output
    --l2p                    # Use JSON Lines for input, PPRINT for output
    --l2t                    # Use JSON Lines for input, TSV for output
    --l2u                    # Use JSON Lines for input, box-drawing-tabular for output
    --l2x                    # Use JSON Lines for input, XTAB for output
    --l2y                    # Use JSON Lines for input, YAML for output
    --m2c                    # Use markdown-tabular for input, CSV for output
    --m2d                    # Use markdown-tabular for input, DKVP for output
    --m2j                    # Use markdown-tabular for input, JSON for output
    --m2l                    # Use markdown-tabular for input, JSON Lines for output
    --m2n                    # Use markdown-tabular for input, NIDX for output
    --m2p                    # Use markdown-tabular for input, PPRINT for output
    --m2t                    # Use markdown-tabular for input, TSV for output
    --m2u                    # Use markdown-tabular for input, box-drawing-tabular for output
    --m2x                    # Use markdown-tabular for input, XTAB for output
    --m2y                    # Use markdown-tabular for input, YAML for output
    --n2b                    # Use NIDX for input, PPRINT with `--barred` for output
    --n2c                    # Use NIDX for input, CSV for output
    --n2d                    # Use NIDX for input, DKVP for output
    --n2j                    # Use NIDX for input, JSON for output
    --n2l                    # Use NIDX for input, JSON Lines for output
    --n2m                    # Use NIDX for input, markdown tabular for output
    --n2p                    # Use NIDX for input, PPRINT for output
    --n2t                    # Use NIDX for input, TSV for output
    --n2u                    # Use NIDX for input, box-drawing-tabular for output
    --n2x                    # Use NIDX for input, XTAB for output
    --n2y                    # Use NIDX for input, YAML for output
    --p2c                    # Use PPRINT for input, CSV for output
    --p2d                    # Use PPRINT for input, DKVP for output
    --p2j                    # Use PPRINT for input, JSON for output
    --p2l                    # Use PPRINT for input, JSON Lines for output
    --p2m                    # Use PPRINT for input, markdown-tabular for output
    --p2n                    # Use PPRINT for input, NIDX for output
    --p2t                    # Use PPRINT for input, TSV for output
    --p2u                    # Use PPRINT for input, box-drawing-tabular for output
    --p2x                    # Use PPRINT for input, XTAB for output
    --p2y                    # Use PPRINT for input, YAML for output
    --t2b                    # Use TSV for input, PPRINT with `--barred` for output
    --t2c                    # Use TSV for input, CSV for output
    --t2d                    # Use TSV for input, DKVP for output
    --t2j                    # Use TSV for input, JSON for output
    --t2l                    # Use TSV for input, JSON Lines for output
    --t2m                    # Use TSV for input, markdown tabular for output
    --t2n                    # Use TSV for input, NIDX for output
    --t2p                    # Use TSV for input, PPRINT for output
    --t2u                    # Use TSV for input, box-drawing-tabular for output
    --t2x                    # Use TSV for input, XTAB for output
    --t2y                    # Use TSV for input, YAML for output
    --u2c                    # Use box-drawing-tabular for input, CSV for output
    --u2d                    # Use box-drawing-tabular for input, DKVP for output
    --u2j                    # Use box-drawing-tabular for input, JSON for output
    --u2l                    # Use box-drawing-tabular for input, JSON Lines for output
    --u2m                    # Use box-drawing-tabular for input, markdown-tabular for output
    --u2n                    # Use box-drawing-tabular for input, NIDX for output
    --u2p                    # Use box-drawing-tabular for input, PPRINT for output
    --u2t                    # Use box-drawing-tabular for input, TSV for output
    --u2x                    # Use box-drawing-tabular for input, XTAB for output
    --u2y                    # Use box-drawing-tabular for input, YAML for output
    --x2b                    # Use XTAB for input, PPRINT with `--barred` for output
    --x2c                    # Use XTAB for input, CSV for output
    --x2d                    # Use XTAB for input, DKVP for output
    --x2j                    # Use XTAB for input, JSON for output
    --x2l                    # Use XTAB for input, JSON Lines for output
    --x2m                    # Use XTAB for input, markdown-tabular for output
    --x2n                    # Use XTAB for input, NIDX for output
    --x2p                    # Use XTAB for input, PPRINT for output
    --x2t                    # Use XTAB for input, TSV for output
    --x2u                    # Use XTAB for input, box-drawing-tabular for output
    --x2y                    # Use XTAB for input, YAML for output
    --y2c                    # Use YAML for input, CSV for output
    --y2d                    # Use YAML for input, DKVP for output
    --y2j                    # Use YAML for input, JSON for output
    --y2l                    # Use YAML for input, JSON Lines for output
    --y2m                    # Use YAML for input, markdown-tabular for output
    --y2n                    # Use YAML for input, NIDX for output
    --y2p                    # Use YAML for input, PPRINT for output
    --y2t                    # Use YAML for input, TSV for output
    --y2u                    # Use YAML for input, box-drawing-tabular for output
    --y2x                    # Use YAML for input, XTAB for output
    --y2y                    # Use YAML for input and output
)

# Miller main CLI options (valid before the first verb)
type mlr-main-flags = (
    ...mlr-format-flags
    ...mlr-conversion-flags
    -I                                                            # Process input files in-place
    -n                                                            # Process no input records (run `begin`/`end` blocks only)
    --from*: path                                                 # Specify an input data file before the verb chain
    --mfrom*: ...path                                             # Specify multiple input data files up to `--` or next flag
    --files*: path                                                # Read list of input filenames from a manifest file
    -s*: path                                                     # Execute Miller CLI arguments from a script file
    --s-no-comment-strip*: path                                   # Read script file without stripping `#` comments
    --load*: path                                                 # Preload DSL script file or directory before verbs
    --mload*: ...path                                             # Preload multiple DSL script files before verbs
    --seed: int                                                   # Random number generator seed (`0x...` or decimal integer)
    --nr-progress-mod: int                                        # Print progress message to stderr every M records
    --tz: string                                                  # Default timezone name (e.g. `UTC`, `America/Los_Angeles`)
    --ofmt: string                                                # Printf-style floating-point output format (e.g. `%.4f`)
    --ofmte: int                                                  # Significant digits for scientific `%e` float output
    --ofmtf: int                                                  # Decimal places for fixed `%f` float output
    --ofmtg: int                                                  # Significant digits for general `%g` float output
    --flatsep(--jflatsep): string                                 # Nested key separator for JSON/CSV auto-flatten (default `.`)
    --no-auto-flatten                                             # Disable automatic flattening of nested records for flat outputs
    --no-auto-unflatten                                           # Disable automatic unflattening of dotted keys for JSON/YAML
    --no-auto-unsparsify                                          # Do not auto-unsparsify heterogeneous records for CSV output
    --prepipe: string                                             # External decompression command piped before reading each file
    --prepipex: string                                            # Raw external decompression command without `<` redirection
    --prepipe-gunzip                                              # Decompress input via external `gunzip`
    --prepipe-zcat                                                # Decompress input via external `zcat`
    --prepipe-zstdcat                                             # Decompress input via external `zstdcat`
    --prepipe-bz2                                                 # Decompress input via external `bunzip2`
    --gzin                                                        # Decompress gzip input natively in-process
    --zin                                                         # Decompress zlib input natively in-process
    --bz2in                                                       # Decompress bzip2 input natively in-process
    --zstdin                                                      # Decompress zstd input natively in-process
    --skip-comments                                               # Strip `#` comment lines from input data
    --skip-comments-with: string                                  # Strip comment lines starting with custom prefix
    --pass-comments                                               # Pass `#` comment lines directly to output
    --pass-comments-with: string                                  # Pass comment lines starting with custom prefix to output
    --always-color(-C)                                            # Force ANSI colorized output even when piped
    --no-color(-M)                                                # Disable ANSI colorized output
    --list-color-names                                            # List recognized color and style names
    --pass-terminal-escapes                                       # Pass raw ANSI escape sequences without escaping
    --key-color: string                                           # Color/style for record keys
    --value-color: string                                         # Color/style for record values
    --pass-color: string                                          # Color/style for passing regression test output
    --fail-color: string                                          # Color/style for failing regression test output
    --help-color: string                                          # Color/style for highlighted help headings
    --infer-none(-S)                                              # Treat all input field values as strings (no int/float inference)
    --infer-int-as-float(-A)                                      # Parse all numeric fields as floating-point numbers
    --infer-octal(-O)                                             # Treat leading-zero numbers as octal integers
    --no-dedupe-field-names                                       # Preserve duplicate keys instead of renaming `k_2`, `k_3`
    --records-per-batch: int                                      # Channel batch size for streaming pipeline (default 500)
    --hash-records                                                # Use hash-indexed record maps
    --no-hash-records                                             # Use linear-scan record maps
    --fflush                                                      # Flush output buffer after every single record
    --no-fflush                                                   # Use buffered output flushing even on a terminal
    --norc                                                        # Do not load `~/.mlrrc` or `./.mlrrc`
    --no-shell                                                    # Disable shell execution inside DSL and pipes
    -x                                                            # Exit non-zero if any record has a DSL runtime data error
    --time                                                        # Print elapsed wall-clock runtime to stderr at completion
    --cpuprofile: path                                            # Write Go pprof CPU profile to file
    --traceprofile                                                # Enable execution trace profiling
    --profile(-P): string                                         # Named execution profile
    --list-all-verbs(-l)                                          # List all Miller verb names vertically
    --list-verbs(-L)                                              # List all Miller verb names as a paragraph
    --help-all-verbs                                              # Print full usage documentation for every verb
    --help-all-functions(-F)                                      # Print documentation for every DSL built-in function
    --help-all-keywords(-K)                                       # Print documentation for every DSL keyword
    --version(-v)                                                 # Print Miller version and exit
    --bare-version                                                # Print bare version number without banner
    --help(-h)                                                    # Show Miller help overview
)

# Like awk, sed, cut, join, and sort for name-indexed data such as CSV, TSV, and tabular JSON
@example "Pretty-print a CSV file in a tabular format" "mlr --icsv --opprint cat <example_csv>"
@example "Sort alphabetically on a field" "mlr --icsv --opprint sort -f <field> <example_csv>"
@example "Sort in descending numerical order on a field" "mlr --icsv --opprint sort -nr <field> <example_csv>"
@example "Convert CSV to JSON, performing calculations, and display those calculations" "mlr --icsv --ojson put '$<new_field1> = $<old_field_a>/$<old_field_b>' <example_csv>"
@example "Filter lines of a compressed CSV file treating numbers as Strings" r#'mlr --prepipe 'gunzip' -c filter -S '$<field_name> =~ "<regex>"' <example_csv_gz>'#
export extern mlr [
    ...mlr-main-flags
]

# Interactive Miller online help and machine-readable capability catalog
export extern "mlr help" [
    --as-json                                                     # Emit structured JSON catalog instead of prose
    --index                                                       # Emit compact JSON capability index (with --as-json)
    --help(-h)                                                    # Show help usage
    topic?: string@$MLR_HELP_TOPICS                               # Help topic, category, or item kind
    item?: string                                                 # Specific verb, flag, function, or keyword name
]

# Search Miller verbs, functions, keywords, and flags by natural-language intent
export extern "mlr which" [
    --help(-h)                                                    # Show usage for mlr which
    query: string                                                 # Natural-language search query
]

# Generate shell tab-completion scripts
export extern "mlr completion" [
    --help(-h)                                                    # Show completion usage
    shell?: string@[bash zsh]                                     # Target shell
]

# Launch interactive Miller DSL read-eval-print loop
export extern "mlr repl" [
    ...mlr-main-flags
    --help(-h)                                                    # Show REPL usage
    ...files: path                                                # Optional data files to open in REPL
]

# Print Miller version
export extern "mlr version" []

# List Miller terminal subcommands
export extern "mlr terminal-list" []

# List Miller auxiliary byte/encoding utilities
export extern "mlr aux-list" []

# Hex-dump files or stdin
export extern "mlr hex" [
    -r                                                            # Raw hex dump without offsets or ASCII sidebar
    --help(-h)                                                    # Show usage
    ...files: path                                                # Files to hex-dump
]

# Convert hex dump back to raw bytes
export extern "mlr unhex" [
    --help(-h)                                                    # Show usage
    ...files: path                                                # Files to decode
]

# Echo input with visible colored CR/LF line-ending markers
export extern "mlr lecat" [
    --mono                                                        # Disable ANSI colors
    --help(-h)                                                    # Show usage
    ...files: path                                                # Files to inspect
]

# Convert line endings across CR, LF, and CRLF
export extern "mlr termcvt" [
    --cr2crlf                                                     # Convert CR to CRLF
    --lf2crlf                                                     # Convert LF to CRLF
    --crlf2cr                                                     # Convert CRLF to CR
    --crlf2lf                                                     # Convert CRLF to LF
    --cr2lf                                                       # Convert CR to LF
    --lf2cr                                                       # Convert LF to CR
    -I                                                            # Convert files in-place
    --help(-h)                                                    # Show usage
    ...files: path                                                # Files to convert
]

# Given fields with values of the form a,b,c,d,e,f emits a=b,c=d,e=f pairs
@options-first
export extern "mlr altkv" [
    --help(-h)                                             # Show usage for mlr altkv
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Replaces a numeric field with a number of asterisks, allowing for cheesy
@options-first
export extern "mlr bar" [
    -f: list<string@mlr-fields.name>                       # Field names to convert to bars
    --lo: float                                            # Lower-limit value for min-width bar: default '0.000000'
    --hi: float                                            # Upper-limit value for max-width bar: default '100.000000'
    -w: int                                                # Bar-field width: default '40'
    --auto                                                 # Automatically computes limits, ignoring --lo and --hi
    -c: string                                             # Fill character: default '*'
    -x: string                                             # Out-of-bounds character: default '#'
    -b: string                                             # Blank character: default '.'
    --help(-h)                                             # Show usage for mlr bar
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `bootstrap` record transformer
@options-first
export extern "mlr bootstrap" [
    -n: int                                                # Number of samples to output
    --help(-h)                                             # Show usage for mlr bootstrap
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `bootstrap-ci` record transformer
@options-first
export extern "mlr bootstrap-ci" [
    -a: string                                             # Names of statistics to bootstrap: one or more of the listed values, as in mlr stats1 -a
    -f: list<string@mlr-fields.name>                       # Value-field names on which to compute statistics
    -g: list<string@mlr-fields.name>                       # Optional group-by-field names
    -n: int                                                # Number of bootstrap resamples
    -c: float                                              # Confidence level, strictly between 0 and 1
    -i                                                     # Use interpolated percentiles, like R's type=7, for percentile statistics as well as for the confiden
    --help(-h)                                             # Show usage for mlr bootstrap-ci
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Uppercases strings in record keys and/or values
@options-first
export extern "mlr case" [
    -k                                                     # Case only keys, not keys and values
    -v                                                     # Case only values, not keys and values
    -f: list<string@mlr-fields.name>                       # Specify which field names to case (default: all)
    -u                                                     # Convert to uppercase
    -l                                                     # Convert to lowercase
    -s                                                     # Convert to sentence case (capitalize first letter)
    -t                                                     # Convert to title case (capitalize words)
    --help(-h)                                             # Show usage for mlr case
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Passes input records directly to output. Most useful for format conversion
@options-first
export extern "mlr cat" [
    -n                                                     # Prepend field "n" to each record with record-counter starting at 1
    -N: string                                             # Prepend field {name} to each record with record-counter starting at 1
    --start: int                                           # First record to number (default 1)
    --step: int                                            # Number every {n}th record from --start (default 1)
    -g: list<string@mlr-fields.name>                       # Optional group-by-field names for counters, e.g
    --filename                                             # Prepend current filename to each record
    --filenum                                              # Prepend current filenum (1-up) to each record
    --help(-h)                                             # Show usage for mlr cat
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Consumes records without printing any output,
@options-first
export extern "mlr check" [
    -n: int                                                # Maximum number of input parse errors to report before stopping
    --help(-h)                                             # Show usage for mlr check
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# For each record, for each field in the record, whitespace-cleans the keys and/or
@options-first
export extern "mlr clean-whitespace" [
    --keys-only(-k)                                        # Do not touch values
    --values-only(-v)                                      # Do not touch keys
    --help(-h)                                             # Show usage for mlr clean-whitespace
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `count` record transformer
@options-first
export extern "mlr count" [
    -g: list<string@mlr-fields.name>                       # Optional group-by-field names for counts, e.g
    -n                                                     # Show only the number of distinct values
    -o: string                                             # Field name for output-count
    --help(-h)                                             # Show usage for mlr count
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Prints number of records having distinct values for specified field names
@options-first
export extern "mlr count-distinct" [
    -f: list<string@mlr-fields.name>                       # Field names for distinct count (synonym for -g)
    -g: list<string@mlr-fields.name>                       # Field names for distinct count
    -x: list<string@mlr-fields.name>                       # Field names to exclude for distinct count; use each record's other fields instead
    -n                                                     # Show only the number of distinct values
    -o: string                                             # Field name for output count
    -u                                                     # Do unlashed counts for multiple field names
    --help(-h)                                             # Show usage for mlr count-distinct
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Ingests all records, then emits each record augmented by a count of
@options-first
export extern "mlr count-similar" [
    -g: list<string@mlr-fields.name>                       # Group-by-field names for counts, e.g
    -o: string                                             # Field name for output-counts
    --help(-h)                                             # Show usage for mlr count-similar
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Passes through input records with specified fields included/excluded
@options-first
export extern "mlr cut" [
    -f: list<string@mlr-fields.name>                       # Comma-separated field names to include or exclude, e.g
    -o                                                     # Retain fields in the order specified by -f rather than in input-record order
    --complement(-x)                                       # Exclude, rather than include, the field names specified by -f
    -r                                                     # Treat field names as regular expressions
    --help(-h)                                             # Show usage for mlr cut
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Passes through one of every n records, optionally by category
@options-first
export extern "mlr decimate" [
    -b                                                     # Decimate by printing first of every n
    -e                                                     # Decimate by printing last of every n (default)
    -g: list<string@mlr-fields.name>                       # Optional group-by-field names for decimate counts, e.g
    -n: int                                                # Decimation factor (default 10)
    --help(-h)                                             # Show usage for mlr decimate
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Shows a compact schema for the input data: field names, types, and value shape
@options-first
export extern "mlr describe" [
    --max-values(-n): int                                  # Option -n
    --help(-h)                                             # Show usage for mlr describe
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `fill-down` record transformer
@options-first
export extern "mlr fill-down" [
    --all                                                  # Operate on all fields in the input
    --only-if-absent(-a)                                   # If a given record has a missing value for a given field, fill that from the corresponding value from
    -f: list<string@mlr-fields.name>                       # Field names for fill-down
    --help(-h)                                             # Show usage for mlr fill-down
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Fills empty-string fields with specified fill-value
@options-first
export extern "mlr fill-empty" [
    -v: string                                             # Fill-value: defaults to "N/A"
    -S                                                     # Don't infer type -- so '-v 0' would fill string 0 not int 0
    --help(-h)                                             # Show usage for mlr fill-empty
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `filter` record transformer
@options-first
export extern "mlr filter" [
    -f*: path                                              # File containing a DSL expression (see examples below)
    -e*: string                                            # DSL expression to evaluate
    -s*: string                                            # Predefines out-of-stream variable @name to have the given value
    -x                                                     # Prints records for which {expression} evaluates to false, not true, i.e
    -q                                                     # Does not include the modified record in the output stream
    -S                                                     # No-op in Miller 6 and above, since type-inferencing is now done by the record-readers before filter/
    -F                                                     # No-op in Miller 6 and above, since type-inferencing is now done by the record-readers before filter/
    -w                                                     # Print warnings about things like uninitialized variables
    -W                                                     # Same as -w, but exit the process if there are any warnings
    -p                                                     # Prints the expression's AST (abstract syntax tree), which gives full transparency on the precedence 
    -d                                                     # Like -p but uses a parenthesized-expression format for the AST
    -D                                                     # Like -d but with output all on one line
    -E                                                     # Echo DSL expression before printing parse-tree
    -v                                                     # Same as -E -p
    -X                                                     # Exit after parsing but before stream-processing
    --explain                                              # Parse and type-check the DSL expression, report whether it is valid, and exit without reading the in
    --help(-h)                                             # Show usage for mlr filter
    expression?: string                                    # Miller DSL boolean filter expression
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `flatten` record transformer
@options-first
export extern "mlr flatten" [
    -f: list<string@mlr-fields.name>                       # Comma-separated list of field names to flatten (default all)
    -s: string                                             # Separator, defaulting to mlr --flatsep value
    --help(-h)                                             # Show usage for mlr flatten
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Applies format strings to all field values, depending on autodetected type
@options-first
export extern "mlr format-values" [
    -i: string                                             # Integer format string; defaults to "%d"
    -f: string                                             # Float format string; defaults to "%f"
    -s: string                                             # String format string; defaults to "%s"
    -n                                                     # Coerce field values autodetected as int to float, and then apply the float format
    --help(-h)                                             # Show usage for mlr format-values
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# For each record's value in specified fields, computes the ratio of that
@options-first
export extern "mlr fraction" [
    -f: list<string@mlr-fields.name>                       # Field name(s) for fraction calculation
    -g: list<string@mlr-fields.name>                       # Optional group-by-field name(s) for fraction counts
    -p                                                     # Produce percents [0..100], not fractions [0..1]
    -c                                                     # Produce cumulative distributions, i.e
    --help(-h)                                             # Show usage for mlr fraction
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# One of -n or -g is required
@options-first
export extern "mlr gap" [
    -g: list<string@mlr-fields.name>                       # Print a gap whenever values of these fields (e.g
    -n: int                                                # Print a gap every n records
    --help(-h)                                             # Show usage for mlr gap
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Passes through records which match the regular expression
@options-first
export extern "mlr grep" [
    -i                                                     # Use case-insensitive search
    -v                                                     # Invert: pass through records which do not match the regex
    -a                                                     # Only grep for values, not keys and values
    --help(-h)                                             # Show usage for mlr grep
    pattern: string                                        # Regular expression pattern to match across serialized records
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `group-by` record transformer
@options-first
export extern "mlr group-by" [
    --help(-h)                                             # Show usage for mlr group-by
    fields: list<string@mlr-fields.name>                   # Comma-separated field names to group records by
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `group-like` record transformer
@options-first
export extern "mlr group-like" [
    --help(-h)                                             # Show usage for mlr group-like
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Replaces old string with new string in specified field(s), with regex support
@options-first
export extern "mlr gsub" [
    -f: list<string@mlr-fields.name>                       # Field names to apply substitution to
    -r: string                                             # Regular expression for field names to apply substitution to
    -a                                                     # Apply substitution to all fields
    --help(-h)                                             # Show usage for mlr gsub
    old_text: string                                       # Regex pattern to replace globally within target field values
    new_text: string                                       # Replacement string
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Conditionally passes through records depending on each record's field names
@options-first
export extern "mlr having-fields" [
    --at-least: list<string@mlr-fields.name>               # Pass records that have at least these field names
    --which-are: list<string@mlr-fields.name>              # Pass records whose field names are exactly these
    --at-most: list<string@mlr-fields.name>                # Pass records that have at most these field names
    --all-matching: string                                 # Pass records where all field names match the regex
    --any-matching: string                                 # Pass records where any field name matches the regex
    --none-matching: string                                # Pass records where no field name matches the regex
    --help(-h)                                             # Show usage for mlr having-fields
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Passes through the first n records, optionally by category
@options-first
export extern "mlr head" [
    -g: list<string@mlr-fields.name>                       # Optional group-by-field names for head counts, e.g
    -n: int                                                # Head-count to print
    --help(-h)                                             # Show usage for mlr head
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Just a histogram. Input values < lo or > hi are not counted
@options-first
export extern "mlr histogram" [
    -f: list<string@mlr-fields.name>                       # Value-field names for histogram counts
    --lo: float                                            # Histogram low value
    --hi: float                                            # Histogram high value
    --nbins: int                                           # Number of histogram bins
    --auto                                                 # Automatically computes limits, ignoring --lo and --hi
    -o: string                                             # Prefix for output field name
    -s                                                     # Print a one-line Unicode sparkline per field instead of per-bin counts
    --help(-h)                                             # Show usage for mlr histogram
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Joins records from specified left file name with records from all file names
@options-first
export extern "mlr join" [
    ...mlr-format-flags
    -f: path                                               # Left file name for join
    -j: list<string@mlr-fields.name>                       # Comma-separated join-field names for output
    -l: list<string@mlr-join-left-fields.name>             # Comma-separated join-field names for left input file; defaults to -j values if omitted
    -r: list<string@mlr-fields.name>                       # Comma-separated join-field names for right input file(s); defaults to -j values if omitted
    --lk: list<string@mlr-join-left-fields.name>           # If supplied, this means keep only the specified field names from the left file
    --left-keep-field-names: list<string@mlr-join-left-fields.name> # If supplied, this means keep only the specified field names from the left file
    --lp: string                                           # Additional prefix for non-join output field names from the left file
    --rp: string                                           # Additional prefix for non-join output field names from the right file(s)
    --rp-list: list<string>                                # Prefixes for non-join fields by right input file, in command-line order
    --np                                                   # Do not emit paired records
    --ul                                                   # Emit unpaired records from the left file
    --ur                                                   # Emit unpaired records from the right file(s)
    --ignore-empty                                         # Treat records with empty-string values in any join-field as if that join-field were absent, on both 
    --sorted-input(-s)                                     # Require sorted input: records must be sorted lexically by their join-field names, else not all recor
    -u                                                     # Enable unsorted input
    --prepipe: string                                      # Shell command to prepipe the left-file input through
    --prepipex: string                                     # Shell command to prepipe the left-file input through (no shell quoting)
    --help(-h)                                             # Show usage for mlr join
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `json-parse` record transformer
@options-first
export extern "mlr json-parse" [
    -f: list<string@mlr-fields.name>                       # Comma-separated list of field names to json-parse (default all)
    -k                                                     # If supplied, then on parse fail for any cell, keep the (unparsable) input value for the cell
    --help(-h)                                             # Show usage for mlr json-parse
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `json-stringify` record transformer
@options-first
export extern "mlr json-stringify" [
    -f: list<string@mlr-fields.name>                       # Comma-separated list of field names to json-stringify (default all)
    --jvstack                                              # Produce multi-line JSON output
    --no-jvstack                                           # Produce single-line JSON output per record (default)
    --help(-h)                                             # Show usage for mlr json-stringify
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Given n comma-separated names, renames the first n fields of each record to
@options-first
export extern "mlr label" [
    --help(-h)                                             # Show usage for mlr label
    names: list<string>                                    # Comma-separated new field names to assign positionally
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Recursively converts record strings from Latin-1 to UTF-8
@options-first
export extern "mlr latin1-to-utf8" [
    --help(-h)                                             # Show usage for mlr latin1-to-utf8
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Shows the least frequently occurring distinct values for specified field names
@options-first
export extern "mlr least-frequent" [
    -f: list<string@mlr-fields.name>                       # One or more comma-separated field names to group by
    -n: int                                                # Maximum number of results to output
    -b                                                     # Suppress counts; show only field values
    -o: string                                             # Field name for output count
    --help(-h)                                             # Show usage for mlr least-frequent
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Computes univariate statistics for each input record, accumulated across
@options-first
export extern "mlr merge-fields" [
    -a: list<mlr-stats1-acc>                               # Names of accumulators: one or more of the accumulators listed below
    -f: list<string@mlr-fields.name>                       # Value-field names on which to compute statistics
    -r: list<string@mlr-fields.name>                       # Regular expressions for value-field names on which to compute statistics
    -c: list<string>                                       # Substrings for collapse mode: all fields which have the same names after removing substrings will be
    -i                                                     # Use interpolated percentiles, like R's type=7; default like type=1
    -o: string                                             # Output field basename for -f/-r
    -k                                                     # Keep the input fields which contributed to the output statistics; the default is to omit them
    -S                                                     # No-op flag for backward compatibility with Miller 5
    -F                                                     # No-op flag for backward compatibility with Miller 5
    --help(-h)                                             # Show usage for mlr merge-fields
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Shows the most frequently occurring distinct values for specified field names
@options-first
export extern "mlr most-frequent" [
    -f: list<string@mlr-fields.name>                       # One or more comma-separated field names to group by
    -n: int                                                # Maximum number of results to output
    -b                                                     # Suppress counts; show only field values
    -o: string                                             # Field name for output count
    --help(-h)                                             # Show usage for mlr most-frequent
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Explodes specified field values into separate fields/records, or reverses this
@options-first
export extern "mlr nest" [
    --explode                                              # Explode field values into separate fields/records
    --implode                                              # Reverse of --explode
    --values                                               # Operate on field values
    --pairs                                                # Operate on field key-value pairs
    --across-records                                       # Explode/implode across records
    --across-fields                                        # Explode/implode across fields
    -f: string@mlr-fields.name                             # Required field name to operate on
    -r: string                                             # Regular expression for field names
    -o: string                                             # Output field for --implode --values --across-fields -r
    --nested-fs: string                                    # Field separator for nested values
    --nested-ps: string                                    # Pair separator for nested key-value pairs
    --evar: string                                         # Shorthand for --explode --values --across-records --nested-fs {string}
    --ivar: string                                         # Shorthand for --implode --values --across-records --nested-fs {string}
    --help(-h)                                             # Show usage for mlr nest
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Drops all input records. Useful for testing, or after tee/print/etc. have
@options-first
export extern "mlr nothing" [
    --help(-h)                                             # Show usage for mlr nothing
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `put` record transformer
@options-first
export extern "mlr put" [
    -f*: path                                              # File containing a DSL expression (see examples below)
    -e*: string                                            # DSL expression to evaluate
    -s*: string                                            # Predefines out-of-stream variable @name to have the given value
    -x                                                     # Prints records for which {expression} evaluates to false, not true, i.e
    -q                                                     # Does not include the modified record in the output stream
    -S                                                     # No-op in Miller 6 and above, since type-inferencing is now done by the record-readers before filter/
    -F                                                     # No-op in Miller 6 and above, since type-inferencing is now done by the record-readers before filter/
    -w                                                     # Print warnings about things like uninitialized variables
    -W                                                     # Same as -w, but exit the process if there are any warnings
    -p                                                     # Prints the expression's AST (abstract syntax tree), which gives full transparency on the precedence 
    -d                                                     # Like -p but uses a parenthesized-expression format for the AST
    -D                                                     # Like -d but with output all on one line
    -E                                                     # Echo DSL expression before printing parse-tree
    -v                                                     # Same as -E -p
    -X                                                     # Exit after parsing but before stream-processing
    --explain                                              # Parse and type-check the DSL expression, report whether it is valid, and exit without reading the in
    --help(-h)                                             # Show usage for mlr put
    expression?: string                                    # Miller DSL expression to evaluate on each record
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# For each record's value in specified fields, computes the standard
@options-first
export extern "mlr rank" [
    -f: list<string@mlr-fields.name>                       # Field name(s) to rank
    -g: list<string@mlr-fields.name>                       # Optional group-by-field name(s)
    --sorted                                               # Promise that the input is already sorted by the field(s) being ranked (within each group, if -g is g
    --help(-h)                                             # Show usage for mlr rank
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Outputs records sorted lexically ascending by keys
@options-first
export extern "mlr regularize" [
    --help(-h)                                             # Show usage for mlr regularize
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Omits fields which are empty on every input row. Non-streaming
@options-first
export extern "mlr remove-empty-columns" [
    --help(-h)                                             # Show usage for mlr remove-empty-columns
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Renames specified fields
@options-first
export extern "mlr rename" [
    -r                                                     # Treat old field names as regular expressions
    -g                                                     # Do global replacement within each field name rather than first-match replacement
    --help(-h)                                             # Show usage for mlr rename
    pairs: list<string@mlr-fields.name>                    # Comma-separated `old1,new1,old2,new2,...` rename pairs
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `reorder` record transformer
@options-first
export extern "mlr reorder" [
    -e                                                     # Put specified field names at record end: default is to put them at record start
    -f: list<string@mlr-fields.name>                       # Field names to reorder
    -r: list<string@mlr-fields.name>                       # Treat field names as regular expressions
    -b: string                                             # Put field names specified with -f before field name specified by {x}, if any
    -a: string                                             # Put field names specified with -f after field name specified by {x}, if any
    --help(-h)                                             # Show usage for mlr reorder
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Copies input records to output records multiple times
@options-first
export extern "mlr repeat" [
    -n: int                                                # Repeat each input record this many times
    -f: string@mlr-fields.name                             # Same as -n, but take the repeat count from the specified field name of each input record
    --help(-h)                                             # Show usage for mlr repeat
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Wide-to-long options:
@options-first
export extern "mlr reshape" [
    -i: list<string@mlr-fields.name>                       # Input field names for wide-to-long reshape
    -r*: string                                            # Input field regex for wide-to-long reshape
    -o: list<string@mlr-fields.name>                       # Output key-field and value-field names for wide-to-long reshape
    -s: list<string@mlr-fields.name>                       # Key-field and value-field names for long-to-wide reshape
    -S                                                     # Sort the newly-created wide-field keys for long-to-wide reshape (-s)
    -n                                                     # With -S, sort the new wide-field keys naturally (e.g
    --help(-h)                                             # Show usage for mlr reshape
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `sample` record transformer
@options-first
export extern "mlr sample" [
    -g: list<string@mlr-fields.name>                       # Optional: group-by-field names for samples, e.g
    -k: int                                                # Required: number of records to output in total, or by group if using -g
    --help(-h)                                             # Show usage for mlr sample
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Replaces a numeric field representing seconds since the epoch with the
@options-first
export extern "mlr sec2gmt" [
    -1                                                     # Format seconds with 1 decimal place
    -2                                                     # Format seconds with 2 decimal places
    -3                                                     # Format seconds with 3 decimal places
    -4                                                     # Format seconds with 4 decimal places
    -5                                                     # Format seconds with 5 decimal places
    -6                                                     # Format seconds with 6 decimal places
    -7                                                     # Format seconds with 7 decimal places
    -8                                                     # Format seconds with 8 decimal places
    -9                                                     # Format seconds with 9 decimal places
    --millis                                               # Input numbers are treated as milliseconds since the epoch
    --micros                                               # Input numbers are treated as microseconds since the epoch
    --nanos                                                # Input numbers are treated as nanoseconds since the epoch
    --help(-h)                                             # Show usage for mlr sec2gmt
    fields: list<string@mlr-fields.name>                   # Comma-separated epoch-seconds field names to format as GMT
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Replaces a numeric field representing seconds since the epoch with the
@options-first
export extern "mlr sec2gmtdate" [
    --help(-h)                                             # Show usage for mlr sec2gmtdate
    fields: list<string@mlr-fields.name>                   # Comma-separated epoch-seconds field names to format as YYYY-MM-DD
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Produces a sequence of counters.  Discards the input record stream. Produces
@options-first
export extern "mlr seqgen" [
    -f: string                                             # Field name for counters
    --start: float                                         # Inclusive start value
    --step: float                                          # Step value
    --stop: float                                          # Inclusive stop value
    --help(-h)                                             # Show usage for mlr seqgen
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Outputs records randomly permuted. No output records are produced until
@options-first
export extern "mlr shuffle" [
    --help(-h)                                             # Show usage for mlr shuffle
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Passes through all records except those with zero fields,
@options-first
export extern "mlr skip-trivial-records" [
    --help(-h)                                             # Show usage for mlr skip-trivial-records
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Sorts records primarily by the first specified field, secondarily by the second
@options-first
export extern "mlr sort" [
    -f*: list<string@mlr-fields.name>                      # Lexical ascending sort on the specified field names
    -r*: list<string@mlr-fields.name>                      # Lexical descending sort on the specified field names
    -c*: list<string@mlr-fields.name>                      # Case-folded lexical ascending sort on the specified field names
    -cr*: list<string@mlr-fields.name>                     # Case-folded lexical descending sort on the specified field names
    -n*: list<string@mlr-fields.name>                      # Numerical ascending sort on the specified field names; nulls sort last
    -nf*: list<string@mlr-fields.name>                     # Same as -n
    -nr*: list<string@mlr-fields.name>                     # Numerical descending sort on the specified field names; nulls sort first
    -t*: list<string@mlr-fields.name>                      # Natural ascending sort on the specified field names
    -b                                                     # Move sort fields to start of record, as in reorder -b
    -tr*: list<string@mlr-fields.name>                     # Natural descending sort on the specified field names
    -rt*: list<string@mlr-fields.name>                     # Natural descending sort on the specified field names
    --help(-h)                                             # Show usage for mlr sort
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `sort-within-records` record transformer
@options-first
export extern "mlr sort-within-records" [
    -f: list<string@mlr-fields.name>                       # Sort only these keys; others preserve record order
    -r: string                                             # Sort only keys matching this regex; others preserve record order
    -n                                                     # Sort field names naturally (e.g
    --help(-h)                                             # Show usage for mlr sort-within-records
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Reduces numeric field(s), across all records in input order, to a compact
@options-first
export extern "mlr sparkline" [
    -f: list<string@mlr-fields.name>                       # Field names to sparkline
    --help(-h)                                             # Show usage for mlr sparkline
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `sparsify` record transformer
@options-first
export extern "mlr sparsify" [
    -s: string                                             # What values to remove
    -f: list<string@mlr-fields.name>                       # Specify field names to be operated on; any other fields won't be modified
    --help(-h)                                             # Show usage for mlr sparsify
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `split` record transformer
@options-first
export extern "mlr split" [
    ...mlr-output-format-flags
    -n: int                                                # Cap output file sizes at N records
    -m: int                                                # Produce M files, round-robining records among them
    -g: list<string@mlr-fields.name>                       # Write separate files with records having distinct values for the specified field names
    --prefix: string                                       # Output filename prefix
    --suffix: string                                       # Output filename suffix
    --folder: directory                                    # Output directory
    -a                                                     # Append to existing files rather than overwriting
    -v                                                     # Send records downstream as well as splitting to files
    -e                                                     # Do NOT URL-escape names of output files
    -j: string                                             # String used to join filename parts
    --help(-h)                                             # Show usage for mlr split
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Replaces old string with new string in specified field(s), without regex support for
@options-first
export extern "mlr ssub" [
    -f: list<string@mlr-fields.name>                       # Field names to apply substitution to
    -r: string                                             # Regular expression for field names to apply substitution to
    -a                                                     # Apply substitution to all fields
    --help(-h)                                             # Show usage for mlr ssub
    old_text: string                                       # Literal substring to match within target field values
    new_text: string                                       # Literal replacement string
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `stats1` record transformer
@options-first
export extern "mlr stats1" [
    -a*: list<mlr-stats1-acc>                              # Names of accumulators: one or more of the listed values
    -f*: list<string@mlr-fields.name>                      # Value-field names on which to compute statistics
    --fr*: string                                          # Regex for value-field names on which to compute statistics (compute statistics on values in all fiel
    --fx*: string                                          # Inverted regex for value-field names on which to compute statistics (compute statistics on values in
    -g*: list<string@mlr-fields.name>                      # Optional group-by-field names
    --gr*: string                                          # Regex for optional group-by-field names (group by values in field names matching the regex)
    --gx*: string                                          # Inverted regex for optional group-by-field names (group by values in field names not matching the re
    --grfx*: string                                        # Shorthand for --gr {regex} --fx {that same regex}
    -i                                                     # Use interpolated percentiles, like R's type=7; default like type=1
    -s                                                     # Print iterative stats
    -w*: int                                               # Sliding-window mode: compute statistics over a trailing window of up to n records (including the cur
    -S                                                     # No-op flag for backward compatibility with Miller 5
    -F                                                     # No-op flag for backward compatibility with Miller 5
    --help(-h)                                             # Show usage for mlr stats1
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Computes bivariate statistics for one or more given field-name pairs,
@options-first
export extern "mlr stats2" [
    -a*: list<string@$MLR_STATS2_ACCS>                     # Names of accumulators: one or more of the listed values
    -f*: list<string@mlr-fields.name>                      # Value-field name-pairs on which to compute statistics
    -g*: list<string@mlr-fields.name>                      # Optional group-by-field names
    -v                                                     # Print additional output for linreg-pca
    -s                                                     # Print iterative stats
    --fit                                                  # Rather than printing regression parameters, applies them to the input data to compute new fit fields
    -S                                                     # No-op flag for backward compatibility with Miller 5
    -F                                                     # No-op flag for backward compatibility with Miller 5
    --help(-h)                                             # Show usage for mlr stats2
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Computes values dependent on earlier/later records, optionally grouped by category
@options-first
export extern "mlr step" [
    -a: list<mlr-stepper>                                  # Names of steppers: comma-separated, one or more of the listed values
    -f: list<string@mlr-fields.name>                       # Value-field names on which to compute statistics
    -g: list<string@mlr-fields.name>                       # Optional group-by-field names
    -F                                                     # Computes integerable things (e.g
    -d: list<string>                                       # Weights for EWMA
    -o: list<string>                                       # Custom suffixes for EWMA output fields
    --help(-h)                                             # Show usage for mlr step
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Replaces old string with new string in specified field(s), with regex support
@options-first
export extern "mlr sub" [
    -f: list<string@mlr-fields.name>                       # Field names to apply substitution to
    -r: string                                             # Regular expression for field names to apply substitution to
    -a                                                     # Apply substitution to all fields
    --help(-h)                                             # Show usage for mlr sub
    old_text: string                                       # Regex pattern to match within target field values
    new_text: string                                       # Replacement string
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Show summary statistics about the input data
@options-first
export extern "mlr summary" [
    -a: list<string@$MLR_SUMMARY_ACCS>                     # Use only the specified summarizers
    -x: list<string@$MLR_SUMMARY_ACCS>                     # Use all summarizers except the specified ones
    --all                                                  # Use all available summarizers
    --transpose                                            # Show output with field names as column names
    --help(-h)                                             # Show usage for mlr summary
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `surv` record transformer
@options-first
export extern "mlr surv(survive)" [
    -d: string@mlr-fields.name                             # Name of duration field (time-to-event or censoring)
    -s: string@mlr-fields.name                             # Name of status field (0=censored, 1=event)
    --help(-h)                                             # Show usage for mlr surv
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Prints records in reverse order from the order in which they were encountered
@options-first
export extern "mlr tac" [
    --help(-h)                                             # Show usage for mlr tac
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `tail` record transformer
@options-first
export extern "mlr tail" [
    -g: list<string@mlr-fields.name>                       # Optional group-by-field names for tail counts, e.g
    -n: int                                                # Tail-count to print
    --help(-h)                                             # Show usage for mlr tail
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `tee` record transformer
@options-first
export extern "mlr tee" [
    ...mlr-output-format-flags
    -a                                                     # Append to existing file, if any, rather than overwriting
    -p                                                     # Treat filename as a pipe-to command
    --help(-h)                                             # Show usage for mlr tee
    target: path                                           # Output file path (or shell command when `-p` is given)
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Places input-record fields in the order specified by list of column names
@options-first
export extern "mlr template" [
    -f: list<string@mlr-fields.name>                       # Comma-separated field names for template, e.g
    -t: path                                               # CSV file whose header line will be used for template
    --fill-with: string                                    # What to fill absent fields with
    --help(-h)                                             # Show usage for mlr template
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Prints the n records with smallest/largest values at specified fields,
@options-first
export extern "mlr top" [
    -f: list<string@mlr-fields.name>                       # Value-field names for top counts
    -g: list<string@mlr-fields.name>                       # Optional group-by-field names for top counts
    -n: int                                                # How many records to print per category; default 1
    -a                                                     # Print all fields for top-value records; default is to print only value and group-by fields
    --max                                                  # Print top largest values
    --min                                                  # Print top smallest values; default is top largest values
    -F                                                     # Keep top values as floats even if they look like integers (ignored in Miller 6, kept for backward co
    -o: string                                             # Field name for output indices
    --help(-h)                                             # Show usage for mlr top
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `unflatten` record transformer
@options-first
export extern "mlr unflatten" [
    -f: list<string@mlr-fields.name>                       # Comma-separated list of field names to unflatten (default all)
    -s: string                                             # Separator, defaulting to mlr --flatsep value
    --help(-h)                                             # Show usage for mlr unflatten
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Prints distinct values for specified field names. With -c, same as
@options-first
export extern "mlr uniq" [
    -g: list<string@mlr-fields.name>                       # Group-by field names for uniq counts
    -f: list<string@mlr-fields.name>                       # Synonym for -g
    -x: list<string@mlr-fields.name>                       # Field names to exclude for uniq; use each record's other fields instead
    -c                                                     # Show repeat counts in addition to unique values
    -n                                                     # Show only the number of distinct values
    -o: string                                             # Field name for output count
    -a                                                     # Output each unique record only once
    --help(-h)                                             # Show usage for mlr uniq
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Replaces spaces in record keys and/or values with _. This is helpful for PPRINT output
@options-first
export extern "mlr unspace" [
    -f: string                                             # Replace spaces with specified filler character
    -k                                                     # Unspace only keys, not keys and values
    -v                                                     # Unspace only values, not keys and values
    --help(-h)                                             # Show usage for mlr unspace
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Run Miller `unsparsify` record transformer
@options-first
export extern "mlr unsparsify" [
    --fill-with: string                                    # What to fill absent fields with
    -f: list<string@mlr-fields.name>                       # Specify field names to be operated on; others are not modified and operation is streaming
    --from-header                                          # Operate on the field names from the header line of the current input file; others are not modified a
    --only-header                                          # Stream records with exactly the fields in each input header, in header order
    --help(-h)                                             # Show usage for mlr unsparsify
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Recursively converts record strings from UTF-8 to Latin-1
@options-first
export extern "mlr utf8-to-latin1" [
    --help(-h)                                             # Show usage for mlr utf8-to-latin1
    (("then" ...chain: string@(argv-of mlr)) | ("+" ...plus_chain: string@(argv-of mlr)) | ...files: path)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
