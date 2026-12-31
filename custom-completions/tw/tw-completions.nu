# Completions for tw / tabiew (https://github.com/shshemi/tabiew).

const TW_FORMATS = {
    dsv: "Delimiter-separated values"
    csv: "Comma-separated values"
    tsv: "Tab-separated values"
    parquet: "Apache Parquet columnar format"
    jsonl: "JSON Lines (newline-delimited JSON)"
    json: "JSON array or records"
    arrow: "Apache Arrow IPC format"
    fwf: "Fixed-width text format"
    sqlite: "SQLite database file"
    excel: "Excel workbook (.xlsx, .xls, .ods)"
    logfmt: "Logfmt key=value log records"
    avro: "Apache Avro format"
    html: "HTML document tables"
    markdown: "Markdown document tables"
}

const TW_INFER_TYPES = {
    all: "Infer all supported data types"
    int: "Infer integer columns"
    float: "Infer floating-point columns"
    boolean: "Infer boolean columns"
    date: "Infer calendar date columns"
    datetime: "Infer date-time timestamp columns"
}

@refresh once
def tw-separators []: nothing -> table<value: string, description: string> {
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
def tw-quote-chars []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ['"' "Double quote (default)"]
        ["'" "Single quote"]
    ]
}

# Space-separated list of inferred column types (`int float date`)
type tw-type-vec = [first: string@$TW_INFER_TYPES (" " rest: string@$TW_INFER_TYPES)*]

# Target instance options for `tw ctl` commands
type tw-ctl-target = (
    (--pid: int@processes)                                        # Target tabiew instance process ID (see `tw ctl ps`)
    --help(-h)                                                    # Print help information
)

# Lightweight TUI for viewing and querying tabular data (CSV, Parquet, Arrow, SQLite, JSON, Excel)
@at-most-one [--infer-types --no-type-inference]
@example "Open one or more files, detecting the format based on the file extension" "tw <path_to_file1> <path_to_file2>"
@example "Open a file, overriding the format detection" "tw <path_to_file> -f <csv_tsv_parquet_sqlite_excel>"
@example "Open a delimiter-separated file with a custom separator" "tw <path_to_file_csv> --separator '<value>'"
@example "Open a delimiter-separated file without a header row" "tw <path_to_file_csv> --no-header"
@example "Open files with identical columns and concatenate them vertically into a single table" "tw --multiparts <path_to_part1_csv> <path_to_part2_csv>"
export extern tw [
    --multiparts: ...path                                         # Open and concatenate multiple files vertically
    --format(-f): string@$TW_FORMATS                              # Input file format (inferred from extension by default)
    --sqlite-key: string                                          # Encryption key for SQLite databases
    --no-header                                                   # Input does not contain a header row
    --ignore-errors                                               # Ignore parsing errors while loading
    --separator: string@tw-separators.value                       # Field separator character for DSV files (default `,`)
    --quote-char: string@tw-quote-chars.value                     # Quote character for DSV fields (default `"`)
    --widths: list<int>                                           # Comma-separated column widths for FWF files
    --separator-length: int                                       # Separator width in characters for FWF files
    --no-flexible-width                                           # Enforce strict column width restrictions for FWF files
    --truncate-ragged-lines                                       # Truncate lines exceeding header column count
    --infer-types: tw-type-vec                                    # Space-separated types to infer for text files
    --no-type-inference                                           # Disable automatic column type inference
    --max-rows: int                                               # Maximum number of rows to load from input
    --help(-h)                                                    # Print help information
    --version(-V)                                                 # Print version information
    ...sources: path                                              # Path(s) to tabular file(s) to open
]

# Control a running tabiew instance over IPC
export extern "tw ctl" [
    --help(-h)                                                    # Print help information
]

# List running tabiew instances
export extern "tw ctl ps" [
    --help(-h)                                                    # Print help information
]

# Open a new tab in a running tabiew instance with a SQL query
export extern "tw ctl sql" [
    ...tw-ctl-target
    query: string                                                 # SQL query to run
]

# Print loaded tables and column schemas of a tabiew instance as JSON
export extern "tw ctl schema" [
    ...tw-ctl-target
]

# Print open tabs and view stacks of a tabiew instance as JSON
export extern "tw ctl tabs" [
    ...tw-ctl-target
]

# Switch the active tab of a running tabiew instance
export extern "tw ctl tab-switch" [
    ...tw-ctl-target
    (--tab-idx: int)                                              # 0-based index of the tab to activate
]

# Close a tab in a running tabiew instance
export extern "tw ctl rm-tab" [
    ...tw-ctl-target
    (--tab-idx: int)                                              # 0-based index of the tab to close
]

# Move the cursor to a 0-based row index in the current table
export extern "tw ctl row-select" [
    ...tw-ctl-target
    (--row-idx: int)                                              # 0-based row index to select
]

# Print rows from the current table of a tabiew instance as JSON
export extern "tw ctl rows" [
    ...tw-ctl-target
    --offset: int                                                 # 0-based index of the first row to print
    --count: int                                                  # Number of rows to print
]

# Filter the current table using a SQL WHERE condition
export extern "tw ctl filter" [
    ...tw-ctl-target
    filter: string                                                # SQL WHERE clause condition
]

# Project columns or expressions from the current table
export extern "tw ctl select" [
    ...tw-ctl-target
    columns: string                                               # Comma-separated SQL SELECT columns or expressions
]

