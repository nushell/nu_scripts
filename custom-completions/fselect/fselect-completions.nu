# Completions for fselect (jhspetersson/fselect), in the completion language.

const FSELECT_FORMATS = {
    tabs: "Tab-separated values (default)"
    lines: "One item per line"
    list: "Single line for xargs"
    csv: "Comma-separated values"
    json: "JSON array of objects"
    html: "HTML table document"
}

const FSELECT_ROOT_OPTS = {
    mindepth: "Minimum traversal depth"
    maxdepth: "Maximum traversal depth"
    depth: "Maximum traversal depth"
    archives: "Search inside archives"
    arc: "Search inside archives"
    symlinks: "Follow symbolic links"
    sym: "Follow symbolic links"
    gitignore: "Respect .gitignore files"
    git: "Respect .gitignore files"
    nogitignore: "Ignore .gitignore files"
    nogit: "Ignore .gitignore files"
    hgignore: "Respect .hgignore files"
    hg: "Respect .hgignore files"
    nohgignore: "Ignore .hgignore files"
    nohg: "Ignore .hgignore files"
    dockerignore: "Respect .dockerignore files"
    docker: "Respect .dockerignore files"
    nodockerignore: "Ignore .dockerignore files"
    nodocker: "Ignore .dockerignore files"
    dfs: "Depth-first traversal"
    bfs: "Breadth-first traversal (default)"
    regexp: "Treat root path as regex"
    rx: "Treat root path as regex"
    as: "Declare root alias"
}

