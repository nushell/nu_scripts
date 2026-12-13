# Completions for vd and visidata (https://github.com/saulpw/visidata, v3.5).

const VD_BOOL = {options: {case_sensitive: false}, completions: {
    True: "Enable option"
    False: "Disable option"
}}

const VD_CONFIRM_MODES = {
    a: "Ask interactively before confirming"
    y: "Confirm automatically without prompting"
}

const VD_OVERWRITE_MODES = {
    c: "Check and confirm before overwriting existing files"
    y: "Allow overwriting existing files without confirmation"
    n: "Read-only: never overwrite existing files"
}

const VD_PCAP_INTERNET = {
    n: "Do not include internet hosts in graph"
    s: "Combine all internet hosts into a single node"
    y: "Include each internet host separately"
}

const VD_FILETYPES = {
    airtable: "Airtable base tables via REST API"
    arrow: "Apache Arrow IPC file format"
    arrows: "Apache Arrow IPC streaming format"
    babyl: "Emacs RMAIL Babyl mailbox format"
    bigquery: "Google BigQuery dataset/table URL"
    bytes: "Raw binary byte stream viewer"
    claude: "Claude conversation/transcript JSON"
    clickhouse: "ClickHouse database URL"
    conll: "CoNLL tab-separated linguistic annotations"
    conllu: "Universal Dependencies CoNLL-U format"
    csv: "Comma-separated values"
    dir: "Filesystem directory listing sheet"
    dta: "Stata .dta statistical dataset"
    duckdb: "DuckDB analytical database"
    eml: "RFC 822 / MIME email message"
    f5log: "F5 BIG-IP system log"
    fdir: "Recursive file tree directory sheet"
    fec: "US Federal Election Commission .fec filing"
    fixed: "Fixed-width column text format"
    forg: "Org-mode file tree"
    frictionless: "Frictionless Data Package (datapackage.json)"
    gdrive: "Google Drive spreadsheet/folder URL"
    geojson: "GeoJSON geographic features"
    git: "Git repository log/status/blame sheets"
    grep: "grep/ripgrep filename:line:match output"
    gsheets: "Google Sheets spreadsheet URL"
    h5: "HDF5 hierarchical scientific data (.h5/.hdf5)"
    html: "HTML <table> elements"
    http: "HTTP/HTTPS remote resource"
    imap: "IMAP mailbox URL"
    jrnl: "jrnl command-line journal export"
    json: "JSON array of objects or nested document"
    jsonl: "JSON Lines (newline-delimited JSON)"
    jsonla: "JSON Lines of arrays"
    jsonobj: "Single top-level JSON object key/value sheet"
    lsv: "Awk-style record/line-separated key:value blocks"
    maildir: "Maildir email directory"
    mbox: "Unix mbox email archive"
    mbtiles: "Mapbox MBTiles SQLite vector/raster tileset"
    mh: "MH mailbox folder"
    mmdf: "MMDF mailbox archive"
    mnu: "Menu definition sheet"
    msgpack: "MessagePack binary serialized data"
    mysql: "MySQL / MariaDB database URL"
    npy: "NumPy .npy single array"
    npz: "NumPy .npz compressed multi-array archive"
    ods: "OpenDocument Spreadsheet (.ods)"
    org: "Emacs Org-mode tables and outlines"
    orgdir: "Directory of Org-mode notes"
    pandas: "Pandas DataFrame pickle/loader"
    parquet: "Apache Parquet columnar storage"
    pbf: "OpenStreetMap Protocolbuffer Binary Format (.osm.pbf)"
    pcap: "Packet capture network trace (.pcap/.pcapng)"
    pdf: "PDF pages or extracted PDF tables (--pdf-tables)"
    png: "PNG raster pixel canvas"
    postgres: "PostgreSQL database URL"
    psv: "Pipe-separated values (`|`)"
    puz: "Across Lite .puz crossword puzzle"
    puzzle: "Crossword puzzle format"
    pyprof: "Python cProfile .pyprof profiling stats"
    rds: "AWS RDS database URL"
    rec: "GNU Recutils plain-text database (.rec)"
    reddit: "Reddit subreddit/thread API URL"
    rows: "Nested row subsheet loader"
    s3: "Amazon S3 bucket/object URL (s3://)"
    sas7bdat: "SAS7BDAT statistical dataset"
    scrape: "Web scraper HTML links/tables sheet"
    shp: "ESRI Shapefile geospatial vectors (.shp)"
    snowflake: "Snowflake data warehouse URL"
    spss: "SPSS .sav statistical dataset"
    sqlite: "SQLite3 database (.sqlite/.db)"
    syspaste: "System clipboard contents"
    tar: "Tape archive (.tar, .tar.gz, .tar.xz, .tgz)"
    text: "Plain text lines"
    toml: "TOML configuration document"
    transcript: "Conversation transcript log"
    tsv: "Tab-separated values (VisiData native fast parser)"
    ttf: "TrueType / OpenType font glyph tables"
    txt: "Plain text or auto-detected TSV"
    usv: "Unicode delimiter-separated values (U+001F / U+001E)"
    vcf: "vCard contact cards (.vcf)"
    vd: "VisiData TSV command log (.vd)"
    vdj: "VisiData JSON command log (.vdj)"
    vds: "VisiData native typed sheet format (.vds)"
    vdsql: "Ibis / SQL query sheet"
    vdx: "VisiData minimal command script (.vdx)"
    xd: "xd crossword puzzle format"
    xls: "Legacy Microsoft Excel 97-2003 workbook (.xls)"
    xlsb: "Microsoft Excel binary workbook (.xlsb)"
    xlsx: "Microsoft Excel OpenXML workbook (.xlsx)"
    xml: "XML elements and attributes"
    xpt: "SAS XPORT transport file (.xpt)"
    yaml: "YAML document (.yaml/.yml)"
    yml: "YAML document (.yml/.yaml)"
    zip: "ZIP archive directory sheet"
    zulip: "Zulip chat messages via API"
}

