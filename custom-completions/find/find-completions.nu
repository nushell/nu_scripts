# Completions for find (from find(1), GNU findutils 4.10 and BSD/macOS), in the completion language.
# Load with `use find-completions.nu` (no `*`): `^find …` then completes and highlights from these
# declarations while `find` stays Nushell's builtin filter. `use find-completions.nu *` makes the
# word `find` itself the external.
#
# The expression after the starting points is a recursive grammar (`find-expr`), so completion
# follows `'(' … ')'`, `!` and `-o` to any depth, and the highlighter paints operators, primaries
# and their values. Nushell owns `(`, `)`, `;` and `{}`: quote them, as in
# `^find . '(' -name '*.rs' -o -type d ')' -exec wc -l '{}' '+'`. Primaries only one of the two
# finds has say so in their description.

# --- Sources --------------------------------------------------------------------------------------

const FIND_TYPES = [[value description];
    [f "Regular file"]
    [d "Directory"]
    [l "Symbolic link"]
    [b "Block special file"]
    [c "Character special file"]
    [p "Named pipe (FIFO)"]
    [s "Socket"]
    [D "Door (Solaris, GNU)"]
]

const FIND_SIZE_UNITS = [[value description];
    [c "Bytes"]
    [k "KiB (1024 bytes)"]
    [M "MiB (1024 KiB)"]
    [G "GiB (1024 MiB)"]
    [b "512-byte blocks (GNU; the default without a unit)"]
    [w "Two-byte words (GNU)"]
    [T "TiB (BSD)"]
    [P "PiB (BSD)"]
]

const FIND_TIME_UNITS = [[value description];
    [s "Seconds (BSD)"]
    [m "Minutes (BSD)"]
    [h "Hours (BSD)"]
    [d "Days (BSD; the default without a unit)"]
    [w "Weeks (BSD)"]
]

const FIND_DATES = [[value description];
    ["00:00" "Midnight today (any HH:MM, or a date YYYY-MM-DD [HH:MM])"]
    [yesterday "24 hours ago"]
    ["1 hour ago" "An hour ago (also N minutes, hours, days or weeks ago)"]
    ["1 day ago" "A day ago"]
    ["1 week ago" "A week ago"]
]

const FIND_MODES = [[value description];
    ["644" "rw-r--r--"]
    ["755" "rwxr-xr-x"]
    ["600" "rw-------"]
    ["700" "rwx------"]
    ["777" "rwxrwxrwx"]
    ["111" "--x--x--x (with / or +: anyone may execute)"]
    ["4000" "Set-user-ID bit"]
    ["2000" "Set-group-ID bit"]
    ["1000" "Sticky bit"]
    ["u+x" "User may execute"]
    ["g+w" "Group may write"]
    ["o+w" "Others may write"]
]

const FIND_FILE_FLAGS = [[value description];
    [arch "Archived (super-user only)"]
    [nodump "Excluded from dump(8)"]
    [opaque "Opaque directory in a union mount"]
    [sappnd "System append-only (super-user only)"]
    [schg "System immutable (super-user only)"]
    [uappnd "User append-only"]
    [uchg "User immutable"]
    [hidden "Hidden from the macOS GUI"]
    [restricted "Protected by System Integrity Protection (macOS)"]
]

const FIND_REGEX_TYPES = [[value description];
    [findutils-default "Emacs syntax with findutils' extensions (the default)"]
    [emacs "GNU Emacs regular expressions"]
    [posix-basic "POSIX basic regular expressions (BRE)"]
    [posix-extended "POSIX extended regular expressions (ERE)"]
    [posix-egrep "POSIX egrep syntax"]
    [posix-awk "POSIX awk syntax"]
    [posix-minimal-basic "Minimal POSIX basic syntax"]
    [ed "ed(1) syntax"]
    [sed "sed(1) syntax"]
    [grep "grep(1) syntax"]
    [egrep "egrep(1) syntax"]
    [awk "awk(1) syntax"]
    [gnu-awk "GNU awk syntax"]
]

const FIND_DEBUG = [[value description];
    [exec "-exec, -execdir, -ok and -okdir"]
    [opt "How the expression tree is optimised"]
    [rates "How often each predicate succeeded"]
    [search "Each directory visited"]
    [stat "Calls to stat(2) and lstat(2)"]
    [time "Time-of-day and timestamp comparisons"]
    [tree "The expression tree, before and after optimisation"]
    [all "Every category but help"]
    [help "Explain the categories"]
]

