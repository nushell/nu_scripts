# Completions for Darcs 2.18.6 (`darcs`), modeled in Nushell's completion language.

def --wrapped darcs-lines [...args: string]: nothing -> list<string> {
    try {
        let out = ^darcs ...$args | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

const darcs_prefs = {
    test: "Shell command executed by darcs test and record --test"
    predist: "Shell command executed before darcs dist builds archive"
    boringfile: "Repository path to custom boring ignore file"
    binariesfile: "Repository path to custom binary regex file"
}

# Tags recorded in the Darcs repository
@refresh 30sec --watch [_darcs/hashed_inventory]
def darcs-tags []: nothing -> list<string> {
    darcs-lines show tags
}

# Tracked files in the Darcs working tree
@refresh 15sec --watch [_darcs/index _darcs/hashed_inventory]
def darcs-tracked-files []: nothing -> list<string> {
    darcs-lines show files --no-directories
    | each {|f| $f | str replace --regex '^\./' '' }
}

# Unrecorded changed files in the working tree
@refresh 10sec --watch [_darcs/index]
def darcs-changed-files []: nothing -> table<value: string, description: string> {
    let kinds = {M: 'Modified', A: 'Added', R: 'Removed', F: 'Moved'}
    darcs-lines whatsnew --summary
    | parse --regex '^(?<code>[MARF!])\s+\./(?<value>\S+)'
    | each {|r| {value: $r.value, description: ($kinds | get --optional $r.code | default $r.code)} }
}

# Recent patches from `darcs log` with hash and title
@refresh 20sec --watch [_darcs/hashed_inventory]
def darcs-patches []: nothing -> table<hash: string, description: string> {
    darcs-lines log --max-count 50 --machine-readable
    | parse --regex '^patch\s+(?<hash>[0-9a-f]{12,64})'
    | each {|r| {hash: $r.hash, description: 'Recorded patch'} }
}

# Known peer repositories from `_darcs/prefs/repos` and `defaultrepo`
@refresh 30sec --watch [_darcs/prefs/repos _darcs/prefs/defaultrepo]
def darcs-repos []: nothing -> list<string> {
    let repos = try { open --raw _darcs/prefs/repos | lines | where $it != '' } catch { [] }
    let def_repo = try { open --raw _darcs/prefs/defaultrepo | lines | where $it != '' } catch { [] }
    ($def_repo ++ $repos) | uniq
}

# Repository patch authors
@refresh 1min --watch [_darcs/hashed_inventory]
def darcs-authors []: nothing -> list<string> {
    darcs-lines show authors
    | parse --regex '^\s*\d+\s+(?<author>.+)$'
    | get author
    | each { str trim }
}

# Match a single non-tag patch (`matchOneNontag`)
type darcs-match-one-nontag = (
    --match: string                            # Select single patch matching expression
    --patch(-p): string                        # Select single patch matching regex
    --hash: string@darcs-patches.hash          # Select single patch by hash prefix
)

# Match at most one patch or tag (`matchUpToOne`)
type darcs-match-up-to-one = (
    ...darcs-match-one-nontag
    --tag(-t): string@darcs-tags               # Select single tag matching regex
    --index(-n): int                           # Select single patch by 1-based index
)

# Match a clone target context (`matchOneContext`)
type darcs-match-one-context = (
    --to-match: string                         # Clone up to patch matching expression
    --to-patch: string                         # Clone up to patch matching regex
    --to-hash: string@darcs-patches.hash       # Clone up to patch hash prefix
    --tag(-t): string@darcs-tags               # Clone state at tag matching regex
    --context: path                            # Clone state specified by context file
)

# Match multiple patches (`matchSeveral`)
type darcs-match-several = (
    --matches*: string                         # Select patches matching expression
    --patches(-p)*: string                     # Select patches matching regex
    --tags(-t)*: string@darcs-tags             # Select patches up to matching tags
    --hash*: string@darcs-patches.hash         # Select patch by hash prefix
)

# Upper-bound range match options (`matchTo`)
type darcs-match-to = (
    --to-match: string                         # Select changes up to matching patch
    --to-patch: string                         # Select changes up to patch regex
    --to-hash: string@darcs-patches.hash       # Select changes up to patch hash
    --to-tag: string@darcs-tags                 # Select changes up to tag regex
)

# Lower-bound range match options (`matchFrom`)
type darcs-match-from = (
    --from-match: string                       # Select changes starting from match
    --from-patch: string                       # Select changes starting from patch regex
    --from-hash: string@darcs-patches.hash     # Select changes starting from patch hash
    --from-tag: string@darcs-tags               # Select changes starting from tag regex
)

# Patch range match options (`matchRange`)
type darcs-match-range = (
    ...darcs-match-to
    ...darcs-match-from
    --last: int                                # Select the last N patches
    --index(-n): [start: int ("-" end: int)?]  # Select patch index N or range N-M
)

# Match several patches or from/last (`matchSeveralOrLast`)
type darcs-match-several-or-last = (
    ...darcs-match-from
    --last: int                                # Select the last N patches
    ...darcs-match-several
)

# Match several patches or up-to/last (`matchSeveralOrFirst`)
type darcs-match-several-or-first = (
    ...darcs-match-to
    --last: int                                # Select the first/last N patches
    ...darcs-match-several
)

# Match any range or set of patches (`matchSeveralOrRange`)
type darcs-match-several-or-range = (
    ...darcs-match-range
    ...darcs-match-several
)

# Interactive vs non-interactive selection options
type darcs-interactive-flags = (
    (
        --all(-a)                              # Answer yes to all patches
        | --no-interactive                     # Answer yes without interactive prompts
        | --interactive(-i)                    # Prompt interactively for each patch
    )?
)

# Dependency prompting options
type darcs-select-deps-flags = (
    (
        --no-deps                              # Skip patches with unselected dependencies
        | --auto-deps(--dont-prompt-for-dependencies)  # Automatically include dependencies
        | --prompt-deps(--prompt-for-dependencies)  # Prompt for dependent patches
    )?
)

# Diff algorithm choice
type darcs-diff-algo-flags = (
    (
        --myers                                # Use standard Myers diff algorithm
        | --patience                           # Use patience diff algorithm
    )?
)

# Long patch comment editing options
type darcs-long-comment-flags = (
    (
        --edit-long-comment                    # Always open editor for long description
        | --skip-long-comment                  # Never prompt for long description
        | --prompt-long-comment                # Ask whether to edit long description
    )?
)

# Conflict handling strategy options
type darcs-conflict-flags = (
    (
        --mark-conflicts                       # Insert conflict markers in working files
        | --allow-conflicts                    # Apply conflicts without marking files
        | --external-merge: string             # Resolve conflicts using external tool
        | --no-allow-conflicts(--dont-allow-conflicts --no-resolve-conflicts)  # Refuse patches that cause conflicts
        | --skip-conflicts                     # Skip patches that would conflict
    )?
)

# Cryptographic patch bundle signing options
type darcs-sign-flags = (
    (
        --sign                                 # Sign patch bundle with default GPG key
        | --sign-as: string                    # Sign patch bundle with specified GPG key
        | --sign-ssl: path                     # Sign patch bundle using OpenSSL key file
        | --no-sign(--dont-sign)               # Do not sign patch bundle
    )?
)

# Bundle signature verification options
type darcs-verify-flags = (
    (
        --verify: path                         # Verify GPG signature against keyring
        | --verify-ssl: path                   # Verify OpenSSL signature against keys
        | --no-verify                          # Do not verify patch bundle signatures
    )?
)

# Output file options (`-o` / `-O[=DIR]`)
type darcs-output-flags = (
    (
        --output(-o): path                     # Write bundle to explicit filename or '-'
        | --output-auto-name(-O)[=]: directory # Write auto-named bundle into directory
    )?
)

# Working tree look-for-adds/moves/replaces flags
type darcs-lookfor-flags = (
    --[no-]look-for-adds(-l)                   # Check untracked files for additions
    --dont-look-for-adds                       # Ignore untracked files
    --[no-]look-for-moves                      # Detect unrecorded file moves
    --dont-look-for-moves                      # Disable automatic move detection
    --[no-]look-for-replaces                   # Detect token replacements
    --dont-look-for-replaces                   # Disable automatic replace detection
    --[no-]boring                              # Include boring ignored files too
)

# Patch format selection flags
type darcs-format-flags = (
    (
        --darcs-3                              # Use experimental Darcs-3 patch format
        | --darcs-2                            # Use standard Darcs-2 patch format
        | --darcs-1                            # Use legacy Darcs-1 hashed format
    )?
)

# Darcs patch-theory distributed version control system
@global [
    --repodir
    --help
    --list-options
    --disable
    --quiet
    --standard-verbosity
    --verbose
    --debug
    --timings
    --no-cache
    --ignore-times
    --no-ignore-times
    --prehook
    --no-prehook
    --prompt-prehook
    --run-prehook
    --posthook
    --no-posthook
    --prompt-posthook
    --run-posthook
]
@prefix
@at-most-one [--quiet --standard-verbosity --verbose]
@at-most-one [--prehook --no-prehook]
@at-most-one [--posthook --no-posthook]
@at-most-one [--prompt-prehook --run-prehook]
@at-most-one [--prompt-posthook --run-posthook]
export extern darcs [
    --repodir: directory@cwd                   # Run command in specified repository dir
    --help                                     # Display command usage and options
    --list-options                             # Emit plain list of command options
    --disable                                  # Disable execution of this command
    --quiet(-q)                                # Suppress informational output
    --standard-verbosity                       # Use normal informational output
    --verbose(-v)                              # Enable verbose output
    --debug                                    # Print internal debug diagnostics
    --timings                                  # Print execution timing breakdown
    --no-cache                                 # Do not use global patch caches
    --[no-]ignore-times                        # Ignore file mtimes and hash contents
    --prehook: string                          # Command to run before Darcs command
    --no-prehook                               # Disable configured prehook
    --prompt-prehook                           # Prompt before running prehook
    --run-prehook                              # Run prehook without prompting
    --posthook: string                         # Command to run after Darcs command
    --no-posthook                              # Disable configured posthook
    --prompt-posthook                          # Prompt before running posthook
    --run-posthook                             # Run posthook without prompting
    --version(-V)                              # Print Darcs version string
    --exact-version                            # Print exact build metadata and deps
    --commands                                 # List available top-level commands
]

# Schedule new files and directories to be tracked
export extern "darcs add" [
    --[no-]boring                              # Allow adding files matching boring rules
    --[no-]case-ok                             # Allow filenames differing only in case
    --[no-]reserved-ok                         # Allow Windows-reserved filenames
    --[no-]recursive(-r)                       # Recurse into subdirectories
    --not-recursive                            # Do not recurse into subdirectories
    --dry-run(-n)                              # List files that would be added
    --umask: string                            # Set explicit file creation umask
    --
    ...paths: path
]

# Modify an already-recorded patch with working tree changes
export extern "darcs amend(amend-record)" [
    --unrecord                                 # Remove hunks from target patch
    --record                                   # Add more hunks to target patch (default)
    --not-in-remote*: string@darcs-repos       # Consider only patches absent from remote
    --[no-]test                                # Run repository test suite before amending
    --leave-test-directory                     # Keep temporary test directory on failure
    --remove-test-directory                    # Delete temporary test directory
    --author(-A): string@darcs-authors         # Override patch author identity
    --select-author                            # Pick author interactively from list
    --name(-m): string                         # Replace patch summary title
    --[no-]ask-deps                            # Manually select explicit patch deps
    --[no-]keep-date                           # Preserve original patch timestamp
    --[no-]set-scripts-executable              # Make #! script files executable
    --umask: string                            # Set explicit file creation umask
    ...darcs-match-one-nontag
    ...darcs-interactive-flags
    ...darcs-long-comment-flags
    ...darcs-lookfor-flags
    ...darcs-diff-algo-flags
    --
    ...paths: path
]

# Annotate each line of a tracked file with the patch that last touched it
export extern "darcs annotate" [
    --machine-readable                         # Emit machine-parseable patch hashes
    --human-readable                           # Emit normal human-readable annotations
    --with-patch-index                         # Build or update patch index during query
    --no-patch-index                           # Do not build patch index
    ...darcs-match-up-to-one
    path: string@darcs-tracked-files           # File or directory to annotate
]

# Apply a Darcs patch bundle file to the repository
export extern "darcs apply" [
    --[no-]reorder-patches                     # Reorder local-only patches above applied
    --dry-run(-n)                              # Preview patches without applying
    --xml-output                               # Format dry-run summary as XML
    --[no-]test                                # Run repository test script
    --leave-test-directory                     # Keep test directory on failure
    --remove-test-directory                    # Remove test directory
    --[no-]set-scripts-executable              # Make #! script files executable
    --[no-]reverse                             # Present patches in reverse order
    --[no-]pause-for-gui                       # Pause for external GUI diff/merge tool
    --umask: string                            # Set explicit file creation umask
    ...darcs-verify-flags
    ...darcs-interactive-flags
    ...darcs-match-several
    ...darcs-conflict-flags
    ...darcs-diff-algo-flags
    patchfile?: path                           # Patch bundle file (or stdin)
]

# Verify consistency of recorded patches against pristine tree
export extern "darcs check" [
    --umask: string                            # Set explicit file creation umask
    ...darcs-diff-algo-flags
]

# Make a copy of an existing local or remote Darcs repository
export extern "darcs clone(get put)" [
    --repo-name: directory                     # Output directory name
    (
        --lazy                                 # Fetch patch files on demand
        | --complete                           # Download every historical patch file
    )?
    --[no-]set-default                         # Record source as default push/pull repo
    --[no-]inherit-default                     # Inherit defaultrepo from source repo
    --[no-]set-scripts-executable              # Make #! script files executable
    (
        --with-working-dir                     # Populate working tree files (default)
        | --no-working-dir                     # Create bare repository without working dir
    )?
    --[no-]packs                               # Download packed repository tarballs
    --with-patch-index                         # Build patch index after cloning
    --no-patch-index                           # Skip building patch index
    --[no-]prefs-templates                     # Populate _darcs/prefs templates
    --with-prefs-templates                     # Create template preference files
    --no-prefs-templates                       # Create empty preference files
    --remote-darcs: string                     # Path to darcs executable on remote host
    --umask: string                            # Set explicit file creation umask
    ...darcs-match-one-context
    source: string                             # Source repository path or URL
    destination?: directory                    # Destination directory
]

# Convert repositories between Darcs formats or Git fast-import streams
export extern "darcs convert" []

# Upgrade a legacy Darcs-1 repository to Darcs-2 format
export extern "darcs convert darcs-2" [
    --repo-name: directory                     # Output repository directory
    --[no-]set-scripts-executable              # Make #! script files executable
    --with-working-dir                         # Populate working tree
    --no-working-dir                           # Create bare repository
    --with-patch-index                         # Build patch index
    --no-patch-index                           # Skip patch index
    --remote-darcs: string                     # Remote darcs binary path
    --umask: string                            # Set explicit file creation umask
    ...darcs-format-flags
    source: directory                          # Source Darcs-1 repository
    destination?: directory                    # Target Darcs-2 directory
]

# Export Darcs repository history as a Git fast-export stream
export extern "darcs convert export" [
    --read-marks: path                         # Read existing marks file for incremental
    --write-marks: path                        # Write updated marks file after export
    --remote-darcs: string                     # Remote darcs binary path
]

# Import a Git fast-export stream on stdin into a new Darcs repository
export extern "darcs convert import" [
    --repo-name: directory                     # Destination repository directory
    --read-marks: path                         # Read existing marks file
    --write-marks: path                        # Write updated marks file
    --[no-]set-scripts-executable              # Make #! script files executable
    --with-working-dir                         # Populate working tree
    --no-working-dir                           # Create bare repository
    --with-patch-index                         # Build patch index
    --no-patch-index                           # Skip patch index
    --with-prefs-templates                     # Populate template preference files
    --no-prefs-templates                       # Create empty preference files
    --umask: string                            # Set explicit file creation umask
    ...darcs-format-flags
    ...darcs-diff-algo-flags
    destination?: directory                    # Target repository directory
]

# Produce a unified or external diff between versions or working tree
export extern "darcs diff" [
    --diff-command: string                     # External diff command (%1 %2)
    --diff-opts*: string                       # Extra arguments passed to `diff`
    --[no-]unified(-u)                         # Pass -u unified format to diff
    --[no-]store-in-memory                     # Construct compared trees in memory
    --[no-]pause-for-gui                       # Pause for external GUI diff viewer
    ...darcs-match-one-nontag
    ...darcs-match-range
    ...darcs-lookfor-flags
    --
    ...paths: path
]

# Create a release distribution archive (`.tar.gz` or `.zip`)
export extern "darcs dist" [
    --dist-name(-d): string                    # Archive basename and top directory
    --zip                                      # Create .zip archive instead of .tar.gz
    --[no-]set-scripts-executable              # Set executable bit on scripts
    --[no-]store-in-memory                     # Construct tree in memory
    ...darcs-match-up-to-one
]

# Fetch new patches from remote repository into a local patch bundle
export extern "darcs fetch" [
    --dry-run(-n)                              # List patches that would be fetched
    --[no-]summary(-s)                         # Show per-file change summary
    --[no-]set-default                         # Save remote as default repository
    --[no-]inherit-default                     # Inherit remote's default repository
    --ignore-unrelated-repos                   # Fetch even with no common history
    (
        --intersection                         # Fetch patches common to all remotes
        | --union                              # Fetch union of patches from remotes
        | --complement                         # Fetch patches in 1st absent from rest
    )?
    --remote-darcs: string                     # Remote darcs binary path
    ...darcs-match-several
    ...darcs-interactive-flags
    ...darcs-select-deps-flags
    ...darcs-output-flags
    ...darcs-diff-algo-flags
    ...repositories: string@darcs-repos
]

# Check or repair CRC checksums of gzipped patch files
export extern "darcs gzcrcs" [
    (
        --check                                # Report corrupt gzip CRCs
        | --repair                             # Rewrite corrupt gzip CRCs
    )
    --just-this-repo                           # Skip sibling caches and linked repos
]

# Display help about Darcs commands or configuration
export extern "darcs help" [
    --markdown                                 # Emit manual in Markdown format
    topic?: string                             # Command or help topic
    subcommand?: string                        # Subcommand name
]

# Create an empty Darcs repository in the target directory
export extern "darcs initialize(init)" [
    --repo-name: directory                     # Directory to initialize
    --with-working-dir                         # Create working directory (default)
    --no-working-dir                           # Create bare repository
    --with-patch-index                         # Enable patch index from start
    --no-patch-index                           # Disable patch index
    --hashed                                   # Deprecated alias for --darcs-1
    --with-prefs-templates                     # Create template preference files
    --no-prefs-templates                       # Create empty preference files
    --umask: string                            # Set explicit file creation umask
    ...darcs-format-flags
    directory?: directory                      # Target repository directory
]

# List patches in the repository history
export extern "darcs log(changes)" [
    --max-count: int                           # Show at most N matching patches
    --[no-]only-to-files                       # Show only hunks affecting listed files
    (
        --context                              # Output context file for `clone --context`
        | --xml-output                         # Output log in XML format
        | --human-readable                     # Normal human-readable log output
        | --machine-readable                   # Machine-readable internal patch format
        | --number                             # Number patches for `--index`
        | --count                              # Print matching patch count only
    )?
    --[no-]summary(-s)                         # Summarize file changes per patch
    --[no-]unified(-u)                         # Show patch hunks with context lines
    --[no-]reverse                             # Show oldest patches first
    --repo: string@darcs-repos                 # Inspect remote or local repository URL
    --remote-darcs: string                     # Remote darcs binary path
    --with-patch-index                         # Create or use patch index
    --no-patch-index                           # Do not create patch index
    ...darcs-match-several-or-range
    ...darcs-interactive-flags
    --
    ...paths: path
]

# Mark unresolved patch conflicts in the working tree
export extern "darcs mark-conflicts" [
    --dry-run(-n)                              # Check for conflicts without modifying files
    --xml-output                               # Format dry-run output as XML
    --umask: string                            # Set explicit file creation umask
    ...darcs-diff-algo-flags
]

# Move or rename tracked files or directories
export extern "darcs move(mv)" [
    --[no-]case-ok                             # Allow target differing only in letter case
    --[no-]reserved-ok                         # Allow Windows-reserved filenames
    --umask: string                            # Set explicit file creation umask
    --
    ...paths: path
]

# Optimize repository storage, caches, compression, and patch index
export extern "darcs optimize" []

# Garbage-collect unreferenced pristine and patch files
export extern "darcs optimize clean" [
    --umask: string                            # Set explicit file creation umask
]

# Upgrade repository to latest hashed Darcs-2 storage layout
export extern "darcs optimize upgrade" [
    --umask: string                            # Set explicit file creation umask
]

# Generate pack tarballs for fast HTTP cloning
export extern "darcs optimize http" [
    --[no-]packs                               # Build packed repository tarballs
    --umask: string                            # Set explicit file creation umask
]

# Gzip-compress uncompressed patch and pristine files
export extern "darcs optimize compress" [
    --umask: string                            # Set explicit file creation umask
]

# Decompress gzipped patch and pristine files
export extern "darcs optimize uncompress" [
    --umask: string                            # Set explicit file creation umask
]

# Build and enable the fast file-lookup patch index
export extern "darcs optimize enable-patch-index" [
    --umask: string                            # Set explicit file creation umask
]

# Delete and disable the repository patch index
export extern "darcs optimize disable-patch-index" [
    --umask: string                            # Set explicit file creation umask
]

# Reorder inventory patches around latest tag (`--deep` or `--shallow`)
export extern "darcs optimize reorder" [
    (
        --deep                                 # Reorder across all tags
        | --shallow                            # Reorder only since latest tag
    )?
    --umask: string                            # Set explicit file creation umask
]

# Hardlink identical patch files with sibling repositories
export extern "darcs optimize relink" [
    --sibling*: directory                      # Sibling Darcs repository directory
    --umask: string                            # Set explicit file creation umask
]

# Prune stale entries from the global Darcs patch cache
export extern "darcs optimize cache" [
    ...repos: directory                        # Known active repositories to retain
]

# Optimize pristine tree storage
export extern "darcs optimize pristine" [
    --umask: string                            # Set explicit file creation umask
]

# Copy and apply patches from a remote repository into this one
export extern "darcs pull" [
    --[no-]reorder-patches                     # Reorder local patches above pulled ones
    --[no-]test                                # Run test script on pulled state
    --leave-test-directory                     # Keep test directory on failure
    --remove-test-directory                    # Remove test directory
    --dry-run(-n)                              # Preview patches without pulling
    --xml-output                               # Format dry-run summary as XML
    --[no-]summary(-s)                         # Show per-file change summary
    --[no-]set-default                         # Save remote as default repository
    --[no-]inherit-default                     # Inherit defaultrepo from remote
    --ignore-unrelated-repos                   # Pull even with no common history
    (
        --intersection                         # Pull patches common to all sources
        | --union                              # Pull union of patches from sources
        | --complement                         # Pull patches in 1st absent from rest
    )?
    --[no-]set-scripts-executable              # Make #! script files executable
    --[no-]reverse                             # Present patches in reverse order
    --[no-]pause-for-gui                       # Pause for external GUI merge viewer
    --remote-darcs: string                     # Remote darcs binary path
    --umask: string                            # Set explicit file creation umask
    ...darcs-match-several
    ...darcs-interactive-flags
    ...darcs-conflict-flags
    ...darcs-select-deps-flags
    ...darcs-diff-algo-flags
    ...repositories: string@darcs-repos
]

# Copy and apply local patches to a target repository
export extern "darcs push" [
    --dry-run(-n)                              # Preview patches that would be pushed
    --xml-output                               # Format dry-run summary as XML
    --[no-]summary(-s)                         # Show per-file change summary
    --[no-]set-default                         # Save target as default repository
    --[no-]inherit-default                     # Inherit defaultrepo
    --ignore-unrelated-repos                   # Push even with no common history
    --[no-]reorder-patches                     # Reorder remote patches when applying
    --apply-as: string                         # Apply on remote via sudo as USERNAME
    --no-apply-as                              # Apply on remote as login user
    --[no-]reverse                             # Present patches in reverse order
    --[no-]compress                            # Compress pushed patch bundle
    --dont-compress                            # Do not compress pushed bundle
    --remote-darcs: string                     # Remote darcs binary path
    ...darcs-match-several
    ...darcs-select-deps-flags
    ...darcs-interactive-flags
    ...darcs-sign-flags
    repository?: string@darcs-repos            # Target repository path or SSH URL
]

# Suspend, edit, and replay local patches onto updated upstream state
export extern "darcs rebase" []

# Move selected recorded patches into the suspended rebase queue
export extern "darcs rebase suspend" [
    --not-in-remote*: string@darcs-repos       # Select only patches absent from remote
    --[no-]summary(-s)                         # Summarize changes per patch
    --[no-]reverse                             # Present patches in reverse order
    --umask: string                            # Set explicit file creation umask
    ...darcs-match-several-or-last
    ...darcs-select-deps-flags
    ...darcs-interactive-flags
    ...darcs-diff-algo-flags
]

# Replay suspended patches back into the active repository history
export extern "darcs rebase unsuspend" [
    --[no-]summary(-s)                         # Summarize changes per patch
    --author(-A): string@darcs-authors         # Override patch author
    --select-author                            # Select author interactively
    --name(-m): string                         # Override patch name
    --[no-]ask-deps                            # Prompt for explicit dependencies
    --[no-]keep-date                           # Preserve original patch timestamps
    --umask: string                            # Set explicit file creation umask
    ...darcs-conflict-flags
    ...darcs-match-several-or-first
    ...darcs-interactive-flags
    ...darcs-long-comment-flags
    ...darcs-diff-algo-flags
]

# Materialize suspended patches with fixups reflected as explicit changes
export extern "darcs rebase reify" [
    --[no-]summary(-s)                         # Summarize changes per patch
    --[no-]keep-date                           # Preserve original patch dates
    --author(-A): string@darcs-authors         # Author for fixup patches
    --umask: string                            # Set explicit file creation umask
    ...darcs-match-several-or-first
    ...darcs-interactive-flags
    ...darcs-diff-algo-flags
]

# Fold pending fixups into the first suspended patch
export extern "darcs rebase inject" [
    --[no-]keep-date                           # Preserve original patch date
    --author(-A): string@darcs-authors         # Override patch author
    --umask: string                            # Set explicit file creation umask
    ...darcs-diff-algo-flags
]

# Permanently discard suspended patches from the rebase queue
export extern "darcs rebase obliterate" [
    --umask: string                            # Set explicit file creation umask
    ...darcs-interactive-flags
    ...darcs-diff-algo-flags
]

# Amend or edit metadata of suspended rebase patches
export extern "darcs rebase edit(amend)" [
    --[no-]summary(-s)                         # Summarize changes per patch
    --umask: string                            # Set explicit file creation umask
    ...darcs-diff-algo-flags
]

# Pull remote patches while automatically suspending conflicting local ones
export extern "darcs rebase pull" [
    --[no-]reorder-patches                     # Reorder patches during pull
    --[no-]test                                # Run repository test script
    --dry-run(-n)                              # Preview without modifying repository
    --xml-output                               # Format dry-run summary as XML
    --[no-]summary(-s)                         # Summarize changes per patch
    --ignore-unrelated-repos                   # Pull even with no common history
    (
        --intersection                         # Pull patches common to all remotes
        | --union                              # Pull union of patches from remotes
        | --complement                         # Pull patches in 1st absent from rest
    )?
    --[no-]set-scripts-executable              # Make #! script files executable
    --[no-]reverse                             # Present patches in reverse order
    --remote-darcs: string                     # Remote darcs binary path
    --umask: string                            # Set explicit file creation umask
    ...darcs-match-several
    ...darcs-interactive-flags
    ...darcs-conflict-flags
    ...darcs-select-deps-flags
    ...darcs-diff-algo-flags
    ...repositories: string@darcs-repos
]

# Apply a patch bundle while automatically suspending conflicting local patches
export extern "darcs rebase apply" [
    --[no-]reorder-patches                     # Reorder patches during apply
    --dry-run(-n)                              # Preview without modifying repository
    --xml-output                               # Format dry-run summary as XML
    --[no-]set-scripts-executable              # Make #! script files executable
    --[no-]reverse                             # Present patches in reverse order
    --[no-]pause-for-gui                       # Pause for GUI viewer
    --umask: string                            # Set explicit file creation umask
    ...darcs-verify-flags
    ...darcs-interactive-flags
    ...darcs-match-several
    ...darcs-diff-algo-flags
    patchfile?: path                           # Patch bundle file (or stdin)
]

# List currently suspended patches in the rebase queue
export extern "darcs rebase log(changes)" [
    --[no-]summary(-s)                         # Summarize changes per suspended patch
    --[no-]unified(-u)                         # Show patch hunks with context
    ...darcs-interactive-flags
]

# Upgrade an old-format rebase state to current Darcs rebase format
export extern "darcs rebase upgrade" [
    --umask: string                            # Set explicit file creation umask
]

# Create a new recorded patch from working tree changes
export extern "darcs record(commit)" [
    --name(-m): string                         # Set patch summary name
    --author(-A): string@darcs-authors         # Specify author name and email
    --[no-]test                                # Run test suite before recording patch
    --leave-test-directory                     # Keep test directory on test failure
    --remove-test-directory                    # Delete test directory after run
    --pipe                                     # Read date, author, and log from stdin
    --[no-]ask-deps                            # Prompt to add explicit patch deps
    --logfile: path                            # Read patch name and long comment from file
    --[no-]delete-logfile                      # Delete logfile after successful record
    --[no-]set-scripts-executable              # Make #! script files executable
    --umask: string                            # Set explicit file creation umask
    ...darcs-interactive-flags
    ...darcs-long-comment-flags
    ...darcs-lookfor-flags
    ...darcs-diff-algo-flags
    --
    ...paths: path
]

# Stop tracking files or directories without deleting them from disk
export extern "darcs remove(rm unadd)" [
    --[no-]recursive(-r)                       # Remove directory trees recursively
    --not-recursive                            # Do not recurse into subdirectories
    --umask: string                            # Set explicit file creation umask
    --
    ...paths: string@darcs-tracked-files
]

# Replay patches to verify and repair a corrupted pristine tree
export extern "darcs repair" [
    --dry-run(-n)                              # Check only without writing repairs
    --umask: string                            # Set explicit file creation umask
    ...darcs-diff-algo-flags
]

# Record a structured token-replacement patch across tracked files
export extern "darcs replace" [
    --token-chars: string                      # Character class defining token bounds
    --[no-]force(-f)                           # Proceed even if new token already exists
    --umask: string                            # Set explicit file creation umask
    old_token: string                          # Existing identifier token
    new_token: string                          # Replacement identifier token
    ...paths: string@darcs-tracked-files
]

# Discard unrecorded changes in the working tree (saved for unrevert)
export extern "darcs revert(clean)" [
    --[no-]unified(-u)                         # Display hunks with context lines
    --umask: string                            # Set explicit file creation umask
    ...darcs-interactive-flags
    ...darcs-lookfor-flags
    ...darcs-diff-algo-flags
    --
    ...paths: path
]

# Apply the inverse of recorded changes into the working tree
export extern "darcs rollback" [
    --[no-]unified(-u)                         # Show hunks with context lines
    --umask: string                            # Set explicit file creation umask
    ...darcs-match-several-or-last
    ...darcs-interactive-flags
    ...darcs-diff-algo-flags
    --
    ...paths: string@darcs-tracked-files
]

# Prepare a signed/unsigned patch bundle and send via email or save to file
export extern "darcs send" [
    --from: string                             # Sender email address
    --to*: string                              # Recipient email address
    --cc*: string                              # Carbon-copy email address
    --subject: string                          # Custom email Subject header
    --in-reply-to: string                      # Message-ID header to reply to
    --author(-A): string@darcs-authors         # Sender author identity
    --charset: string                          # Character set for MIME email
    --mail                                     # Send bundle immediately via sendmail
    --sendmail-command: string                 # Custom mailer command template
    --dry-run(-n)                              # Preview patches that would be sent
    --xml-output                               # Format dry-run summary as XML
    --[no-]summary(-s)                         # Include diff summary
    --[no-]edit-description                    # Edit bundle cover letter in editor
    --dont-edit-description                    # Skip editing cover letter
    --[no-]set-default                         # Save target as default repository
    --[no-]inherit-default                     # Inherit defaultrepo
    --[no-]minimize                            # Minimize context lines in patch bundle
    --ignore-unrelated-repos                   # Allow sending against unrelated repo
    --logfile: path                            # Read cover description from file
    --[no-]delete-logfile                      # Delete logfile after sending
    --context: path                            # Target repository context file
    --[no-]reverse                             # Present patches in reverse order
    --remote-darcs: string                     # Remote darcs binary path
    ...darcs-match-several
    ...darcs-select-deps-flags
    ...darcs-interactive-flags
    ...darcs-output-flags
    ...darcs-sign-flags
    repository?: string@darcs-repos            # Target repository or context reference
]

# Set a repository preference (`test`, `predist`, `boringfile`, `binariesfile`)
export extern "darcs setpref" [
    --umask: string                            # Set explicit file creation umask
    pref: string@$darcs_prefs                  # Preference name
    value: string                              # New preference value
]

# Query internal repository information and metadata
export extern "darcs show" []

# List patch authors ranked by commit count
export extern "darcs show authors" []

# Print the recorded contents of tracked files at a given version
export extern "darcs show contents" [
    ...darcs-match-up-to-one
    ...files: string@darcs-tracked-files
]

# Output patch dependency graph in Graphviz DOT format
export extern "darcs show dependencies" [
    ...darcs-match-range
]

# List version-controlled files in the working tree or pristine state
export extern "darcs show files(manifest)" [
    --[no-]files                               # Include regular files (default)
    --[no-]directories                         # Include directories
    --[no-]pending                             # Reflect pending unrecorded adds/moves
    --null(-0)                                 # Separate paths with NUL byte
    ...darcs-match-up-to-one
    ...paths: path
]

# Dump raw `_darcs/index` stat cache entries
export extern "darcs show index" [
    --null(-0)                                 # Terminate entries with NUL
]

# Dump internal file-to-patch index tables
export extern "darcs show patch-index" [
    --null(-0)                                 # Terminate entries with NUL
]

# Dump pristine tree hashes and paths
export extern "darcs show pristine" [
    --null(-0)                                 # Terminate entries with NUL
]

# Display repository format, paths, caches, and patch counts
export extern "darcs show repo" [
    --xml-output                               # Output repository metadata as XML
    --[no-]enum-patches                        # Count recorded patches (default true)
]

# List all recorded tags in the repository
export extern "darcs show tags" [
    --repo: string@darcs-repos                 # Query tags of specified URL/path
]

# Name the current repository state with a new tag patch
export extern "darcs tag" [
    --name(-m): string                         # Tag name
    --author(-A): string@darcs-authors         # Tag author identity
    --pipe                                     # Read timestamp and author from stdin
    --[no-]ask-deps                            # Select explicit subset of dependencies
    --umask: string                            # Set explicit file creation umask
    ...darcs-long-comment-flags
    tagname?: string                           # Tag name
]

# Run the test command or search patch history for a test failure
export extern "darcs test" [
    (
        --once                                 # Run test on current state only
        | --linear                             # Linear backward search for regression
        | --backoff                            # Exponential backoff search
        | --bisect                             # Binary search across patch history
    )?
    (
        --leave-test-directory                 # Keep temporary test tree on failure
        | --remove-test-directory              # Remove temporary test tree
    )?
    --[no-]set-scripts-executable              # Make #! script files executable
    --[no-]shrink-failure                      # Minimize failing patch subset
    init_cmd?: string                          # Optional one-time setup shell command
    test_cmd?: string                          # Test shell command
]

# Internal SSH transfer-mode server helper
export extern "darcs transfer-mode" []

# Delete recorded patches from repository AND revert their changes (unpull)
export extern "darcs obliterate(unpull)" [
    --not-in-remote*: string@darcs-repos       # Restrict to patches absent from remote
    --[no-]summary(-s)                         # Show per-file change summary
    --[no-]minimize                            # Minimize saved backup bundle context
    --dry-run(-n)                              # List patches that would be obliterated
    --xml-output                               # Format dry-run summary as XML
    --[no-]reverse                             # Present patches in reverse order
    --umask: string                            # Set explicit file creation umask
    ...darcs-match-several-or-last
    ...darcs-select-deps-flags
    ...darcs-interactive-flags
    ...darcs-output-flags
    ...darcs-diff-algo-flags
]

# Remove recorded patches while leaving their changes in the working tree
export extern "darcs unrecord" [
    --not-in-remote*: string@darcs-repos       # Restrict to patches absent from remote
    --[no-]unified(-u)                         # Show hunks with context lines
    --[no-]reverse                             # Present patches in reverse order
    --umask: string                            # Set explicit file creation umask
    ...darcs-match-several-or-last
    ...darcs-select-deps-flags
    ...darcs-interactive-flags
]

# Restore working tree changes discarded by the last `darcs revert`
export extern "darcs unrevert" [
    --[no-]unified(-u)                         # Show hunks with context lines
    --umask: string                            # Set explicit file creation umask
    ...darcs-interactive-flags
    ...darcs-diff-algo-flags
]

# Display unrecorded changes in the working tree
export extern "darcs whatsnew(status)" [
    --[no-]summary(-s)                         # Show compact per-file change summary
    --[no-]unified(-u)                         # Show unified hunks with context
    --machine-readable                         # Output internal patch representation
    --human-readable                           # Normal human-readable diff output
    ...darcs-lookfor-flags
    ...darcs-diff-algo-flags
    ...darcs-interactive-flags
    --
    ...paths: path
]
