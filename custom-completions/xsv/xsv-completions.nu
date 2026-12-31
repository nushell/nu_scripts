# Completions for xsv (https://github.com/BurntSushi/xsv).

@refresh once
def xsv-delimiters []: nothing -> table<value: string, description: string> {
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

@refresh once
def xsv-quote-chars []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ['"' "Double quote (default)"]
        ["'" "Single quote"]
    ]
}

def xsv-read-headers [raw_path: any, delimiter?: string, no_headers: bool = false]: nothing -> table<name: string, description: string> {
    if $no_headers or ($raw_path == null) { return [] }
    let raw = ($raw_path | into string)
    if ($raw == "-") or ($raw | is-empty) { return [] }
    let p = ($raw | path expand)
    if not ($p | path exists) or (($p | path type) != "file") { return [] }
    let hdr = (try { open --raw $p | lines | first } catch { return [] })
    if ($hdr | is-empty) { return [] }

    let sep = if ($delimiter != null) {
        $delimiter | str replace -a '\t' "\t"
    } else if ($raw | str ends-with ".tsv") or ($raw | str ends-with ".tab") or (($hdr | str contains "\t") and not ($hdr | str contains ",")) {
        "\t"
    } else {
        ","
    }

    $hdr | split row $sep | enumerate | each {|it|
        let clean = ($it.item | str trim | str trim -c '"')
        {name: $clean, description: $"Column (($it.index + 1))"}
    } | where ($it.name | is-not-empty)
}

def xsv-headers [
    input?: path
    --delimiter(-d): string
    --no-headers(-n)
]: nothing -> table<name: string, description: string> {
    xsv-read-headers $input $delimiter $no_headers
}

def xsv-headers-left [
    input1?: path
    --delimiter(-d): string
    --no-headers(-n)
]: nothing -> table<name: string, description: string> {
    xsv-read-headers $input1 $delimiter $no_headers
}

def xsv-headers-right [
    input2?: path
    --delimiter(-d): string
    --no-headers(-n)
]: nothing -> table<name: string, description: string> {
    xsv-read-headers $input2 $delimiter $no_headers
}

# Single column selector or range (`1`, `1-4`, `3-`, `-2`, `col`, `col1-col4`, `col[2]`)
type xsv-col-item = [
    col: string@xsv-headers.name ("[" dup: int "]")? ("-" (end: string@xsv-headers.name ("[" end_dup: int "]")?)?)?
] | [
    "-" end: string@xsv-headers.name ("[" end_dup: int "]")?
]

# Column selection list with optional `!` inversion (`col1,col2`, `!1-3`, `a-d`)
type xsv-selection = [
    ("!")? first: xsv-col-item ("," rest: xsv-col-item)*
]

# Left-table join key selector for `xsv join`
type xsv-join-item-left = [
    col: string@xsv-headers-left.name ("[" dup: int "]")? ("-" (end: string@xsv-headers-left.name ("[" end_dup: int "]")?)?)?
] | [
    "-" end: string@xsv-headers-left.name ("[" end_dup: int "]")?
]

# Left-table join key selection
type xsv-join-left = [
    ("!")? first: xsv-join-item-left ("," rest: xsv-join-item-left)*
]

# Right-table join key selector for `xsv join`
type xsv-join-item-right = [
    col: string@xsv-headers-right.name ("[" dup: int "]")? ("-" (end: string@xsv-headers-right.name ("[" end_dup: int "]")?)?)?
] | [
    "-" end: string@xsv-headers-right.name ("[" end_dup: int "]")?
]

# Right-table join key selection
type xsv-join-right = [
    ("!")? first: xsv-join-item-right ("," rest: xsv-join-item-right)*
]

# Shared delimiter and help flags
type xsv-delim-flags = (
    --delimiter(-d): string@xsv-delimiters.value                  # Field delimiter for reading CSV data (default `,`)
    --help(-h)                                                    # Display help for this xsv command
)

# Shared output and delimiter flags
type xsv-output-flags = (
    ...xsv-delim-flags
    --output(-o): path                                            # Write output to file instead of stdout
)

# Shared header and delimiter flags
type xsv-header-flags = (
    ...xsv-delim-flags
    --no-headers(-n)                                              # Do not interpret first row as column headers
)

# Common xsv options (`-d`, `-n`, `-o`, `-h`)
type xsv-common-flags = (
    ...xsv-output-flags
    --no-headers(-n)                                              # Do not interpret first row as column headers
)

