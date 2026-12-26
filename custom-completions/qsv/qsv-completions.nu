# Completions for qsv (https://github.com/dathere/qsv).

const QSV_APPLY_OPS = {
    censor: "Profanity filter replacing matches"
    censor_check: "Boolean check whether profanity is detected"
    censor_count: "Count of profanities detected"
    copy: "Copy column before transforming"
    crc32: "CRC32 checksum"
    currencytonum: "Parse currency strings into numeric values"
    decode62: "Base62 decode"
    decode64: "Base64 decode"
    encode62: "Base62 encode"
    encode64: "Base64 encode"
    escape: "Escape special characters (Rust escape_default)"
    eudex: "Multilingual phonetic sounds-like check against --comparand"
    gender_guess: "Guess gender from given name"
    len: "Character/byte string length"
    lower: "Transform text to lowercase"
    ltrim: "Trim leading whitespace"
    mltrim: "Trim leading characters matching --comparand"
    mrtrim: "Trim trailing characters matching --comparand"
    mtrim: "Trim leading and trailing characters matching --comparand"
    numtocurrency: "Format numeric values as currency"
    regex_replace: "Replace regex --comparand matches with --replacement"
    replace: "Replace literal --comparand matches with --replacement"
    round: "Round numeric values to decimal places in --formatstr"
    rtrim: "Trim trailing whitespace"
    sentiment: "Normalized VADER English sentiment score (-1.0 to 1.0)"
    simdl: "Damerau-Levenshtein edit distance to --comparand"
    simdln: "Normalized Damerau-Levenshtein similarity (0.0 to 1.0)"
    simhm: "Hamming distance to --comparand"
    simjw: "Jaro-Winkler similarity to --comparand (0.0 to 1.0)"
    simod: "Optimal String Alignment distance to --comparand"
    simsd: "Sorensen-Dice similarity to --comparand (0.0 to 1.0)"
    squeeze: "Collapse consecutive whitespace characters into one"
    squeeze0: "Remove all whitespace characters"
    strip_prefix: "Strip literal prefix specified in --comparand"
    strip_suffix: "Strip literal suffix specified in --comparand"
    thousands: "Format numbers with thousands separators"
    titlecase: "Daring Fireball English titlecase"
    trim: "Trim leading and trailing whitespace"
    upper: "Transform text to uppercase"
    whatlang: "Detect language across 87 languages"
}

const QSV_SQLP_FORMATS = {
    arrow: "Apache Arrow IPC file"
    avro: "Apache Avro file"
    csv: "Comma-separated values (default)"
    json: "JSON array"
    jsonl: "JSON Lines (NDJSON)"
    parquet: "Apache Parquet columnar file"
}

const QSV_PARQUET_COMPRESSIONS = {
    gzip: "Gzip deflate compression"
    lz4raw: "Fast LZ4 raw block compression"
    snappy: "Google Snappy fast compression"
    uncompressed: "No compression"
    zstd: "Zstandard compression (default)"
}

const QSV_GEOCONVERT_IN = {
    csv: "CSV with WKT geometry or latitude/longitude columns"
    geojson: "GeoJSON FeatureCollection or geometry"
    shp: "ESRI Shapefile (.shp)"
}

const QSV_GEOCONVERT_OUT = {
    csv: "CSV with WKT geometry column"
    geojson: "GeoJSON FeatureCollection"
    geojsonl: "GeoJSON Text Sequences (newline-delimited)"
    svg: "Scalable Vector Graphics vector map"
}

const QSV_WRITESTAT_FORMATS = {
    dta: "Stata .dta dataset"
    por: "SPSS portable ASCII .por file"
    sav: "SPSS binary .sav dataset"
    xpt: "SAS XPORT transport file (v8)"
    xpt5: "SAS XPORT transport file (v5)"
    xpt8: "SAS XPORT transport file (v8 explicit)"
}

const QSV_READSTAT_METADATA = {
    csv: "Variable metadata table as CSV"
    json: "Compact JSON metadata"
    none: "Emit dataset rows rather than metadata (default)"
    "pretty-json": "Indented JSON metadata"
}

const QSV_JOINP_VALIDATE = {
    "1:1": "One-to-one unique key relationship"
    "1:m": "One-to-many from left to right"
    "m:1": "Many-to-one from left to right"
    "m:m": "Many-to-many (no uniqueness constraint)"
    none: "Skip join key cardinality validation"
}

const QSV_JOINP_ORDER = {
    left: "Preserve left table row order"
    left_right: "Preserve left then right row order"
    none: "Do not constrain output row order (fastest)"
    right: "Preserve right table row order"
    right_left: "Preserve right then left row order"
}

const QSV_ASOF_STRATEGY = {
    backward: "Match most recent key <= left key (default)"
    forward: "Match earliest key >= left key"
    nearest: "Match closest key in either direction"
}

@refresh once
def qsv-delimiters []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ["," "Comma (default)"]
        ["\t" "Tab"]
        [";" "Semicolon"]
        ["|" "Pipe"]
        [":" "Colon"]
        [" " "Space"]
    ]
}

def qsv-read-headers [raw_path: any, delimiter?: string, no_headers: bool = false]: nothing -> table<name: string, description: string> {
    if $no_headers or ($raw_path == null) { return [] }
    let target = (
        if (($raw_path | describe) =~ '^list') {
            if ($raw_path | is-empty) { "" } else { $raw_path | first | into string }
        } else {
            $raw_path | into string
        }
    )
    if ($target == "-") or ($target | is-empty) { return [] }
    let p = ($target | path expand)
    if not ($p | path exists) or (($p | path type) != "file") { return [] }
    let hdr = (try { open --raw $p | lines | first } catch { return [] })
    if ($hdr | is-empty) { return [] }

    let sep = if ($delimiter != null) {
        $delimiter | str replace -a '\t' "\t"
    } else if ($target | str ends-with ".tsv") or ($target | str ends-with ".tab") or (($hdr | str contains "\t") and not ($hdr | str contains ",")) {
        "\t"
    } else if ($target | str ends-with ".ssv") or (($hdr | str contains ";") and not ($hdr | str contains ",")) {
        ";"
    } else {
        ","
    }

    $hdr | split row $sep | enumerate | each {|it|
        let clean = ($it.item | str trim | str trim -c '"')
        {name: $clean, description: $"Column (($it.index + 1))"}
    } | where ($it.name | is-not-empty)
}

def qsv-headers [
    input?: any
    inputs?: any
    --delimiter(-d): string
    --no-headers(-n)
]: nothing -> table<name: string, description: string> {
    let src = if ($input != null) { $input } else { $inputs }
    qsv-read-headers $src $delimiter $no_headers
}

def qsv-headers-left [
    input1?: path
    input_left?: path
    --delimiter(-d): string
    --no-headers(-n)
]: nothing -> table<name: string, description: string> {
    let src = if ($input1 != null) { $input1 } else { $input_left }
    qsv-read-headers $src $delimiter $no_headers
}

def qsv-headers-right [
    input2?: path
    input_right?: path
    --delimiter(-d): string
    --no-headers(-n)
]: nothing -> table<name: string, description: string> {
    let src = if ($input2 != null) { $input2 } else { $input_right }
    qsv-read-headers $src $delimiter $no_headers
}

# Single qsv column selector, range, duplicate index, or `/regex/` selector
type qsv-col-item = [
    col: string@qsv-headers.name ("[" dup: int "]")? ("-" (end: string@qsv-headers.name ("[" end_dup: int "]")?)?)?
] | [
    "-" end: string@qsv-headers.name ("[" end_dup: int "]")?
]

# qsv column selection (`col1,col2`, `!1-3`, `a-d`, `/^regex/`)
type qsv-selection = [
    ("!")? first: qsv-col-item ("," rest: qsv-col-item)*
]

# Left-table column selector for `qsv join`, `qsv joinp`, and `qsv exclude`
type qsv-join-item-left = [
    col: string@qsv-headers-left.name ("[" dup: int "]")? ("-" (end: string@qsv-headers-left.name ("[" end_dup: int "]")?)?)?
] | [
    "-" end: string@qsv-headers-left.name ("[" end_dup: int "]")?
]

# Left-table join key selection
type qsv-join-left = [
    ("!")? first: qsv-join-item-left ("," rest: qsv-join-item-left)*
]

# Right-table column selector for `qsv join`, `qsv joinp`, and `qsv exclude`
type qsv-join-item-right = [
    col: string@qsv-headers-right.name ("[" dup: int "]")? ("-" (end: string@qsv-headers-right.name ("[" end_dup: int "]")?)?)?
] | [
    "-" end: string@qsv-headers-right.name ("[" end_dup: int "]")?
]

# Right-table join key selection
type qsv-join-right = [
    ("!")? first: qsv-join-item-right ("," rest: qsv-join-item-right)*
]

# Shared delimiter and help flags
type qsv-delim-flags = (
    --delimiter(-d): string@qsv-delimiters.value                  # Field delimiter for reading CSV data (default `,`)
    --help(-h)                                                    # Display command help message
)

# Shared output, delimiter, and help flags
type qsv-output-flags = (
    ...qsv-delim-flags
    --output(-o): path                                            # Write output to file instead of stdout
)

# Common qsv options (`-d`, `-n`, `-o`, `-h`)
type qsv-common-flags = (
    ...qsv-output-flags
    --no-headers(-n)                                              # Do not interpret first row as column headers
)

# Ultra-fast CSV data-wrangling toolkit
@example "Display help" "qsv --help"
@example "Display version" "qsv --version"
export extern qsv [
    --list                                                        # List all installed qsv commands
    --envlist                                                     # List all qsv-relevant environment variables
    --capabilities                                                # Print version, enabled features, and commands as JSON
    --update(-u)                                                  # Update qsv to the latest GitHub release
    --updatenow(-U)                                               # Update qsv without interactive confirmation
    --generate-help-md                                            # Generate Markdown help files under docs/help/
    --export-tool-definitions: directory                          # Export JSON tool definitions and Markdown docs to directory
    --update-mcp-skills                                           # Regenerate MCP skills JSON files
    --help(-h)                                                    # Display qsv help message
    --version(-v)                                                 # Print detailed qsv version and build metadata
]

# Display qsv usage help
export extern "qsv help" [
    --help(-h)                                                    # Display help message
]