# Order the current table using a SQL ORDER BY clause
export extern "tw ctl order" [
    ...tw-ctl-target
    order_by: string                                              # Comma-separated SQL ORDER BY columns
]

# Load a file into a running tabiew instance as a new table
export extern "tw ctl import" [
    --help(-h)                                                    # Print help information
]

# Import a CSV/DSV file into a running tabiew instance
export extern "tw ctl import csv" [
    ...tw-ctl-target
    --separator: string@tw-separators.value                       # Field separator character (default `,`)
    --quote-char: string@tw-quote-chars.value                     # Field quote character (default `"`)
    --no-header                                                   # Input does not contain a header row
    --ignore-errors                                               # Ignore parsing errors while loading
    --truncate-ragged-lines                                       # Truncate ragged lines while reading
    --max-rows: int                                               # Limit number of rows loaded
    source: path                                                  # Path or URL of CSV/DSV file to import
]

# Import a Parquet file into a running tabiew instance
export extern "tw ctl import parquet" [
    ...tw-ctl-target
    --max-rows: int                                               # Limit number of rows loaded
    source: path                                                  # Path or URL of Parquet file to import
]

# Import a JSON file into a running tabiew instance
export extern "tw ctl import json" [
    ...tw-ctl-target
    --ignore-errors                                               # Ignore parsing errors while loading
    --max-rows: int                                               # Limit number of rows loaded
    source: path                                                  # Path or URL of JSON file to import
]

# Import a JSON Lines file into a running tabiew instance
export extern "tw ctl import jsonl" [
    ...tw-ctl-target
    --ignore-errors                                               # Ignore parsing errors while loading
    --max-rows: int                                               # Limit number of rows loaded
    source: path                                                  # Path or URL of JSONL file to import
]

# Import an Arrow IPC file into a running tabiew instance
export extern "tw ctl import arrow" [
    ...tw-ctl-target
    --max-rows: int                                               # Limit number of rows loaded
    source: path                                                  # Path or URL of Arrow file to import
]

# Import an Avro file into a running tabiew instance
export extern "tw ctl import avro" [
    ...tw-ctl-target
    --max-rows: int                                               # Limit number of rows loaded
    source: path                                                  # Path or URL of Avro file to import
]

# Import a fixed-width (FWF) file into a running tabiew instance
export extern "tw ctl import fwf" [
    ...tw-ctl-target
    --widths: list<int>                                           # Comma-separated column widths
    --separator-length: int                                       # Separator length in characters
    --no-flexible-width                                           # Enforce strict column width restrictions
    --no-header                                                   # Input does not contain a header row
    source: path                                                  # Path or URL of FWF file to import
]

# Import a SQLite database into a running tabiew instance
export extern "tw ctl import sqlite" [
    ...tw-ctl-target
    --sqlite-key: string                                          # SQLite encryption key (if required)
    source: path                                                  # Path or URL of SQLite file to import
]

# Import an Excel workbook into a running tabiew instance
export extern "tw ctl import excel" [
    ...tw-ctl-target
    source: path                                                  # Path or URL of Excel workbook to import
]

# Import a logfmt file into a running tabiew instance
export extern "tw ctl import logfmt" [
    ...tw-ctl-target
    source: path                                                  # Path or URL of logfmt file to import
]

# Import HTML tables into a running tabiew instance
export extern "tw ctl import html" [
    ...tw-ctl-target
    source: path                                                  # Path or URL of HTML file to import
]

# Import Markdown tables into a running tabiew instance
export extern "tw ctl import markdown" [
    ...tw-ctl-target
    source: path                                                  # Path or URL of Markdown file to import
]

# Save the current table of a running tabiew instance to a file
export extern "tw ctl export" [
    --help(-h)                                                    # Print help information
]

# Save current table as a CSV/DSV file
export extern "tw ctl export csv" [
    ...tw-ctl-target
    --separator: string@tw-separators.value                       # Field separator character (default `,`)
    --quote-char: string@tw-quote-chars.value                     # Field quote character (default `"`)
    --no-header                                                   # Do not write a header row
    path: path                                                    # Output CSV/DSV path
]

# Save current table as a TSV file
export extern "tw ctl export tsv" [
    ...tw-ctl-target
    --quote-char: string@tw-quote-chars.value                     # Field quote character (default `"`)
    --no-header                                                   # Do not write a header row
    path: path                                                    # Output TSV path
]

# Save current table as a JSON file
export extern "tw ctl export json" [
    ...tw-ctl-target
    path: path                                                    # Output JSON path
]

# Save current table as a JSON Lines file
export extern "tw ctl export jsonl" [
    ...tw-ctl-target
    path: path                                                    # Output JSONL path
]

# Save current table as a Parquet file
export extern "tw ctl export parquet" [
    ...tw-ctl-target
    path: path                                                    # Output Parquet path
]

# Save current table as an Arrow IPC file
export extern "tw ctl export arrow" [
    ...tw-ctl-target
    path: path                                                    # Output Arrow path
]

# Save current table as an Avro file
export extern "tw ctl export avro" [
    ...tw-ctl-target
    path: path                                                    # Output Avro path
]

# Save current table as a Markdown table file
export extern "tw ctl export markdown" [
    ...tw-ctl-target
    path: path                                                    # Output Markdown path
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
