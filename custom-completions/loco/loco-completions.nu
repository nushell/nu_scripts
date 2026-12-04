# Completions for loco, the Loco app generator, written in the completion language.
#
# Everything is static: the options of `loco new` and their values follow `loco --help`.

const loco_log_levels = [
    [value description];
    [off "No logging"]
    [error "Errors only (the default)"]
    [warn "Warnings and errors"]
    [info "Informational messages"]
    [debug "Debugging messages"]
    [trace "Everything"]
]

const loco_commands = [
    [value description];
    [new "Create a new Loco app"]
    [help "Print the help of loco or a subcommand"]
]

# Generate Loco apps.
export extern loco [
    --log(-l): string@$loco_log_levels  # Verbosity level
]

# Print help or the version.
export extern loco [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Create a new Loco app.
export extern "loco new" [
    --log(-l): string@$loco_log_levels             # Verbosity level
    --path(-p): directory                          # Directory to generate the app in (default .)
    --name(-n): string@none                        # Name of the app
    --db: string@[sqlite postgres none]            # Database provider
    --bg: string@[async queue blocking none]       # Background worker configuration
    --assets: string@[serverside clientside none]  # How assets are served
    --allow-in-git-repo(-a)                        # Create the app inside a git repository
    --os: string@[windows linux macos]             # Optimize the app for this OS (default linux)
    (
        --help(-h)                                 # Print help
        | --version(-V)                            # Print the version
    )?
]

# Print the help of loco or of a subcommand.
export extern "loco help" [
    command?: string@$loco_commands  # Subcommand to describe
]