const VD_OUTPUT_FILETYPES = {
    all: "Save all stacked sheets"
    arrow: "Apache Arrow IPC file"
    arrows: "Apache Arrow IPC stream"
    csv: "Comma-separated values"
    dot: "Graphviz DOT graph"
    dta: "Stata .dta dataset"
    duckdb: "DuckDB database table"
    fixed: "Fixed-width text columns"
    geojson: "GeoJSON FeatureCollection"
    grep: "grep-style file:line:text"
    html: "HTML <table> document"
    jira: "Jira markup table"
    jrnl: "jrnl journal JSON"
    json: "JSON array of row objects"
    jsonl: "JSON Lines (newline-delimited JSON)"
    jsonla: "JSON Lines of row arrays"
    lsv: "Line-separated key:value blocks"
    md: "GitHub-flavored Markdown table"
    npy: "NumPy .npy binary array"
    org: "Emacs Org-mode table"
    parquet: "Apache Parquet columnar file"
    png: "PNG image export"
    psv: "Pipe-separated values"
    rec: "GNU Recutils .rec file"
    sqlite: "SQLite database"
    svg: "SVG vector plot"
    table: "Formatted ASCII/Unicode text table"
    tsv: "Tab-separated values"
    txt: "Plain text lines"
    usv: "Unicode unit/record-separated values"
    vdj: "VisiData JSON command log"
    vds: "VisiData native typed sheet"
    vdx: "VisiData minimal command log"
    visidatarc: "Python .visidatarc options dump"
    workbook: "Multi-sheet Excel workbook"
    xd: "xd crossword format"
    xls: "Excel .xls workbook"
    xlsx: "Excel .xlsx workbook"
    xml: "XML document"
    zip: "ZIP archive of sheets"
}

@refresh once
def vd-themes []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ["default" "Default dark 256-color VisiData theme"]
        ["light" "Light terminal background color theme"]
        ["adwaita" "Adwaita dark palette theme"]
        ["ascii8" "8-color ASCII-only terminal theme"]
        ["asciimono" "Monochrome ASCII-only terminal theme"]
    ]
}

