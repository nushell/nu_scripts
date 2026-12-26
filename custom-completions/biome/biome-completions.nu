# Completions for biome, the fast formatter, linter, analyzer, and GritQL search toolchain.
# Load with `use biome-completions.nu *`.

# --- Constant value sets --------------------------------------------------------------------------

const BIOME_DIAGNOSTIC_LEVELS = {
    info: "Display info, warning, and error diagnostics"
    warn: "Display warning and error diagnostics"
    error: "Display error diagnostics only"
}

const BIOME_REPORTERS = {
    default: "Full terminal diagnostics and execution summary (default)"
    concise: "Single-line concise diagnostics grouped by category"
    summary: "Aggregated counts grouped by rule and file"
    json: "Compact machine-readable JSON diagnostics"
    json-pretty: "Pretty-printed JSON diagnostics"
    github: "GitHub Actions workflow check annotations"
    gitlab: "GitLab Code Quality JSON report"
    junit: "JUnit XML test report"
    checkstyle: "Checkstyle XML report"
    rdjson: "Reviewdog diagnostic JSON format"
    sarif: "SARIF v2.1.0 static analysis report"
}

const BIOME_COLORS = {
    off: "Disable ANSI terminal colors"
    force: "Force ANSI terminal colors even when piped"
}

const BIOME_LOG_LEVELS = {
    none: "Disable internal CLI logging (default)"
    tracing: "Emit detailed tracing span events"
    debug: "Emit debug, info, warn, and error internal logs"
    info: "Emit info, warn, and error internal logs"
    warn: "Emit warn and error internal logs"
    error: "Emit error internal logs only"
}

const BIOME_LOG_KINDS = {
    pretty: "Multiline human-readable logs (default)"
    compact: "Single-line compact logs"
    json: "Structured JSON log lines"
}

const BIOME_INDENT_STYLES = {
    tab: "Indent using tab characters (default)"
    space: "Indent using space characters"
}

const BIOME_LINE_ENDINGS = {
    lf: "Line Feed \\n (macOS/Linux default)"
    crlf: "Carriage Return + Line Feed \\r\\n (Windows)"
    cr: "Carriage Return \\r only"
    auto: "Match the host OS platform convention"
}

const BIOME_QUOTE_STYLES = {
    double: "Prefer double quotes \"...\" (default)"
    single: "Prefer single quotes '...'"
}

const BIOME_QUOTE_PROPERTIES = {
    as-needed: "Only quote object properties when syntactically required (default)"
    preserve: "Preserve object property quotes as written in input"
}

const BIOME_TRAILING_COMMAS = {
    all: "Add trailing commas wherever syntax allows, including function calls (default)"
    es5: "Add trailing commas in ES5 arrays and objects only"
    none: "Omit trailing commas everywhere"
}

const BIOME_SEMICOLONS = {
    always: "Print semicolons at the end of every statement (default)"
    as-needed: "Omit semicolons where Automatic Semicolon Insertion is safe"
}

const BIOME_ARROW_PARENS = {
    always: "Always wrap arrow function parameters in parentheses (default)"
    as-needed: "Omit parentheses around a sole untyped arrow parameter"
}

const BIOME_ATTR_POSITIONS = {
    auto: "Format JSX/HTML attributes inline or multiline automatically (default)"
    multiline: "Wrap JSX/HTML attributes onto separate lines"
}

const BIOME_EXPAND_MODES = {
    auto: "Expand objects/arrays across lines when exceeding line width (default)"
    always: "Always expand objects/arrays across multiple lines"
    never: "Keep objects/arrays on a single line when possible"
}

const BIOME_SEARCH_LANGUAGES = {
    javascript: "JavaScript / TypeScript / JSX / TSX grammar (default)"
    css: "CSS / SCSS grammar"
    json: "JSON / JSONC grammar"
}

const BIOME_WATCHER_KINDS = {
    recommended: "Platform-native filesystem watcher (default)"
    polling: "Interval-based polling filesystem watcher"
    none: "Disable filesystem watching"
}

