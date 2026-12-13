# Completions for sg (ast-grep structural AST search, lint, and rewrite CLI), in the completion language.
# Load with `use custom-completions/sg/sg-completions.nu *`.

const SG_CUSTOM_LANG_POLICIES = {
    allow: "Load native custom language libraries for this run"
    ignore: "Skip native custom language libraries (default)"
    trust: "Trust and remember this project's custom languages"
    revoke: "Revoke trust for this project's custom languages"
}

const SG_STRICTNESS = {
    cst: "Match all concrete syntax nodes exactly"
    smart: "Match all nodes except trivial punctuation (default)"
    ast: "Match only named AST nodes"
    relaxed: "Match named AST nodes while ignoring comments"
    signature: "Match AST node kinds without comparing text"
    template: "Match source text while ignoring node kinds"
}

const SG_DEBUG_FORMATS = {
    pattern: "Dump parsed ast-grep pattern structure"
    ast: "Dump named tree-sitter AST nodes"
    cst: "Dump all named and unnamed CST nodes"
    sexp: "Dump tree-sitter S-expression"
}

const SG_JSON_STYLES = {
    pretty: "Formatted multi-line JSON array"
    stream: "Newline-delimited JSON objects (NDJSON)"
    compact: "Single-line minified JSON array"
}

const SG_COLORS = {
    auto: "Emit colors only when stdout is a TTY"
    always: "Always emit colors"
    ansi: "Always emit ANSI escape sequences"
    never: "Never emit colors"
}

const SG_HEADINGS = {
    auto: "Group matches under file headings on TTY only"
    always: "Always group matches under file headings"
    never: "Prefix every match with file path"
}

const SG_GRANULARITY = {
    nothing: "Disable scan tracing output (default)"
    summary: "Print file and rule count summary to stderr"
    entity: "Print per-file and per-rule scan decisions"
}

const SG_IGNORE_FILES = {
    hidden: "Search hidden dot-files and dot-directories"
    dot: "Disregard .ignore files"
    exclude: "Disregard .git/info/exclude"
    global: "Disregard global git excludesFile"
    parent: "Disregard ignore files in parent directories"
    vcs: "Disregard .gitignore and VCS ignore files"
}

const SG_SEVERITIES = {
    error: "Error-level diagnostics"
    warning: "Warning-level diagnostics"
    info: "Informational diagnostics"
    hint: "Hint-level diagnostics"
    off: "Disabled rules"
}

const SG_PLATFORMS = {
    github: "GitHub Actions workflow command annotations"
    sarif: "SARIF static analysis JSON format"
}

const SG_REPORT_STYLES = {
    rich: "Full diagnostic with source code snippets (default)"
    medium: "Condensed diagnostic with line, message, and notes"
    short: "Single-line diagnostic summary"
}

const SG_OUTLINE_ITEMS = {
    auto: "Structure for files/stdin, exports for directories"
    structure: "Top-level local definitions excluding imports"
    exports: "Top-level exported symbols"
    imports: "Top-level imported symbols"
    all: "All top-level definitions, imports, and exports"
}

const SG_OUTLINE_VIEWS = {
    auto: "Digest for files/stdin, names for directories"
    names: "Grouped symbol names per file"
    signatures: "One signature line per top-level item"
    digest: "Signatures plus compact member name digests"
    expanded: "Signatures plus direct member signatures"
}

const SG_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

const SG_BUILTIN_LANGS = {
    bash: "Bash / shell script"
    c: "C"
    cpp: "C++"
    csharp: "C#"
    css: "CSS"
    elixir: "Elixir"
    go: "Go"
    haskell: "Haskell"
    hcl: "HCL / Terraform"
    html: "HTML"
    java: "Java"
    javascript: "JavaScript"
    js: "JavaScript (short alias)"
    json: "JSON"
    kotlin: "Kotlin"
    lua: "Lua"
    nix: "Nix"
    php: "PHP"
    py: "Python (short alias)"
    python: "Python"
    rb: "Ruby (short alias)"
    rs: "Rust (short alias)"
    ruby: "Ruby"
    rust: "Rust"
    scala: "Scala"
    solidity: "Solidity"
    swift: "Swift"
    ts: "TypeScript (short alias)"
    tsx: "TypeScript JSX (TSX)"
    typescript: "TypeScript"
    yaml: "YAML"
}