@refresh once
def vd-encodings []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ["utf-8-sig" "UTF-8 with optional BOM (default)"]
        ["utf-8" "UTF-8"]
        ["latin-1" "ISO-8859-1 / Latin-1"]
        ["cp1252" "Windows-1252 Western European"]
        ["utf-16" "UTF-16 with BOM"]
        ["ascii" "7-bit US-ASCII"]
    ]
}

@refresh once
def vd-encoding-errors []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ["surrogateescape" "Preserve undecodable bytes via surrogates (default)"]
        ["replace" "Replace malformed bytes with replacement marker"]
        ["ignore" "Drop malformed byte sequences"]
        ["strict" "Fail with UnicodeDecodeError on invalid bytes"]
        ["backslashreplace" "Replace malformed bytes with \\xNN escapes"]
    ]
}

@refresh once
def vd-delimiters []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ["\t" "Tab (default for tsv)"]
        ["," "Comma"]
        [";" "Semicolon"]
        ["|" "Pipe"]
        [":" "Colon"]
        [" " "Space"]
    ]
}

def vd-headers [
    inputs?: any
    --delimiter(-d): string
    --csv-delimiter: string
    --filetype(-f): string
    --skip: int
]: nothing -> table<name: string, description: string> {
    if ($inputs == null) { return [] }
    let raw_list = (if (($inputs | describe) =~ '^list') { $inputs } else { [$inputs] })
    let files = (
        $raw_list
        | each {|x| $x | into string }
        | where {|s| ($s | is-not-empty) and ($s != "-") and not ($s | str starts-with "+") and not ($s | str contains "=") }
    )
    if ($files | is-empty) { return [] }
    let raw = ($files | first)
    let p = ($raw | path expand)
    if not ($p | path exists) or (($p | path type) != "file") { return [] }
    let skip_n = ($skip | default 0)
    let hdr = (try { open --raw $p | lines | skip $skip_n | first } catch { return [] })
    if ($hdr | is-empty) { return [] }

    let sep = if ($delimiter != null) {
        $delimiter | str replace -a '\t' "\t"
    } else if ($csv_delimiter != null) {
        $csv_delimiter | str replace -a '\t' "\t"
    } else if ($filetype == "tsv") or ($raw | str ends-with ".tsv") or ($raw | str ends-with ".tab") {
        "\t"
    } else if ($filetype == "psv") or ($raw | str ends-with ".psv") {
        "|"
    } else if ($hdr | str contains "\t") and not ($hdr | str contains ",") {
        "\t"
    } else {
        ","
    }

    $hdr | split row $sep | enumerate | each {|it|
        let clean = ($it.item | str trim | str trim -c '"')
        {name: $clean, description: $"Column (($it.index + 1))"}
    } | where ($it.name | is-not-empty)
}

# Starting cursor position (`+row`, `+col:row`, `+sheet:col:row`, `+sheet:subsheet:col:row`)
type vd-start-pos = ["+" (part: string@vd-headers.name)? (":" (more: string@vd-headers.name)?)*]

# Input path/URL, `+sheet:subsheet:col:row` cursor position, or `field=value` replay argument
type vd-input = vd-start-pos | path