const BIOME_RULE_GROUPS = {
    a11y: "Accessibility lint rules"
    complexity: "Code complexity and simplification rules"
    correctness: "Outright wrong or useless code rules"
    nursery: "Experimental rules under active development"
    performance: "Runtime and bundle performance rules"
    security: "Security vulnerability and injection rules"
    style: "Consistent and idiomatic style rules"
    suspicious: "Code likely containing subtle bugs"
    source: "Assist source actions (e.g. source/organizeImports)"
    plugin: "Configured GritQL analyzer plugins"
    project: "Project-wide cross-module rules domain"
    types: "Type-aware lint rules domain"
    react: "React and React Hooks domain"
    next: "Next.js framework domain"
    test: "Testing frameworks domain"
    solid: "SolidJS framework domain"
    vue: "Vue framework domain"
    qwik: "Qwik framework domain"
}

# --- Dynamic provider reading `biome.json` / `biome.jsonc` ----------------------------------------

@refresh --watch [biome.json biome.jsonc]
def biome-configured-selectors []: nothing -> table<selector: string, description: string> {
    let p_json = ($env.PWD | path join "biome.json")
    let p_jsonc = ($env.PWD | path join "biome.jsonc")
    let cfg_path = if ($p_json | path exists) {
        $p_json
    } else if ($p_jsonc | path exists) {
        $p_jsonc
    } else {
        ""
    }
    if ($cfg_path | is-empty) { return [] }
    try {
        let cfg = (
            open --raw $cfg_path
            | lines
            | each {|line| $line | str replace -r '^\s*//.*$' '' }
            | str join "\n"
            | str replace -ra ',(\s*[}\]])' '$1'
            | from json
        )
        let rules = ($cfg | get -o linter | default {} | get -o rules | default {})
        $rules
        | transpose group entries
        | where {|row| ($row.entries | describe) =~ '^record' }
        | each {|row|
            $row.entries
            | transpose rule val
            | each {|r|
                let summary = ($r.val | to json --raw | str substring 0..40)
                {selector: $"($row.group)/($r.rule)", description: $"Configured in ($cfg_path | path basename): ($summary)"}
            }
        }
        | flatten
    } catch { [] }
}

# --- Named choice types & reusable option spreads -------------------------------------------------

type biome-max-diagnostics = int | string@[none]

type biome-selector = string@$BIOME_RULE_GROUPS | string@biome-configured-selectors.selector | [group: string@$BIOME_RULE_GROUPS "/" rule: text] | string

type biome-explain-topic = string@[daemon-logs] | string@biome-configured-selectors.selector | string

# General CLI, diagnostic, and reporter flags
type biome-cli-flags = (
    --colors: string@$BIOME_COLORS                      # Control ANSI color output (off or force)
    --use-server                                        # Connect to a running Biome daemon server
    --verbose                                           # Print extra diagnostic advice and processed file lists
    --config-path: path                                 # Explicit path to biome.json/biome.jsonc or its directory
    --max-diagnostics: biome-max-diagnostics            # Maximum diagnostics displayed (integer or 'none')
    --skip-parse-errors                                 # Skip files with syntax errors instead of failing
    --no-errors-on-unmatched                            # Exit 0 when no matching files are processed
    --error-on-warnings                                 # Exit with non-zero code when warnings are emitted
    --reporter*: string@$BIOME_REPORTERS                # Output diagnostic reporter format
    --reporter-file*: path                              # Write associated reporter output to file path
    --diagnostic-level: string@$BIOME_DIAGNOSTIC_LEVELS # Minimum diagnostic severity to display (info, warn, error)
)

# Internal CLI and daemon logging flags
type biome-log-flags = (
    --log-file: path                                    # Write internal CLI tracing logs to file
    --log-prefix-name: string                           # Filename prefix for rotated daemon logs
    --log-path: directory                               # Directory path for rotated daemon log files
    --log-level: string@$BIOME_LOG_LEVELS               # Internal CLI/daemon log verbosity level
    --log-kind: string@$BIOME_LOG_KINDS                 # Internal log output format (pretty, compact, json)
)