def sg-locate-config [explicit?: any]: nothing -> string {
    if $explicit != null and ($explicit | into string | is-not-empty) {
        let p = ($explicit | into string)
        if ($p | path exists) { return $p } else { return '' }
    }
    if ('sgconfig.yml' | path exists) {
        'sgconfig.yml'
    } else if ('sgconfig.yaml' | path exists) {
        'sgconfig.yaml'
    } else {
        ''
    }
}

# Built-in ast-grep languages plus `customLanguages` declared in `sgconfig.yml`.
@refresh --watch [sgconfig.yml sgconfig.yaml]
def sg-languages [--config: path]: nothing -> table<name: string, description: string> {
    let cfg_path = (sg-locate-config $config)
    let custom = if $cfg_path != '' {
        let doc = try { open --raw $cfg_path | from yaml } catch { {} }
        let langs = ($doc.customLanguages? | default {})
        if ($langs | describe | str starts-with 'record') {
            $langs | columns | each {|name| {name: $name, description: $"Custom language from ($cfg_path)"} }
        } else { [] }
    } else { [] }
    $custom | append ($SG_BUILTIN_LANGS | transpose name description) | uniq-by name
}

# Rule IDs, severities, and languages discovered from `sgconfig.yml` `ruleDirs` YAML files.
@refresh --watch [sgconfig.yml sgconfig.yaml rules]
def sg-rules [--config: path]: nothing -> table<id: string, severity: string, language: string, description: string> {
    let cfg_path = (sg-locate-config $config)
    let base_dir = if $cfg_path != '' { $cfg_path | path dirname } else { '.' }
    let rule_dirs = if $cfg_path != '' {
        let doc = try { open --raw $cfg_path | from yaml } catch { {} }
        $doc.ruleDirs? | default ['rules']
    } else if ('rules' | path exists) {
        ['rules']
    } else {
        []
    }
    $rule_dirs
    | each {|dir|
        let full_dir = ($base_dir | path join ($dir | into string))
        if not ($full_dir | path exists) { return [] }
        let pattern_yml = ($full_dir | path join '**' '*.yml' | into glob)
        let pattern_yaml = ($full_dir | path join '**' '*.yaml' | into glob)
        let files = ((try { glob $pattern_yml } catch { [] }) | append (try { glob $pattern_yaml } catch { [] }))
        $files | each {|f|
            let parsed = try { open --raw $f | from yaml } catch { null }
            if $parsed == null { return [] }
            [$parsed]
            | flatten
            | each {|item|
                let id = ($item.id? | default '' | into string)
                if $id == '' {
                    null
                } else {
                    let sev = ($item.severity? | default 'hint' | into string)
                    let lang = ($item.language? | default '' | into string)
                    let msg = ($item.message? | default ($item.note? | default "ast-grep rule") | into string | lines | first | default "ast-grep rule")
                    {
                        id: $id
                        severity: $sev
                        language: $lang
                        description: $"[($lang) ($sev)] ($msg)"
                    }
                }
            }
            | compact
        } | flatten
    }
    | flatten
    | uniq-by id
}

# Shared input-traversal flags.
type sg-input-flags = (
    --follow # Follow symbolic links while traversing directories
    --no-ignore*: string@$SG_IGNORE_FILES # Disregard specified ignore file categories
    --stdin # Read source code from standard input
    --globs*: glob # Include or exclude paths (!glob excludes)
    --threads(-j): int # Approximate worker thread count (0 = auto)
)

# Shared output and rewrite-session flags.
type sg-output-flags = (
    --interactive(-i) # Start interactive rewrite review session
    --update-all(-U) # Apply all rewrites without confirmation
    --files-with-matches # Print only matching file paths
    --json[=]: string@$SG_JSON_STYLES # Emit matches as JSON (--json or --json=STYLE)
    --color: string@$SG_COLORS # Control ANSI color output
    --inspect: string@$SG_GRANULARITY # Print file/rule scan tracing to stderr
)

