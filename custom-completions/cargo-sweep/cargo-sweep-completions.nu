# Completions for cargo-sweep, which removes old or unused build artifacts from target
# directories, in the completion language. Load with `use cargo-sweep-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_SWEEP_UNITS = {
    B: "Bytes"
    KB: "Kilobytes"
    KiB: "Kibibytes"
    MB: "Megabytes"
    MiB: "Mebibytes (the unit when none is given)"
    GB: "Gigabytes"
    GiB: "Gibibytes"
    TB: "Terabytes"
    TiB: "Tebibytes"
}

# The output of a program, or nothing when it fails or is missing; never installs toolchains.
def cargo-sweep-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The installed toolchains, by full name and by the name without the host triple.
@refresh 1min
def cargo-sweep-toolchains []: nothing -> table<value: string, description: string> {
    let host = cargo-sweep-quietly { ^rustc -vV } | parse --regex '(?m)^host: (?<host>\S+)' | get -o 0.host | default ''
    cargo-sweep-quietly { ^rustup toolchain list } | lines
    | parse --regex '^(?<full>\S+)(?:\s+\((?<status>[^)]*)\))?'
    | each {|t|
        let short = if ($host | is-empty) { $t.full } else { $t.full | str replace $"-($host)" '' }
        [{value: $short, description: ($t.status | default 'installed')} {value: $t.full, description: ''}]
    }
    | flatten | uniq-by value
}

# --- cargo sweep ----------------------------------------------------------------------------------

# Print help or the version.
export extern "cargo sweep" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Remove build artifacts by one criterion.
export extern "cargo sweep" [
    ...paths: directory  # Projects, or directories holding them (default: the current one)
    (
        --stamp(-s)  # Write a sweep.timestamp file for a later --file
        | --file(-f)  # Remove what is older than the sweep.timestamp file
        | --installed(-i)  # Keep only what the installed toolchains built
        | --all(-a)  # Remove every artifact
        | --time(-t): int  # Remove what wasn't used in this many days
        | --maxsize(-m): [size: int (unit: string@$CARGO_SWEEP_UNITS)?]  # Remove the oldest until the target directory is this small
        | --toolchains: list<string@cargo-sweep-toolchains>  # Keep only what these toolchains built
    )
    --dry-run(-d)  # Show what would be removed
    --recursive(-r)  # Look for projects in subdirectories too
    --hidden  # With --recursive, look in hidden directories too
    --verbose(-v)*  # Say more (-vv: trace)
]