# Daemon filesystem watcher options
type biome-watcher-flags = (
    --watcher-kind: string@$BIOME_WATCHER_KINDS         # Filesystem watcher implementation
    --watcher-polling-interval: int                     # Polling interval in milliseconds when watcher-kind=polling
)

# Version control integration options
type biome-vcs-flags = (
    --vcs-enabled: bool                                 # Enable or disable VCS integration
    --vcs-client-kind: string@[git]                     # Version control system kind (git)
    --vcs-use-ignore-file: bool                         # Respect .gitignore and .ignore files
    --vcs-root: directory                               # Root directory of the VCS repository
    --vcs-default-branch: string                        # Default base branch used by --changed
)

# File discovery and size threshold options
type biome-files-flags = (
    --files-max-size: int                               # Maximum source file size in bytes (default 1 MiB)
    --files-ignore-unknown: bool                        # Silently skip unrecognized file extensions
)

# Global formatter options
type biome-formatter-flags = (
    --format-with-errors: bool                          # Format files even when they contain syntax errors
    --indent-style: string@$BIOME_INDENT_STYLES         # Indentation character style (tab or space)
    --indent-width(--indent-size): int                  # Spaces per indentation level (0-24, default 2)
    --line-ending: string@$BIOME_LINE_ENDINGS           # Line ending sequence
    --line-width: int                                   # Preferred maximum line wrap width (1-320, default 80)
    --attribute-position: string@$BIOME_ATTR_POSITIONS  # JSX/HTML attribute wrapping style (auto or multiline)
    --bracket-spacing: bool                             # Insert spaces inside single-line object braces { a }
    --bracket-same-line: bool                           # Put closing > of multiline JSX/HTML tags on last line
    --expand: string@$BIOME_EXPAND_MODES                # Object and array multiline expansion mode
    --trailing-newline: bool                            # Ensure files end with a trailing newline
)

# JavaScript / TypeScript parser, formatter, linter, and assist options
type biome-javascript-flags = (
    --jsx-everywhere: bool                              # Allow JSX syntax inside .js/.mjs/.cjs files
    --javascript-formatter-enabled: bool                # Toggle JavaScript/TypeScript formatter
    --quote-style: string@$BIOME_QUOTE_STYLES           # Preferred string quote style in JS/TS (double or single)
    --jsx-quote-style: string@$BIOME_QUOTE_STYLES       # Preferred JSX attribute quote style (double or single)
    --quote-properties: string@$BIOME_QUOTE_PROPERTIES  # Object literal property quoting policy
    --trailing-commas: string@$BIOME_TRAILING_COMMAS    # Trailing comma policy in multiline lists (all, es5, none)
    --trailing-comma: string@$BIOME_TRAILING_COMMAS     # Legacy alias for --trailing-commas
    --semicolons: string@$BIOME_SEMICOLONS              # Statement semicolon policy (always or as-needed)
    --arrow-parentheses: string@$BIOME_ARROW_PARENS     # Arrow function parameter parentheses (always or as-needed)
    --javascript-formatter-indent-style: string@$BIOME_INDENT_STYLES # JS-specific indent style override
    --javascript-formatter-indent-width: int            # JS-specific indent width override
    --javascript-formatter-line-ending: string@$BIOME_LINE_ENDINGS # JS-specific line ending override
    --javascript-formatter-line-width: int              # JS-specific line width override
    --javascript-formatter-quote-style: string@$BIOME_QUOTE_STYLES # JS-specific quote style override
    --javascript-formatter-bracket-same-line: bool      # JS-specific JSX closing bracket placement
    --javascript-formatter-bracket-spacing: bool        # JS-specific object brace spacing
    --javascript-formatter-attribute-position: string@$BIOME_ATTR_POSITIONS # JS-specific JSX attribute wrapping
    --javascript-formatter-expand: string@$BIOME_EXPAND_MODES # JS-specific object/array expansion
    --javascript-linter-enabled: bool                   # Toggle JavaScript/TypeScript linter
    --javascript-assist-enabled: bool                   # Toggle JavaScript/TypeScript assist actions
)