# Shared match context-line flags.
type sg-context-flags = (
    --after(-A): int # Show NUM lines after each match
    --before(-B): int # Show NUM lines before each match
    --context(-C): int # Show NUM lines before and after each match
)

# Search and rewrite code using AST patterns (`sg` defaults to `sg run` with `-p`/`-k`).
@global [--config --custom-languages --help --version]
@at-most-one [--pattern --kind]
@at-most-one [--selector --kind]
@at-most-one [--strictness --kind]
@at-most-one [--files-with-matches --interactive]
@at-most-one [--files-with-matches --json]
@at-most-one [--files-with-matches --update-all]
@at-most-one [--json --interactive]
@at-most-one [--context --after]
@at-most-one [--context --before]
@requires [--selector] [--pattern]
@requires [--strictness] [--pattern]
@requires [--debug-query] [--lang]
@requires [--update-all] [--rewrite]
export extern sg [
    --config(-c): path # Path to root sgconfig.yml file
    --custom-languages: string@$SG_CUSTOM_LANG_POLICIES # Policy for native custom language libraries
    --pattern(-p): string # AST pattern to match
    --kind(-k): string # Tree-sitter node kind or ESQuery selector
    --selector: string # Sub-node kind to extract from --pattern
    --strictness: string@$SG_STRICTNESS # AST matching strictness algorithm
    --rewrite(-r): string # Replacement template for matched AST nodes
    --lang(-l): string@sg-languages.name # Source language of pattern and input
    --debug-query[=]: string@$SG_DEBUG_FORMATS # Dump parsed query AST/CST (--debug-query[=FMT])
    --heading: string@$SG_HEADINGS # Group matches under file path headings
    ...sg-input-flags
    ...sg-output-flags
    ...sg-context-flags
    --help(-h) # Print help information
    --version(-V) # Print version information
    ...paths: path # Files or directories to search
]

# Run one-time AST pattern or node-kind search and rewrite (`sg run`).
@at-most-one [--selector --kind]
@at-most-one [--strictness --kind]
@at-most-one [--files-with-matches --interactive]
@at-most-one [--files-with-matches --json]
@at-most-one [--files-with-matches --update-all]
@at-most-one [--json --interactive]
@at-most-one [--context --after]
@at-most-one [--context --before]
@requires [--selector] [--pattern]
@requires [--strictness] [--pattern]
@requires [--debug-query] [--lang]
@requires [--update-all] [--rewrite]
@example "Rewrite code in the current directory using patterns" "sg run --pattern '<pattern>' --rewrite '<replacement>' --lang <python>"
@example "Visualize possible changes without applying them" "sg run --pattern '<useState_number_A>' --rewrite '<useState_A>' --lang <typescript>"
@example "Output results as JSON, extract information using `jq`, and interactively view it using `jless`" "sg run --pattern '<Some_A>' --rewrite '<None>' --json | jq '<replacement>' | jless"
export extern "sg run" [
    (
        --pattern(-p): string # AST pattern to match
        | --kind(-k): string # Tree-sitter node kind or ESQuery selector
    )
    --selector: string # Sub-node kind to extract from --pattern
    --strictness: string@$SG_STRICTNESS # AST matching strictness algorithm
    --rewrite(-r): string # Replacement template for matched AST nodes
    --lang(-l): string@sg-languages.name # Source language of pattern and input
    --debug-query[=]: string@$SG_DEBUG_FORMATS # Dump parsed query AST/CST (--debug-query[=FMT])
    --heading: string@$SG_HEADINGS # Group matches under file path headings
    ...sg-input-flags
    ...sg-output-flags
    ...sg-context-flags
    ...paths: path # Files or directories to search
]