const FSELECT_FIELDS = {
    name: "File name with extension"
    filename: "File name without extension"
    fname: "File name without extension"
    ext: "File extension"
    extension: "File extension"
    path: "Relative file path"
    abspath: "Absolute file path"
    dir: "Relative parent directory"
    directory: "Relative parent directory"
    dirname: "Relative parent directory"
    absdir: "Absolute parent directory"
    depth: "Depth relative to search root"
    size: "File size in bytes"
    fsize: "Formatted file size with unit"
    hsize: "Formatted file size with unit"
    uid: "Owner numeric UID"
    gid: "Group numeric GID"
    user: "Owner user name"
    group: "Owner group name"
    created: "Creation timestamp"
    accessed: "Last access timestamp"
    modified: "Last modification timestamp"
    is_dir: "True if directory"
    is_file: "True if regular file"
    is_symlink: "True if symbolic link"
    link_target: "Symlink target path"
    symlink_target: "Symlink target path"
    is_broken_symlink: "True if dangling symlink"
    is_broken_link: "True if dangling symlink"
    is_pipe: "True if FIFO/pipe"
    is_fifo: "True if FIFO/pipe"
    is_char: "True if character device"
    is_character: "True if character device"
    is_block: "True if block device"
    is_socket: "True if socket"
    device: "Storage device ID"
    rdev: "Special file device ID"
    inode: "Inode number"
    blocks: "Allocated 512-byte blocks"
    blksize: "Preferred I/O block size"
    block_size: "Preferred I/O block size"
    hardlinks: "Number of hard links"
    atime: "Access time (epoch seconds)"
    atime_nsec: "Access time nanoseconds"
    mtime: "Modification time (epoch seconds)"
    mtime_nsec: "Modification time nanoseconds"
    ctime: "Status change time (epoch seconds)"
    ctime_nsec: "Status change time nanoseconds"
    mode: "Permission string (rwxr-xr-x)"
    user_read: "Owner read permission"
    user_write: "Owner write permission"
    user_exec: "Owner execute permission"
    user_all: "Owner rwx permissions"
    user_rwx: "Owner rwx permissions"
    group_read: "Group read permission"
    group_write: "Group write permission"
    group_exec: "Group execute permission"
    group_all: "Group rwx permissions"
    group_rwx: "Group rwx permissions"
    other_read: "Others read permission"
    other_write: "Others write permission"
    other_exec: "Others execute permission"
    other_all: "Others rwx permissions"
    other_rwx: "Others rwx permissions"
    suid: "Set-UID bit set"
    is_suid: "Set-UID bit set"
    sgid: "Set-GID bit set"
    is_sgid: "Set-GID bit set"
    is_sticky: "Sticky bit set"
    sticky: "Sticky bit set"
    is_hidden: "Hidden file or directory"
    has_xattrs: "Has extended attributes"
    xattr_count: "Number of extended attributes"
    extattrs: "chattr/lsattr attribute letters"
    has_extattrs: "Has extended file attributes"
    acl: "POSIX ACL entries"
    has_acl: "Has non-trivial ACL entries"
    default_acl: "Default POSIX ACL entries"
    has_default_acl: "Has default POSIX ACL entries"
    has_capabilities: "Has Linux file capabilities"
    has_caps: "Has Linux file capabilities"
    capabilities: "Linux file capabilities string"
    caps: "Linux file capabilities string"
    is_shebang: "Starts with #! shebang"
    is_git_repo: "Directory is a git repository root"
    is_git_tracked: "File is tracked by git"
    git_tracked: "File is tracked by git"
    is_gitignored: "File is ignored by git"
    is_git_ignored: "File is ignored by git"
    git_status: "Git working-tree status"
    git_branch: "Current git branch"
    git_last_commit_hash: "Last commit SHA touching file"
    git_commit_hash: "Last commit SHA touching file"
    git_last_commit_date: "Last commit timestamp touching file"
    git_commit_date: "Last commit timestamp touching file"
    git_last_commit_author: "Last commit author touching file"
    git_commit_author: "Last commit author touching file"
    is_empty: "Empty file or directory"
    width: "Image or video width in pixels"
    height: "Image or video height in pixels"
    duration: "Audio/video duration in seconds"
    mp3_bitrate: "Audio bitrate in kbps"
    bitrate: "Audio bitrate in kbps"
    mp3_freq: "Audio sample rate in Hz"
    freq: "Audio sample rate in Hz"
    mp3_title: "Audio track title"
    title: "Audio track title"
    mp3_artist: "Audio artist"
    artist: "Audio artist"
    mp3_album: "Audio album"
    album: "Audio album"
    mp3_year: "Audio release year"
    audio_year: "Audio release year"
    mp3_genre: "Audio genre"
    genre: "Audio genre"
    mp3_comment: "Audio metadata comment"
    comment: "Audio metadata comment"
    mp3_track: "Audio track number"
    track: "Audio track number"
    mp3_disc: "Audio disc number"
    disc: "Audio disc number"
    exif_datetime: "EXIF timestamp"
    exif_datetime_original: "EXIF original capture timestamp"
    exif_dto: "EXIF original capture timestamp"
    exif_altitude: "EXIF GPS altitude"
    exif_alt: "EXIF GPS altitude"
    exif_latitude: "EXIF GPS latitude"
    exif_lat: "EXIF GPS latitude"
    exif_longitude: "EXIF GPS longitude"
    exif_lon: "EXIF GPS longitude"
    exif_lng: "EXIF GPS longitude"
    exif_make: "EXIF camera manufacturer"
    exif_model: "EXIF camera model"
    exif_software: "EXIF software"
    exif_version: "EXIF metadata version"
    exif_exposure_time: "EXIF exposure time"
    exif_exptime: "EXIF exposure time"
    exif_aperture: "EXIF aperture"
    exif_shutter_speed: "EXIF shutter speed"
    exif_f_number: "EXIF f-number"
    exif_f_num: "EXIF f-number"
    exif_iso_speed: "EXIF ISO speed"
    exif_iso: "EXIF ISO speed"
    exif_sensitivity: "EXIF photographic sensitivity"
    exif_photo_sensitivity: "EXIF photographic sensitivity"
    exif_focal_length: "EXIF focal length"
    exif_focal_len: "EXIF focal length"
    exif_lens_make: "EXIF lens manufacturer"
    exif_lens_model: "EXIF lens model"
    exif_description: "EXIF image description"
    exif_desc: "EXIF image description"
    exif_artist: "EXIF artist"
    exif_copyright: "EXIF copyright"
    exif_orientation: "EXIF orientation"
    exif_flash: "EXIF flash status"
    exif_color_space: "EXIF color space"
    exif_exposure_program: "EXIF exposure program"
    exif_exp_program: "EXIF exposure program"
    exif_exposure_bias: "EXIF exposure bias"
    exif_exp_bias: "EXIF exposure bias"
    exif_white_balance: "EXIF white balance"
    exif_wb: "EXIF white balance"
    exif_metering_mode: "EXIF metering mode"
    exif_scene_type: "EXIF scene capture type"
    exif_scene: "EXIF scene capture type"
    exif_contrast: "EXIF contrast"
    exif_saturation: "EXIF saturation"
    exif_sharpness: "EXIF sharpness"
    exif_body_serial: "EXIF camera body serial"
    exif_serial: "EXIF camera body serial"
    exif_lens_serial: "EXIF lens serial"
    exif_user_comment: "EXIF user comment"
    exif_comment: "EXIF user comment"
    exif_image_width: "EXIF image width"
    exif_width: "EXIF image width"
    exif_image_height: "EXIF image height"
    exif_height: "EXIF image height"
    exif_max_aperture: "EXIF max lens aperture"
    exif_digital_zoom: "EXIF digital zoom ratio"
    exif_dzoom: "EXIF digital zoom ratio"
    mime: "Detected MIME type"
    line_count: "Number of lines in text file"
    word_count: "Number of words in text file"
    words: "Number of words in text file"
    char_count: "Number of characters in text file"
    chars: "Number of characters in text file"
    encoding: "Detected text encoding"
    has_bom: "Starts with byte-order mark"
    line_ending: "Line ending style (LF/CRLF/CR/Mixed)"
    line_endings: "Line ending style (LF/CRLF/CR/Mixed)"
    eol: "Line ending style (LF/CRLF/CR/Mixed)"
    is_binary: "Has binary contents"
    is_text: "Has text contents"
    is_archive: "Archive file extension"
    is_audio: "Audio file extension"
    is_book: "Book file extension"
    is_doc: "Document file extension"
    is_font: "Font file extension"
    is_image: "Image file extension"
    is_source: "Source code file extension"
    is_video: "Video file extension"
    sha1: "SHA-1 digest"
    sha2_256: "SHA-256 digest"
    sha256: "SHA-256 digest"
    sha2_512: "SHA-512 digest"
    sha512: "SHA-512 digest"
    sha3_512: "SHA3-512 digest"
    sha3: "SHA3-512 digest"
}