# JSON / JSONC parser, formatter, linter, and assist options
type biome-json-flags = (
    --json-parse-allow-comments: bool                   # Allow // and /* */ comments in JSON files
    --json-parse-allow-trailing-commas: bool            # Allow trailing commas in JSON arrays and objects
    --json-formatter-enabled: bool                      # Toggle JSON formatter
    --json-formatter-indent-style: string@$BIOME_INDENT_STYLES # JSON-specific indent style override
    --json-formatter-indent-width: int                  # JSON-specific indent width override
    --json-formatter-line-ending: string@$BIOME_LINE_ENDINGS # JSON-specific line ending override
    --json-formatter-line-width: int                    # JSON-specific line width override
    --json-formatter-trailing-commas: string@[none all] # Trailing commas in formatted JSONC
    --json-formatter-expand: string@$BIOME_EXPAND_MODES # JSON object/array expansion mode
    --json-formatter-bracket-spacing: bool              # Spaces inside JSON object braces
    --json-linter-enabled: bool                         # Toggle JSON linter
    --json-assist-enabled: bool                         # Toggle JSON assist actions
)

# CSS / SCSS parser, formatter, linter, and assist options
type biome-css-flags = (
    --css-parse-css-modules: bool                       # Parse CSS Modules syntax (:local, :global, composes)
    --css-parse-tailwind-directives: bool               # Parse Tailwind CSS v4 @theme/@utility/@apply directives
    --css-formatter-enabled: bool                       # Toggle CSS formatter
    --css-formatter-indent-style: string@$BIOME_INDENT_STYLES # CSS-specific indent style override
    --css-formatter-indent-width: int                   # CSS-specific indent width override
    --css-formatter-line-ending: string@$BIOME_LINE_ENDINGS # CSS-specific line ending override
    --css-formatter-line-width: int                     # CSS-specific line width override
    --css-formatter-quote-style: string@$BIOME_QUOTE_STYLES # CSS-specific string quote style
    --css-formatter-delimiter-spacing: bool             # Spaces inside single-line CSS () and []
    --css-linter-enabled: bool                          # Toggle CSS linter
    --css-assist-enabled: bool                          # Toggle CSS assist actions
)

# GraphQL, HTML, Markdown, YAML, and GritQL options
type biome-extra-lang-flags = (
    --graphql-formatter-enabled: bool                   # Toggle GraphQL formatter
    --graphql-formatter-indent-style: string@$BIOME_INDENT_STYLES # GraphQL indent style
    --graphql-formatter-indent-width: int               # GraphQL indent width
    --graphql-formatter-line-ending: string@$BIOME_LINE_ENDINGS # GraphQL line ending
    --graphql-formatter-line-width: int                 # GraphQL line width
    --graphql-formatter-quote-style: string@$BIOME_QUOTE_STYLES # GraphQL quote style
    --graphql-linter-enabled: bool                      # Toggle GraphQL linter
    --graphql-assist-enabled: bool                      # Toggle GraphQL assist actions
    --html-formatter-enabled: bool                      # Toggle experimental HTML/Vue/Svelte/Astro formatter
    --html-formatter-indent-style: string@$BIOME_INDENT_STYLES # HTML indent style
    --html-formatter-indent-width: int                  # HTML indent width
    --html-formatter-line-ending: string@$BIOME_LINE_ENDINGS # HTML line ending
    --html-formatter-line-width: int                    # HTML line width
    --html-formatter-attribute-position: string@$BIOME_ATTR_POSITIONS # HTML attribute position
    --html-linter-enabled: bool                         # Toggle HTML linter
    --html-assist-enabled: bool                         # Toggle HTML assist actions
    --md-parse-frontmatter: bool                        # Parse YAML/TOML frontmatter in Markdown
    --md-analyze-embeds: bool                           # Analyze embedded fenced code blocks in Markdown
    --md-formatter-enabled: bool                        # Toggle Markdown formatter
    --md-formatter-indent-style: string@$BIOME_INDENT_STYLES # Markdown indent style
    --md-formatter-indent-width: int                    # Markdown indent width
    --md-formatter-line-width: int                      # Markdown line width
    --md-formatter-line-ending: string@$BIOME_LINE_ENDINGS # Markdown line ending
    --md-formatter-trailing-newline: bool               # Markdown trailing newline
    --md-linter-enabled: bool                           # Toggle Markdown linter
    --yaml-formatter-enabled: bool                      # Toggle YAML formatter
    --yaml-formatter-indent-width: int                  # YAML indent width
    --yaml-formatter-line-width: int                    # YAML line width
    --yaml-formatter-quote-style: string@$BIOME_QUOTE_STYLES # YAML string quote style
    --yaml-linter-enabled: bool                         # Toggle YAML linter
    --grit-formatter-enabled: bool                      # Toggle GritQL formatter
    --grit-linter-enabled: bool                         # Toggle GritQL linter
    --grit-assist-enabled: bool                         # Toggle GritQL assist actions
)

