# Completions for lsd, written in the completion language.
#
# lsd is an ls with colours, icons, trees and more (flags from `lsd --help`, lsd 1.x). The
# display styles, sort keys and blocks complete with descriptions; `--blocks` reads a comma list
# and `--date` a style or a `+FORMAT` strftime format. `--all`/`--almost-all` and
# `--recursive`/`--tree` exclude each other; of the layouts and of the sort orders the last wins.

# How `--date` shows dates.
const lsd_date_styles = [
    [value description];
    [date "Date and time (default)"]
    [locale "The locale's date format"]
    [relative "Relative to now (3 days ago)"]
]

# The blocks of the long view, in the order `--blocks` lists them.
const lsd_blocks = [
    [value description];
    [permission "Permissions"]
    [user "Owner"]
    [group "Group"]
    [context "Security context"]
    [size "Size"]
    [date "Modification date"]
    [name "File name"]
    [inode "Inode number"]
    [links "Number of hard links"]
    [git "Git status"]
]

# A `--date` value: a style, or a strftime format after `+` (`+%F`).
type lsd-date = string@$lsd_date_styles | ["+" text]

# List directory contents, with colours and icons.
export extern lsd [
    (
        | --all(-a)                               # Do not ignore entries starting with .
        | --almost-all(-A)                        # Do not list implied . and ..
    )?
    --color: string@[always auto never]           # When to use terminal colours [default: auto]
    --icon: string@[always auto never]            # When to print icons [default: auto]
    --icon-theme: string@[fancy unicode]          # Icon theme [default: fancy]
    --classify(-F)                                # Append an indicator (*/=>@|) to file names
    (
        | --long(-l)                              # Display extended metadata as a table
        | --oneline(-1)                           # One entry per line
    )*
    (
        | --recursive(-R)                         # Recurse into directories
        | --tree                                  # Recurse and display as a tree
    )?
    --classic                                     # Classic ls-like output
    --ignore-config                               # Ignore the configuration file
    --config-file: path                           # Use this configuration file
    --human-readable(-h)                          # For ls compatibility only (default)
    --depth: int                                  # Maximum recursion depth
    --directory-only(-d)                          # List directories themselves, not their contents
    --permission: string@[rwx octal attributes disable] # How to display permissions
    --size: string@[default short bytes]          # How to display sizes [default: default]
    --total-size                                  # Display the total size of directories
    --date: lsd-date                              # How to display dates [default: date]
    (
        | --timesort(-t)                          # Sort by modification time
        | --sizesort(-S)                          # Sort by size
        | --extensionsort(-X)                     # Sort by extension
        | --gitsort(-G)                           # Sort by git status
        | --versionsort(-v)                       # Natural sort of version numbers
        | --sort: string@[size time version extension git none]  # Sort by this key instead of name
        | --no-sort(-U)                           # Do not sort; directory order
    )*
    --reverse(-r)                                 # Reverse the sort order
    (
        | --group-dirs: string@[none first last]  # Group directories before or after files
        | --group-directories-first               # Same as --group-dirs=first
    )*
    --blocks: list<string@$lsd_blocks>            # Blocks to display, in order
    --no-symlink                                  # Do not display symlink targets
    --ignore-glob(-I)*: string@none               # Hide entries matching this glob
    --inode(-i)                                   # Display inode numbers
    --git(-g)                                     # Show git status (with --long)
    --dereference(-L)                             # Show info for symlink targets
    --context(-Z)                                 # Print the security context
    --hyperlink: string@[always auto never]       # Hyperlink file names [default: never]
    --header                                      # Display block headers
    --truncate-owner-after: int                   # Truncate user and group names after N characters
    --truncate-owner-marker: string@none          # Marker appended to truncated names
    --system-protected                            # Include Windows system-protected files
    --literal(-N)                                 # Print names without quoting
    ...paths: path                                # Files and directories to list
]

# Print help or the version.
export extern lsd [
    (
        | --help         # Print help
        | --version(-V)  # Print the version
    )
]