const FIND_OPTIMIZE = [[value description];
    ["0" "Same as 1"]
    ["1" "Name-only tests first (the default)"]
    ["2" "Then -type/-xtype, before tests that need the inode"]
    ["3" "Full cost-based optimiser"]
]

const FIND_PRINTF = [[value description];
    [p "Path, with its starting point"]
    [P "Path, without its starting point"]
    [f "Base name"]
    [h "Leading directories (dirname)"]
    [H "The starting point it was found under"]
    [d "Depth below the starting point"]
    [s "Size in bytes"]
    [k "Disk space used, in KiB"]
    [b "Disk space used, in 512-byte blocks"]
    [S "Sparseness: blocks used × 512 / size"]
    [m "Permission bits, octal"]
    [M "Permissions, symbolic (as ls -l)"]
    [u "Owner's user name (or ID)"]
    [U "Owner's user ID"]
    [g "Group name (or ID)"]
    [G "Group ID"]
    [n "Number of hard links"]
    [i "Inode number"]
    [D "Device number"]
    [F "File system type"]
    [l "Target of a symbolic link (empty otherwise)"]
    [y "Type letter (as -type)"]
    [Y "Type letter, following symbolic links"]
    [Z "SELinux context"]
    [a "Access time, ctime(3) format"]
    [c "Status change time, ctime(3) format"]
    [t "Modification time, ctime(3) format"]
    ["%" "A literal %"]
]

# The fields of `%A`, `%B`, `%C` and `%T` (access, birth, change, modification time).
const FIND_PRINTF_FIELDS = [[value description];
    ["@" "Seconds since the epoch, with fraction"]
    ["+" "Date and time: YYYY-MM-DD+HH:MM:SS"]
    [Y "Year (4 digits)"]
    [m "Month (01..12)"]
    [d "Day of the month (01..31)"]
    [H "Hour (00..23)"]
    [M "Minute (00..59)"]
    [S "Second, with fraction"]
    [T "Time: HH:MM:SS"]
    [D "Date: mm/dd/yy"]
    [F "Date: YYYY-MM-DD"]
    [j "Day of the year (001..366)"]
    [a "Abbreviated weekday name"]
    [b "Abbreviated month name"]
    [Z "Time zone"]
]

const FIND_ESCAPES = [[value description];
    [n "Newline"]
    [t "Tab"]
    ["0" "NUL"]
    [r "Carriage return"]
    [a "Bell"]
    [c "Stop printing and flush"]
    ["\\" "A literal backslash"]
]

# The file system types of this machine's mounts, each described by where it is mounted.
@refresh 1min
def find-fstypes []: nothing -> table<value: string, description: string> {
    let mounts = if ('/proc/self/mounts' | path exists) {
        let table = try { open --raw /proc/self/mounts } catch { return [] }
        $table | lines | split column " " device dir value | select value dir
    } else {
        let out = try { ^mount | complete } catch { return [] }
        if $out.exit_code != 0 { return [] }
        $out.stdout | lines | parse --regex '^.+? on (?<dir>.+) \((?<value>[^,)]+)' | select value dir
    }
    let pseudo = if $nu.os-info.name == linux { [] } else {
        [[value description]; [local "Any local file system (BSD)"] [rdonly "Any read-only file system (BSD)"]]
    }
    $mounts | group-by value --to-table | each {|type|
        let dirs = $type.items.dir | uniq
        let more = if ($dirs | length) > 3 { ", …" } else { "" }
        {value: $type.value, description: $"Mounted on ($dirs | first 3 | str join ', ')($more)"}
    } | append $pseudo
}

# N for a numeric test: +N more than N, -N less than N, N exactly N.
type find-number = [("+" | "-")? n: int@none]

# A size: N 512-byte blocks, or N units (+N more, -N less; sizes round up to whole units).
type find-size = [("+" | "-")? n: int@none (unit: string@$FIND_SIZE_UNITS)?]

# An age for -atime, -ctime, -mtime and -Btime: N days (rounded down), or N units (BSD).
type find-time = [("+" | "-")? n: int@none (unit: string@$FIND_TIME_UNITS)?]