# --- Root `biome` and subcommands -----------------------------------------------------------------

# Fast web toolchain for formatting, linting, analyzing, and searching code.
@example "Display version" "biome -V"
export extern biome [
    --version(-V)                                       # Print Biome version and exit
    --help(-h)                                          # Print help information
]

# Run formatter, linter, and assist checks (and optional fixes) together on files.
@requires [--since] [--changed]
@example "Run format, lint, and import sorting, applying safe fixes" "biome check --write <path_to_file_or_directory>"
export extern "biome check" [
    ...biome-cli-flags
    ...biome-log-flags
    ...biome-vcs-flags
    ...biome-files-flags
    ...biome-formatter-flags
    ...biome-javascript-flags
    ...biome-json-flags
    ...biome-css-flags
    ...biome-extra-lang-flags
    --write(--fix)                                      # Apply formatting, safe lint fixes, and safe assist actions
    --unsafe                                            # Also apply unsafe fixes when used with --write or --fix
    --formatter-enabled: bool                           # Enable or disable formatting checks for this run
    --linter-enabled: bool                              # Enable or disable linting checks for this run
    --assist-enabled: bool                              # Enable or disable assist actions for this run
    --enforce-assist: bool                              # Fail command when required assist actions are unapplied
    --stdin-file-path: path                             # Process stdin using virtual file path and write to stdout
    (
        --staged                                        # Check only git-staged files
        | --changed                                     # Check only files changed relative to VCS base branch
    )?
    --since: string                                     # Base git ref for --changed (requires --changed)
    --only*: biome-selector                             # Run only specified rule, group, domain, action, or plugin
    --skip*: biome-selector                             # Skip specified rule, group, domain, action, or plugin
    --profile-rules                                     # Print execution timing breakdown per analyzer rule
    --profile-type-inference                            # Print type-inference timing ranked by source file
    --watch                                             # Keep running and re-check modified files
    --help(-h)                                          # Print help information
    ...paths: path                                      # Files or directories to check
]

# Run Biome's linter on specified files or directories.
@requires [--since] [--changed]
@requires [--reason] [--suppress]
@example "Lint files and apply safe fixes" "biome lint --write <path_to_file_or_directory>"
export extern "biome lint" [
    ...biome-cli-flags
    ...biome-log-flags
    ...biome-vcs-flags
    ...biome-files-flags
    ...biome-javascript-flags
    ...biome-json-flags
    ...biome-css-flags
    ...biome-extra-lang-flags
    (
        --write(--fix)                                  # Apply safe lint fixes to files
        | --suppress                                    # Insert biome-ignore suppression comments instead of fixing
    )?
    --unsafe                                            # Also apply unsafe lint fixes with --write or --fix
    --reason: string                                    # Explanation text added to --suppress comments
    --only*: biome-selector                             # Run only specified rule, group, domain, or plugin
    --skip*: biome-selector                             # Skip specified rule, group, domain, or plugin
    --stdin-file-path: path                             # Lint stdin using virtual file path
    (
        --staged                                        # Lint only git-staged files
        | --changed                                     # Lint only files changed since VCS base branch
    )?
    --since: string                                     # Base git ref for --changed (requires --changed)
    --profile-rules                                     # Print per-rule execution timings
    --profile-type-inference                            # Print per-file type-inference timings
    --watch                                             # Watch paths and re-lint on file modifications
    --help(-h)                                          # Print help information
    ...paths: path                                      # Files or directories to lint
]