# Fast CSV command-line toolkit written in Rust
export extern xsv [
    --list                                                        # List all available xsv commands
    --help(-h)                                                    # Display xsv help message
    --version                                                     # Print xsv version information and exit
]

# Concatenate CSV data by row or by column
export extern "xsv cat" [
    --help(-h)                                                    # Display help for xsv cat
]

# Concatenate CSV files vertically by row
export extern "xsv cat rows" [
    ...xsv-common-flags
    ...inputs: path                                               # CSV files to concatenate by row
]

# Concatenate CSV files horizontally by column
export extern "xsv cat columns" [
    ...xsv-common-flags
    --pad(-p)                                                     # Pad shorter inputs with empty fields so all rows appear
    ...inputs: path                                               # CSV files to concatenate by column
]

# Count records in CSV data
@example "Count the number of entries" "xsv count <path_to_file_csv>"
export extern "xsv count" [
    ...xsv-header-flags
    input?: path                                                  # CSV file to count records in
]

# Force all CSV records to have the same length
export extern "xsv fixlengths" [
    ...xsv-output-flags
    --length(-l): int                                             # Forcefully set length of each record (truncates or pads)
    input?: path                                                  # CSV file to normalize record lengths for
]

# Print flattened records with one labeled field per line
export extern "xsv flatten" [
    ...xsv-header-flags
    --condense(-c): int                                           # Limit displayed length of each field value
    --separator(-s): string                                       # Line separator written after each record (default `#`)
    input?: path                                                  # CSV file to flatten
]

# Reformat CSV output with custom delimiters, quoting, or line endings
export extern "xsv fmt" [
    ...xsv-output-flags
    --out-delimiter(-t): string@xsv-delimiters.value              # Field delimiter for writing CSV output (default `,`)
    --crlf                                                        # Use CRLF (`\r\n`) line endings in output
    --ascii                                                       # Use ASCII unit/record separators
    --quote: string@xsv-quote-chars.value                         # Quote character to use (default `"`)
    --quote-always                                                # Put quotes around every field value
    --escape: string                                              # Escape character for quotes
    input?: path                                                  # CSV file to reformat
]

# Build frequency tables for each column in CSV data
export extern "xsv frequency" [
    ...xsv-common-flags
    --select(-s): xsv-selection                                   # Subset of columns to compute frequencies for
    --limit(-l): int                                              # Limit to N most common items per column (0 = unlimited)
    --asc(-a)                                                     # Sort counts in ascending order instead of descending
    --no-nulls                                                    # Exclude empty/NULL values from frequency tables
    --jobs(-j): int                                               # Number of parallel worker jobs (0 = detected CPUs)
    input?: path                                                  # CSV file to analyze
]

# Show header names and 1-based column indices
@example "Inspect the headers of a file" "xsv headers <path_to_file_csv>"
export extern "xsv headers" [
    ...xsv-delim-flags
    --just-names(-j)                                              # Print header names only without column numbers
    --intersect                                                   # Show intersection of headers across all inputs
    ...inputs: path                                               # CSV file(s) to inspect headers from
]

# Display xsv usage help message
export extern "xsv help" [
    --help(-h)                                                    # Display help message
]

# Create a `.idx` random-access index for a CSV file
export extern "xsv index" [
    ...xsv-output-flags
    input: path                                                   # CSV file to index (stdin not supported)
]

# Read CSV data with non-standard quoting or escaping rules
export extern "xsv input" [
    ...xsv-output-flags
    --quote: string@xsv-quote-chars.value                         # Quote character to use when parsing (default `"`)
    --escape: string                                              # Escape character to use when parsing
    --no-quoting                                                  # Disable quote parsing completely
    input?: path                                                  # CSV file to read
]

# Relational join across two CSV datasets on selected key columns
@at-most-one [--left --right --full --cross]
@example "Join a column from one file to another" "xsv join --no-case <column1> <path_to_file1_csv> <column2> <path_to_file2_csv> | xsv table"
export extern "xsv join" [
    ...xsv-common-flags
    --no-case                                                     # Compare join keys case-insensitively
    --left                                                        # Perform a left outer join
    --right                                                       # Perform a right outer join
    --full                                                        # Perform a full outer join
    --cross                                                       # Perform a Cartesian cross join
    --nulls                                                       # Allow empty fields to match each other
    columns1: xsv-join-left                                       # Join key column(s) in first CSV input
    input1: path                                                  # First CSV input file (or `-` for stdin)
    columns2: xsv-join-right                                      # Join key column(s) in second CSV input
    input2: path                                                  # Second CSV input file (or `-` for stdin)
]

