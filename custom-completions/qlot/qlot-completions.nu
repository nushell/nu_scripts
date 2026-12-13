# Completions for qlot, the project-local Quicklisp dependency manager for Common Lisp.
#
# Modeled directly from qlot/src/cli.lisp and qlot/src/source/*.lisp.

const QLOT_SOURCES = {
    ql: "Quicklisp distribution project (ql <project> [version])"
    ultralisp: "Ultralisp fast-moving Common Lisp distribution"
    github: "GitHub repository (github <project> <user/repo>)"
    git: "Git repository URL (git <project> <url>)"
    http: "HTTP/HTTPS tarball archive (http <project> <url>)"
    local: "Local filesystem directory (local <project> <path>)"
    asdf: "Pinned ASDF version (asdf <version>)"
    dist: "Custom Quicklisp-compatible dist (dist <name> <url>)"
}

const QLOT_DISTS = {
    quicklisp: "Official Quicklisp distribution"
    "https://dist.ultralisp.org/": "Ultralisp community rolling distribution"
}

# Parse declared project names from local qlfile and qlfile.lock.
@refresh --watch [qlfile qlfile.lock]
def qlot-projects []: nothing -> table<value: string, description: string> {
    try {
        let from_qlfile = (
            if ("qlfile" | path exists) {
                open --raw qlfile
                | lines
                | parse --regex '^\s*(?<src>ql|ultralisp|github|git|http|local|dist)\s+(?<value>[^\s#]+)'
                | where {|r| $r.value != ":all" }
                | each {|r| {value: $r.value, description: $"($r.src) dependency from qlfile"} }
            } else { [] }
        )
        let from_lock = (
            if ("qlfile.lock" | path exists) {
                open --raw qlfile.lock
                | parse --regex '\("(?<value>[A-Za-z0-9_.*+!/-]+)"\s+\.'
                | each {|r| {value: $r.value, description: "Locked library from qlfile.lock"} }
            } else { [] }
        )
        ($from_qlfile ++ $from_lock) | uniq-by value
    } catch { [] }
}

# Project-local Common Lisp library manager built on Quicklisp.
@global [--dir --no-color --quiet --help]
export extern qlot [
    --dir: directory@cwd                                                        # Project directory in which to run Qlot
    --no-color                                                              # Disable ANSI terminal coloring
    --quiet                                                                 # Suppress output except errors and warnings
    --version                                                               # Show Qlot version and exit
    --help                                                                  # Show Qlot usage help
]

# Initialize a Common Lisp project with a fresh qlfile.
export extern "qlot init" [
    --dist: string@$QLOT_DISTS | string                                     # Add an initial distribution to qlfile
]

# Install all libraries pinned in qlfile / qlfile.lock into ./.qlot.
export extern "qlot install" [
    --no-deps                                                               # Skip scanning local .asd system dependencies
    --cache: directory                                                      # Directory to cache intermediate build artifacts
    --no-cache                                                              # Disable shared Qlot cache for this run
    --jobs: int                                                             # Number of parallel installation threads (default 4)
    --debug                                                                 # Enable verbose Qlot debug logging
]

# Update libraries and rewrite pinned versions in qlfile.lock.
export extern "qlot update" [
    --no-deps                                                               # Skip scanning local .asd system dependencies
    --cache: directory                                                      # Directory to cache intermediate build artifacts
    --no-cache                                                              # Disable shared Qlot cache for this run
    --jobs: int                                                             # Number of parallel update threads (default 4)
    --debug                                                                 # Enable verbose Qlot debug logging
    --project*: string@qlot-projects | string                               # Deprecated comma-separated project filter
    ...projects: string@qlot-projects | string                              # Specific project names to update
]

# Add a library entry to qlfile and run qlot install.
export extern "qlot add" [
    --no-install                                                            # Modify qlfile without running qlot install
    --debug                                                                 # Enable verbose Qlot debug logging
    --upstream                                                              # Track latest upstream git branch for Quicklisp project
    --branch: string                                                        # Pin Git/GitHub source to branch name
    --tag: string                                                           # Pin Git/GitHub source to tag name
    --ref: string                                                           # Pin Git/GitHub source to commit SHA
    --dist: string                                                          # Select Quicklisp distribution for project
    source: string@$QLOT_SOURCES | string                                   # Source type, project name, or user/repo
    ...args: string | path                                                  # Project name, URL/repo/path, and source options
]

# Remove libraries from qlfile and update ./.qlot installation.
export extern "qlot remove" [
    --no-install                                                            # Remove from qlfile without running qlot install
    --debug                                                                 # Enable verbose Qlot debug logging
    (...projects: string@qlot-projects | string)+                           # Project names to remove from qlfile
]

# Verify that ./.qlot matches qlfile and qlfile.lock.
export extern "qlot check" [
    --debug                                                                 # Enable verbose Qlot debug logging
]

# Check whether newer upstream versions exist for installed libraries.
export extern "qlot outdated" [
    --debug                                                                 # Enable verbose Qlot debug logging
    ...projects: string@qlot-projects | string                              # Optional subset of project names to check
]

# Execute a Lisp or shell command with project-local Quicklisp (.qlot) active.
export extern "qlot exec" [
    ...command: string@command                                              # Command and arguments (e.g. sbcl, ros run)
]

# Bundle all project dependencies into a standalone directory (default .bundle-libs/).
export extern "qlot bundle" [
    --output: directory                                                     # Destination bundle directory (default .bundle-libs/)
    --exclude*: string@qlot-projects | string                               # Exclude system name and its dependencies
    --debug                                                                 # Enable verbose Qlot debug logging
]