# Format source files using Biome's formatter.
@requires [--since] [--changed]
@example "Format files and overwrite them in place" "biome format --write <path_to_file_or_directory>"
@example "Check formatting without applying changes" "biome format <path_to_file_or_directory>"
export extern "biome format" [
    ...biome-cli-flags
    ...biome-log-flags
    ...biome-vcs-flags
    ...biome-files-flags
    ...biome-formatter-flags
    ...biome-javascript-flags
    ...biome-json-flags
    ...biome-css-flags
    ...biome-extra-lang-flags
    --write(--fix)                                      # Write formatted output to files in place
    --stdin-file-path: path                             # Format stdin using virtual file path and write to stdout
    (
        --staged                                        # Format only git-staged files
        | --changed                                     # Format only files changed since VCS base branch
    )?
    --since: string                                     # Base git ref for --changed (requires --changed)
    --watch                                             # Watch paths and re-format modified files
    --help(-h)                                          # Print help information
    ...paths: path                                      # Files or directories to format
]

# Run read-only formatting, linting, and assist verification in Continuous Integration.
@requires [--since] [--changed]
@example "Run all checks in CI mode (no fixes applied, exits with error if issues found)" "biome ci <path_to_file_or_directory>"
export extern "biome ci" [
    ...biome-cli-flags
    ...biome-log-flags
    ...biome-vcs-flags
    ...biome-files-flags
    ...biome-formatter-flags
    ...biome-javascript-flags
    ...biome-json-flags
    ...biome-css-flags
    ...biome-extra-lang-flags
    --formatter-enabled: bool                           # Enable or disable formatting checks
    --linter-enabled: bool                              # Enable or disable linting checks
    --assist-enabled: bool                              # Enable or disable assist checks
    --enforce-assist: bool                              # Fail CI if assist actions are needed
    --changed                                           # Check only files changed since VCS base branch
    --since: string                                     # Base git ref for --changed (requires --changed)
    --threads: int                                      # Worker thread count for CI runners
    --only*: biome-selector                             # Run only specified rule, group, domain, action, or plugin
    --skip*: biome-selector                             # Skip specified rule, group, domain, action, or plugin
    --help(-h)                                          # Print help information
    ...paths: path                                      # Files or directories to check in CI
]

# Create a default biome.json or biome.jsonc configuration file in the working directory.
export extern "biome init" [
    --jsonc                                             # Emit biome.jsonc with comments enabled instead of biome.json
    --git                                               # Enable Git VCS and .gitignore integration in generated config
    --help(-h)                                          # Print help information
]

# Start or connect to the Biome daemon and proxy Language Server Protocol over stdio.
export extern "biome lsp-proxy" [
    ...biome-log-flags
    ...biome-watcher-flags
    --stdio                                             # Communicate over standard input/output
    --help(-h)                                          # Print help information
]

# Migrate biome.json across major versions or import Prettier/ESLint/Stylelint configs.
export extern "biome migrate" [
    ...biome-cli-flags
    ...biome-log-flags
    --write(--fix)                                      # Write migrated configuration to disk
    --help(-h)                                          # Print help information
]

# Import Prettier configuration and .prettierignore into biome.json.
export extern "biome migrate prettier" [
    ...biome-cli-flags
    ...biome-log-flags
    --write(--fix)                                      # Write imported Prettier settings to biome.json
    --help(-h)                                          # Print help information
]

