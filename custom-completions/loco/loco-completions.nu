# Completions for loco, the Loco app generator, in the completion language.
# Load with `use loco-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const LOCO_LOG_LEVELS = {
    off: "No logging"
    error: "Errors only (default)"
    warn: "Warnings and errors"
    info: "Informational messages"
    debug: "Debugging messages"
    trace: "Everything"
}

const LOCO_DB_OPTIONS = {
    sqlite: "SQLite"
    postgres: "PostgreSQL"
    none: "No database"
}

const LOCO_BG_OPTIONS = {
    async: "In-process async tasks (default)"
    queue: "Standalone workers, through a queue"
    blocking: "Run tasks in the foreground"
    none: "No background jobs"
}

const LOCO_ASSETS_OPTIONS = {
    serverside: "Server-side rendered views and static assets"
    clientside: "A client-side frontend app"
    none: "No assets"
}

const LOCO_OS_OPTIONS = {
    linux: "Linux (default)"
    macos: "macOS"
    windows: "Windows"
}

const LOCO_COMMANDS = {
    new: "Create a new Loco app"
    help: "Print help for loco or a subcommand"
}

# --- loco -----------------------------------------------------------------------------------------

# Print help or version information.
export extern loco [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Generate Loco apps.
@global [--log]
export extern loco [
    --log(-l): string@$LOCO_LOG_LEVELS  # Verbosity level (default: error)
]

# Create a new Loco app.
export extern "loco new" [
    --path(-p): directory  # Directory to generate the app in (default: .)
    --name(-n): string  # Name of the app
    --db: string@$LOCO_DB_OPTIONS  # Database provider
    --bg: string@$LOCO_BG_OPTIONS  # Background worker configuration
    --assets: string@$LOCO_ASSETS_OPTIONS  # How assets are served
    --embedded-assets  # Embed static assets into the binary (serverside apps only)
    --allow-in-git-repo(-a)  # Create the app inside a git repository
    --os: string@$LOCO_OS_OPTIONS  # Optimize the app for this OS (default: linux)
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )?
]

# Print help for loco or a subcommand.
export extern "loco help" [
    command?: string@$LOCO_COMMANDS  # Subcommand to describe
]