const FSELECT_FUNCS = {
    lower: "Convert value to lowercase"
    lowercase: "Convert value to lowercase"
    lcase: "Convert value to lowercase"
    upper: "Convert value to UPPERCASE"
    uppercase: "Convert value to UPPERCASE"
    ucase: "Convert value to UPPERCASE"
    initcap: "Capitalize initials (Title Case)"
    length: "String length"
    len: "String length"
    to_base64: "Encode as Base64"
    base64: "Encode as Base64"
    from_base64: "Decode Base64"
    concat: "Concatenate arguments"
    concat_ws: "Concatenate with separator"
    locate: "Substring position (MySQL order)"
    position: "Substring position (MySQL order)"
    strpos: "Substring position (PostgreSQL order)"
    substring: "Extract substring"
    substr: "Extract substring"
    replace: "Replace substring"
    trim: "Trim leading and trailing whitespace"
    ltrim: "Trim leading whitespace"
    rtrim: "Trim trailing whitespace"
    bin: "Format integer in binary"
    hex: "Format integer in hexadecimal"
    oct: "Format integer in octal"
    abs: "Absolute numeric value"
    power: "Raise to power"
    pow: "Raise to power"
    sqrt: "Square root"
    log: "Logarithm with base"
    ln: "Natural logarithm"
    exp: "e raised to power"
    least: "Smallest argument"
    greatest: "Largest argument"
    pi: "Value of Pi"
    floor: "Round down to integer"
    ceil: "Round up to integer"
    ceiling: "Round up to integer"
    round: "Round to integer or decimal places"
    contains_japanese: "Contains Japanese characters"
    japanese: "Contains Japanese characters"
    contains_hiragana: "Contains Hiragana characters"
    hiragana: "Contains Hiragana characters"
    contains_katakana: "Contains Katakana characters"
    katakana: "Contains Katakana characters"
    contains_kana: "Contains Kana characters"
    kana: "Contains Kana characters"
    contains_kanji: "Contains Kanji characters"
    kanji: "Contains Kanji characters"
    contains_greek: "Contains Greek characters"
    greek: "Contains Greek characters"
    contains_cyrillic: "Contains Cyrillic characters"
    cyrillic: "Contains Cyrillic characters"
    format_size: "Format byte count with unit"
    format_filesize: "Format byte count with unit"
    format_time: "Format duration in human form"
    pretty_time: "Format duration in human form"
    current_date: "Current local date"
    cur_date: "Current local date"
    curdate: "Current local date"
    current_time: "Current local time"
    cur_time: "Current local time"
    curtime: "Current local time"
    current_timestamp: "Current local timestamp"
    now: "Current local timestamp"
    day: "Day of month from date"
    month: "Month from date"
    year: "Year from date"
    dayofweek: "Day of week number"
    dow: "Day of week number"
    dayname: "Day of week name"
    dayofyear: "Day of year (1..366)"
    doy: "Day of year (1..366)"
    date_add: "Add days to date"
    dateadd: "Add days to date"
    date_sub: "Subtract days from date"
    datesub: "Subtract days from date"
    date_diff: "Days between two dates"
    datediff: "Days between two dates"
    from_unixtime: "Format Unix timestamp"
    last_day: "Last day of month"
    last_date: "Last day of month"
    extract: "Extract part from date"
    date_trunc: "Truncate date to unit"
    datetrunc: "Truncate date to unit"
    current_uid: "Current effective UID"
    current_user: "Current username"
    current_gid: "Current effective GID"
    current_group: "Current group name"
    contains: "File body contains substring"
    has_xattr: "File has named xattr"
    xattr: "Value of named xattr"
    has_extattr: "File has chattr/lsattr flag"
    has_acl_entry: "File has POSIX ACL entry"
    acl_entry: "Permissions of POSIX ACL entry"
    has_default_acl_entry: "Directory has default ACL entry"
    default_acl_entry: "Permissions of default ACL entry"
    has_capability: "File has Linux capability"
    has_cap: "File has Linux capability"
    coalesce: "First non-empty argument"
    rand: "Random number"
    random: "Random number"
    min: "Minimum value (aggregate)"
    max: "Maximum value (aggregate)"
    avg: "Average value (aggregate)"
    sum: "Sum of values (aggregate)"
    count: "Row/value count (aggregate)"
    stddev_pop: "Population standard deviation"
    stddev: "Population standard deviation"
    std: "Population standard deviation"
    stddev_samp: "Sample standard deviation"
    var_pop: "Population variance"
    variance: "Population variance"
    var_samp: "Sample variance"
}