# -perm's mode, octal or symbolic: exactly mode, -mode all of its bits, /mode any of them (GNU),
# +mode any of them (BSD).
type find-perm = [("-" | "/" | "+")? mode: string@$FIND_MODES]

# -flags: flags to be set, and `no`-prefixed flags to be clear. -flags: at least these, +flags:
# any of these, neither: exactly these.
type find-flags = [("-" | "+")? flags: list<string@$FIND_FILE_FLAGS>]

# A -printf format: text with %-directives (`%A`, `%B`, `%C`, `%T` take a time field after them,
# as in `%TY`) and \-escapes.
type find-format = [(
    text
    | "%" (directive: string@$FIND_PRINTF | ("A" | "B" | "C" | "T") field: string@$FIND_PRINTF_FIELDS)
    | "\\" escape: string@$FIND_ESCAPES
)*]

# An expression: terms joined by operators. Two terms side by side are joined by -a.
type find-expr = [find-term ((
        "-o"  # Or: the right side runs only if the left side is false
    | "-or"  # Same as -o
    | "-a"  # And: the right side runs only if the left side is true
    | "-and"  # Same as -a
    | ","  # List: run both sides; the value is the right side's (GNU)
)? find-term)*]

# A term: a negated term, a parenthesised expression, or a primary.
type find-term = [(
        "!"  # Not: true if the next term is false
    | "-not"  # Same as !
) find-term] | ["(" find-expr ")"] | find-option | find-test | find-action

# Options: always true; they change the whole search, wherever they are written (GNU warns when
# one follows a test).
type find-option = [(
        -maxdepth: int@none  # Descend at most N levels below the starting points
    | -mindepth: int@none  # Apply no tests or actions above level N (1: skip the starting points)
    | -depth  # Process a directory's contents before the directory itself
    | -xdev  # Do not descend into directories on other file systems
    | -mount  # Same as -xdev
    | -noleaf  # Do not assume a directory has two hard links fewer than subdirectories
    | -ignore_readdir_race  # Do not report files that vanish during the search
    | -noignore_readdir_race  # Report files that vanish during the search (the default)
    | -follow  # Follow symbolic links (deprecated: use -L)
    | -daystart  # Measure times from the start of today, not from now (GNU)
    | -regextype: string@$FIND_REGEX_TYPES  # Regular-expression syntax of later -regex and -iregex (GNU)
    | -files0-from: path  # Read NUL-separated starting points from a file, `-` for stdin (GNU)
    | -warn  # Warn about questionable command lines (GNU)
    | -nowarn  # Do not warn about questionable command lines (GNU)
)]

