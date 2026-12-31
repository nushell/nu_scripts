# Completions for pls (pls-rs/pls), in the completion language.

const PLS_DETAILS = {
    dev: "Device ID"
    ino: "Inode number"
    nlink: "Number of hard links"
    typ: "Entry type character"
    perm: "Symbolic Unix permissions"
    oct: "Octal Unix permissions"
    user: "Owner user name"
    uid: "Owner numeric UID"
    group: "Owner group name"
    gid: "Owner numeric GID"
    size: "File storage size"
    blocks: "Allocated filesystem blocks"
    btime: "Creation timestamp"
    ctime: "Metadata change timestamp"
    mtime: "Modification timestamp"
    atime: "Last access timestamp"
    git: "Git working-tree status"
    none: "Clear all detail columns"
    std: "Standard columns (nlink, typ, perm, user, group, size, mtime)"
    all: "All available metadata columns"
}

const PLS_UNITS = {
    binary: "Binary 2^10 prefixes (KiB, MiB, GiB)"
    decimal: "Decimal 10^3 prefixes (kB, MB, GB)"
    none: "Exact byte counts with no unit prefix"
}

const PLS_TYPES = {
    dir: "Directory"
    symlink: "Symbolic link"
    fifo: "Named pipe (FIFO)"
    socket: "Unix domain socket"
    block-device: "Block special device"
    char-device: "Character special device"
    file: "Regular file"
    none: "Match no entry types"
    all: "Match all entry types"
}

const PLS_SORT_FIELDS = {
    dev: "Device ID (ascending)"
    dev_: "Device ID (descending)"
    ino: "Inode number (ascending)"
    ino_: "Inode number (descending)"
    nlink: "Hard-link count (ascending)"
    nlink_: "Hard-link count (descending)"
    typ: "Entry type (ascending)"
    typ_: "Entry type (descending)"
    cat: "Category: dirs before files"
    cat_: "Category: files before dirs"
    user: "Owner user name (A-Z)"
    user_: "Owner user name (Z-A)"
    uid: "Owner numeric UID (ascending)"
    uid_: "Owner numeric UID (descending)"
    group: "Owner group name (A-Z)"
    group_: "Owner group name (Z-A)"
    gid: "Owner numeric GID (ascending)"
    gid_: "Owner numeric GID (descending)"
    size: "File size (smallest first)"
    size_: "File size (largest first)"
    blocks: "Allocated blocks (ascending)"
    blocks_: "Allocated blocks (descending)"
    btime: "Creation timestamp (oldest first)"
    btime_: "Creation timestamp (newest first)"
    ctime: "Status-change timestamp (oldest first)"
    ctime_: "Status-change timestamp (newest first)"
    mtime: "Modification timestamp (oldest first)"
    mtime_: "Modification timestamp (newest first)"
    atime: "Access timestamp (oldest first)"
    atime_: "Access timestamp (newest first)"
    name: "Exact entry name (A-Z)"
    name_: "Exact entry name (Z-A)"
    cname: "Canonical name without leading symbols (A-Z)"
    cname_: "Canonical name without leading symbols (Z-A)"
    ext: "File extension (A-Z)"
    ext_: "File extension (Z-A)"
    none: "Disable sorting"
}

# Discover installed Open VSX icon packs from pls's data directory.
@refresh --watch [~/.local/share/pls/icon-packs "~/Library/Application Support/pls/icon-packs"]
def pls-icon-packs []: nothing -> table<name: string, description: string> {
    let xdg = ($env | get -o XDG_DATA_HOME | default ("~/.local/share" | path expand))
    let candidates = [
        ($xdg | path join "pls" "icon-packs")
        ("~/Library/Application Support/pls/icon-packs" | path expand)
    ] | uniq

    $candidates | each {|root|
        if not ($root | path exists) { return [] }
        let dirs = try { %ls $root | where type == dir } catch { return [] }
        $dirs | each {|d|
            let id = ($d.name | path basename)
            let pkg_json = ($d.name | path join "extension" "package.json")
            let desc = if ($pkg_json | path exists) {
                try { open $pkg_json | get -o displayName | default "Installed icon pack" } catch { "Installed icon pack" }
            } else {
                "Installed icon pack"
            }
            {name: $id, description: $desc}
        }
    } | flatten | uniq-by name
}

# Prettier and powerful ls(1) with .pls.yml specs, collapsing, and detail views.
export extern pls [
    ...paths: path                                  # Files or directories to list
    --det(-d)*: string@$PLS_DETAILS                 # Metadata columns to display
    --header(-H)*: bool                             # Show column headers above table
    --unit(-u)*: string@$PLS_UNITS                  # Unit system for file sizes
    --grid(-g)*: bool                               # Display entries in multi-column grid
    --down(-D)*: bool                               # Order multi-column grid top-to-bottom
    --icon(-i)*: bool                               # Show file and directory icons
    --suffix(-S)*: bool                             # Show entry type indicator suffixes
    --sym(-l)*: bool                                # Show symbolic link targets
    --collapse(-c)*: bool                           # Nest dependent files under parent files
    --align(-a)*: bool                              # Align names accounting for leading dots
    --typ(-t)*: string@$PLS_TYPES                   # Entry types to include in listing
    --imp(-I)*: int                                 # Minimum importance cutoff
    --exclude(-e)*: string                          # Hide entries matching byte regex
    --only(-o)*: string                             # Show only entries matching byte regex
    --sort(-s)*: string@$PLS_SORT_FIELDS                       # Sort fields (append _ to reverse order)
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
]

# Manage Open VSX icon packs for graphic terminal icons.
export extern "pls icon-pack" [
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
]

# Download and install an icon pack from Open VSX.
export extern "pls icon-pack add" [
    source: string                                  # Open VSX publisher.extension ID or URL
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
]

# List themes provided by all or a specific installed icon pack.
export extern "pls icon-pack list(ls)" [
    source?: string@pls-icon-packs.name             # Installed icon pack ID
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
]

# Remove an installed icon pack.
export extern "pls icon-pack remove(rm)" [
    source: string@pls-icon-packs.name              # Installed icon pack ID to remove
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
]

# Bust the rasterized Kitty SVG icon cache.
export extern "pls icon-pack bust" [
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
]
