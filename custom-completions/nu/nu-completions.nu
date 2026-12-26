# Completions for Nushell's `nu` binary, in the completion language.

# Table border styles accepted by `-m` / `--table-mode`.
const nu_table_modes = {
    basic: "ASCII borders (+, -, |)"
    thin: "Thin single-line Unicode box borders"
    light: "Light header underline without outer box"
    compact: "Compact single-line borders without row separators"
    frameless: "Inner column separators without outer frame"
    with_love: "Heart-decorated borders"
    compact_double: "Compact double-line borders"
    default: "Default Nushell table border mode"
    rounded: "Rounded Unicode box borders (default)"
    reinforced: "Single-line borders with reinforced double corners"
    heavy: "Heavy bold Unicode box borders"
    none: "Borderless whitespace-aligned columns"
    psql: "PostgreSQL psql-style header separator"
    markdown: "GitHub-flavored Markdown pipe table"
    dots: "Dotted borders"
    restructured: "reStructuredText grid table"
    ascii_rounded: "ASCII borders with rounded-style corners"
    basic_compact: "Compact ASCII borders without row separators"
    single: "Full single-line Unicode box grid"
    double: "Full double-line Unicode box grid"
}

# Diagnostic error rendering styles accepted by `--error-style`.
const nu_error_styles = {
    fancy: "Graphical miette source snippets and labels (default)"
    plain: "Plain single-column diagnostic text without box graphics"
    short: "Compact one-line diagnostic summary"
}

# Diagnostic log levels accepted by `--log-level`.
const nu_log_levels = {
    error: "Log errors only"
    warn: "Log warnings and errors"
    perf: "Log startup and runtime performance timings (nu::perf)"
    info: "Log informational, warning, and error messages"
    debug: "Log debug diagnostics and above"
    trace: "Log verbose trace events and above"
}

# Diagnostic log output destinations accepted by `--log-target`.
const nu_log_targets = {
    stdout: "Write log messages to standard output"
    stderr: "Write log messages to standard error (default)"
    mixed: "Write errors to stderr and other levels to stdout"
    file: "Write log messages to --log-file"
}

# MCP server transport modes accepted by `--mcp-transport`.
const nu_mcp_transports = {
    stdio: "Communicate over standard input/output (default)"
    http: "Serve Model Context Protocol over HTTP"
}

# Experimental options for `--experimental-options`.
const nu_experimental_options = {
    all: "Toggle all non-deprecated experimental options"
    "cell-path-types": "Enforce parse-time type inference on full cell paths"
    "dc-glob": "Use dc-glob backend for glob command and argument expansion"
    "enforce-runtime-annotations": "Enforce runtime type checking on typed let bindings"
    example: "Example experimental option (deprecated)"
    "frame-painter": "Draw interactive REPL prompt via reedline cell-grid frame painter"
    "native-clip": "Enable native OS clipboard commands (clip copy / clip paste)"
    pipefail: "Set $env.LAST_EXIT_CODE to rightmost failing external command in pipeline"
    "reorder-cell-paths": "Prioritize row access before column projection in cell paths"
}

# Built-in Nushell crate prefixes commonly passed to `--log-include` / `--log-exclude`.
const nu_log_modules = {
    nu: "Top-level nu binary crate"
    "nu::perf": "Startup and execution performance timers"
    nu_cli: "REPL, line editor, menus, and completion host"
    nu_cmd_base: "Shared command helpers"
    nu_cmd_lang: "Core Nushell language commands"
    nu_command: "Standard built-in command suite"
    nu_completion: "Declarative completion engine"
    nu_config: "Configuration loading and path resolution"
    nu_dap: "Debug Adapter Protocol server"
    nu_engine: "Evaluation engine and call execution"
    nu_explore: "Interactive table explorer"
    nu_lsp: "Language Server Protocol implementation"
    nu_mcp: "Model Context Protocol server"
    nu_parser: "Lexer, parser, and type/shape checker"
    nu_path: "Path expansion and canonicalization"
    nu_plugin: "Plugin protocol client"
    nu_plugin_engine: "Plugin process lifecycle and registry"
    nu_protocol: "Core AST, Value, Type, and EngineState definitions"
    nu_std: "Embedded Nushell standard library"
    nu_system: "OS process and system inspection"
    nu_table: "Table layout and border rendering"
    nu_utils: "Shared string, terminal, and timing utilities"
}