# Scan and rewrite codebase using YAML rules and `sgconfig.yml` (`sg scan`).
@at-most-one [--rule --inline-rules]
@at-most-one [--rule --filter]
@at-most-one [--format --json]
@at-most-one [--format --interactive]
@at-most-one [--report-style --json]
@at-most-one [--max-results --interactive]
@at-most-one [--files-with-matches --interactive]
@at-most-one [--files-with-matches --json]
@at-most-one [--files-with-matches --update-all]
@at-most-one [--json --interactive]
@at-most-one [--context --after]
@at-most-one [--context --before]
@requires [--include-metadata] [--json]
@example "Scan for possible queries using interactive mode" "sg scan --interactive"
export extern "sg scan" [
    --rule(-r): path # Scan with a single YAML rule file
    --inline-rules: string # Scan with inline YAML rule text
    --filter: string@sg-rules.id # Run only project rules matching regex or ID
    --format: string@$SG_PLATFORMS # Cloud/CI diagnostic format (github or sarif)
    --report-style: string@$SG_REPORT_STYLES # Terminal diagnostic verbosity style
    --include-metadata # Include rule metadata in --json output
    --min-severity: string@$SG_SEVERITIES # Minimum rule severity threshold to report
    --error[=]*: string@sg-rules.id # Elevate rule ID (or all rules) to error
    --warning[=]*: string@sg-rules.id # Set rule ID (or all rules) to warning
    --info[=]*: string@sg-rules.id # Set rule ID (or all rules) to info
    --hint[=]*: string@sg-rules.id # Set rule ID (or all rules) to hint
    --off[=]*: string@sg-rules.id # Disable rule ID (or all rules)
    --max-results: int # Stop scanning after NUM matches
    ...sg-input-flags
    ...sg-output-flags
    ...sg-context-flags
    ...paths: path # Files or directories to scan
]

# Run ast-grep rule unit tests and snapshot checks (`sg test`).
export extern "sg test" [
    --test-dir(-t): directory # Directory containing rule test YAML files
    --snapshot-dir: directory # Snapshot subdirectory name (default __snapshots__)
    (
        --skip-snapshot-tests # Validate test cases without snapshot checks
        | --update-all(-U) # Update all mismatched test snapshots
    )?
    --interactive(-i) # Interactively review snapshot updates
    --filter(-f): string@sg-rules.id # Run only rule tests matching regex or ID
    --include-off # Include rules configured with severity: off
    --follow # Follow symbolic links when discovering tests
    --color: string@$SG_COLORS # Control ANSI color output
]

# Scaffold a new ast-grep project, rule, test, or utility (`sg new`).
export extern "sg new" [
    --lang(-l): string@sg-languages.name # Language of the new rule or utility
    --yes(-y) # Accept defaults non-interactively
    name?: string # Identifier of the item to create
]

# Scaffold a new ast-grep project with `sgconfig.yml` and folders (`sg new project`).
export extern "sg new project" [
    --yes(-y) # Create default folders without prompting
]

# Create a new YAML rule in `ruleDirs` (`sg new rule`).
export extern "sg new rule" [
    --lang(-l): string@sg-languages.name # Target language for the new rule
    --yes(-y) # Use first ruleDir without prompting
    name?: string # Rule ID to create
]

# Create a new YAML test case in `testConfigs` (`sg new test`).
export extern "sg new test" [
    --yes(-y) # Use first testDir without prompting
    name?: string # Test case ID to create
]

# Create a new global utility rule in `utilDirs` (`sg new util`).
export extern "sg new util" [
    --lang(-l): string@sg-languages.name # Target language for the utility rule
    --yes(-y) # Use first utilDir without prompting
    name?: string # Utility rule ID to create
]

# Start the ast-grep Language Server Protocol server over stdio (`sg lsp`).
export extern "sg lsp" []

# Explore code structure for symbols, imports, exports, and members (`sg outline`).
export extern "sg outline" [
    --lang(-l): string@sg-languages.name # Input language (required with --stdin)
    --json[=]: string@$SG_JSON_STYLES # Emit outline entries in JSON format
    --color: string@$SG_COLORS # Control ANSI color output
    --items: string@$SG_OUTLINE_ITEMS # Which top-level items to include
    --type: list<string> # Keep only comma-separated symbol types
    --match: string # Keep only top-level items matching regex
    --pub-members # Show only public members in member views
    --view: string@$SG_OUTLINE_VIEWS # Text presentation level
    --outline-rules*: path # Additional YAML outline extractor files
    --no-default-outline-rules # Skip bundled outline extractor definitions
    ...sg-input-flags
    ...paths: path # Files or directories to outline
]

# Generate shell completion script (`sg completions`).
export extern "sg completions" [
    shell?: string@$SG_SHELLS # Shell flavor (inferred from env if omitted)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
