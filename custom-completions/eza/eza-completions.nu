# nu-version: 0.116.2
# Completions for eza v0.23, a modern replacement for ls, in the completion language.
# Load with `use eza-completions.nu *`.

# Fields --sort accepts.
const EZA_SORT = [[value description];
    [name "Name, case-sensitive"] [Name "Name, uppercase first"]
    [extension "Extension, case-sensitive"] [Extension "Extension, uppercase first"]
    [size "File size"] [type "File type"] [inode "Inode number"]
    [modified "Modification time"] [date "Alias of modified"] [time "Alias of modified"] [old "Alias of modified"]
    [new "Modification time, newest first"]
    [changed "Status change time"] [accessed "Access time"] [created "Creation time"]
    [none "Unsorted (directory order)"]
]

# Timestamp styles for --time-style, or `+FORMAT` (strftime) for a custom one.
const EZA_TIME_STYLES = [[value description];
    [default "Locale-dependent default"] [iso "ISO date, time for recent files"] [long-iso "YYYY-MM-DD HH:MM"]
    [full-iso "Full timestamp with nanoseconds and zone"] [relative "Relative time, e.g. 2 hours ago"]
    ["+" "A custom strftime format, e.g. +%Y-%m-%d"]
]

# Help or version instead of a listing.
export extern eza [
    (
        --help  # show list of command-line options
        | --version(-v)  # show version of eza
    )
]

# A modern, maintained replacement for ls.
#
# It uses colours for information by default, helping you distinguish between
# many types of files, such as whether you are the owner, or in the owning group.
#
# It also has extra features not present in the original ls, such as viewing
# the Git status for a directory, or recursing into directories with a tree view.
@at-most-one [--oneline --long --grid]
@at-most-one [--recurse --tree]
@at-most-one [--only-dirs --only-files]
@at-most-one [--group-directories-first --group-directories-last]
@at-most-one [--binary --bytes]
@at-most-one [--colour --color]
@at-most-one [--colour-scale --color-scale]
@at-most-one [--colour-scale-mode --color-scale-mode]
@at-most-one [--show-symlinks --no-symlinks]
@at-most-one [--modified --accessed --created --changed --time]
export extern eza [
    ...paths: path  # Files and folders to list
    --oneline(-1)  # display one entry per line
    --long(-l)  # display extended file metadata as a table
    --grid(-G)  # display entries as a grid (default)
    --across(-x)  # sort the grid across, rather than downwards
    --recurse(-R)  # recurse into directories
    --tree(-T)  # recurse into directories as a tree
    --dereference(-X)  # dereference symbolic links when displaying information
    --classify(-F)[=]: string@[always auto never]  # display type indicator by file names
    --colour[=]: string@[always auto never]  # when to use terminal colours
    --color[=]: string@[always auto never]  # when to use terminal colors
    --colour-scale[=]: string@[all age size]  # highlight levels of 'field' distinctly
    --color-scale[=]: string@[all age size]  # highlight levels of 'field' distinctly
    --colour-scale-mode: string@[fixed gradient]  # use gradient or fixed colors in --colour-scale
    --color-scale-mode: string@[fixed gradient]  # use gradient or fixed colors in --color-scale
    --icons[=]: string@[always auto never]  # when to display icons
    --no-quotes  # don't quote file names with spaces
    --hyperlink  # display entries as hyperlinks
    --absolute[=]: string@[on follow off]  # display entries with their absolute path (on, follow, off)
    --follow-symlinks  # drill down into symbolic links that point to directories
    --width(-w): int@none  # set screen width in columns
    --all(-a)*  # show hidden and 'dot' files. Use this twice to also show the '.' and '..' directories
    --almost-all(-A)  # equivalent to --all; included for compatibility with `ls -A`
    --treat-dirs-as-files(-d)  # list directories as files; don't list their contents
    --only-dirs(-D)  # list only directories
    --only-files(-f)  # list only files
    --show-symlinks  # explicitly show symbolic links (for use with --only-dirs | --only-files)
    --no-symlinks  # do not show symbolic links
    --level(-L): int@none  # limit the depth of recursion
    --reverse(-r)  # reverse the sort order
    --sort(-s): string@$EZA_SORT  # which field to sort by
    --group-directories-first  # list directories before other files
    --group-directories-last  # list directories after other files
    --ignore-glob(-I): string@none  # glob patterns (pipe-separated) of files to ignore
    --git-ignore  # ignore files mentioned in '.gitignore'
    --binary(-b)  # list file sizes with binary prefixes
    --bytes(-B)  # list file sizes in bytes, without any prefixes
    --group(-g)  # list each file's group
    --smart-group  # only show group if it has a different name from owner
    --header(-h)  # add a header row to each column
    --links(-H)  # list each file's number of hard links
    --inode(-i)  # list each file's inode number
    --modified(-m)  # use the modified timestamp field
    --mounts(-M)  # show mount details (Linux and Mac only)
    --numeric(-n)  # list numeric user and group IDs
    --flags(-O)  # list file flags (Mac, BSD, and Windows only)
    --blocksize(-S)  # show size of allocated file system blocks
    --time(-t): string@[modified accessed created changed]  # which timestamp field to list
    --accessed(-u)  # use the accessed timestamp field
    --created(-U)  # use the created timestamp field
    --changed  # use the changed timestamp field
    --time-style: string@$EZA_TIME_STYLES  # how to format timestamps (also a custom style '+<FORMAT>' like '+%Y-%m-%d %H:%M')
    --total-size  # show the size of a directory as the size of all files and directories inside (unix only)
    --octal-permissions(-o)  # list each file's permission in octal format
    --no-permissions  # suppress the permissions field
    --no-filesize  # suppress the filesize field
    --no-user  # suppress the user field
    --no-time  # suppress the time field
    --stdin  # read file names from stdin
    --[no-]git  # list each file's Git status, if tracked or ignored
    --git-repos  # list root of git-tree status
    --git-repos-no-status  # list each git-repos branch name (much faster)
    --extended  # list each file's extended attributes and sizes
    --context(-Z)  # list each file's security context
]