# Import ESLint configuration and .eslintignore into biome.json.
export extern "biome migrate eslint" [
    ...biome-cli-flags
    ...biome-log-flags
    --write(--fix)                                      # Write imported ESLint rules to biome.json
    --include-inspired                                  # Also enable Biome rules inspired by ESLint equivalents
    --include-nursery                                   # Also include matching nursery rules
    --help(-h)                                          # Print help information
]

# Import Stylelint configuration into biome.json.
export extern "biome migrate stylelint" [
    ...biome-cli-flags
    ...biome-log-flags
    --write(--fix)                                      # Write imported Stylelint rules to biome.json
    --include-inspired                                  # Include Biome rules inspired by Stylelint equivalents
    --include-nursery                                   # Include matching nursery rules
    --help(-h)                                          # Print help information
]

# Inspect resolved Biome configuration, active plugins, or file AST/IR.
export extern "biome inspect" [
    ...biome-cli-flags
    --help(-h)                                          # Print help information
]

# List plugin rules enabled by the active Biome configuration.
export extern "biome inspect plugins" [
    ...biome-cli-flags
    --path: path                                        # Show only plugin rules matching this file path
    --help(-h)                                          # Print help information
]

# Display final resolved Biome configuration after merging extends and overrides.
export extern "biome inspect config" [
    ...biome-cli-flags
    --path: path                                        # Evaluate overrides matching this file path
    --help(-h)                                          # Print help information
    key?: string                                        # Optional dotted configuration key (e.g. formatter.lineWidth)
]

# Print CST, AST, formatter IR, or semantic model of a source file.
export extern "biome inspect file" [
    ...biome-cli-flags
    --ast                                               # Print typed AST instead of CST
    --ir                                                # Print formatter intermediate representation
    --semantic                                          # Print semantic bindings and scope information
    --help(-h)                                          # Print help information
    path: path                                          # File to inspect
]

# Print environment, platform, workspace, and daemon diagnostics for bug reports.
export extern "biome rage" [
    ...biome-cli-flags
    ...biome-log-flags
    --daemon-logs                                       # Include recent Biome daemon server logs
    --formatter                                         # Include effective formatter settings
    --linter                                            # Include effective linter rules and settings
    --help(-h)                                          # Print help information
]

# Search code for structural AST matches using a GritQL pattern.
export extern "biome search" [
    ...biome-cli-flags
    ...biome-log-flags
    ...biome-vcs-flags
    ...biome-files-flags
    --language(-l): string@$BIOME_SEARCH_LANGUAGES      # Target language grammar (javascript, css, json)
    --stdin-file-path: path                             # Virtual path compatibility flag
    --help(-h)                                          # Print help information
    pattern: string                                     # GritQL pattern (e.g. '`console.log($msg)`')
    ...paths: path                                      # Files or directories to search
]

# Display documentation for a Biome lint rule or print daemon log path.
@example "Explain a specific lint rule" "biome explain <rule_name>"
export extern "biome explain" [
    --help(-h)                                          # Print help information
    name: biome-explain-topic                           # Rule name (e.g. noDebugger) or 'daemon-logs'
]

# Print Biome CLI and connected daemon version details.
export extern "biome version" [
    ...biome-cli-flags
    --help(-h)                                          # Print help information
]

# Upgrade standalone or Homebrew Biome binary to the latest stable version.
export extern "biome upgrade" [
    --help(-h)                                          # Print help information
]

# Delete rotated Biome daemon server log files.
export extern "biome clean" [
    --help(-h)                                          # Print help information
]

# Start the background Biome daemon server.
export extern "biome start" [
    ...biome-log-flags
    ...biome-watcher-flags
    --help(-h)                                          # Print help information
]

# Stop the running background Biome daemon server.
export extern "biome stop" [
    --help(-h)                                          # Print help information
]

# Internal entrypoint used to run the Biome workspace server process.
export extern "biome __run_server" [
    ...biome-log-flags
    ...biome-watcher-flags
    --stop-on-disconnect                                # Shut down server automatically when last client disconnects
    --help(-h)                                          # Print help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
