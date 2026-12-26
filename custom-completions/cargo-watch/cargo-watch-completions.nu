# Completions for cargo-watch (`cargo watch`), written in the completion language.
#
# `-x` takes a cargo command line (`-x 'test --lib'`), completed as cargo's own when cargo's module
# is loaded; `-s` takes a shell command, and the words after `--` a command to run.

const CARGO_WATCH_BACKTRACE = {
    "0": "No backtraces"
    "1": "Short backtraces"
    full: "Full backtraces"
}

const CARGO_WATCH_SHELLS = [sh bash zsh fish nu pwsh]

# The features of the crates of the workspace, from their Cargo.toml.
@refresh --watch [Cargo.toml]
def cargo-watch-features []: nothing -> table<name: string, description: string> {
    mut at = $env.PWD
    mut chain = []
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) { $chain = ($chain | append $candidate) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    if ($chain | is-empty) { return [] }
    let root = $chain
        | where {|m| (try { (open --raw $m | from toml).workspace? != null } catch { false }) }
        | last
        | default ($chain | first)
    let root_dir = $root | path dirname
    let members = try {
        let doc = open --raw $root | from toml
        ($doc.workspace?.members? | default [])
        | each {|pat| try { glob ($root_dir | path join $pat | path join Cargo.toml) } catch { [] } }
        | flatten
    } catch { [] }
    ([$root] ++ $chain ++ $members)
    | uniq
    | where { path exists }
    | each {|m|
        try {
            let doc = open --raw $m | from toml
            let pkg = $doc.package?.name? | default 'workspace'
            (($doc | get -o features) | default {} | transpose name enables) | each {|f|
                let detail = if ($f.enables | is-empty) { 'feature' } else { $"enables ($f.enables | str join ', ')" }
                {name: $f.name, description: $"($pkg): ($detail)"}
            }
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

# `KEY=VALUE`
type cargo-watch-env = [key: string@env "=" (value: text)?]

# Run cargo commands, or other commands, when the project's files change.
export extern "cargo watch" [
    --exec(-x)*: string@(argv-of cargo --split " ")  # Run this cargo command on changes (default: check)
    --shell(-s)*: string@(script sh)                 # Run this shell command on changes
    --watch(-w)*: path                               # Watch this file or directory (default: .)
    --ignore(-i)*: glob                              # Ignore paths matching this pattern
    --delay(-d): number                              # Wait this many seconds after a change (default: 0.5)
    --features: list<string@cargo-watch-features.name>  # Features passed to the cargo commands
    --workdir(-C): directory@cwd                     # Run the commands in this directory
    --env(-E)*: cargo-watch-env                      # Set an environment variable for the commands
    --env-file*: path                                # Load environment variables from this file
    -B: string@$CARGO_WATCH_BACKTRACE                # Set RUST_BACKTRACE for the commands
    -L: string                                       # Set RUST_LOG for the commands
    --use-shell: string@$CARGO_WATCH_SHELLS | string # The shell to run -s commands with
    --clear(-c)                                      # Clear the screen before each run
    --why                                            # Show the paths that changed
    --debug                                          # Show debug output
    --quiet(-q)                                      # Print nothing of cargo-watch's own
    --ignore-nothing                                 # Ignore nothing, not even target/ and .git/
    --no-vcs-ignores(--no-gitignore)                 # Don't read .gitignore files
    --no-dot-ignores(--no-ignore)                    # Don't read .ignore files
    --no-restart                                     # Don't restart a command that is still running
    --no-process-group                               # Don't run the commands in a process group
    --poll                                           # Poll for changes instead of using events
    --postpone                                       # Wait for a change before the first run
    --watch-when-idle                                # Ignore changes while the commands run
    --skip-local-deps                                # Don't watch the local path dependencies
    --notify(-N)                                     # Send a desktop notification on changes
    --version(-V)                                    # Print the version
    --help(-h)                                       # Print help
    --
    ...command: string@command                       # Run this command instead of -x and -s
]