type nu-include-path = [dir: directory ((":" | ";") more: directory)*]
type nu-exp-item = [("no-")? option: string@$nu_experimental_options ("=" enabled: bool)?]
type nu-exp-options = list<nu-exp-item> | ["[" (" ")* first: nu-exp-item ((" ")* ("," (" ")*)? more: nu-exp-item)* (" ")* "]"]
type nu-log-filter = string@$nu_log_modules | string@$nu_log_levels | string
type nu-log-filters = list<nu-log-filter> | ["[" (" ")* first: nu-log-filter ((" ")* ("," (" ")*)? more: nu-log-filter)* (" ")* "]"]
type nu-plugin-arg = path | ["[" text "]"]

# The Nushell language and structured shell
@options-first
@requires [--log-file] [--log-target]
@requires [--log-file] [--log-level]
@example "Execute specific commands" 'nu -c "<echo_nu_is_executed>"'
@example "Execute a specific script" "nu <path_to_script_nu>"
@example "Execute a specific script with logging" "nu --log-level <error_warn_info_debug_trace> <path_to_script_nu>"
export extern nu [
    --help(-h)                                          # Show CLI help message and exit
    --version(-v)                                       # Print Nushell version and exit
    --commands(-c): string@(script nu)                  # Run the given Nushell commands and exit
    --execute(-e): string@(script nu)                   # Run the given commands and enter an interactive shell
    --include-path(-I): nu-include-path                 # Set NU_LIB_DIRS search paths (colon- or semicolon-separated)
    --interactive(-i)                                   # Start as an interactive shell
    --login(-l)                                         # Start as a login shell
    --table-mode(-m): string@$nu_table_modes            # Table border rendering mode
    --error-style: string@$nu_error_styles              # Diagnostic error rendering style
    --no-newline                                        # Print result for --commands(-c) without trailing newline
    --no-config-file(-n)                                # Start without loading config.nu or env.nu
    --no-history                                        # Disable reading and writing command history
    --no-std-lib                                        # Start without loading the standard library
    --config: path                                      # Start with an alternate config.nu file
    --env-config: path                                  # Start with an alternate env.nu file
    --config-home: directory                            # Start with an alternate Nushell config directory
    --log-level: string@$nu_log_levels                  # Diagnostic log verbosity level
    --log-target: string@$nu_log_targets                # Destination stream or file for diagnostic logs
    --log-file: path                                    # Custom log file path (requires --log-target file and --log-level)
    --log-include*: nu-log-filters                      # Rust module prefixes or levels to include in log output
    --log-exclude*: nu-log-filters                      # Rust module prefixes or levels to exclude from log output
    --stdin                                             # Redirect standard input into -c command or script main
    --ide-goto-def: int                                 # Go to definition at byte offset in script file
    --ide-hover: int                                    # Show hover type/help info at byte offset in script file
    --ide-complete: int                                 # List completions at byte offset in script file
    --ide-check: int                                    # Run diagnostic check and cap reported errors to count
    --ide-ast                                           # Print JSON AST of the given script file
    --lsp                                               # Start Nushell Language Server Protocol server
    --dap                                               # Start Nushell Debug Adapter Protocol server over stdio
    --plugin-config: path                               # Start with an alternate plugin registry file
    --plugins*: nu-plugin-arg                           # Plugin executable paths (repeatable or bracketed list)
    --mcp                                               # Start Nushell Model Context Protocol server
    --mcp-transport: string@$nu_mcp_transports          # Transport protocol for MCP server
    --mcp-port: int                                     # TCP port for MCP HTTP transport
    --mcp-host: string                                  # Bind address for MCP HTTP transport
    --mcp-allowed-hosts*: list<string>                  # Allowed Host header values for MCP HTTP transport
    --mcp-allowed-origins*: list<string>                # Allowed CORS Origin values for MCP HTTP transport
    --experimental-options*: nu-exp-options             # Enable or disable experimental options
    script?: path                                       # Nushell script file to execute
    ...args: string                                     # Arguments forwarded to the script
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