# The keywords of a query, which fselect reads in any case.
const FSELECT_KEYWORDS = {options: {case_sensitive: false}, completions: {
    select: "The columns to show"
    top: "Only the first N results"
    as: "Name the column"
    from: "The directories to search"
    where: "Only the files that match"
    "group by": "Aggregate by these columns"
    having: "Only the groups that match"
    "order by": "Sort by these columns"
    asc: "Ascending"
    desc: "Descending"
    limit: "At most N results"
    offset: "Skip the first N results"
    into: "Output format"
}}

# The direction of a column of `order by`.
type fselect-direction = string@$FSELECT_KEYWORDS.value(value: asc) | string@$FSELECT_KEYWORDS.value(value: desc)

# Single-string SQL-like query: [select] [top N] COL[, ...] [from ...] [where ...] [group by ...] [having ...] [order by ...] [limit N] [offset N] [into FORMAT].
type fselect-sql = [
    (string@$FSELECT_KEYWORDS.value(value: select) " ")?
    (string@$FSELECT_KEYWORDS.value(value: top) " " top_n: int " ")?
    (
        "*"
        | col1: string@$FSELECT_FIELDS
        | fn1: string@$FSELECT_FUNCS "(" farg1: text ")"
    )
    (" " string@$FSELECT_KEYWORDS.value(value: as) " " alias1: string)?
    (
        (" ")* "," (" ")*
        (
            "*"
            | coln: string@$FSELECT_FIELDS
            | fnn: string@$FSELECT_FUNCS "(" fargn: text ")"
        )
        (" " string@$FSELECT_KEYWORDS.value(value: as) " " aliasn: string)?
    )*
    (" " string@$FSELECT_KEYWORDS.value(value: from) " " roots: text)?
    (" " string@$FSELECT_KEYWORDS.value(value: where) " " where_expr: text)?
    (
        " " string@$FSELECT_KEYWORDS.value(value: "group by") " "
        gcol1: string@$FSELECT_FIELDS ((" ")* "," (" ")* gcoln: string@$FSELECT_FIELDS)*
    )?
    (" " string@$FSELECT_KEYWORDS.value(value: having) " " having_expr: text)?
    (
        " " string@$FSELECT_KEYWORDS.value(value: "order by") " "
        (ocol1: string@$FSELECT_FIELDS | ofn1: string@$FSELECT_FUNCS "(" oarg1: text ")")
        (" " fselect-direction)?
        (
            (" ")* "," (" ")*
            (ocoln: string@$FSELECT_FIELDS | ofnn: string@$FSELECT_FUNCS "(" oargn: text ")")
            (" " fselect-direction)?
        )*
    )?
    (" " string@$FSELECT_KEYWORDS.value(value: limit) " " limit_n: int)?
    (" " string@$FSELECT_KEYWORDS.value(value: offset) " " offset_n: int)?
    (" " string@$FSELECT_KEYWORDS.value(value: into) " " fmt: string@$FSELECT_FORMATS)?
]