# Partition CSV rows into separate files by column value
export extern "xsv partition" [
    ...xsv-header-flags
    --filename: string                                            # Output filename template containing `{}` (default `{}.csv`)
    --prefix-length(-p): int                                      # Truncate partition key value to N bytes
    --drop                                                        # Drop the partition key column from output files
    column: xsv-col-item                                          # Column name or 1-based index to partition by
    outdir: directory                                             # Destination directory for partitioned CSV files
    input?: path                                                  # CSV file to partition
]

# Reverse the row order of CSV data
export extern "xsv reverse" [
    ...xsv-common-flags
    input?: path                                                  # CSV file whose rows should be reversed
]

# Uniformly sample random rows from CSV data
@example "Show 10 random entries" "xsv sample 10 <path_to_file_csv>"
export extern "xsv sample" [
    ...xsv-common-flags
    --seed: int                                                   # RNG seed for reproducible sampling
    sample_size: int                                              # Number of records to sample
    input?: path                                                  # CSV file to sample from
]

# Filter CSV rows matching a regular expression
export extern "xsv search" [
    ...xsv-common-flags
    --ignore-case(-i)                                             # Match regex case-insensitively
    --select(-s): xsv-selection                                   # Restrict regex search to selected columns
    --invert-match(-v)                                            # Emit only rows that do not match
    regex: string                                                 # Regular expression pattern to match
    input?: path                                                  # CSV file to search
]

# Select, reorder, duplicate, or drop CSV columns
@example "Select a few columns" "xsv select <column1_column2> <path_to_file_csv>"
export extern "xsv select" [
    ...xsv-common-flags
    selection: xsv-selection                                      # Column selection (`1,4`, `a-d`, `!1-2`, `Foo[2]`)
    input?: path                                                  # CSV file to select columns from
]

# Extract a contiguous slice of records by 0-based row index
@at-most-one [--end --len --index]
@at-most-one [--start --index]
export extern "xsv slice" [
    ...xsv-common-flags
    --start(-s): int                                              # 0-based starting record index
    --end(-e): int                                                # 0-based ending record index (exclusive)
    --len(-l): int                                                # Number of records to slice (alternative to --end)
    --index(-i): int                                              # Slice a single record at 0-based index
    input?: path                                                  # CSV file to slice
]

# Sort CSV records lexicographically or numerically
export extern "xsv sort" [
    ...xsv-common-flags
    --select(-s): xsv-selection                                   # Subset of key columns to sort by
    --numeric(-N)                                                 # Compare values numerically instead of lexicographically
    --reverse(-R)                                                 # Sort in descending/reverse order
    input?: path                                                  # CSV file to sort
]

# Split CSV data into fixed-size row chunks
export extern "xsv split" [
    ...xsv-header-flags
    --size(-s): int                                               # Number of records per chunk (default 500)
    --jobs(-j): int                                               # Number of parallel splitting jobs (0 = detected CPUs)
    --filename: string                                            # Output chunk filename template containing `{}`
    outdir: directory                                             # Destination directory for chunk files
    input?: path                                                  # CSV file to split
]

# Compute streaming and in-memory summary statistics per column
@example "Get an overview of the shape of entries" "xsv stats <path_to_file_csv> | xsv table"
export extern "xsv stats" [
    ...xsv-common-flags
    --select(-s): xsv-selection                                   # Subset of columns to compute statistics for
    --everything                                                  # Compute all available statistics
    --mode                                                        # Include mode (requires buffering in memory)
    --cardinality                                                 # Include distinct cardinality (requires memory)
    --median                                                      # Include median (requires buffering in memory)
    --nulls                                                       # Include NULLs in population size for mean/stddev
    --jobs(-j): int                                               # Number of parallel worker jobs (0 = detected CPUs)
    input?: path                                                  # CSV file to compute statistics on
]

# Format CSV rows into aligned fixed-width text columns
export extern "xsv table" [
    ...xsv-output-flags
    --width(-w): int                                              # Minimum width of each column (default 2)
    --pad(-p): int                                                # Minimum spaces between columns (default 2)
    --condense(-c): int                                           # Maximum characters displayed per cell
    input?: path                                                  # CSV file to align as a table
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
