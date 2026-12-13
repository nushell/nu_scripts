# Completions for hexyl (command-line hex viewer).
# Load with `use custom-completions/hexyl/hexyl-completions.nu *`.

const HEXYL_COLORS = {
    always: "Always use colorized output"
    auto: "Colorize only when stdout is an interactive terminal"
    never: "Do not use colorized output"
    force: "Use colorized output even when NO_COLOR is set"
}

const HEXYL_BORDERS = {
    unicode: "Draw border with Unicode box-drawing characters"
    ascii: "Draw border with ASCII characters (+, -, |)"
    none: "Do not draw any border"
}

const HEXYL_CHAR_TABLES = {
    default: "Printable ASCII plus symbols for NULL, whitespace, and non-ASCII"
    ascii: "Printable ASCII as-is and '.' for all other bytes"
    "codepage-1047": "EBCDIC code page 1047 character mapping"
    "codepage-437": "IBM PC code page 437 character mapping"
    braille: "Unicode braille patterns for non-printable bytes"
}

const HEXYL_COLOR_SCHEMES = {
    default: "Standard category colors (bright-black, green, cyan, yellow)"
    gradient: "Violet and heatmap RGB gradients by byte value"
}

const HEXYL_GROUP_SIZES = {
    "1": "Group 1 byte (octet) per column"
    "2": "Group 2 bytes per column"
    "4": "Group 4 bytes per column"
    "8": "Group 8 bytes per column"
}

const HEXYL_ENDIANNESS = {
    big: "Big-endian byte order within groups (default)"
    little: "Little-endian byte order within groups"
}

const HEXYL_BASES = {
    binary: "Base 2 (8 binary digits per byte)"
    bin: "Alias for binary (base 2)"
    b: "Short alias for binary (base 2)"
    "2": "Numeric base 2"
    octal: "Base 8 (3 octal digits per byte)"
    oct: "Alias for octal (base 8)"
    o: "Short alias for octal (base 8)"
    "8": "Numeric base 8"
    decimal: "Base 10 (3 decimal digits per byte)"
    dec: "Alias for decimal (base 10)"
    d: "Short alias for decimal (base 10)"
    "10": "Numeric base 10"
    hexadecimal: "Base 16 (2 hex digits per byte, default)"
    hex: "Alias for hexadecimal (base 16)"
    x: "Short alias for hexadecimal (base 16)"
    "16": "Numeric base 16"
}

const HEXYL_PANELS = {
    auto: "Fit maximum hex panels to current terminal width"
}

const HEXYL_SHELLS = {
    bash: "Bourne Again SHell completion script"
    elvish: "Elvish completion script"
    fish: "Friendly Interactive SHell completion script"
    powershell: "PowerShell completion script"
    zsh: "Z shell completion script"
}

const HEXYL_BLOCK_UNITS = {options: {case_sensitive: false}, completions: {
    kB: "Kilobytes (10^3 bytes)"
    MB: "Megabytes (10^6 bytes)"
    GB: "Gigabytes (10^9 bytes)"
    TB: "Terabytes (10^12 bytes)"
    KiB: "Kibibytes (2^10 bytes)"
    MiB: "Mebibytes (2^20 bytes)"
    GiB: "Gibibytes (2^30 bytes)"
    TiB: "Tebibytes (2^40 bytes)"
}}

const HEXYL_OFFSET_UNITS = {options: {case_sensitive: false}, completions: {
    kB: "Kilobytes (10^3 bytes)"
    MB: "Megabytes (10^6 bytes)"
    GB: "Gigabytes (10^9 bytes)"
    TB: "Terabytes (10^12 bytes)"
    KiB: "Kibibytes (2^10 bytes)"
    MiB: "Mebibytes (2^20 bytes)"
    GiB: "Gibibytes (2^30 bytes)"
    TiB: "Tebibytes (2^40 bytes)"
    block: "Blocks of --block-size bytes (default 512)"
    blocks: "Blocks of --block-size bytes (default 512)"
}}

# The prefix of a hexadecimal count, in either case.
const HEXYL_HEX = {options: {case_sensitive: false}, completions: {
    "0x": "Hexadecimal"
}}

# Positive byte size for --block-size (decimal with unit or 0x hex; no block unit).
type hexyl-block-size = [
    count: int (unit: string@$HEXYL_BLOCK_UNITS)?
    | prefix: string@$HEXYL_HEX hex: text
]

# Non-negative byte count for --length / --display-offset (optional +, decimal+unit, or 0x hex).
type hexyl-byte-count = [
    ("+")? (
        count: int (unit: string@$HEXYL_OFFSET_UNITS)?
        | prefix: string@$HEXYL_HEX hex: text
    )
]

# Signed byte offset for --skip (+ from start, - from end of file, decimal+unit, or 0x hex).
type hexyl-byte-offset = [
    ("+" | "-")? (
        count: int (unit: string@$HEXYL_OFFSET_UNITS)?
        | prefix: string@$HEXYL_HEX hex: text
    )
]

# View binary files in a colorized hex and character table layout.
@at-most-one [--length --bytes -c -l]
@at-most-one [--group-size --groupsize]
@at-most-one [--panels --terminal-width]
@at-most-one [--include --endianness]
@at-most-one [--include -e]
@example "Print the hexadecimal representation of a file" "hexyl <path_to_file>"
@example "Print the hexadecimal representation of the first n bytes of a file" "hexyl -n <n> <path_to_file>"
export extern hexyl [
    --length(-n): hexyl-byte-count             # Read only N bytes from input
    --bytes: hexyl-byte-count                  # Read only N bytes from input (alias of --length)
    -c: hexyl-byte-count                       # Read only N bytes from input (short alias)
    -l: hexyl-byte-count                       # Read only N bytes from input (short alias)
    --skip(-s): hexyl-byte-offset              # Skip N bytes from start (or -N from end)
    --block-size: hexyl-block-size             # Set size of the 'block' unit (default 512)
    --no-squeezing(-v)                         # Display all lines without squeezing repeats
    --color: string@$HEXYL_COLORS              # Control when to use colorized output
    --border: string@$HEXYL_BORDERS            # Border style around hex and character panels
    --plain(-p)                                # Plain output without characters, position, border, or color
    (
        --characters(-C)                       # Show character panel on the right
        | --no-characters                      # Hide character panel on the right
    )*
    --character-table: string@$HEXYL_CHAR_TABLES  # Byte-to-character mapping table
    --color-scheme: string@$HEXYL_COLOR_SCHEMES   # Color scheme for byte categories
    --no-position(-P)                          # Hide byte-offset position panel on the left
    --display-offset(-o): hexyl-byte-count     # Add N bytes to displayed file positions
    --panels: int | string@$HEXYL_PANELS     # Number of hex data panels or 'auto'
    --group-size(-g): string@$HEXYL_GROUP_SIZES   # Bytes grouped together per column
    --groupsize: string@$HEXYL_GROUP_SIZES     # Alias for --group-size (xxd compatibility)
    (
        --endianness: string@$HEXYL_ENDIANNESS # Byte order within multi-byte groups
        | -e                                   # Little-endian byte order (alias for --endianness=little)
    )*
    --base(-b): string@$HEXYL_BASES            # Numeric base for byte display
    --terminal-width: int                      # Fit panels within N terminal columns
    --print-color-table                        # Print byte color reference table and exit
    --include(-i)                              # Format output as C include array (xxd -i style)
    --completion: string@$HEXYL_SHELLS         # Print shell completion script and exit
    --help(-h)                                 # Print help information
    --version(-V)                              # Print version information
    file?: path                                # Input file to view (default: stdin)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