# VisiData CLI and sheet configuration flags
type vd-flags = (
    --filetype(-f --input-filetype)*: string@$VD_FILETYPES  # Input loader filetype (overrides file extension)
    -if*: string@$VD_FILETYPES                           # Short alias for --input-filetype / --filetype
    --output-filetype: string@$VD_OUTPUT_FILETYPES       # Output saver filetype for -o / --output
    -of: string@$VD_OUTPUT_FILETYPES                     # Short alias for --output-filetype
    --save-filetype: string@$VD_OUTPUT_FILETYPES         # Default filetype used when saving sheets interactively
    --confirm-overwrite[=]: string@$VD_BOOL              # Confirm before overwriting existing files on save
    -y                                                   # Confirm overwrites and interactive prompts without asking
    --confirm: string@$VD_CONFIRM_MODES                  # Interactive prompt confirmation mode (a=ask, y=yes)
    --overwrite: string@$VD_OVERWRITE_MODES              # File overwrite policy (c=check, y=yes, n=readonly)
    --readonly                                           # Disallow saving or overwriting existing files
    -ro                                                  # Short alias for --readonly
    --output(-o): path                                   # Save final visible sheet to output path after replay/batch
    --output-cell(-O): path                              # Write cursor cell display value to path (or `-` for stdout) at exit
    --batch(-b)                                          # Replay in headless batch mode without curses UI
    --interactive(-i)                                    # Enter interactive TUI after batch replay finishes
    --play(-p): path                                     # Replay commands from a .vd / .vdj / .vdx script
    --preplay(-P): string                                # Space-separated command longnames to execute before replay
    --replay-wait(-w): float                             # Seconds to wait between replayed commands
    --replay-ignore-errors[=]: string@$VD_BOOL           # Continue command replay on error instead of aborting
    --global(-g)*                                        # Apply subsequent CLI options globally to all sheets (default)
    --nonglobal(-n)*                                     # Apply subsequent CLI options only to inputs opened on the CLI
    --nothing(-N)                                        # Disable loading .visidatarc config and plugins
    --config(-c): path                                   # Python configuration file to execute on startup (default ~/.visidatarc)
    --visidata-dir: directory                            # Directory for VisiData plugins, macros, and cache
    --imports: string                                    # Python modules to preload before .visidatarc
    --plugins-autoload[=]: string@$VD_BOOL               # Autoload installed VisiData entry-point plugins
    --delimiter(-d)*: string@vd-delimiters.value         # Field delimiter for tsv/csv sources
    --row-delimiter*: string                             # Row delimiter for tsv/csv sources
    --csv-delimiter*: string@vd-delimiters.value         # Delimiter passed to Python csv.reader
    --csv-dialect*: string@[excel excel-tab unix]        # CSV dialect passed to Python csv.reader
    --csv-quotechar*: string                             # Quote character passed to Python csv.reader
    --csv-escapechar*: string                            # Escape character passed to Python csv.reader
    --csv-lineterminator*: string                        # Line terminator passed to Python csv.writer
    --csv-quoting*: int                                  # Quoting mode integer passed to Python csv module
    --csv-doublequote[=]*: string@$VD_BOOL               # Enable quote-doubling in Python csv.reader
    --csv-skipinitialspace[=]*: string@$VD_BOOL          # Skip whitespace immediately following CSV delimiter
    --safety-first[=]*: string@$VD_BOOL                  # Sanitize TSV/CSV input and output for edge cases
    --encoding*: string@vd-encodings.value               # Character encoding used when reading input files
    --encoding-errors*: string@vd-encoding-errors.value  # Codec error handler when decoding input files
    --save-encoding: string@vd-encodings.value           # Character encoding used when saving output files
    --skip*: int                                         # Skip first N lines of input before parsing header
    --header*: int                                       # Parse first N rows as column header names (default 1)
    --max-rows*: int                                     # Maximum number of rows to load from each source
    --load-lazy[=]*: string@$VD_BOOL                     # Load subsheets lazily on demand
    --clean-names[=]*: string@$VD_BOOL                   # Clean column and sheet names into valid Python identifiers
    --default-colname: string                            # Default column name for scalar/non-dict JSON rows
    --default-width: int                                 # Default display width of newly created columns
    --default-height: int                                # Default display height of multiline cells
    --wrap[=]: string@$VD_BOOL                           # Wrap text lines to window width on TextSheet
    --theme: string@vd-themes.value                      # Display and color theme name
    --force-256-colors[=]: string@$VD_BOOL               # Force 256-color palette even if terminal reports fewer
    -r                                                   # Recurse into subdirectories infinitely on DirSheet
    --dir-depth: int                                     # Folder recursion depth when opening directories
    --dir-hidden[=]: string@$VD_BOOL                     # Include hidden dotfiles on DirSheet
    --fixed-rows: int                                    # Number of rows sampled to detect fixed-width column boundaries
    --fixed-maxcols: int                                 # Maximum number of fixed-width columns to infer (0 = unlimited)
    --json-indent: int                                   # Indentation spaces when saving JSON
    --json-sort-keys[=]: string@$VD_BOOL                 # Sort object keys alphabetically when saving JSON
    --json-ensure-ascii[=]: string@$VD_BOOL              # Escape non-ASCII characters when saving JSON
    --pdf-tables[=]: string@$VD_BOOL                     # Extract tabular structures from PDFs instead of raw page text
    --xlsx-color-cells[=]: string@$VD_BOOL               # Apply cell foreground/background colors from .xlsx styles
    --xlsx-meta-columns[=]: string@$VD_BOOL              # Include .xlsx cell metadata/font/fill columns
    --xml-parser-huge-tree[=]: string@$VD_BOOL           # Allow deep XML trees and large text nodes
    --xml-parser-recover[=]: string@$VD_BOOL             # Recover best-effort structure from malformed XML
    --sqlite-onconnect: string                           # SQL statement executed immediately after opening SQLite
    --duckdb-onconnect: string                           # SQL statement executed immediately after opening DuckDB
    --postgres-schema: string                            # Target PostgreSQL schema name (default `public`)
    --s3-anon[=]: string@$VD_BOOL                        # Access Amazon S3 buckets anonymously
    --s3-endpoint: string                                # Custom S3-compatible endpoint URL
    --s3-glob[=]: string@$VD_BOOL                        # Enable wildcard globbing on S3 paths
    --s3-version-aware[=]: string@$VD_BOOL               # Display all object versions in versioned S3 buckets
    --pcap-internet: string@$VD_PCAP_INTERNET            # How internet hosts are grouped when exporting pcap graphs
    --npy-allow-pickle[=]: string@$VD_BOOL               # Allow unpickling Python objects in NumPy files
    --pandas-allow-pickle[=]: string@$VD_BOOL            # Allow unpickling Python objects in Pandas loaders
    --http-max-next: int                                 # Maximum pagination links followed for HTTP APIs
    --http-ssl-verify[=]: string@$VD_BOOL                # Verify TLS certificates for HTTPS requests
    --regex-flags: string                                # Python re.compile flags string (e.g. I, M, S)
    --regex-skip*: string                                # Regex matching comment/preamble lines to skip in text sources
    --null-value: string                                 # String value treated as null in aggregations
    --histogram-bins: int                                # Number of histogram buckets for numeric frequency tables
    --numeric-binning[=]: string@$VD_BOOL                # Bin numeric columns into intervals in frequency tables
    --describe-aggrs: string                             # Space-separated numeric aggregators computed on Describe sheet
    --clipboard-copy-cmd: string                         # External command used to copy stdin to system clipboard
    --clipboard-paste-cmd: string                        # External command used to paste system clipboard to stdout
    --server-addr: string                                # IP address for VisiData command server
    --server-port: int                                   # TCP port for VisiData command server
    --server-socket: path                                # Unix domain socket path for VisiData command server
    --undo[=]: string@$VD_BOOL                           # Enable command undo/redo tracking (default True)
    --quitguard[=]: string@$VD_BOOL                      # Confirm before quitting modified sheets
    --profile[=]: string@$VD_BOOL                        # Record cProfile thread execution profile to vd.pyprof
    --debug[=]: string@$VD_BOOL                          # Abort on error and print full Python stacktrace
    --guides                                             # Open the built-in VisiData interactive guide index
    --color-active-status: string                        # Active window status bar color
    --color-add-pending: string                          # Color for rows pending add
    --color-aggregator: string                           # Color of aggregator summary on bottom row
    --color-bottom-hdr: string                           # Color of the bottom header row
    --color-change-pending: string                       # Color for cells pending modification
    --color-clickable: string                            # Color of internally clickable item
    --color-cmdpalette: string                           # Base color of command palette
    --color-code: string                                 # Color of code sample
    --color-column-sep: string                           # Color of column separators
    --color-currency-neg: string                         # Color for negative values in currency displayer
    --color-current-cell: string                         # Color of current cell, if different from color_current_row+color_current_col
    --color-current-col: string                          # Color of the cursor column
    --color-current-hdr: string                          # Color of the header for the cursor column
    --color-current-row: string                          # Color of the cursor row
    --color-default: string                              # The default fg and bg colors
    --color-default-hdr: string                          # Color of the column headers
    --color-delete-pending: string                       # Color for rows pending delete
    --color-edit-cell: string                            # Cell color to use when editing cell
    --color-edit-unfocused: string                       # Display color for unfocused input in form
    --color-error: string                                # Error message color
    --color-f5log-logid-alarm: string                    # Color of alarms
    --color-f5log-logid-info: string                     # Color of info
    --color-f5log-logid-notice: string                   # Color of notice
    --color-f5log-logid-warn: string                     # Color of warnings
    --color-f5log-mon-checking: string                   # Color of monitor status checking
    --color-f5log-mon-disabled: string                   # Color of monitor status disabled
    --color-f5log-mon-down: string                       # Color of f5log monitor status down
    --color-f5log-mon-unknown: string                    # Color of f5log monitor status unknown
    --color-f5log-mon-up: string                         # Color of f5log monitor status up
    --color-git-current-branch: string                   # Color of current branch on branches sheet
    --color-git-hunk-add: string                         # Color for added hunk lines
    --color-git-hunk-del: string                         # Color for deleted hunk lines
    --color-git-hunk-diff: string                        # Color for hunk diffs
    --color-git-remote-branch: string                    # Color of remote branches on branches sheet
    --color-git-staged-add: string                       # Color of files staged for addition
    --color-git-staged-del: string                       # Color of files staged for deletion
    --color-git-staged-mod: string                       # Color of files staged with modifications
    --color-git-unstaged-del: string                     # Color of files deleted but unstaged
    --color-git-untracked: string                        # Color of ignored/untracked files
    --color-graph-axis: string                           # Color for graph axis labels
    --color-graph-hidden: string                         # Color of legend for hidden attribute
    --color-graph-refline: string                        # Color for graph reference value lines
    --color-graph-selected: string                       # Color of selected graph points
    --color-guide-unwritten: string                      # Color of unwritten guides in GuideGuide
    --color-heading: string                              # Color of header
    --color-hidden-col: string                           # Color of hidden columns on metasheets
    --color-highlight-search: string                     # Color to use for highlighting search results
    --color-highlight-status: string                     # Color of highlighted elements in statusbar
    --color-inactive-status: string                      # Inactive window status bar color
    --color-key-col: string                              # Color of key columns
    --color-keys: string                                 # Color of keystrokes in help
    --color-keystrokes: string                           # Color of input keystrokes
    --color-longname-guide: string                       # Color of command longnames
    --color-longname-status: string                      # Color of command longnames
    --color-match: string                                # Color for matching chars in palette chooser
    --color-menu: string                                 # Color of menu items in general
    --color-menu-active: string                          # Color of active menu items
    --color-menu-help: string                            # Color of helpbox
    --color-menu-spec: string                            # Color of sheet-specific menu items
    --color-multiline-bottom: string                     # Color of bottom line of multiline rows
    --color-note-pending: string                         # Color of note in pending cells
    --color-note-row: string                             # Color of row note on left edge
    --color-note-type: string                            # Color of cell note for non-str types in anytype columns
    --color-readonly: string                             # Color for readonly columns
    --color-selected-row: string                         # Color of selected rows
    --color-sidebar: string                              # Base color of sidebar
    --color-sidebar-title: string                        # Color of sidebar title
    --color-status: string                               # Status line color
    --color-status-replay: string                        # Color of replay status indicator
    --color-top-status: string                           # Top window status bar color
    --color-warning: string                              # Warning message color
    --color-working: string                              # Color of system running smoothly
    --color-xlsx-auto-dark: string                       # Color of Automatic xlsx text on light fills
    --color-xlsx-auto-light: string                      # Color of Automatic xlsx text on dark fills
    --color-xword-active: string                         # Color of active clue
    --help(-h)                                           # Print VisiData manual/help and exit
    --version(-v)                                        # Print VisiData version and exit
)

# Interactive terminal multitool for exploring and arranging tabular data
export extern vd [
    ...vd-flags
    ...inputs: vd-input                                  # Files, URLs, or `+sheet:subsheet:col:row` positions
]

# Interactive terminal multitool for exploring and arranging tabular data
export extern visidata [
    ...vd-flags
    ...inputs: vd-input                                  # Files, URLs, or `+sheet:subsheet:col:row` positions
]
