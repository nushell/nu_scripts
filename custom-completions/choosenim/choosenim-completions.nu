# Completions for `choosenim`, the official Nim toolchain installer and switcher.

# Release channels recognized by `choosenim`.
const CHOOSENIM_CHANNELS = {
    stable: "Latest stable Nim release channel"
    devel: "Latest nightly/development Nim channel"
    "#head": "Latest commit on Nim's upstream devel branch"
    "#devel": "Pinned devel git branch toolchain"
}

# Arguments accepted by `choosenim show`.
const CHOOSENIM_SHOW_ARGS = {
    path: "Print only the filesystem path of the active Nim toolchain"
}

# Installed Nim toolchains scanned from `~/.choosenim/toolchains` (or `$env.CHOOSENIM_DIR`).
@refresh 10sec
export def choosenim-installed []: nothing -> table<name: string, description: string> {
    try {
        let base = (
            if ("CHOOSENIM_DIR" in $env) and (($env.CHOOSENIM_DIR | str trim) != "") {
                $env.CHOOSENIM_DIR
            } else {
                [$nu.home-dir ".choosenim"] | path join
            }
        )
        let tc_dir = ([$base "toolchains"] | path join)
        if not ($tc_dir | path exists) { return [] }
        %ls $tc_dir
        | where type == dir
        | get name
        | path basename
        | where {|d| not ($d | str starts-with "mingw") }
        | each {|d|
            let ver = ($d | str replace --regex '^nim-' '')
            {name: $ver, description: $"Installed toolchain (($d))"}
        }
        | uniq-by name
    } catch { [] }
}

# Channels plus installed Nim versions for `choosenim <version|channel>`.
export def choosenim-targets []: nothing -> table<name: string, description: string> {
    ($CHOOSENIM_CHANNELS | transpose name description) | append (choosenim-installed) | uniq-by name
}

# Targets accepted by `choosenim update` (`self`, channels, or installed versions).
export def choosenim-update-targets []: nothing -> table<name: string, description: string> {
    ({self: "Update choosenim binary itself"} | transpose name description)
    | append ($CHOOSENIM_CHANNELS | transpose name description)
    | append (choosenim-installed)
    | uniq-by name
}

# Dual `:dir` / `=dir` directory flag value used by Nim `parseopt`.
type choosenim-colon-dir = [(":" | "=") dir: directory]

# Shared CLI options from `src/choosenimpkg/cliparams.nim`.
type choosenim-flags = (
    --choosenimDir: directory  # Directory where toolchains are installed (default: ~/.choosenim)
    "--choosenimDir<dir>": choosenim-colon-dir  # Directory where toolchains are installed (: or =)
    --nimbleDir: directory  # Nimble directory where proxy binaries are placed (default: ~/.nimble)
    "--nimbleDir<dir>": choosenim-colon-dir  # Nimble directory where binaries are placed (: or =)
    --firstInstall  # Perform initial PATH/proxy configuration (used by install script)
    --noColor  # Disable colored terminal output
    --yes(-y)  # Automatically agree to all confirmation prompts
    --force(-f)  # Force re-download or self-update even if already current
    --latest(-l)  # Build the latest commit on the devel branch instead of nightly binary
    --skipClean  # Keep build artifacts if toolchain compilation fails
    --verbose  # Display low-priority diagnostic output
    --debug  # Display debug-priority diagnostic output
    --getNimbleBin  # Print target Nimble bin directory and exit
    --help(-h)  # Display choosenim usage help
)

# Select or install a Nim version, release channel, or custom Nim directory.
export extern choosenim [
    ...choosenim-flags
    --version(-v)  # Display choosenim version
    target?: string@choosenim-targets.name | path  # Channel (stable/devel/#head), version (2.2.0), or local path
]

# Update `choosenim` itself (`self`) or an installed release channel/version.
export extern "choosenim update" [
    ...choosenim-flags
    target: string@choosenim-update-targets.name | string  # 'self', channel (stable/devel), or version
]

# Display the currently selected Nim version, channel, and installed toolchains.
export extern "choosenim show" [
    ...choosenim-flags
    what?: string@$CHOOSENIM_SHOW_ARGS  # Pass 'path' to print only the active toolchain path
]

# List available and installed Nim toolchain versions.
export extern "choosenim versions" [
    ...choosenim-flags
    --installed  # List only locally installed toolchains without network requests
]

# Remove an installed Nim toolchain version.
export extern "choosenim remove" [
    ...choosenim-flags
    version: string@choosenim-installed.name | string  # Installed Nim version to remove
]