# Run qsv behead
export extern "qsv behead" [
    --help(-h)                                             # Display help for qsv behead
    --flexible(-f)                                         # Do not validate if the CSV has different number of fields per record, increasing performance
    --output(-o): path                                     # Write output to <file> instead of stdout
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv blake3
export extern "qsv blake3" [
    --help(-h)                                             # Display help for qsv blake3
    --keyed                                                # Use the keyed mode, reading the 32-byte key from stdin
    --derive-key: string                                   # Use the key derivation mode, with the given context string
    --length(-l): int                                      # The number of output bytes, before hex encoding
    --no-mmap                                              # Disable memory mapping
    --no-names                                             # Omit filenames in the output
    --raw                                                  # Write raw output bytes to stdout, rather than hex
    --tag                                                  # Output checksums in tagged format
    --check(-c)                                            # Read blake3 sums from the input files and check them
    --jobs(-j): int                                        # The number of jobs to run in parallel for hashing
    --output(-o): path                                     # Write output to <file> instead of stdout
    --quiet(-q)                                            # Skip printing OK for each checked file
    ...inputs: path                                        # Files to hash with BLAKE3
]

# Run qsv clean
export extern "qsv clean" [
    --help(-h)                                             # Display help for qsv clean
    --stale                                                # Only remove STALE or ORPHANED caches: a cache whose source file is newer than the cache, or whos
    --recursive(-r)                                        # Recurse into subdirectories when <input> is a directory
    --dry-run(-n)                                          # Preview only; never delete
    --force(-f)                                            # Actually delete the files
    --index                                                # Index (.idx) caches
    --stats                                                # Stats caches
    --frequency                                            # Frequency caches
    --schema                                               # schema .schema.json / .pschema.json outputs
    --validate                                             # validate .valid / .invalid / .validation-errors.tsv outputs
    --moarstats                                            # moarstats .stats.bivariate[.joined].csv outputs
    --all                                                  # Select every category above
    --quiet(-q)                                            # Do not print the per-file / summary report
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv clipboard
export extern "qsv clipboard" [
    --help(-h)                                             # Display help for qsv clipboard
    --save(-s)                                             # Save output to clipboard
]

# Run qsv color
export extern "qsv color" [
    ...qsv-output-flags
    --color(-C)                                            # Force color on, even in situations where colors would normally be disabled
    --row-numbers(-n)                                      # Show row numbers
    --title(-t): string                                    # Add a title row above the headers
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv count
@example "Count the rows in a CSV file" "qsv count <path_to_file_csv>"
export extern "qsv count" [
    ...qsv-delim-flags
    --human-readable(-H)                                   # Comma separate counts
    --width                                                # Also return the estimated widths of each record
    --width-no-delims                                      # Same as --width but does not count the delimiters in the width
    --json                                                 # Output the width stats in JSON format
    --no-polars                                            # Use the "regular", single-threaded, streaming CSV reader instead of the much faster multithreade
    --flexible(-f)                                         # Do not validate if the CSV has different number of fields per record, increasing performance whe
    --no-headers(-n)                                       # When set, the first row will be included in the count
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Format date/datetime strings
export extern "qsv datefmt" [
    ...qsv-common-flags
    --formatstr: string                                    # The date format to use for the datefmt operation
    --new-column(-c): string                               # Put the transformed values in new column(s) instead of replacing the source column(s)
    --rename(-r): string                                   # New name for the transformed column
    --prefer-dmy                                           # Prefer to parse dates in dmy format
    --keep-zero-time                                       # If a formatted date ends with "T00:00:00+00:00", keep the time instead of removing it
    --input-tz: string                                     # The timezone to use for the input date if the date does not have timezone specified
    --output-tz: string                                    # The timezone to use for the output date
    --default-tz: string                                   # Fallback timezone consulted only when --input-tz or --output-tz is set to "local" but local-time
    --utc                                                  # Shortcut for --input-tz and --output-tz set to UTC
    --zulu                                                 # Shortcut for --output-tz set to UTC and --formatstr set to "%Y-%m-%dT%H:%M:%SZ"
    --ts-resolution(-R): string                            # The resolution to use when parsing Unix timestamps
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --batch(-b): int                                       # The number of rows per batch to load into memory, before running in parallel
    --progressbar(-p)                                      # Show progress bars
    column: qsv-selection                                  # Date/datetime column(s) to reformat
    input?: path                                           # Input CSV file
]

# Remove redundant rows
export extern "qsv dedup" [
    ...qsv-common-flags
    --select(-s): qsv-selection                            # Select a subset of columns to dedup
    --numeric(-N)                                          # Compare according to string numerical value
    --ignore-case(-i)                                      # Compare strings disregarding case
    --sorted                                               # The input is already sorted
    --dupes-output(-D): path                               # Write duplicates to <file>
    --human-readable(-H)                                   # Comma separate duplicate count
    --jobs(-j): int                                        # The number of jobs to run in parallel when sorting an unsorted CSV, before deduping
    --quiet(-q)                                            # Do not print duplicate count to stderr
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv denull
export extern "qsv denull" [
    ...qsv-common-flags
    --select(-s): qsv-selection                            # Select the columns to scan
    --vocab: string                                        # Comma-separated null sentinel vocabulary, REPLACING the built-in list
    --add-vocab: string                                    # Comma-separated tokens to ADD to the built-in list
    --max-distinct: int                                    # Abandon a column once it holds this many distinct non-numeric values
    --all-columns                                          # Also report columns with nothing to flag
    --apply                                                # Rewrite the data instead of only reporting it
    --json                                                 # Emit the report as a JSON array instead of CSV
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv describegpt
export extern "qsv describegpt" [
    --help(-h)                                             # Display help for qsv describegpt
    --dictionary                                           # Create a Data Dictionary using a hybrid "neuro-symbolic" pipeline - i.e
    --description                                          # Infer a general Description of the dataset based on detailed statistical context
    --tags                                                 # Infer Tags that categorize the dataset based on detailed statistical context
    --all(-A)                                              # Shortcut for --dictionary --description --tags
    --num-examples: int                                    # The number of Example values to include in the dictionary
    --truncate-str: int                                    # The maximum length of an Example value in the dictionary
    --infer-content-type                                   # Also have the LLM classify each field's semantic "Content Type", mapped to a curated, documented
    --infer-null-values                                    # Also have the LLM propose each field's null sentinels - literal values that stand in for "missin
    --two-pass                                             # Run a second LLM call that takes the full first-pass Data Dictionary as JSON context and refines
    --addl-cols                                            # Add additional columns to the dictionary from the Summary Statistics
    --addl-cols-list: string                               # A comma-separated list of additional stats columns to add to the dictionary
    --num-tags: int                                        # The maximum number of tags to infer when the --tags option is used
    --tag-vocab: path                                      # The CSV file containing the tag vocabulary to use for inferring tags
    --cache-dir: directory                                 # The directory to use for caching downloaded tag vocabulary resources
    --ckan-api: string                                     # The URL of the CKAN API to use for downloading tag vocabulary resources with the "ckan://" schem
    --ckan-token: path                                     # The CKAN API token to use
    --stats-options: string                                # Options for the stats command used to generate summary statistics
    --freq-options: string                                 # Options for the frequency command used to generate frequency distributions
    --enum-threshold: int                                  # The threshold for compiling Enumerations with the frequency command before bucketing other uniqu
    --prompt(-p): string                                   # Custom prompt to answer questions about the dataset
    --sql-results: path                                    # The file to save the SQL query results to
    --prompt-file: path                                    # The configurable TOML file containing prompts to use for inferencing
    --context-file: path                                   # Path to a file with additional context about the dataset - e.g
    --markdown-template: path                              # TOML file with MiniJinja templates for Markdown output
    --sample-size: int                                     # The number of rows to randomly sample from the input file for the sample data
    --fewshot-examples                                     # By default, few-shot examples are NOT included in the LLM prompt when generating SQL queries
    --session: string                                      # Enable stateful session mode for iterative SQL RAG refinement
    --session-len: int                                     # Maximum number of recent messages to keep in session context before summarizing older messages
    --no-score-sql                                         # Disable scoresql validation of generated SQL queries before execution
    --score-threshold: int                                 # Minimum scoresql score for a SQL query to be accepted
    --score-max-retries: int                               # Max LLM re-prompts to improve a low-scoring SQL query
    --base-url(-u): string                                 # The LLM API URL
    --model(-m): string                                    # The model to use for inferencing
    --language: string                                     # The output language/dialect/tone to use for the response
    --tour-audience: string                                # Also write an "x-qsv.tour" guided-tour narration for the qsv viz smart Data Schematic into the g
    --addl-props: string                                   # Additional model properties to pass to the LLM chat/completion API
    --api-key(-k): string                                  # The API key to use
    --max-tokens(-t): int                                  # Limits the number of generated tokens in the output
    --timeout: int                                         # Timeout for completions in seconds
    --user-agent: string                                   # Specify custom user agent
    --export-prompt: path                                  # Export the default prompts to the specified file that can be used with the --prompt-file option
    --no-cache                                             # Disable default disk cache
    --disk-cache-dir: directory                            # The directory to store the disk cache
    --redis-cache                                          # Use Redis instead of the default disk cache to cache LLM completions
    --fresh                                                # Send a fresh request to the LLM API, refreshing a cached response if it exists
    --forget                                               # Remove the cached LLM answers of the selected phases (all phases when none is selected) and then
    --flush-cache                                          # Flush the current cache entries on startup
    --prepare-context                                      # Output the prompt context as JSON to stdout without calling the LLM
    --process-response                                     # Process LLM responses provided as JSON via stdin
    --format: string                                       # Output format: Markdown, TSV, JSON, TOON, JSONSchema, SemanticMd, or OKF
    --allow-extra-cols                                     # When the format is JSONSchema, emit additionalProperties as true at the schema root (default is 
    --strict-dates                                         # When the format is JSONSchema, emit format date or date-time for columns that stats infers as Da
    --ds-source: string                                    # For the SemanticMd & OKF formats only: the dataset source/provenance recorded in the document fr
    --ds-updated: string                                   # For the SemanticMd & OKF formats only: the dataset's last-updated date recorded in the document 
    --ds-license: string                                   # For the SemanticMd format only: the dataset license recorded in the document frontmatter
    --okf-type: string                                     # For the OKF format only: the value of the required `type` frontmatter key (e.g
    --output(-o): path                                     # Write output to <file> instead of stdout
    --quiet(-q)                                            # Do not print status messages to stderr
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Find the difference between two CSVs
export extern "qsv diff" [
    ...qsv-output-flags
    --no-headers-left                                      # When set, the first row will be considered as part of the left CSV to diff
    --no-headers-right                                     # When set, the first row will be considered as part of the right CSV to diff
    --no-headers-output                                    # When set, the diff result won't have a header row in its output
    --delimiter-left: string                               # The field delimiter for reading CSV data on the left
    --delimiter-right: string                              # The field delimiter for reading CSV data on the right
    --delimiter-output: string                             # The field delimiter for writing the CSV diff result
    --key(-k)*: string                                     # The column indices that uniquely identify a record as a comma separated list of 0-based indices,
    --sort-columns*: string                                # The column indices by which the diff result should be sorted as a comma separated list of indice
    --drop-equal-fields                                    # Drop values of equal fields in modified rows of the CSV diff result (and replace them with the e
    --drop-equal-columns                                   # Drop entire columns from the diff result that have no differences anywhere
    --jobs(-j): int                                        # The number of jobs to run in parallel
    input_left?: path                                      # Left CSV file to compare
    input_right?: path                                     # Right CSV file to compare
]

# Replace a cell's value specified by row and column
export extern "qsv edit" [
    --help(-h)                                             # Display help for qsv edit
    --in-place(-i)                                         # Overwrite the input file data with the output
    --output(-o): path                                     # Write output to <file> instead of stdout
    --no-headers(-n)                                       # Start row indices from the header row as 0 (allows editing the header row)
    input: path                                            # CSV file to edit
    column: string@qsv-headers.name                        # Target column name or 0-based index
    row: int                                               # 0-based row index to modify
    value: string                                          # Replacement cell value
]

# Add a new column enumerating CSV lines
export extern "qsv enum" [
    ...qsv-common-flags
    --new-column(-c): string                               # Name of the column to create
    --start: int                                           # The value to start the enumeration from
    --increment: int                                       # The value to increment the enumeration by
    --constant: string                                     # Fill a new column with the given value
    --copy: qsv-selection                                  # Name of a column to copy
    --uuid4                                                # When set, the column will be populated with uuids (v4) instead of the incremental identifier
    --uuid7                                                # When set, the column will be populated with uuids (v7) instead of the incremental identifier
    --hash: qsv-selection                                  # Create a new column filled with the hash of the given column/s
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Exports an Excel sheet to a CSV
export extern "qsv excel" [
    ...qsv-output-flags
    --sheet(-s): string                                    # Name (case-insensitive) or zero-based index of sheet to export
    --header-row: int                                      # The header row
    --metadata: string                                     # Outputs workbook metadata in CSV or JSON format: index, sheet_name, type, visible, headers, colu
    --table: string                                        # An Excel table (case-insensitive) to extract to a CSV
    --range: string                                        # An Excel format range - like RangeName, C:T, C3:T25 or 'Sheet1!C3:T25' to extract to the CSV
    --cell: string                                         # A single cell reference - like C3 or 'Sheet1!C3' to extract
    --error-format: string                                 # The format to use when formatting error cells
    --flexible                                             # Continue even if the number of columns is different from row to row
    --trim                                                 # Trim all fields so that leading & trailing whitespaces are removed
    --fill-merged                                          # Copy the value of each merged region's top-left cell into the region's other cells, which are ot
    --date-format: string                                  # Optional date format to use when formatting dates
    --keep-zero-time                                       # Keep the time part of a date-time field if it is 00:00:00
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --quiet(-q)                                            # Do not display export summary message
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Excludes the records in one CSV from another
export extern "qsv exclude" [
    ...qsv-common-flags
    --ignore-case(-i)                                      # When set, matching is done case insensitively
    --invert(-v)                                           # When set, matching rows will be the only ones included, forming set intersection, instead of the
    --memcheck                                             # Check if there is enough memory to load <input2> into memory using CONSERVATIVE heuristics
    columns1: qsv-join-left                                # Key column(s) in primary CSV input
    input1: path                                           # Primary CSV input file
    columns2: qsv-join-right                               # Key column(s) in exclusion CSV input
    input2: path                                           # Exclusion CSV input file
]

# Explode rows based on some column separator
export extern "qsv explode" [
    ...qsv-common-flags
    --rename(-r): string                                   # New name for the exploded column
    column: qsv-selection                                  # Column to split into multiple rows
    separator: string                                      # Delimiter string within the exploded column
    input?: path                                           # Input CSV file
]

# Remove duplicates rows from an arbitrarily large text file
export extern "qsv extdedup" [
    ...qsv-delim-flags
    --select(-s): qsv-selection                            # Select a subset of columns to dedup
    --no-output                                            # Do not write deduplicated output to <output>
    --dupes-output(-D): path                               # Write duplicates to <file>
    --human-readable(-H)                                   # Comma separate duplicate count
    --memory-limit: int                                    # How much memory to use before deduping switches to a temporary file on disk (see --temp-dir)
    --temp-dir: string                                     # Directory to store temporary hash table file
    --no-headers(-n)                                       # When set, the first row will not be interpreted as headers
    --quiet(-q)                                            # Do not print duplicate count to stderr
    input?: path                                           # Arbitrarily large input text/CSV file
    output?: path                                          # Output file path
]

# Sort arbitrarily large text file
export extern "qsv extsort" [
    ...qsv-delim-flags
    --select(-s): qsv-selection                            # Select a subset of columns to sort (CSV MODE)
    --reverse(-R)                                          # Reverse order
    --memory-limit: int                                    # The memory budget for sorting each in-memory chunk
    --tmp-dir: string                                      # The directory to use for externally sorting file segments
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --no-headers(-n)                                       # When set, the first row will not be interpreted as headers and will be sorted with the rest of t
    input?: path                                           # Arbitrarily large input text/CSV file
    output?: path                                          # Sorted output file path
]

# Run qsv fetch
export extern "qsv fetch" [
    ...qsv-common-flags
    --url-template: string                                 # URL template to use
    --new-column(-c): string                               # Put the fetched values in a new column
    --jaq: string                                          # Apply jaq selector to API returned JSON value
    --jaqfile: path                                        # Load jaq selector from file instead
    --pretty                                               # Prettify JSON responses
    --rate-limit: int                                      # Rate Limit in Queries Per Second (max: 1000)
    --timeout: int                                         # Timeout for each URL request
    --default-encoding: string                             # Fallback character encoding used to decode a response body when the server does NOT send a chars
    --http-header(-H)*: string                             # Append custom header(s) to the HTTP header
    --max-retries: int                                     # Maximum number of retries per record before an error is raised
    --max-errors: int                                      # Maximum number of errors before aborting
    --store-error                                          # On error, store error code/message instead of blank value
    --cookies                                              # Allow cookies
    --user-agent: string                                   # Specify custom user agent
    --report: string                                       # Creates a report of the fetch job
    --no-cache                                             # Do not cache responses
    --mem-cache-size: int                                  # Maximum number of entries in the in-memory LRU cache
    --disk-cache                                           # Use a persistent disk cache for responses
    --disk-cache-dir: directory                            # The directory <dir> to store the disk cache
    --redis-cache                                          # Use Redis to cache responses
    --cache-error                                          # Cache error responses even if a request fails
    --flush-cache                                          # Flush all the keys in the current cache on startup
    --progressbar(-p)                                      # Show progress bars
    url_column?: string@qsv-headers.name                   # Column containing target URLs (omit when using --url-template)
    input?: path                                           # Input CSV file
]

# Fetches data from web services for every row using HTTP Post
export extern "qsv fetchpost" [
    ...qsv-common-flags
    --payload-tpl(-t): path                                # Instead of <column-list>, use a MiniJinja template file to render a JSON payload in the HTTP Pos
    --content-type: string                                 # Overrides automatic content types for `<column-list>` (`application/x-www-form-urlencoded`) and 
    --globals-json(-j): path                               # A JSON file containing global variables
    --new-column(-c): string                               # Put the fetched values in a new column
    --jaq: string                                          # Apply jaq selector to API returned JSON response
    --jaqfile: path                                        # Load jaq selector from file instead
    --pretty                                               # Prettify JSON responses
    --rate-limit: int                                      # Rate Limit in Queries Per Second (max: 1000)
    --timeout: int                                         # Timeout for each URL request
    --default-encoding: string                             # Fallback character encoding used to decode a response body when the server does NOT send a chars
    --http-header(-H)*: string                             # Append custom header(s) to the HTTP header
    --compress                                             # Compress the HTTP request body using gzip
    --max-retries: int                                     # Maximum number of retries per record before an error is raised
    --max-errors: int                                      # Maximum number of errors before aborting
    --store-error                                          # On error, store error code/message instead of blank value
    --cookies                                              # Allow cookies
    --user-agent: string                                   # Specify custom user agent
    --report: string                                       # Creates a report of the fetchpost job
    --no-cache                                             # Do not cache responses
    --mem-cache-size: int                                  # Maximum number of entries in the in-memory LRU cache
    --disk-cache                                           # Use a persistent disk cache for responses
    --disk-cache-dir: directory                            # The directory <dir> to store the disk cache
    --redis-cache                                          # Use Redis to cache responses
    --cache-error                                          # Cache error responses even if a request fails
    --flush-cache                                          # Flush all the keys in the current cache on startup
    --progressbar(-p)                                      # Show progress bars
    url_column: string@qsv-headers.name                    # Column containing target POST endpoint URLs
    column_list?: qsv-selection                            # Columns encoded as form/JSON payload (omit with --payload-tpl)
    input?: path                                           # Input CSV file
]

# Run qsv fill
export extern "qsv fill" [
    ...qsv-common-flags
    --groupby(-g): qsv-selection                           # Group by specified columns
    --first(-f)                                            # Fill using the first valid value of a column, instead of the latest
    --backfill(-b)                                         # Fill initial empty values with the first valid value
    --default(-v): string                                  # Fill using this default value
    selection: qsv-selection                               # Column(s) whose empty cells will be filled
    input?: path                                           # Input CSV file
]

# Convert fixed-width text to CSV
export extern "qsv fixedwidth" [
    --help(-h)                                             # Display help for qsv fixedwidth
    --positions: string                                    # Comma-separated, 1-based starting byte position of each column (e.g
    --widths: string                                       # Comma-separated width, in bytes, of each column (e.g
    --output(-o): path                                     # Write output to <file> instead of stdout
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Makes all records have same length
export extern "qsv fixlengths" [
    ...qsv-output-flags
    --length(-l): int                                      # Forcefully set the length of each record
    --remove-empty(-r)                                     # Remove empty columns
    --insert(-i): int                                      # If empty fields need to be inserted, insert them at <pos>
    --quote: string                                        # The quote character to use
    --escape: string                                       # The escape character to use
    --quiet(-q)                                            # Don't print removed column information
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Show one field per line
export extern "qsv flatten" [
    ...qsv-delim-flags
    --condense(-c): int                                    # Limits the length of each field to the value specified
    --field-separator(-f): string                          # A string of characters to write between a column name and its value
    --separator(-s): string                                # A string of characters to write after each record
    --no-headers(-n)                                       # When set, the first row will not be interpreted as headers
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Format CSV output (change field delimiter)
export extern "qsv fmt" [
    ...qsv-output-flags
    --out-delimiter(-t): string@qsv-delimiters.value       # The field delimiter for writing CSV data
    --crlf                                                 # Use '\r\n' line endings in the output
    --ascii                                                # Use ASCII field/record separators: Unit Separator (U+001F) for fields and Record Separator (U+00
    --quote: string                                        # The quote character to use
    --quote-always                                         # Put quotes around every value
    --quote-never                                          # Never put quotes around any value
    --escape: string                                       # The escape character to use
    --no-final-newline                                     # Do not write a newline at the end of the output
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv foreach
export extern "qsv foreach" [
    ...qsv-delim-flags
    --unify(-u)                                            # If the output of the executed command is a CSV, unify the result by skipping headers on each sub
    --new-column(-c): string                               # If unifying, add a new column with given name and copying the value of the current input file li
    --dry-run: path                                        # If set to true (the default for safety reasons), the commands are sent to stdout instead of exec
    --no-headers(-n)                                       # When set, the file will be considered to have no headers
    --progressbar(-p)                                      # Show progress bars
    column: string@qsv-headers.name                        # Column whose value is bound on each iteration
    command: string@(script sh)                            # Shell command template executed per row
    input?: path                                           # Input CSV file
]

# Run qsv frequency
export extern "qsv frequency" [
    ...qsv-common-flags
    --select(-s): qsv-selection                            # Select a subset of columns to compute frequencies for
    --limit(-l): int                                       # Limit the frequency table to the N most common items
    --sketch-method: string                                # Algorithm used to compute the frequency table
    --sketch-map-size: int                                 # Maximum map size for the Frequent Items sketch
    --unq-limit(-u): int                                   # If a column has all unique values, limit the frequency table to a sample of N unique items
    --lmt-threshold: int                                   # The threshold for which --limit and --unq-limit will be applied
    --pct-dec-places: int                                  # The number of decimal places to round the percentage to
    --other-sorted                                         # By default, the "Other" category is placed at the end of the frequency table for a field
    --other-text: string                                   # The text to use for the "Other" category
    --no-other                                             # Don't include the "Other" category in the frequency table
    --null-sorted                                          # By default, the NULL category (controlled by --null-text) is placed at the end of the frequency 
    --asc(-a)                                              # Sort the frequency tables in ascending order by count
    --no-trim                                              # Don't trim whitespace from values when computing frequencies
    --null-text: string                                    # The text to use for NULL values
    --no-nulls                                             # Don't include NULLs in the frequency table
    --pct-nulls                                            # Include NULL values in percentage and rank calculations
    --ignore-case(-i)                                      # Ignore case when computing frequencies
    --no-float: string                                     # Exclude Float columns from frequency analysis
    --stats-filter: string                                 # Filter columns based on their statistics using a Luau expression
    --all-unique-text: string                              # The text to use for the "<ALL_UNIQUE>" category
    --vis-whitespace                                       # Visualize whitespace characters in the output
    --jobs(-j): int                                        # The number of jobs to run in parallel when the given CSV data has an index
    --frequency-jsonl                                      # Write the complete frequency distribution as a JSONL cache file (FILESTEM.freq.csv.data.jsonl)
    --high-card-threshold: int                             # Absolute cardinality threshold for HIGH_CARDINALITY classification in the frequency cache
    --high-card-pct: int                                   # Percentage of rowcount threshold for HIGH_CARDINALITY classification in the frequency cache
    --force                                                # Force recomputation even when a valid frequency cache exists, bypassing the auto-reuse path
    --json                                                 # Output frequency table as nested JSON instead of CSV
    --pretty-json                                          # Same as --json but pretty prints the JSON output
    --toon                                                 # Output frequency table and select stats in TOON format instead of CSV
    --no-stats                                             # When using the JSON or TOON output mode, do not include the additional stats
    --weight: qsv-selection                                # Compute weighted frequencies using the specified column as weights
    --flexible                                             # Allow records with a varying number of fields
    --memcheck                                             # Use CONSERVATIVE heuristics for the in-memory load check (file size vs
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Convert between spatial formats & CSV, including GeoJSON, SHP & more
export extern "qsv geoconvert" [
    ...qsv-output-flags
    --geometry(-g): qsv-selection                          # The name of the column that has WKT geometry
    --latitude(-y): qsv-selection                          # The name of the column with northing values
    --longitude(-x): qsv-selection                         # The name of the column with easting values
    --max-length(-l): int                                  # The maximum column length in bytes when the output format is CSV
    input: path                                            # Spatial or CSV file to convert (or `-` for stdin)
    input_format: string@$QSV_GEOCONVERT_IN                # Source spatial format
    output_format: string@$QSV_GEOCONVERT_OUT              # Target spatial/tabular format
]

# Run qsv headers
export extern "qsv headers" [
    ...qsv-delim-flags
    --just-names(-j)                                       # Only show the header names (hide column index)
    --just-count(-J)                                       # Only show the number of headers
    --union                                                # Shows the union of headers across all inputs (deduplicated)
    --trim                                                 # Trim leading/trailing space, tab, and quote characters from header name
    ...inputs: path                                        # CSV file(s) to inspect headers from
]

# Implode rows by grouping on key(s) and joining a value column
export extern "qsv implode" [
    ...qsv-common-flags
    --keys(-k): qsv-selection                              # Key column(s) to group by
    --value(-v): qsv-selection                             # The column whose values will be joined per group
    --rename(-r): string                                   # New name for the imploded value column
    --sorted                                               # Assume input is pre-sorted by the key column(s)
    --skip-empty                                           # Skip empty values when joining
    separator: string                                      # Separator used to join grouped cell values
    input?: path                                           # Input CSV file
]

# Create CSV index for faster access
export extern "qsv index" [
    --help(-h)                                             # Display help for qsv index
    --output(-o): path                                     # Write index to <file> instead of <input>.idx
    input: path                                            # CSV file to build random-access `.idx` index for
]

# Read CSVs w/ special quoting, skipping, trimming & transcoding rules
export extern "qsv input" [
    ...qsv-output-flags
    --quote: string                                        # The quote character to use
    --escape: string                                       # The escape character to use
    --no-quoting                                           # Disable quoting completely when reading CSV data
    --quote-style: string                                  # The quoting style to use when writing CSV data
    --skip-lines: int                                      # The number of preamble CSV records to skip
    --auto-skip                                            # Sniffs a CSV for preamble records and automatically skips them
    --skip-lastlines: int                                  # The number of epilogue CSV records to skip
    --trim-headers                                         # Trim leading & trailing whitespace & quotes from header values
    --trim-fields                                          # Trim leading & trailing whitespace from field values
    --comment: string                                      # The comment character to use (single-byte; only the first byte of the UTF-8 encoding is matched)
    --encoding-errors: string                              # How to handle UTF-8 encoding errors
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Join CSV files
@at-most-one [--left --left-anti --left-semi --right --right-anti --right-semi --full --cross]
export extern "qsv join" [
    ...qsv-common-flags
    --left                                                 # Do a 'left outer' join
    --left-anti                                            # Do a 'left anti' join
    --left-semi                                            # Do a 'left semi' join
    --right                                                # Do a 'right outer' join
    --right-anti                                           # This returns only the rows in the second CSV data set that do not have a corresponding row in th
    --right-semi                                           # This returns only the rows in the second CSV data set that have a corresponding row in the first
    --full                                                 # Do a 'full outer' join
    --cross                                                # USE WITH CAUTION
    --nulls                                                # When set, joins will work on empty fields
    --keys-output: path                                    # Write successfully joined keys to <file>
    columns1: qsv-join-left                                # Join key column(s) in left CSV input
    input1: path                                           # Left CSV file
    columns2: qsv-join-right                               # Join key column(s) in right CSV input
    input2: path                                           # Right CSV file
]

# Shared options for `qsv joinp`
type qsv-joinp-flags = (
    ...qsv-output-flags
    --left                                                 # Do a 'left outer' join
    --left-anti                                            # This returns only the rows in the first CSV data set that do not have a corresponding row in the
    --left-semi                                            # This returns only the rows in the first CSV data set that have a corresponding row in the second
    --right                                                # Do a 'right outer' join
    --right-anti                                           # This returns only the rows in the second CSV data set that do not have a corresponding row in th
    --right-semi                                           # This returns only the rows in the second CSV data set that have a corresponding row in the first
    --full                                                 # Do a 'full outer' join
    --coalesce                                             # Force the join to coalesce columns with the same name
    --filter-left: string                                  # Filter the left CSV data set by the given Polars SQL expression BEFORE the join
    --filter-right: string                                 # Filter the right CSV data set by the given Polars SQL expression BEFORE the join
    --validate: string@$QSV_JOINP_VALIDATE                 # Validate the join keys BEFORE performing the join
    --maintain-order: string@$QSV_JOINP_ORDER              # Which row order to preserve, if any
    --nulls                                                # When set, unquoted empty fields are read as null (so they are written as the --null-value string
    --streaming                                            # Write the join result as it is computed, batch by batch, instead of collecting the whole result 
    --try-parsedates                                       # When set, will attempt to parse the columns as dates
    --infer-len: int                                       # The number of rows to scan when inferring the schema of the CSV
    --cache-schema: int                                    # Create and cache Polars schema JSON files
    --no-optimizations                                     # Disable non-default join optimizations
    --ignore-errors                                        # Read CSV values that can't be parsed as their column's type as empty (null) instead of failing
    --decimal-comma                                        # Use comma as the decimal separator when parsing & writing CSVs
    --asof                                                 # Do an 'asof' join
    --no-sort                                              # Do not sort the CSV data sets on the join columns by default
    --left_by: string                                      # Do an 'asof_by' join - a special implementation of the asof join that searches for the nearest k
    --right_by: string                                     # Do an 'asof_by' join
    --strategy: string@$QSV_ASOF_STRATEGY                  # The strategy to use for the asof join: backward - For each row in the first CSV data set, we fin
    --tolerance: string                                    # The tolerance for the nearest asof join
    --allow-exact-matches(-X)                              # When set, the asof join will allow exact matches
    --sql-filter: string                                   # The SQL expression to apply against the join result
    --datetime-format: string                              # The datetime format to use writing datetimes
    --date-format: string                                  # The date format to use writing dates
    --time-format: string                                  # The time format to use writing times
    --float-precision: int                                 # The number of digits of precision to use when writing floats
    --null-value: string                                   # The string to use when writing null values
    --quiet(-q)                                            # Do not return join shape to stderr
)

# Join CSV files using the Pola.rs engine
@at-most-one [--left --left-anti --left-semi --right --right-anti --right-semi --full --asof]
export extern "qsv joinp" [
    ...qsv-joinp-flags
    columns1: qsv-join-left                                # Join key column(s) in left CSV input
    input1: path                                           # Left CSV file
    columns2: qsv-join-right                               # Join key column(s) in right CSV input
    input2: path                                           # Right CSV file
]

# Cartesian cross join of two CSV files using the Pola.rs engine
@at-most-one [--cross --left --left-anti --left-semi --right --right-anti --right-semi --full --asof]
export extern "qsv joinp" [
    ...qsv-joinp-flags
    (--cross)                                              # Perform a Cartesian cross join
    input1: path                                           # Left CSV file
    input2: path                                           # Right CSV file
]

# Non-equi expression join of two CSV files using the Pola.rs engine
@at-most-one [--non-equi --left --left-anti --left-semi --right --right-anti --right-semi --full --asof]
export extern "qsv joinp" [
    ...qsv-joinp-flags
    (--non-equi: string)                                   # Polars non-equi join predicate expression
    input1: path                                           # Left CSV file
    input2: path                                           # Right CSV file
]

# Run qsv json
export extern "qsv json" [
    --help(-h)                                             # Display help for qsv json
    --jaq: string                                          # Filter JSON data using jaq syntax (https://github.com/01mf02/jaq), which is identical to the pop
    --select(-s): qsv-selection                            # Select, reorder or drop columns for output
    --output(-o): path                                     # Write output to <file> instead of stdout
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Convert newline-delimited JSON files to CSV
export extern "qsv jsonl" [
    ...qsv-output-flags
    --ignore-errors                                        # Skip malformed input lines
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --batch(-b): int                                       # The number of rows per batch to load into memory, before running in parallel
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv lens
export extern "qsv lens" [
    ...qsv-delim-flags
    --tab-separated(-t)                                    # Use tab separation
    --no-headers                                           # Do not interpret the first row as headers
    --columns: string                                      # Use this regex to select columns to display by default
    --filter: string                                       # Use this regex to filter rows to display by default
    --find: string                                         # Use this regex to find and highlight matches by default
    --ignore-case(-i)                                      # Searches ignore case
    --freeze-columns(-f): int                              # Freeze the first N columns [default: 1]
    --monochrome(-m)                                       # Disable color output
    --wrap-mode(-W): string                                # Set the wrap mode for the output
    --auto-reload(-A)                                      # Automatically reload the data when the file changes
    --streaming-stdin(-S)                                  # Enable streaming stdin (load input as it's being piped in) NOTE: This option only applies to std
    --prompt(-P): string                                   # Set a custom prompt in the status bar
    --echo-column: string                                  # Print the value of this column to stdout for the selected row
    --debug                                                # Show stats for debugging
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv log
export extern "qsv log" [
    --help(-h)                                             # Display help for qsv log
    tool_name: string                                      # Tool or subcommand name to log
    invocation_id: string                                  # Unique invocation identifier
    ...message: string                                     # Log message words
]

# Run qsv moarstats
export extern "qsv moarstats" [
    --help(-h)                                             # Display help for qsv moarstats
    --advanced                                             # Compute Moment Skewness, Kurtosis, Shannon Entropy, Bimodality Coefficient, Jarque-Bera, Gini Co
    --epsilon(-e): float                                   # The Atkinson Index Inequality Aversion parameter
    --stats-options: string                                # Options to pass to the stats command if baseline stats need to be generated
    --round: int                                           # Round statistics to <n> decimal places
    --use-percentiles                                      # Use percentiles instead of Q1/Q3 for winsorization/trimming
    --pct-thresholds: string                               # Comma-separated percentile pair (e.g., "10,90") to use for winsorization/trimming when --use-per
    --bivariate(-B)                                        # Enable bivariate statistics computation
    --bivariate-stats(-S): string                          # Comma-separated list of bivariate statistics to compute
    --cardinality-threshold(-C): int                       # Skip mutual information (mi/nmi/u) and cramersv for field pairs where either field's cardinality
    --bivariate-batch: int                                 # Process at most <n> field pairs per pass over the input, bounding peak memory at the cost of ext
    --join-inputs(-J): path                                # Additional datasets to join
    --join-keys(-K): string                                # Join keys for each dataset
    --join-type(-T): string                                # Join type when using --join-inputs
    --progressbar(-p)                                      # Show progress bars when computing bivariate statistics
    --force                                                # Force recomputing stats even if valid precomputed stats cache exists
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --output(-o): path                                     # Write output to <file> instead of overwriting the stats CSV file
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Partition CSV data based on a column value
export extern "qsv partition" [
    ...qsv-delim-flags
    --filename: path                                       # A filename template to use when constructing the names of the output files
    --prefix-length(-p): int                               # Truncate the partition column after the specified number of bytes when creating the output file
    --drop                                                 # Drop the partition column from results
    --limit: int                                           # Limit the number of simultaneously open files
    --no-headers(-n)                                       # When set, the first row will NOT be interpreted as column names
    column: string@qsv-headers.name                        # Column whose distinct values partition rows
    outdir: directory                                      # Output directory for partitioned CSV files
    input?: path                                           # Input CSV file
]

# Run qsv pivotp
export extern "qsv pivotp" [
    ...qsv-output-flags
    --index(-i): string                                    # The column(s) to use as the index (row labels)
    --values(-v): qsv-selection                            # The column(s) containing values to aggregate
    --agg(-a): string                                      # The aggregation function to use: first - First value encountered last - Last value encountered s
    --sort-columns                                         # Sort the transposed columns by name
    --maintain-order                                       # Accepted for compatibility
    --col-separator: string                                # The separator in generated column names in case of multiple --values columns
    --validate                                             # Report the pivot column(s)' cardinality before pivoting
    --max-columns: int                                     # Maximum number of columns the pivot may create before it is refused
    --try-parsedates                                       # When set, will attempt to parse columns as dates
    --infer-len: int                                       # Number of rows to scan when inferring schema
    --decimal-comma                                        # Use comma as decimal separator when READING the input
    --ignore-errors                                        # Read values that can't be parsed as empty (null) instead of failing
    --grand-total                                          # Append a grand total row summing all numeric non-index columns
    --subtotal                                             # Insert subtotal rows after each group in the first index column
    --total-label: string                                  # Custom label for total rows
    --no-moarstats                                         # For smart aggregation, do not run moarstats --advanced to enrich the stats cache
    --quiet(-q)                                            # Do not return smart aggregation chosen nor pivot result shape to stderr
    on_cols_or_input: qsv-selection                        # Pivot column(s) (or input CSV when single positional)
    input?: path                                           # Input CSV file
]

# Run qsv pragmastat
export extern "qsv pragmastat" [
    ...qsv-common-flags
    --twosample(-t)                                        # Compute two-sample estimators for all column pairs
    --compare1: string                                     # One-sample confirmatory analysis
    --compare2: string                                     # Two-sample confirmatory analysis
    --select(-s): qsv-selection                            # Select columns for analysis
    --misrate(-m): float                                   # Probability that bounds fail to contain the true parameter
    --standalone                                           # Output one-sample results as standalone CSV instead of appending to the stats cache
    --stats-options: string                                # Options to pass to the stats command if baseline stats need to be generated
    --round: int                                           # Round statistics to <n> decimal places
    --force                                                # Force recomputing ps_* columns even if they already exist in the stats cache
    --subsample: int                                       # Randomly subsample N values per column before computing
    --seed: int                                            # Seed for reproducible subsampling
    --no-bounds                                            # Skip confidence bounds computation (~2x faster)
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv profile
export extern "qsv profile" [
    ...qsv-common-flags
    --spec: string                                         # CKAN scheming YAML spec file
    --initial-context: string                              # JSON file providing seed values for the package / resource dicts plus optional JSON-Pointer over
    --no-projection                                        # Skip the metadata projection block (dcat/croissant/ geoconnex, depending on the active profile)
    --no-ckan                                              # Skip the CKAN-shape block
    --croissant-frequency                                  # Embed per-column value-frequency distributions in the metadata projection
    --locate: string                                       # Name the places the data covers, as DCAT-US v3 `spatial` Locations, by looking up the densest co
    --describegpt: string                                  # Use a `qsv describegpt --format json` result as LLM-inferred metadata (see also --infer)
    --infer                                                # Run `qsv describegpt --all` on the input and use its result as with --describegpt
    --tag-vocab: path                                      # With --describegpt or --infer: a local `tag,description` CSV (the format describegpt uses for it
    --dcat-legacy-license                                  # Also emit `license` on the Dataset, alongside the Distribution-level copy
    --no-dcat-discovery                                    # Skip DCAT-markup discovery on URL inputs
    --dcat-discovery-timeout: int                          # Per-request timeout for DCAT-markup discovery probes
    --validate                                             # Validate the emitted projection block against the active profile's declared validators
    --strict                                               # Fail the command, instead of just warning, when an --initial-context override cannot be applied,
    --allow-external-validator                             # Opt in to spawning the validator binary declared by `validation.external` when the profile was l
    --catalog                                              # Wrap the emitted DCAT-US v3 Dataset inside a Catalog envelope (Catalog{dataset:[...]})
    --profile: string                                      # Metadata projection profile to use
    --force                                                # Force recomputing cardinality and unique values even if a stats cache file exists
    --jobs(-j): int                                        # The number of jobs to run in parallel for the underlying stats/frequency passes
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv prompt
export extern "qsv prompt" [
    --help(-h)                                             # Display help for qsv prompt
    --msg(-m): string                                      # The prompt message to display in the file dialog title
    --filters(-F): string                                  # The filter to use for the INPUT file dialog
    --workdir(-d): directory                               # The directory to start the file dialog in
    --fd-output(-f)                                        # Write output to a file by using a save file dialog
    --save-fname: path                                     # The filename to save the output as when using --fd-output
    --base-delay-ms: int                                   # The base delay in milliseconds to use when opening INPUT dialog
    --output(-o): path                                     # Write output to <file> without showing a save dialog
    --quiet(-q)                                            # Do not print --fd-output message to stderr
]

# Run qsv pseudo
export extern "qsv pseudo" [
    ...qsv-common-flags
    --start: int                                           # The starting number for the incremental identifier
    --increment: int                                       # The increment for the incremental identifier
    --formatstr: string                                    # The format string for the incremental identifier
    column: string@qsv-headers.name                        # Column whose values will be pseudonymized
    input?: path                                           # Input CSV file
]

# Run qsv readstat
export extern "qsv readstat" [
    ...qsv-output-flags
    --metadata: string@$QSV_READSTAT_METADATA              # Dump variable metadata instead of the data
    --value-labels                                         # Decode coded values to their label strings (e.g
    --sas7bcat: path                                       # The SAS format catalog (.sas7bcat) holding the value labels of a .sas7bdat file, for use by the 
    --dictionary: path                                     # Also write a JSON Schema data dictionary of the CSV written to <file>
    --compress-numeric                                     # Write float variables that only ever hold whole numbers as integers, without the ".0" (e.g
    --sentinels-as: string                                 # Keep sentinels instead of writing them as empty cells
    --sentinels-embedded                                   # Write each sentinel into its variable's own column instead of a <name>_null column
    --sentinels-columns: string                            # Comma-separated variables to keep sentinels for
    --select: qsv-selection                                # The variables to read, in the order given, using qsv's select syntax: names, 1-based indices, ra
    --offset: int                                          # Skip the first <n> rows
    --limit: int                                           # Write at most <n> rows, counted after the rows skipped by --offset
    --sample: int                                          # Write a random sample of <n> rows, in file order, drawn from the rows --offset & --limit select
    --seed: int                                            # Seed the random number generator of --sample, so the same sample is drawn every time
    --jobs(-j): int                                        # Number of reader threads
    --batch(-b): int                                       # Number of rows to read into memory at a time
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv rename
export extern "qsv rename" [
    ...qsv-common-flags
    --pairwise                                             # Invoke pairwise renaming
    headers: list<string>                                  # Comma-separated replacement column names (or `_generic`)
    input?: path                                           # Input CSV file
]

# Replace patterns in CSV data
export extern "qsv replace" [
    ...qsv-common-flags
    --ignore-case(-i)                                      # Case insensitive search
    --literal                                              # Treat the regex pattern as a literal string
    --exact                                                # Match the ENTIRE field exactly
    --select(-s): qsv-selection                            # Select the columns to search
    --unicode(-u)                                          # Enable unicode support
    --size-limit: int                                      # Set the approximate size limit (MB) of the compiled regular expression
    --dfa-size-limit: int                                  # Set the approximate size of the cache (MB) used by the regular expression engine's Discrete Fini
    --not-one                                              # Use exit code 0 instead of 1 for no replacement found
    --jobs(-j): int                                        # The number of jobs to run in parallel when the given CSV data has an index
    --progressbar(-p)                                      # Show progress bars
    --quiet(-q)                                            # Do not print number of replacements to stderr
    pattern: string                                        # Regular expression pattern to match
    replacement: string                                    # Replacement string
    input?: path                                           # Input CSV file
]

# Reverse rows of CSV data
export extern "qsv reverse" [
    ...qsv-common-flags
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Modify a CSV's header names to db-safe names
export extern "qsv safenames" [
    ...qsv-output-flags
    --mode: string                                         # Rename header names to "safe" names — guaranteed "database-ready" names
    --reserved: string                                     # Comma-delimited list of additional case-insensitive reserved names that should be considered "un
    --prefix: string                                       # Certain systems do not allow header names to start with "_" (e.g
    --collapse                                             # Collapse consecutive runs of non-alphanumeric characters into a single _
    --unicode                                              # Preserve unicode letters & numbers instead of stripping to ASCII
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Randomly sample CSV data
export extern "qsv sample" [
    ...qsv-common-flags
    --seed: int                                            # Random Number Generator (RNG) seed
    --rng: string                                          # The Random Number Generator (RNG) algorithm to use
    --bernoulli                                            # Use Bernoulli sampling instead of indexed or reservoir sampling
    --systematic: string                                   # Use systematic sampling (every nth record as specified by <sample-size>)
    --stratified: string                                   # Use stratified sampling
    --weighted: string                                     # Use weighted sampling
    --varopt: string                                       # Use VAROPT weighted reservoir sampling (A-ExpJ keying)
    --mergeable-reservoir                                  # Use a mergeable Algorithm-R reservoir sampler
    --cluster: string                                      # Use cluster sampling
    --timeseries: string                                   # Use time-series sampling
    --ts-interval: string                                  # Time interval for grouping records
    --ts-start: string                                     # Starting point for time-series sampling
    --ts-adaptive: string                                  # Adaptive sampling mode for time-series data
    --ts-aggregate: string                                 # Aggregation function to apply within each time interval
    --ts-input-tz: string                                  # Timezone for parsing input timestamps
    --ts-prefer-dmy                                        # Prefer to parse dates in dmy format
    --sketch-out: path                                     # After sampling, also write a binary sketch describing the internal sampler state to <file>
    --sketch-in: path                                      # Comma-separated list of sketch files produced by --sketch-out
    --user-agent: string                                   # Specify custom user agent to use when the input is a URL
    --timeout: int                                         # Inactivity timeout for downloading URLs in seconds
    --max-size: int                                        # Maximum size of the file to download in MB before sampling
    --force                                                # Do not use stats cache, even if its available
    sample_size: float                                     # Sample count (integer) or fraction (0.0-1.0)
    input?: path                                           # Input CSV file or URL
]

# Generate JSON Schema from CSV data
export extern "qsv schema" [
    ...qsv-common-flags
    --enum-threshold: string                               # Cardinality threshold for adding enum constraints
    --ignore-case(-i)                                      # Ignore case when compiling unique values for enum constraints
    --strict-dates                                         # Enforce Internet Datetime format (RFC-3339) for detected date/datetime columns
    --strict-formats                                       # Enforce JSON Schema format constraints for detected email, hostname, and IP address columns
    --pattern-columns: string                              # Select columns to derive regex pattern constraints
    --dates-whitelist: string                              # The case-insensitive patterns to look for when shortlisting fields for date inference
    --prefer-dmy                                           # Prefer to parse dates in dmy format
    --force                                                # Force recomputing cardinality and unique values even if stats cache file exists and is current
    --stdout                                               # Send generated JSON schema file to stdout instead
    --jobs(-j): string                                     # The number of jobs to run in parallel
    --polars                                               # Infer a Polars schema instead of a JSON Schema
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv scoresql
export extern "qsv scoresql" [
    ...qsv-output-flags
    --json                                                 # Output results as JSON instead of human-readable report
    --duckdb                                               # Use DuckDB for query plan analysis instead of Polars
    --try-parsedates                                       # Automatically try to parse dates/datetimes and time
    --infer-len: int                                       # Number of rows to scan when inferring schema
    --ignore-errors                                        # Ignore errors when parsing CSVs
    --truncate-ragged-lines                                # Truncate lines with more fields than the header
    --quiet(-q)                                            # Do not print informational messages to stderr
    ...inputs_and_sql: path                                # One or more input CSV files followed by the Polars SQL query
]

# Search CSV data with a regex
@example "Filter rows containing a `regex` or literal text" "qsv search <regex_or_text> <path_to_file_csv>"
export extern "qsv search" [
    ...qsv-common-flags
    --ignore-case(-i)                                      # Case insensitive search
    --literal                                              # Treat the regex as a literal string
    --exact                                                # Match the ENTIRE field exactly
    --select(-s): qsv-selection                            # Select the columns to search
    --invert-match(-v)                                     # Select only rows that did not match
    --unicode(-u)                                          # Enable unicode support
    --flag(-f): string                                     # If given, the command will not filter rows but will instead flag every row in a new column named
    --quick(-Q)                                            # Return on first match with an exitcode of 0, returning the row number of the first match to stde
    --preview-match: int                                   # Preview the first N matches OR all matches found within N milliseconds, whichever occurs first
    --count(-c)                                            # Write the number of matches to stderr
    --size-limit: int                                      # Set the approximate size limit (MB) of the compiled regular expression
    --dfa-size-limit: int                                  # Set the approximate size of the cache (MB) used by the regular expression engine's Discrete Fini
    --json                                                 # Output the result as JSON
    --not-one                                              # Use exit code 0 instead of 1 for no match found
    --jobs(-j): int                                        # The number of jobs to run in parallel when the given CSV data has an index
    --progressbar(-p)                                      # Show progress bars
    --quiet(-q)                                            # Do not write the match count (--count) or the first match row number reported by --quick to stde
    regex: string                                          # Regular expression pattern to match
    input?: path                                           # Input CSV file
]

# Search CSV data with a regex set
export extern "qsv searchset" [
    ...qsv-common-flags
    --ignore-case(-i)                                      # Case insensitive search
    --literal                                              # Treat the regex as a literal string
    --exact                                                # Match the ENTIRE field exactly
    --select(-s): qsv-selection                            # Select the columns to search
    --invert-match(-v)                                     # Select only rows that did not match
    --unicode(-u)                                          # Enable unicode support
    --flag(-f): string                                     # If given, the command will not filter rows but will instead flag the found rows in a new column 
    --flag-matches-only                                    # When --flag is enabled, only rows that match are sent to output
    --unmatched-output: path                               # When --flag-matches-only is enabled, output the rows that did not match to <file>
    --quick(-Q)                                            # Return on first match with an exitcode of 0, returning the row number of the first match to stde
    --count(-c)                                            # Write the number of matches to stderr
    --json(-j)                                             # Return number of matches, number of rows with matches, and number of rows to stderr in JSON form
    --size-limit: int                                      # Set the approximate size limit (MB) of the compiled regular expression
    --dfa-size-limit: int                                  # Set the approximate size of the cache (MB) used by the regular expression engine's Discrete Fini
    --not-one                                              # Use exit code 0 instead of 1 for no match found
    --jobs: int                                            # The number of jobs to run in parallel when the given CSV data has an index
    --progressbar(-p)                                      # Show progress bars
    --quiet(-q)                                            # Do not write the match count (--count) or the first match row number reported by --quick to stde
    regexset_file: path                                    # Text file containing newline-separated regex patterns
    input?: path                                           # Input CSV file
]

# Select, re-order, duplicate or drop columns
@example "Select specific columns from a CSV file" "qsv select <column1_column2> <path_to_file_csv>"
export extern "qsv select" [
    ...qsv-common-flags
    --random(-R)                                           # Randomly shuffle the columns in the selection
    --seed: int                                            # Seed for the random number generator
    --sort(-S)                                             # Sort the selected columns lexicographically, i.e
    selection: qsv-selection                               # Columns to select, reorder, duplicate, or `!`-invert
    input?: path                                           # Input CSV file
]

# Slice records from CSV
@at-most-one [--end --len --index]
@at-most-one [--start --index]
export extern "qsv slice" [
    ...qsv-common-flags
    --start(-s): int                                       # The index of the record to slice from
    --end(-e): int                                         # The index of the record to slice to
    --len(-l): int                                         # The length of the slice (can be used instead of --end)
    --index(-i): int                                       # Slice a single record (shortcut for -s N -l 1)
    --json                                                 # Output the result as JSON
    --invert                                               # slice all records EXCEPT those in the specified range
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Quickly sniff CSV metadata
export extern "qsv sniff" [
    ...qsv-delim-flags
    --sample: float                                        # First n rows to sample to sniff out the metadata
    --prefer-dmy                                           # Prefer to parse dates in dmy format
    --quote: string                                        # The quote character for reading CSV data
    --json                                                 # Return results in JSON format
    --pretty-json                                          # Return results in pretty JSON format
    --save-urlsample: path                                 # Save the URL sample to a file
    --timeout: int                                         # Timeout when sniffing URLs in seconds
    --user-agent: string                                   # Specify custom user agent to use when sniffing a CSV on a URL
    --stats-types                                          # Use the same data type names as `stats`
    --no-infer                                             # Do not infer the schema
    --just-mime                                            # Only return the file's mime type
    --quick(-Q)                                            # When sniffing a non-CSV remote file, only download the first chunk of the file before attempting
    --harvest-mode                                         # This is a convenience flag when using sniff in CKAN harvesters
    --progressbar(-p)                                      # Show progress bars
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Sort CSV data in alphabetical, numerical, reverse or random order
@example "Sort a CSV file by one or more columns" "qsv sort -s <column1_column2> <path_to_file_csv>"
export extern "qsv sort" [
    ...qsv-common-flags
    --select(-s): qsv-selection                            # Select a subset of columns to sort
    --numeric(-N)                                          # Compare according to string numerical value
    --natural                                              # Compare strings using natural sort order (treats numbers within strings as actual numbers, e.g
    --reverse(-R)                                          # Reverse order
    --ignore-case(-i)                                      # Compare strings disregarding case
    --unique(-u)                                           # When set, identical consecutive lines will be dropped to keep only one line per sorted value
    --random                                               # Randomize (scramble) the data by row
    --seed: int                                            # Random Number Generator (RNG) seed to use if --random is set
    --rng: string                                          # The RNG algorithm to use if --random is set
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --faster                                               # When set, the sort will be faster
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Check if a CSV is sorted
export extern "qsv sortcheck" [
    ...qsv-delim-flags
    --select(-s): qsv-selection                            # Select a subset of columns to check for sort
    --numeric(-N)                                          # Compare according to string numerical value
    --natural                                              # Compare using natural sort order (e.g
    --ignore-case(-i)                                      # Compare strings disregarding case
    --all                                                  # Check all records
    --json                                                 # Return results in JSON format, scanning --all records
    --pretty-json                                          # Same as --json but in pretty JSON format
    --no-headers(-n)                                       # When set, the first row will not be interpreted as headers
    --progressbar(-p)                                      # Show progress bars
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Split CSV data into many files
export extern "qsv split" [
    ...qsv-delim-flags
    --size(-s): int                                        # The number of records to write into each chunk
    --chunks(-c): int                                      # The number of chunks to split the data into
    --kb-size(-k): int                                     # The size of each chunk in kilobytes
    --jobs(-j): int                                        # The number of splitting jobs to run in parallel
    --filename: path                                       # A filename template to use when constructing the names of the output files
    --pad: int                                             # The zero padding width that is used in the generated filename
    --filter: string                                       # Run the specified command on each chunk after it is written
    --filter-cleanup                                       # Cleanup the original output filename AFTER the filter command is run successfully for EACH chunk
    --filter-ignore-errors                                 # Ignore errors when running the filter command
    --no-headers(-n)                                       # When set, the first row will NOT be interpreted as column names
    --quiet(-q)                                            # Do not display an output summary to stderr
    outdir: directory                                      # Destination directory for split CSV chunks
    input?: path                                           # Input CSV file
]

# Run qsv sqlp
export extern "qsv sqlp" [
    ...qsv-output-flags
    --format: string@$QSV_SQLP_FORMATS                     # The output format to use
    --try-parsedates                                       # Automatically try to parse dates/datetimes and time
    --infer-len: int                                       # The number of rows to scan when inferring the schema of the CSV
    --cache-schema                                         # Create and cache Polars schema JSON files
    --streaming                                            # Write the query result as it is computed, batch by batch, instead of collecting the whole result
    --no-optimizations                                     # Disable non-default query optimizations
    --truncate-ragged-lines                                # Truncate ragged lines when parsing CSVs
    --ignore-errors                                        # Read CSV values that can't be parsed as their column's type as empty (null) instead of failing
    --rnull-values: string                                 # The comma-delimited list of case-sensitive strings to consider as null values when READING CSV f
    --decimal-comma                                        # Use comma as the decimal separator when parsing & writing CSVs
    --datetime-format: string                              # The datetime format to use writing datetimes
    --date-format: string                                  # The date format to use writing dates
    --time-format: string                                  # The time format to use writing times
    --float-precision: int                                 # The number of digits of precision to use when writing floats
    --wnull-value: string                                  # The string to use when WRITING null values
    --compression: string@$QSV_PARQUET_COMPRESSIONS        # The compression codec to use when writing arrow, avro or parquet files
    --compress-level: int                                  # The compression level to use when using zstd or gzip compression
    --statistics                                           # Compute column statistics when writing parquet files
    --quiet(-q)                                            # Do not return result shape to stderr
    ...inputs_and_sql: path                                # One or more input CSV files (or `SKIP_INPUT`) followed by the SQL query
]

# Run qsv stats
@example "Compute summary statistics and infer data types for each column" "qsv stats <path_to_file_csv>"
export extern "qsv stats" [
    ...qsv-common-flags
    --select(-s): qsv-selection                            # Select a subset of columns to compute stats for
    --everything(-E)                                       # Compute all statistics available
    --typesonly                                            # Infer data types only and do not compute statistics
    --infer-boolean                                        # Infer boolean data type
    --boolean-patterns: string                             # Comma-separated list of boolean pattern pairs in the format "true_pattern:false_pattern"
    --mode                                                 # Compute the mode/s & antimode/s
    --cardinality                                          # Compute the cardinality and the uniqueness ratio
    --zero-padded-numeric                                  # Add a "zero_padded_numeric" column that is "true" when a column's leading/padding zeros would be
    --median                                               # Compute the median
    --mad                                                  # Compute the median absolute deviation (MAD)
    --quartiles                                            # Compute the quartiles (using method 3), the IQR, the lower/upper, inner/outer fences and skewnes
    --percentiles                                          # Compute custom percentiles using the nearest rank method
    --percentile-list: string                              # Comma-separated list of percentiles to compute
    --quantile-method: string                              # Algorithm used to compute the median, quartiles and custom percentiles
    --cardinality-method: string                           # Algorithm used to compute the --cardinality column
    --mode-cardinality-cap: int                            # Bound mode-tracking memory on high-cardinality columns
    --round: int                                           # Round statistics to <decimal_places>
    --nulls                                                # Include NULLs in the population size for computing mean and standard deviation
    --weight: qsv-selection                                # Compute weighted statistics using the specified column as weights
    --infer-dates                                          # Infer date/datetime data types
    --dates-whitelist: string                              # The comma-separated, case-insensitive patterns to look for when shortlisting fields for date inf
    --prefer-dmy                                           # Parse dates in dmy format
    --force                                                # Force recomputing stats even if valid precomputed stats cache exists
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --stats-jsonl                                          # Also write the stats in JSONL format
    --jsonl                                                # Emit the stats to stdout as JSON Lines (NDJSON) - one JSON object per column - instead of CSV
    --pretty-json                                          # Like --jsonl, but emit a single pretty-printed JSON array of the per-column objects instead of n
    --vis-whitespace                                       # Visualize whitespace characters in the output
    --flexible                                             # Allow records with a varying number of fields
    --quote: string                                        # The quote character for READING CSV data
    --escape: string                                       # The escape character for READING CSV data, for data that escapes quotes as \" instead of ""
    --no-quoting                                           # Read quote characters as ordinary data
    --memcheck                                             # Use CONSERVATIVE heuristics for the in-memory load check (file size vs
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv synthesize
export extern "qsv synthesize" [
    ...qsv-output-flags
    --dictionary: path                                     # Data Dictionary JSON file produced by `describegpt --dictionary --infer-content-type --format JS
    --infer-content-type                                   # Generate the Data Dictionary on the fly by invoking `describegpt --dictionary --infer-content-ty
    --rows(-n): int                                        # Number of synthetic rows to generate
    --seed: int                                            # RNG seed for fully reproducible output
    --format: string                                       # Output format: csv, jsonl or parquet
    --shard: string                                        # Generate only slice k of N (k from 1 to N) of the rows --rows asks for
    --rows-per-file: int                                   # Split the output into files of <n> rows each (the last file may hold fewer)
    --save-model: path                                     # Also save the fitted model to <file>, so later runs can generate from it with --model without re
    --model: path                                          # Generate from a model saved with --save-model instead of profiling an input, which must then be 
    --locale: string                                       # Locale for faker-backed columns
    --freq-limit: int                                      # Frequency pool depth passed to the internal `frequency` run as --limit
    --quantiles: int                                       # Number of equal-share buckets that reproduce the shape of numeric and date columns: 2, 4, 5, 10,
    --target: qsv-selection                                # Generate the other columns conditionally on the class of column <col> (a column name; with no he
    --min-count: int                                       # Privacy threshold
    --report: path                                         # Write a JSON report of what the run reproduced from <input>: source and synthetic row counts, ho
    --stats-options: string                                # Extra options appended to the internal `stats` run
    --consistent-fakes                                     # For structured-faker columns with bounded cardinality (cardinality fully captured by `frequency`
    --no-relationships                                     # Disable inter-column relationship modeling
    --discover-relationships: path                         # Find relationships in <input>, use them in this run, and write them to <file> for review
    --joint-cardinality-cap: int                           # Maximum number of distinct value-tuples a `joint` relationship may have
    --correlation-threshold: float                         # Minimum absolute Spearman correlation for a pair of columns to stay in a `correlated` relationsh
    --strict-relationships                                 # Abort instead of warning-and-degrading when a declared relationship fails validation
    --jobs(-j): int                                        # Number of jobs to use for the internal `stats` and `frequency` runs and for generating rows
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv table
export extern "qsv table" [
    ...qsv-output-flags
    --width(-w): int                                       # The minimum width of each column
    --pad(-p): int                                         # The minimum number of spaces between each column
    --align(-a): string                                    # How entries should be aligned in a column
    --condense(-c): int                                    # Limits the length of each field to the value specified
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Render templates using CSV data
export extern "qsv template" [
    ...qsv-common-flags
    --template: string                                     # MiniJinja template string to use (alternative to --template-file)
    --template-file(-t): path                              # MiniJinja template file to use
    --globals-json(-J): path                               # A JSON file containing global variables to make available in templates
    --outfilename: string                                  # MiniJinja template string to use to create the filename of the output files to write to <outdir>
    --outsubdir-size: int                                  # The number of files per subdirectory in <outdir>
    --customfilter-error: string                           # The value to return when a custom filter returns an error
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --batch(-b): int                                       # The number of rows per batch to load into memory, before running in parallel
    --timeout: int                                         # Timeout for downloading lookups on URLs
    --cache-dir: directory                                 # The directory to use for caching downloaded lookup resources
    --ckan-api: string                                     # The URL of the CKAN API to use for downloading lookup resources with the "ckan://" scheme
    --ckan-token: path                                     # The CKAN API token to use
    --progressbar(-p)                                      # Show progress bars
    input?: path                                           # Input CSV file
    outdir?: directory                                     # Optional output directory for per-row rendered files
]

# Run qsv timebucketp
export extern "qsv timebucketp" [
    ...qsv-output-flags
    --index(-i): string                                    # The date, datetime or integer column that defines the windows
    --every: string                                        # Start a new window at this interval
    --period: string                                       # The length of each window
    --offset: string                                       # Shift the window boundaries by this duration
    --date-format: string                                  # The strptime format of a text --index column, e.g
    --by(-b): string                                       # Also group by these columns (comma-separated)
    --agg(-a): string                                      # Comma-separated aggregations, as func:column pairs, e.g
    --label: string                                        # The value written to the index column for each window
    --closed: string                                       # Which window boundaries are inclusive: left, right, both or none
    --start-by: string                                     # Where the first window starts, in window mode only
    --boundaries                                           # Add _lower_boundary and _upper_boundary columns before the index column
    --fill-gaps                                            # Also emit the empty windows between each group's first and last window: count, sum and len are 0
    --rolling                                              # Use rolling mode (see above)
    --sorted                                               # The input is already sorted by --index, within each group when using --by, so skip timebucketp's
    --infer-len: int                                       # Number of rows to scan when inferring the schema
    --decimal-comma                                        # Use comma as decimal separator when READING the input
    --ignore-errors                                        # Read CSV values that can't be parsed as their column's type as empty (null) instead of failing
    --quiet(-q)                                            # Do not print the result's shape to stderr
    input: path                                            # Input time-series CSV file
]

# Run qsv tojsonl
export extern "qsv tojsonl" [
    ...qsv-output-flags
    --trim                                                 # Trim leading and trailing whitespace from fields before converting to JSON
    --no-boolean                                           # Do not infer boolean fields
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --batch(-b): int                                       # The number of rows per batch to load into memory, before running in parallel
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    --quiet(-q)                                            # Do not display enum/const list inferencing messages
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Run qsv transpose
export extern "qsv transpose" [
    ...qsv-output-flags
    --multipass(-m)                                        # Process the transpose by making multiple passes over the dataset
    --select(-s): qsv-selection                            # Select a subset of columns to transpose
    --long: string                                         # Convert wide-format CSV to "long" format
    --memcheck                                             # Check if there is enough memory to load the entire CSV into memory using CONSERVATIVE heuristics
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Validate CSV data for RFC4180-compliance or with JSON Schema
export extern "qsv validate" [
    ...qsv-delim-flags
    --trim                                                 # Trim leading and trailing whitespace from fields before validating
    --no-format-validation                                 # Disable JSON Schema format validation
    --fail-fast                                            # Stops on first error
    --mask-values                                          # Write "value" in place of the field values quoted in JSON Schema validation error messages, so t
    --valid: string                                        # Valid record output file suffix
    --invalid: string                                      # Invalid record output file suffix
    --split-ragged                                         # Opt-in mode: instead of aborting on the first row with the wrong number of columns (a "ragged" r
    --json                                                 # When validating without a JSON Schema, return the RFC 4180 check as a JSON file instead of a mes
    --pretty-json                                          # Same as --json, but pretty printed
    --valid-output: path                                   # Change validation mode behavior so if ALL rows are valid, to pass it to output, return exit code
    --sarif: path                                          # Also write the validation errors to <file> as a SARIF 2.1.0 log, the standard format for static 
    --sarif-max-results: int                               # The most results that --sarif writes; past it, the log notes that results were cut
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --batch(-b): int                                       # The number of rows per batch to load into memory, before running in parallel
    --fancy-regex                                          # Use the fancy regex engine instead of the default regex engine for validation
    --backtrack-limit: int                                 # Set the approximate number of backtracking steps allowed
    --size-limit: int                                      # Set the approximate size limit, in megabytes, of a compiled regex
    --dfa-size-limit: int                                  # Set the approximate capacity, in megabytes, of the cache of transitions used by the engine's laz
    --offline                                              # Do not resolve "$ref"s to schemas outside the JSON Schema file, whether they are URLs or local f
    --timeout: int                                         # Timeout for downloading json-schemas on URLs and for 'dynamicEnum' lookups on URLs
    --cache-dir: directory                                 # The directory to use for caching downloaded dynamicEnum resources
    --ckan-api: string                                     # The URL of the CKAN API to use for downloading dynamicEnum resources with the "ckan://" scheme
    --ckan-token: path                                     # The CKAN API token to use
    --email-required-tld                                   # Require the email to have a valid Top-Level Domain (TLD) (e.g
    --email-display-text                                   # Allow display text in emails
    --email-min-subdomains: int                            # Minimum number of subdomains required in the email
    --email-domain-literal                                 # Allow domain literals in emails
    --no-headers(-n)                                       # When set, the first row will not be interpreted as headers
    --quote: string                                        # The quote character for reading CSV data
    --escape: string                                       # The escape character for reading CSV data, for data that escapes quotes as \" instead of ""
    --no-quoting                                           # Read quote characters as ordinary data
    --progressbar(-p)                                      # Show progress bars
    --quiet(-q)                                            # Do not display validation summary message
    ...inputs: path                                        # CSV file(s) and optional `.schema.json` JSON Schema file
]

# Validate a standalone JSON Schema document
export extern "qsv validate schema" [
    --trim                                                 # Trim leading and trailing whitespace from fields before validating
    --no-format-validation                                 # Disable JSON Schema format validation
    --fail-fast                                            # Stops on first error
    --mask-values                                          # Write "value" in place of the field values quoted in JSON Schema validation error messages, so t
    --valid: string                                        # Valid record output file suffix
    --invalid: string                                      # Invalid record output file suffix
    --split-ragged                                         # Opt-in mode: instead of aborting on the first row with the wrong number of columns (a "ragged" r
    --json                                                 # When validating without a JSON Schema, return the RFC 4180 check as a JSON file instead of a mes
    --pretty-json                                          # Same as --json, but pretty printed
    --valid-output: path                                   # Change validation mode behavior so if ALL rows are valid, to pass it to output, return exit code
    --sarif: path                                          # Also write the validation errors to <file> as a SARIF 2.1.0 log, the standard format for static 
    --sarif-max-results: int                               # The most results that --sarif writes; past it, the log notes that results were cut
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --batch(-b): int                                       # The number of rows per batch to load into memory, before running in parallel
    --fancy-regex                                          # Use the fancy regex engine instead of the default regex engine for validation
    --backtrack-limit: int                                 # Set the approximate number of backtracking steps allowed
    --size-limit: int                                      # Set the approximate size limit, in megabytes, of a compiled regex
    --dfa-size-limit: int                                  # Set the approximate capacity, in megabytes, of the cache of transitions used by the engine's laz
    --offline                                              # Do not resolve "$ref"s to schemas outside the JSON Schema file, whether they are URLs or local f
    --timeout: int                                         # Timeout for downloading json-schemas on URLs and for 'dynamicEnum' lookups on URLs
    --cache-dir: directory                                 # The directory to use for caching downloaded dynamicEnum resources
    --ckan-api: string                                     # The URL of the CKAN API to use for downloading dynamicEnum resources with the "ckan://" scheme
    --ckan-token: path                                     # The CKAN API token to use
    --email-required-tld                                   # Require the email to have a valid Top-Level Domain (TLD) (e.g
    --email-display-text                                   # Allow display text in emails
    --email-min-subdomains: int                            # Minimum number of subdomains required in the email
    --email-domain-literal                                 # Allow domain literals in emails
    --no-headers(-n)                                       # When set, the first row will not be interpreted as headers
    --delimiter(-d): string@qsv-delimiters.value           # The field delimiter for reading CSV data
    --quote: string                                        # The quote character for reading CSV data
    --escape: string                                       # The escape character for reading CSV data, for data that escapes quotes as \" instead of ""
    --no-quoting                                           # Read quote characters as ordinary data
    --progressbar(-p)                                      # Show progress bars
    --quiet(-q)                                            # Do not display validation summary message
    --help(-h)                                             # Display help for qsv validate schema
    json_schema?: path                                     # JSON Schema file to validate
]

# Run qsv writestat
export extern "qsv writestat" [
    ...qsv-output-flags
    --dictionary: path                                     # The JSON Schema data dictionary giving the variable metadata & types (see above)
    --format: string@$QSV_WRITESTAT_FORMATS                # The format to write, if not the one the --output extension names
    --lossy                                                # Write the file even if metadata the format can't hold has to be left out, warning about each
    --compress                                             # Compress an SPSS .sav file (bytecode compression, which every SPSS version reads)
    --table-name: string                                   # The dataset name in a SAS transport file
    input?: path                                           # Input CSV file (defaults to stdin)
]

# Shared options for `qsv apply`
type qsv-apply-flags = (
    ...qsv-common-flags
    --replacement: string                                  # The string to use to replace empty values
    --formatstr: string                                    # The template to use for the dynfmt operation
    --new-column: string                                   # Put the generated values in a new column
    --rename(-r): string                                   # New name for the transformed column
    --comparand(-C): string                                # The string to compare against for replace & similarity operations
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --batch(-b): int                                       # The number of rows per batch to load into memory, before running in parallel
    --base-url(-u): string                                 # Base URL of the OpenAI API-compatible endpoint
    --model(-m): string                                    # Model name compatible with the OpenAI API spec
    --api-key(-k): string                                  # API key for Bearer token authentication
    --max-tokens(-t): int                                  # Maximum number of tokens in the LLM output
    --timeout: int                                         # Timeout for each LLM request in seconds (0 = no timeout)
    --addl-props: string                                   # Additional model properties as a JSON object, e.g
    --prompt: string                                       # MiniJinja prompt template rendered per record
    --prompt-file: path                                    # Read the prompt template from a file
    --rate-limit: float                                    # Seconds to sleep between LLM requests to avoid provider rate limits
    --on-error: string                                     # What to do when an LLM request fails: "fail" aborts; "skip" writes an "<ERROR: ...>" cell and co
    --user-agent: string                                   # Custom user agent for LLM requests
    --cache-dir: directory                                 # Directory for the disk cache
    --no-cache                                             # Disable the disk cache (one LLM call per row, always)
    --fresh                                                # Force fresh LLM calls, refreshing any cached values
    --stats                                                # Append two extra columns per row alongside --new-column: "<new-column>_elapsed_ms" (inference ti
    --progressbar(-p)                                      # Show progress bars
)

# Run qsv apply
export extern "qsv apply" [
    --help(-h)                                             # Display help for qsv apply
]

# Apply 40 string, numeric, phonetic, and NLP operations to columns
export extern "qsv apply operations" [
    ...qsv-apply-flags
    operations: list<string@$QSV_APPLY_OPS>                # Comma-separated operations to apply in sequence
    column: qsv-selection                                  # Target column(s) to transform
    input?: path                                           # Input CSV file
]

# Replace empty cells in selected columns with --replacement
export extern "qsv apply emptyreplace" [
    ...qsv-apply-flags
    column: qsv-selection                                  # Target column(s) whose empty values are replaced
    input?: path                                           # Input CSV file
]

# Construct a formatted column from a template (--formatstr and --new-column)
export extern "qsv apply dynfmt" [
    ...qsv-apply-flags
    input?: path                                           # Input CSV file
]

# Evaluate math formulas and unit conversions (--formatstr and --new-column)
export extern "qsv apply calcconv" [
    ...qsv-apply-flags
    input?: path                                           # Input CSV file
]

# Summarize text columns using an OpenAI-compatible LLM endpoint
export extern "qsv apply summarize" [
    ...qsv-apply-flags
    column: qsv-selection                                  # Column(s) to summarize via LLM
    input?: path                                           # Input CSV file
]

# Shared options for `qsv applydp`
type qsv-applydp-flags = (
    ...qsv-common-flags
    --replacement: string                                  # The string to use to replace empty values
    --formatstr: string                                    # The template to use for the dynfmt operation
    --new-column: string                                   # Put the generated values in a new column
    --rename(-r): string                                   # New name for the transformed column
    --comparand(-C): string                                # The string to compare against for replace, strip, match-trim (mtrim/mltrim/mrtrim) & regex_repla
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --batch(-b): int                                       # The number of rows per batch to load into memory, before running in parallel
)

# Run qsv applydp
export extern "qsv applydp" [
    --help(-h)                                             # Display help for qsv applydp
]

# DataPusher+ subset of `qsv apply operations`
export extern "qsv applydp operations" [
    ...qsv-applydp-flags
    operations: list<string@$QSV_APPLY_OPS>                # Comma-separated operations to apply
    column: qsv-selection                                  # Target column(s)
    input?: path                                           # Input CSV file
]

# Replace empty cells with --replacement (DataPusher+)
export extern "qsv applydp emptyreplace" [
    ...qsv-applydp-flags
    column: qsv-selection                                  # Target column(s)
    input?: path                                           # Input CSV file
]

# Construct dynamic formatted column (DataPusher+)
export extern "qsv applydp dynfmt" [
    ...qsv-applydp-flags
    input?: path                                           # Input CSV file
]

# Shared options for `qsv cat`
type qsv-cat-flags = (
    ...qsv-common-flags
    --pad(-p)                                              # When concatenating columns, this flag will cause all records to appear
    --flexible                                             # When concatenating rows, this flag turns off validation that the input and output CSVs have the 
    --group(-g): qsv-selection                             # When concatenating with rowskey, you can specify a grouping value which will be used as the firs
    --group-name(-N): string                               # When concatenating with rowskey, this flag provides the name for the new grouping column
)

# Run qsv cat
export extern "qsv cat" [
    --help(-h)                                             # Display help for qsv cat
]

# Concatenate CSV files by row (requiring identical column order)
export extern "qsv cat rows" [
    ...qsv-cat-flags
    ...inputs: path                                        # CSV files or directories to concatenate vertically
]

# Concatenate CSV files by row matching columns by header name
export extern "qsv cat rowskey" [
    ...qsv-cat-flags
    ...inputs: path                                        # CSV files to concatenate by header name alignment
]

# Concatenate CSV files horizontally by column
export extern "qsv cat columns" [
    ...qsv-cat-flags
    ...inputs: path                                        # CSV files to concatenate horizontally side-by-side
]

# Shared options for `qsv geocode`
type qsv-geocode-flags = (
    ...qsv-output-flags
    --new-column(-c): string                               # Put the transformed values in a new column instead
    --rename(-r): string                                   # New name for the transformed column
    --country: string                                      # The comma-delimited, case-insensitive list of countries to filter for
    --min-score: float                                     # The minimum Jaro-Winkler distance score
    --admin1: string                                       # The comma-delimited, case-insensitive list of admin1s to filter for
    --k_weight(-k): string                                 # Use population-weighted distance for reverse subcommand
    --api-key: string                                      # The API key for the opencage and geoclient subcommands
    --rate-limit: int                                      # Maximum number of API requests per second
    --cache-ttl: int                                       # Time-to-live for the persistent on-disk result cache
    --no-cache                                             # Disable the persistent on-disk result cache
    --reverse                                              # Force reverse geocoding for opencage/opencagenow (treat the query as a "lat, long" WGS-84 coordi
    --no-annotations                                       # Omit OpenCage annotations (timezone, currency, etc.) from the result and from %json output
    --endpoint: string                                     # The Geoclient lookup: search (default), bin, bbl, normalize, streetcode, address, addresspoint, 
    --params: string                                       # Comma-separated Geoclient parameters for the structured endpoints, each "name={Column}" or "name
    --benchmark: string                                    # The Census Geocoder benchmark (address ranges release)
    --vintage: string                                      # The Census Geocoder vintage (geography release), e.g
    --census-mode: string                                  # Whether to use the Census batch endpoints: auto - (default) batch when the output only needs bat
    --formatstr(-f): string                                # The place format to use
    --language(-l): string                                 # The language to use when geocoding
    --invalid-result: string                               # The string to return when the geocode result is empty/invalid
    --jobs(-j): int                                        # The number of jobs to run in parallel
    --batch(-b): int                                       # The number of rows per batch to load into memory, before running in parallel
    --timeout: int                                         # Timeout for downloading Geonames cities index
    --cache-dir: directory                                 # The directory to use for caching the Geonames cities index and the persistent on-disk OpenCage, 
    --older-than: string                                   # Delete OpenCage, Geoclient and Census cache entries older than this value
    --languages: string                                    # The comma-delimited, case-insensitive list of languages to use when building the Geonames cities
    --cities-url: string                                   # The URL to download the Geonames cities file from
    --force                                                # Force update the Geonames cities index
    --progressbar(-p)                                      # Show progress bars
)

# Run qsv geocode
export extern "qsv geocode" [
    --help(-h)                                             # Display help for qsv geocode
]

# Geocode place names in a CSV column against Geonames
export extern "qsv geocode suggest" [
    ...qsv-geocode-flags
    column: string@qsv-headers.name                        # City/place name column
    input?: path                                           # Input CSV file
]

# Geocode a single city/place name from the CLI
export extern "qsv geocode suggestnow" [
    ...qsv-geocode-flags
    location: string                                       # Place name query to geocode immediately
]

# Reverse-geocode coordinates in a CSV column to nearest city
export extern "qsv geocode reverse" [
    ...qsv-geocode-flags
    column: string@qsv-headers.name                        # Coordinate `(lat, lon)` column
    input?: path                                           # Input CSV file
]

# Reverse-geocode a single coordinate from the CLI
export extern "qsv geocode reversenow" [
    ...qsv-geocode-flags
    location: string                                       # Coordinate string `lat, lon`
]

# Enrich ISO-3166 country codes in a CSV column
export extern "qsv geocode countryinfo" [
    ...qsv-geocode-flags
    column: string@qsv-headers.name                        # ISO country code column
    input?: path                                           # Input CSV file
]

# Look up country metadata for a single country code
export extern "qsv geocode countryinfonow" [
    ...qsv-geocode-flags
    location: string                                       # ISO country code
]

# Geolocate IP addresses in a CSV column
export extern "qsv geocode iplookup" [
    ...qsv-geocode-flags
    column: string@qsv-headers.name                        # IP address or URL column
    input?: path                                           # Input CSV file
]

# Geolocate a single IP address from the CLI
export extern "qsv geocode iplookupnow" [
    ...qsv-geocode-flags
    location: string                                       # IP address or URL
]

# Geocode a CSV column via the OpenCage API
export extern "qsv geocode opencage" [
    ...qsv-geocode-flags
    column: string@qsv-headers.name                        # Address/coordinate column
    input?: path                                           # Input CSV file
]

# Geocode a single query via the OpenCage API
export extern "qsv geocode opencagenow" [
    ...qsv-geocode-flags
    location: string                                       # Address or coordinate query
]

# Geocode NYC addresses via NYC Planning Geoclient
export extern "qsv geocode geoclient" [
    ...qsv-geocode-flags
    column: string@qsv-headers.name                        # NYC address column
    input?: path                                           # Input CSV file
]

# Geocode a single NYC address via Geoclient
export extern "qsv geocode geoclientnow" [
    ...qsv-geocode-flags
    location: string                                       # NYC address string
]

# Geocode US addresses via the US Census Geocoder
export extern "qsv geocode census" [
    ...qsv-geocode-flags
    column: string@qsv-headers.name                        # US street address column
    input?: path                                           # Input CSV file
]

# Geocode a single US street address via US Census
export extern "qsv geocode censusnow" [
    ...qsv-geocode-flags
    location: string                                       # US street address
]

# Load a custom Geonames index file
export extern "qsv geocode index-load" [
    ...qsv-geocode-flags
    index_file: path                                       # Geonames `.rkyv` index file to load
]

# Check local Geonames index status and freshness
export extern "qsv geocode index-check" [
    ...qsv-geocode-flags
]

# Download or rebuild the local Geonames cities index
export extern "qsv geocode index-update" [
    ...qsv-geocode-flags
]

# Reset the local Geonames index to default
export extern "qsv geocode index-reset" [
    ...qsv-geocode-flags
]

# Clear persistent geocoding disk cache
export extern "qsv geocode cache-clear" [
    ...qsv-geocode-flags
]

# Prune expired or old geocoding cache entries
export extern "qsv geocode cache-prune" [
    ...qsv-geocode-flags
]

# Display geocoding disk cache statistics
export extern "qsv geocode cache-info" [
    ...qsv-geocode-flags
]

# Shared options for `qsv get`
type qsv-get-flags = (
    --help(-h)                                             # Display help for qsv get
    --name: string                                         # Logical cache name (the `dc:` handle) for the fetched entry
    --ttl: int                                             # Per-entry time-to-live in seconds
    --refresh: string                                      # Revalidation policy for `dc:` use: on-stale, always or never
    --compress: string                                     # Transparent blob compression: zstd or none
    --force                                                # Re-fetch even if a fresh cached copy exists
    --sample: int                                          # PREVIEW: stream the first N data records of <source> to stdout (or the --output file) WITHOUT ca
    --offset: int                                          # PREVIEW: skip ~<mb> megabytes (via an HTTP Range request) before sampling, realigning to the nex
    --random                                               # PREVIEW: random (reservoir) sampling
    --cloud-opt*: string                                   # Extra cloud object-store config as a `key=value` pair (repeatable), e.g
    --ckan-api: string                                     # CKAN Action API base URL
    --ckan-token: path                                     # CKAN API token
    --timeout: int                                         # HTTP timeout in seconds
    --older-than: string                                   # For cache-prune: remove entries older than this age
    --json                                                 # For cache-list/cache-info: output JSON instead of a table
    --verify                                               # For cache-list: recompute each cached blob's BLAKE3 and report OK/FAIL per name (exits non-zero 
    --cache-dir: directory                                 # The qsv cache directory
    --output(-o): path                                     # For a single <source> (or cache-fetch <name>), write the (decompressed) data to <file> (use `-` 
    --quiet(-q)                                            # Do not print progress/summary messages to stderr
)

# Fetch and cache tabular datasets from HTTP, S3, GCS, Azure, CKAN, or SFTP
export extern "qsv get" [
    ...qsv-get-flags
    ...sources: string                                     # Source URLs or URIs to fetch
]

# List cached datasets in the qsv get disk cache
export extern "qsv get cache-list" [
    ...qsv-get-flags
]

# Show qsv get disk cache directory and size statistics
export extern "qsv get cache-info" [
    ...qsv-get-flags
]

# Emit a cached dataset by name
export extern "qsv get cache-fetch" [
    ...qsv-get-flags
    name: string                                           # Cached dataset entry name
]

# Remove all entries from the qsv get disk cache
export extern "qsv get cache-clear" [
    ...qsv-get-flags
]

# Prune qsv get cache entries older than --older-than
export extern "qsv get cache-prune" [
    ...qsv-get-flags
]

# Update TTL for a cached dataset
export extern "qsv get cache-set-ttl" [
    ...qsv-get-flags
    name: string                                           # Cached dataset entry name
]

# Update refresh policy for a cached dataset
export extern "qsv get cache-set-policy" [
    ...qsv-get-flags
    name: string                                           # Cached dataset entry name
]

# Shared options for `qsv luau`
type qsv-luau-flags = (
    ...qsv-common-flags
    --no-globals(-g)                                       # Don't create Luau global variables for each column, only `col`
    --colindex                                             # Create a 1-based column index
    --remap(-r)                                            # Only the listed new columns are written to the output CSV
    --begin(-B): string                                    # Luau script/file to execute in the BEGINning, before processing the CSV with the main-script
    --end(-E): string                                      # Luau script/file to execute at the END, after processing the CSV with the main-script
    --max-errors: int                                      # The maximum number of errors to tolerate before aborting
    --timeout: int                                         # Timeout for downloading lookup_tables using the qsv_register_lookup() helper function
    --ckan-api: string                                     # The URL of the CKAN API to use for downloading lookup_table resources using the qsv_register_loo
    --ckan-token: path                                     # The CKAN API token to use
    --cache-dir: directory                                 # The directory to use for caching downloaded lookup_table resources using the qsv_register_lookup
    --progressbar(-p)                                      # Show progress bars
)

# Run qsv luau
export extern "qsv luau" [
    --help(-h)                                             # Display help for qsv luau
]

# Compute new CSV column(s) per row with embedded Luau
export extern "qsv luau map" [
    ...qsv-luau-flags
    col_or_script: string                                  # New column name(s) (or script/file when `-n` is set)
    script_or_input?: path                                 # Luau script expression/file (or CSV input when `-n` is set)
    input?: path                                           # Input CSV file
]

# Filter CSV rows using an embedded Luau expression
export extern "qsv luau filter" [
    ...qsv-luau-flags
    main_script: string                                    # Luau boolean filter expression or `file:...` script
    input?: path                                           # Input CSV file
]

# Shared options for `qsv pro`
type qsv-pro-flags = (
    --help(-h)                                             # Display help for qsv pro
)

# Interact with the qsv pro API
export extern "qsv pro" [
    --help(-h)                                             # Display help for qsv pro
]

# Open CSV file in qsv pro Lens
export extern "qsv pro lens" [
    ...qsv-pro-flags
    input?: path                                           # CSV file to open in qsv pro Lens
]

# Interact with qsv pro Workflow API
export extern "qsv pro workflow" [
    ...qsv-pro-flags
    input?: path                                           # CSV file or workflow target
]

# Shared options for `qsv py`
type qsv-py-flags = (
    ...qsv-common-flags
    --helper(-f): path                                     # File containing Python code that's loaded into the qsv_uh Python module
    --batch(-b): int                                       # The number of rows per batch to process before releasing memory and reattaching to the Python in
    --progressbar(-p)                                      # Show progress bars
)

# Run qsv py
export extern "qsv py(python)" [
    --help(-h)                                             # Display help for qsv py
]

# Evaluate a Python expression per CSV row to add a column
export extern "qsv py map" [
    ...qsv-py-flags
    col_or_expr: string                                    # New column name (or Python expression when `-n` is set)
    expr_or_input?: path                                   # Python expression (or CSV input when `-n` is set)
    input?: path                                           # Input CSV file
]

# Filter CSV rows where a Python expression is truthy
export extern "qsv py filter" [
    ...qsv-py-flags
    expression: string                                     # Python boolean expression evaluated per row
    input?: path                                           # Input CSV file
]

# Evaluate a Python expression per CSV row to add a column
export extern "qsv python map" [
    ...qsv-py-flags
    col_or_expr: string                                    # New column name (or Python expression when `-n` is set)
    expr_or_input?: path                                   # Python expression (or CSV input when `-n` is set)
    input?: path                                           # Input CSV file
]

# Filter CSV rows where a Python expression is truthy
export extern "qsv python filter" [
    ...qsv-py-flags
    expression: string                                     # Python boolean expression evaluated per row
    input?: path                                           # Input CSV file
]

# Shared options for `qsv snappy`
type qsv-snappy-flags = (
    --help(-h)                                             # Display help for qsv snappy
    --user-agent: string                                   # Specify custom user agent to use when the input is a URL
    --timeout: int                                         # Timeout for downloading URLs in seconds
    --output(-o): path                                     # Write output to <output> instead of stdout
    --jobs(-j): int                                        # The number of jobs to run in parallel when compressing
    --quiet(-q)                                            # Suppress status messages to stderr
    --progressbar(-p)                                      # Show download progress bars
)

# Compress/decompress data using the Snappy algorithm
export extern "qsv snappy" [
    --help(-h)                                             # Display help for qsv snappy
]

# Compress input stream using the Snappy framing format (.sz)
export extern "qsv snappy compress" [
    ...qsv-snappy-flags
    input?: path                                           # Input file to compress with framing Snappy
]

# Decompress a Snappy-compressed `.sz` file
export extern "qsv snappy decompress" [
    ...qsv-snappy-flags
    input?: path                                           # Snappy `.sz` file to decompress
]

# Quickly check whether input starts with a Snappy header
export extern "qsv snappy check" [
    ...qsv-snappy-flags
    input?: path                                           # File to inspect for a Snappy framing header
]

# Validate all CRC checksums of a Snappy `.sz` stream
export extern "qsv snappy validate" [
    ...qsv-snappy-flags
    input?: path                                           # Snappy `.sz` file to integrity-check
]

# Shared options for `qsv to`
type qsv-to-flags = (
    ...qsv-delim-flags
    --print-package(-k)                                    # Print statistics as datapackage, by default will print field summary
    --dump(-u)                                             # Create database dump file for use with `psql` or `sqlite3` command line tools (postgres/sqlite o
    --stats(-a)                                            # Produce extra statistics about the data beyond just type guessing
    --stats-csv(-c): path                                  # Output stats as CSV to specified file
    --quiet(-q)                                            # Do not print out field summary
    --schema(-s): path                                     # The schema to load the data into
    --infer-len: int                                       # The number of rows to use for schema inference (parquet only)
    --try-parse-dates                                      # Attempt to parse date/datetime columns with polars' date inference logic
    --drop(-d)                                             # Drop tables before loading new data into them (postgres/sqlite only)
    --evolve(-e)                                           # If loading into existing db, alter existing tables so that new data will load
    --pipe(-i)                                             # Adjust output format for piped data (omits row counts and field format columns)
    --table(-t): string                                    # Use this as the table/sheet/file name (postgres/sqlite/xlsx/ods/parquet)
    --separator(-p): string                                # For xlsx, use this character to help truncate xlsx sheet names
    --compression: string@$QSV_PARQUET_COMPRESSIONS        # Parquet compression codec (parquet only)
    --compress-level: int                                  # Compression level (parquet only)
    --all-strings(-A)                                      # Convert all fields to strings
    --jobs(-j): int                                        # The number of jobs to run in parallel
)

# Run qsv to
export extern "qsv to" [
    --help(-h)                                             # Display help for qsv to
]

# Convert CSV files to Apache Parquet
export extern "qsv to parquet" [
    ...qsv-to-flags
    destination: directory                                 # Output directory for generated `.parquet` files
    ...inputs: path                                        # CSV files, directory, or `.infile-list`
]

# Load CSV files into PostgreSQL
export extern "qsv to postgres" [
    ...qsv-to-flags
    destination: string                                    # PostgreSQL connection URI, `env=VAR`, or dump file
    ...inputs: path                                        # CSV files to load
]

# Load CSV files into a SQLite database
export extern "qsv to sqlite" [
    ...qsv-to-flags
    destination: path                                      # Target SQLite `.db`/`.sqlite` file
    ...inputs: path                                        # CSV files to load
]

# Export CSV files into an Excel `.xlsx` workbook
export extern "qsv to xlsx" [
    ...qsv-to-flags
    destination: path                                      # Output Excel `.xlsx` workbook
    ...inputs: path                                        # CSV files (each becomes a worksheet)
]

# Export CSV files into an OpenDocument `.ods` workbook
export extern "qsv to ods" [
    ...qsv-to-flags
    destination: path                                      # Output OpenDocument `.ods` spreadsheet
    ...inputs: path                                        # CSV files (each becomes a sheet)
]

# Generate a Frictionless Data Package descriptor
export extern "qsv to datapackage" [
    ...qsv-to-flags
    destination: path                                      # Output Frictionless `datapackage.json` path
    ...inputs: path                                        # CSV files to describe
]

# Shared options for `qsv viz`
type qsv-viz-flags = (
    ...qsv-common-flags
    --x(-x): qsv-selection                                 # Column for the x-axis / category / bin / group
    --y(-y): qsv-selection                                 # Column for the y-axis / value
    --z(-z): qsv-selection                                 # The z column: a heatmap pivot value (with --x and --y), or the third numeric axis for scatter3d
    --cols: qsv-selection                                  # Columns to use
    --series: qsv-selection                                # Column to split into multiple series (one trace per distinct value)
    --color: qsv-selection                                 # For scatter/scatter3d/ternary/map/geo: a numeric column to encode as marker color (a continuous 
    --size: qsv-selection                                  # For scatter/scatter3d/ternary/map/geo: a numeric column to encode as marker size, producing a bu
    --donut                                                # Render a pie chart as a donut (with a center hole)
    --area                                                 # For funnel: draw a funnel area, whose stacked sections are sized by each stage's share of the to
    --degrees                                              # For barpolar: read --x as an angle in degrees (0 = north, clockwise) and draw each bar at that a
    --ohlc-open: qsv-selection                             # Open-price column for candlestick/ohlc charts
    --high: qsv-selection                                  # High-price column for candlestick/ohlc charts
    --low: qsv-selection                                   # Low-price column for candlestick/ohlc charts
    --close: qsv-selection                                 # Close-price column for candlestick/ohlc charts
    --source: qsv-selection                                # Source node column for a sankey diagram
    --target: qsv-selection                                # Target node column for a sankey diagram
    --value: qsv-selection                                 # Flow value column for a sankey diagram
    --sankey-value-order                                   # Order sankey nodes by total flow (largest at the top of each column) instead of plotly's default
    --bins: int                                            # Number of bins
    --agg: string                                          # How to combine values
    --box-points: string                                   # Which sample points to draw alongside a box or violin
    --lat: qsv-selection                                   # Latitude column for a map (decimal degrees, -90 to 90)
    --lon: qsv-selection                                   # Longitude column for a map (decimal degrees, -180 to 180)
    --text: qsv-selection                                  # Column whose value labels each point on hover
    --density                                              # Render a density heatmap (DensityMap) instead of points
    --style: string                                        # MapLibre basemap style
    --projection: string                                   # Map projection for `viz geo`
    --locations: qsv-selection                             # Column holding the region key for each row (an ISO-3 country code, a 2-letter US state code, a c
    --location-mode: string                                # How --locations values are matched to regions
    --color-scale: string                                  # Colorscale for the region fill
    --map                                                  # Render on a MapLibre tile basemap (a ChoroplethMap) instead of the default projection basemap
    --geojson: string                                      # Custom region polygons: a local file path, an http(s) URL to a GeoJSON FeatureCollection, or a s
    --feature-id-key: string                               # Property path in each GeoJSON feature whose value matches an entry in the locations column, or t
    --feature-name-key: string                             # GeoJSON property path whose value is shown as the human-readable region label in choropleth hove
    --check-geojson-key                                    # Diagnostic mode
    --denominator-key: string                              # GeoJSON property path holding each region's DENOMINATOR (e.g
    --denominator-unit: string                             # Unit the denominator values are IN, so qsv can convert and name them
    --denominator: qsv-selection                           # Column holding each region's DENOMINATOR, as an alternative to reading it from the GeoJSON
    --geocode                                              # Derive the region codes with qsv's geocode engine (needs a build with the geocode feature): eith
    --geocode-country: qsv-selection                       # Column holding each row's expected country, as an ISO-3166-1 alpha-2 code (e.g
    --geocode-admin1: qsv-selection                        # Column holding each row's expected admin1 (state/province), either as a qualified Geonames code 
    --region-state: qsv-selection                          # Column holding each row's state, for a --locations column of county NAMES rather than codes
    --no-snap                                              # For point-in-polygon binning: do not snap at all - drop every point that falls outside every reg
    --snap-max-dist: float                                 # For point-in-polygon binning: the farthest (in km, an equirectangular approximation) an outside 
    --max-charts: int                                      # Maximum number of panels in the Data Schematic
    --grid-cols: int                                       # Number of columns in the Data Schematic grid for the per-column distribution panels
    --preview-threshold: int                               # Row threshold for the interactive data viewer drawer of HTML dashboards
    --tour-steps: int                                      # How many chart panels the guided tour of a `smart` HTML dashboard spotlights
    --heatmap-density: int                                 # For the `viz smart` map panel: at or above <n> mappable points, draw the core as a density heatm
    --cluster: string                                      # For the `viz smart` map panel: whether to offer an in-map "Clusters/Points" toggle that collapse
    --photos                                               # For the `viz smart` map panel: when a column holds image URLs (detected from the stats cache), e
    --limit: int                                           # Top-N categories per frequency bar chart
    --no-nulls                                             # Omit the "(NULL)" bar (empty cells) from frequency bar charts
    --no-other                                             # Omit the "Other (N)" aggregate bar from frequency bar charts
    --smarter                                              # Before building the Data Schematic, run `qsv moarstats --advanced` to enrich the stats cache wit
    --hierarchy-style: string                              # For `smart`, the chart used for the categorical part-to-whole hierarchy panel (built when 2+ low
    --no-parcoords                                         # Don't add the parallel-coordinates panel, which `smart` otherwise draws when 3 or more numeric c
    --dictionary: path                                     # Use a describegpt Data Dictionary to guide panel selection from each field's semantic role/conce
    --dictionary-context: path                             # Path to a file with extra context about the dataset (a glossary, README, data dictionary, PDF, e
    --tour-audience: string                                # Who the guided Tour should talk to
    --dict-info                                            # When a usable Data Dictionary is available (per --dictionary), add a "Data Schematic" link benea
    --dataset-pid: string                                  # A persistent identifier (PID) for the dataset - typically a full URL such as a DOI (https://doi
    --no-daemon-bridge                                     # Leave out the qsv-clientd bridge script
    --bivariate                                            # Add two pairwise-association overview panels driven by `qsv moarstats --bivariate`: a normalized
    --log-scale: string                                    # Use a logarithmic y-axis for panels with a high dynamic range: frequency bar panels whose talles
    --violin: string                                       # Draw distribution panels as violins (a box plot wrapped in a KDE density silhouette - a strict s
    --title: string                                        # Chart title
    --x-title: string                                      # X-axis title
    --y-title: string                                      # Y-axis title
    --y-range: string                                      # Fix the y-axis to an explicit min:max range (two colon- separated numbers, e.g
    --rangeslider                                          # Add a draggable range-slider (a navigator strip) under the x-axis for panning and zooming
    --slider: string                                       # Animate the chart over a column: each distinct value of the given column becomes an animation fr
    --slider-speed: int                                    # Milliseconds each animation frame is shown while playing
    --slider-cumulative                                    # Accumulate rows across frames: frame N includes every row whose --slider value is at or below th
    --annotation: string                                   # Caption note drawn at the bottom of the plot (e.g
    --theme: string                                        # Plotly theme that drives the chart's overall look (background, fonts, axis styling)
    --language: string                                     # Render the Data Schematic UI in this language
    --width: int                                           # Image width in pixels for static export
    --height: int                                          # Image height in pixels for static export
    --scale: float                                         # Image scale factor (static export)
    --open                                                 # Open the generated chart in the default browser/viewer
)

# Run qsv viz
export extern "qsv viz" [
    --help(-h)                                             # Display help for qsv viz
]

# Generate interactive Plotly Auto-recommended Plotly dashboard/chart from dataset schema
export extern "qsv viz smart" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Bar chart
export extern "qsv viz bar" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Line chart
export extern "qsv viz line" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly 2D scatter plot
export extern "qsv viz scatter" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly 3D scatter plot
export extern "qsv viz scatter3d" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Distribution histogram
export extern "qsv viz histogram" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Box-and-whisker quantile plot
export extern "qsv viz box" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Violin kernel-density plot
export extern "qsv viz violin" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Pie / donut chart
export extern "qsv viz pie" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Funnel conversion chart
export extern "qsv viz funnel" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly 2D matrix heatmap
export extern "qsv viz heatmap" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly 2D contour density plot
export extern "qsv viz contour" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Financial OHLC candlestick chart
export extern "qsv viz candlestick" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Financial OHLC tick chart
export extern "qsv viz ohlc" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Sankey flow diagram
export extern "qsv viz sankey" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Polar radar / spider chart
export extern "qsv viz radar" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Polar wind-rose / bar chart
export extern "qsv viz barpolar" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Ternary 3-component simplex plot
export extern "qsv viz ternary" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Tile map scatter/density visualization
export extern "qsv viz map" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Projection-based geographic scatter/line map
export extern "qsv viz geo" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Choropleth regional shaded map
export extern "qsv viz choropleth" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Hierarchical nested treemap
export extern "qsv viz treemap" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Hierarchical radial sunburst chart
export extern "qsv viz sunburst" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Hierarchical icicle partition chart
export extern "qsv viz icicle" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Scatter plot matrix (SPLOM)
export extern "qsv viz splom" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Parallel categories categorical flow plot
export extern "qsv viz parcats" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Generate interactive Plotly Parallel coordinates multivariate plot
export extern "qsv viz parcoords" [
    ...qsv-viz-flags
    input: path                                            # Input CSV file to visualize
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