# Valid leading token of an unquoted multi-word fselect query.
type fselect-head-token = [
    string@$FSELECT_KEYWORDS.value(value: select)
    | string@$FSELECT_KEYWORDS.value(value: top)
    | "*"
    | (col: string@$FSELECT_FIELDS (",")?)
    | (fn: string@$FSELECT_FUNCS "(" farg: text ")" (",")?)
]

# Runtime flags accepted before the SQL-like query.
type fselect-runtime-flags = (
    --nocolor*                                      # Disable ANSI color output
    --no-color*                                     # Disable ANSI color output
    -nocolor*                                       # Disable ANSI color output
    /nocolor*                                       # Disable ANSI color output
    --config(-c)*: path                             # Load custom TOML configuration file
    /config*: path                                  # Load custom TOML configuration file
    /c*: path                                       # Load custom TOML configuration file
    --no-errors*                                    # Suppress non-fatal error messages
    --no-error*                                     # Suppress non-fatal error messages
    --us-dates*                                     # Parse dates in US MM/DD/YYYY order
    --us-date*                                      # Parse dates in US MM/DD/YYYY order
    --crlf*                                         # Use CRLF line endings in output
    --everything*                                   # Query Voidtools Everything index on Windows
    --plocate*                                      # Query plocate database for faster search
)

# Find files with a quoted SQL-like query string.
@options-first
@example "Select only the first 5 results and output as JSON" "fselect size, path from <path_to_directory> limit 5 into json"
@example "Use SQL aggregate functions to calculate minimum, maximum, and average size of files in a directory" 'fselect "<MIN_size_MAX_size_AVG_size_SUM_size_COUNT> from <path_to_directory>"'
export extern fselect [
    ...fselect-runtime-flags
    --interactive(-i)*                              # Launch interactive fselect query REPL
    /i*                                             # Launch interactive fselect query REPL
    query: fselect-sql                              # SQL-like file query string
]

# Find files with an unquoted multi-word SQL-like query.
@options-first
export extern fselect [
    ...fselect-runtime-flags
    head: fselect-head-token                        # Query keyword, column, or function
    next: string                                    # Next SQL query clause or column
    ...tail: string                                 # Remaining SQL query tokens
]

# Launch fselect interactive query mode (`query>` REPL).
@options-first
export extern fselect [
    ...fselect-runtime-flags
    (
        --interactive(-i)                           # Launch interactive fselect query REPL
        | /i                                        # Launch interactive fselect query REPL
    )+
]

# Print supported fields, functions, root options, output formats, help, or version.
export extern fselect [
    (
        --fields                                    # List all queryable file fields
        | --functions                               # List all query functions
        | --root-options                            # List all search-root traversal options
        | --output-formats                          # List all `into` output formats
        | --version(-v)                             # Show fselect version
        | /version                                  # Show fselect version
        | --help(-h)                                # Show detailed usage and query reference
        | -help                                     # Show detailed usage and query reference
        | /help                                     # Show detailed usage and query reference
        | /h                                        # Show detailed usage and query reference
        | info: string@[version help "/?"]          # Show fselect version or detailed usage
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