# Tests: true or false for each file.
type find-test = [(
        -name: glob  # Base name matches a shell pattern
    | -iname: glob  # Like -name, ignoring case
    | -path: glob  # Whole path matches a shell pattern (`*` matches `/` too)
    | -ipath: glob  # Like -path, ignoring case
    | -wholename: glob  # Same as -path
    | -iwholename: glob  # Same as -ipath
    | -regex: string@none  # Whole path matches a regular expression
    | -iregex: string@none  # Like -regex, ignoring case
    | -lname: glob  # Symbolic link whose target matches a shell pattern
    | -ilname: glob  # Like -lname, ignoring case
    | -type: list<string@$FIND_TYPES>  # File is of this type (GNU: several, comma-separated)
    | -xtype: list<string@$FIND_TYPES>  # Like -type, but a symbolic link's target type (GNU)
    | -fstype: string@find-fstypes  # File is on a file system of this type
    | -empty  # Empty regular file or directory
    | -sparse  # Sparse file (BSD)
    | -perm: find-perm  # Permission bits match: exactly, -all of them, /any (GNU) or +any (BSD)
    | -readable  # The current user can read the file (GNU)
    | -writable  # The current user can write the file (GNU)
    | -executable  # The current user can execute the file, or search the directory (GNU)
    | -user: string@users  # Owned by this user (name or numeric ID)
    | -group: string@groups  # Owned by this group (name or numeric ID)
    | -uid: find-number  # Owner's numeric user ID is N
    | -gid: find-number  # Numeric group ID is N
    | -nouser  # No user has the file's user ID
    | -nogroup  # No group has the file's group ID
    | -acl  # Has an extended ACL (BSD)
    | -xattr  # Has extended attributes (BSD)
    | -xattrname: string@none  # Has the named extended attribute (BSD)
    | -flags: find-flags  # File flags (chflags(1)) match; `no` before a flag tests it is clear (BSD)
    | -context: string@none  # SELinux security context matches a shell pattern (GNU)
    | -size: find-size  # Size is N 512-byte blocks, or N units
    | -links: find-number  # Has N hard links
    | -inum: find-number  # Inode number is N
    | -samefile: path  # Same inode as this file (a hard link to it)
    | -amin: find-number  # Last accessed N minutes ago
    | -atime: find-time  # Last accessed N days ago
    | -anewer: path  # Accessed more recently than this file was modified
    | -newerat: string@$FIND_DATES  # Accessed after this date and time
    | -cmin: find-number  # Status last changed N minutes ago
    | -ctime: find-time  # Status last changed N days ago
    | -cnewer: path  # Status changed more recently than this file was modified
    | -newerct: string@$FIND_DATES  # Status changed after this date and time
    | -mmin: find-number  # Last modified N minutes ago
    | -mtime: find-time  # Last modified N days ago
    | -newer: path  # Modified more recently than this file
    | -mnewer: path  # Same as -newer (BSD)
    | -newermt: string@$FIND_DATES  # Modified after this date and time
    | -Bmin: find-number  # Created N minutes ago (BSD)
    | -Btime: find-time  # Created N days ago (BSD)
    | -Bnewer: path  # Created more recently than this file was modified (BSD)
    | -newerBt: string@$FIND_DATES  # Created after this date and time
    | -used: find-number  # Last accessed N days after its status last changed (GNU)
    | -true  # Always true
    | -false  # Always false
)]

# Actions: do something with the file. Without any, find prints each match (-print).
type find-action = [(
        -print  # Print the path and a newline
    | -print0  # Print the path and a NUL (for xargs -0)
    | -printf: find-format  # Print a format: %p path, %s size, %TY year modified, \n newline (GNU)
    | -fprint: path  # Like -print, into a file (GNU)
    | -fprint0: path  # Like -print0, into a file (GNU)
    | -fprintf: [file: path, format: find-format]  # Like -printf, into a file (GNU)
    | -ls  # List in `ls -dils` format
    | -fls: path  # Like -ls, into a file (GNU)
    | -delete  # Delete the file (implies -depth); true if that worked
    | -prune  # Do not descend into this directory
    | -quit  # Exit at once
    | -exec: string@(command --until [";" "+"])  # Run a command on the path `{}`; end with `;`, or `{} +` to batch
    | -execdir: string@(command --until [";" "+"])  # Like -exec, from the file's directory
    | -ok: string@(command --until [";"])  # Like -exec, asking first; end with `;`
    | -okdir: string@(command --until [";"])  # Like -execdir, asking first; end with `;`
)]

# --- find -----------------------------------------------------------------------------------------

# Show find's help or version instead of searching (GNU).
export extern find [
    (
        --help  # Print a usage summary
        | --version  # Print the version
        | -help  # Same as --help
        | -version  # Same as --version
    )
]

# Search directory trees for files that match an expression.
export extern find [
    ...start: path  # Starting points (default: the current directory)
    ...expr: find-expr  # Options, tests and actions joined by operators
    (
        -H  # Follow symbolic links named as starting points only
        | -L  # Follow all symbolic links
        | -P  # Never follow symbolic links (the default)
    )*
    -D: list<string@$FIND_DEBUG>  # Print diagnostics about these comma-separated topics (GNU)
    "-O<level>": string@$FIND_OPTIMIZE  # Query optimisation level, glued: -O3 (GNU)
    -E  # Use extended regular expressions for -regex and -iregex (BSD)
    -X  # Skip, with a warning, file names unsafe for xargs (BSD)
    -d  # Process a directory's contents before the directory itself (BSD; same as -depth)
    -s  # Visit each directory's entries in lexicographic order (BSD)
    -x  # Do not descend into directories on other file systems (BSD; same as -xdev)
    -f*: directory  # A starting point, even one that begins with `-` (BSD)
]
