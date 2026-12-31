# Completions for fblog (JSON log viewer).
# Load with `use custom-completions/fblog/fblog-completions.nu *`.

const FBLOG_SHELLS = {
    bash: "Bourne Again SHell completion script"
    elvish: "Elvish completion script"
    fish: "Friendly Interactive SHell completion script"
    powershell: "PowerShell completion script"
    zsh: "Z shell completion script"
}

const FBLOG_LEVELS = {
    trace: "Trace severity level"
    debug: "Debug severity level"
    info: "Informational severity level"
    warn: "Warning severity level"
    warning: "Warning severity level"
    error: "Error severity level"
    fatal: "Fatal severity level"
    critical: "Critical severity level"
}

# Log level rewrite rule `from=to` for `fblog --map-level`.
type fblog-level-map = [
    from: string "=" to: string@$FBLOG_LEVELS | string
]

# View structured JSON log streams with Handlebars templates and Lua filtering.
@at-most-one [--additional-value --excluded-value]
export extern fblog [
    --additional-value(-a)*: string                     # Include extra JSON key in output
    --excluded-value(-x)*: string                       # Exclude JSON key (enables --dump-all)
    --config-file: path                                 # TOML configuration file to load
    --generate-completions: string@$FBLOG_SHELLS        # Print shell completions to stdout
    --message-key(-m)*: string                          # Extra key to detect log message
    --print-lua                                         # Print Lua init expressions for debugging
    --time-key(-t)*: string                             # Extra key to detect log timestamp
    --level-key(-l)*: string                            # Extra key to detect log severity level
    --map-level*: fblog-level-map                       # Rewrite log level value as from=to
    --dump-all(-d)                                      # Dump all JSON fields of each entry
    --with-prefix(-p)                                   # Treat text before '{' as line prefix
    --filter(-f): string                                # Lua expression to filter log entries
    --no-implicit-filter-return-statement               # Do not prepend 'return' to --filter Lua
    --main-line-format: string                          # Handlebars template for main log line
    --additional-value-format: string                   # Handlebars template for extra values
    --substitute(-s)                                    # Substitute context placeholders in messages
    --context-key(-c): string                           # JSON key holding substitution values
    --placeholder-format(-F): string                    # Placeholder pattern containing 'key'
    --help(-h)                                          # Print help information
    --version(-V)                                       # Print version information
    input?: path                                        # Input JSON log file (default: '-' stdin)
]
