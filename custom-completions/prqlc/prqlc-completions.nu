# Completions for prqlc (PRQL compiler CLI @ de1c34c), in the completion language.
# Load with `use custom-completions/prqlc/prqlc-completions.nu *`.
#
# Models every Clap subcommand and nested `debug` / `experimental` subcommand in
# `src/cli/mod.rs` and `watch.rs`, global `--color`, all 13 `sql.<dialect>`
# targets from `dialect.rs` + `Target::names()`, `["-" | path]` IO positionals,
# and pure-Nushell pipeline discovery from `.prql` source trees.

const PRQLC_COLORS = {
    auto: "Emit ANSI colors when writing to a terminal"
    always: "Always emit ANSI color escape sequences"
    never: "Disable colored output"
}

const PRQLC_FORMATS = {
    yaml: "YAML serialization (default)"
    json: "Pretty-printed JSON serialization"
}

const PRQLC_DOC_FORMATS = {
    markdown: "Markdown documentation (default)"
    html: "HTML documentation"
}

const PRQLC_IR_TYPES = {
    pl: "Pipelined Language (PL) AST JSON Schema"
    rq: "Relational Query (RQ) IR JSON Schema"
    lineage: "Column-level FrameCollector lineage JSON Schema"
}

const PRQLC_TARGETS = {
    "sql.any": "Use `prql target:...` header or generic SQL (default)"
    "sql.ansi": "ANSI SQL standard dialect"
    "sql.bigquery": "Google BigQuery SQL dialect"
    "sql.clickhouse": "ClickHouse SQL dialect"
    "sql.duckdb": "DuckDB SQL dialect"
    "sql.generic": "Generic portable SQL dialect"
    "sql.mssql": "Microsoft SQL Server (T-SQL) dialect"
    "sql.mysql": "MySQL dialect"
    "sql.oracle": "Oracle Database SQL dialect"
    "sql.postgres": "PostgreSQL dialect"
    "sql.redshift": "Amazon Redshift SQL dialect"
    "sql.sqlite": "SQLite SQL dialect"
    "sql.snowflake": "Snowflake SQL dialect"
}

const PRQLC_SHELLS = {
    bash: "Bourne Again SHell completion script"
    carapace: "Carapace YAML spec"
    elvish: "Elvish shell completion script"
    fig: "Fig TypeScript completion spec"
    fish: "Fish shell completion script"
    nushell: "Nushell completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

const PRQLC_SUBCOMMANDS = {
    parse: "Parse into PL AST"
    lex: "Lex into Lexer Representation"
    fmt: "Parse and format PRQL code"
    collect: "Collect whole project into one PRQL file"
    debug: "Debugging commands"
    experimental: "Experimental commands"
    compile: "Compile PRQL to SQL"
    watch: "Watch directory and compile .prql files"
    "list-targets": "Show available compile target names"
    lsp: "Language Server Protocol server"
    "shell-completion": "Print shell completion script"
    help: "Print help for prqlc or a subcommand"
}

const PRQLC_DEBUG_SUBCOMMANDS = {
    annotate: "Combine source with relation-type comments"
    lineage: "Output column-level lineage graph"
    ast: "Print PL AST memory layout info"
    "json-schema": "Print JSON Schema for an IR stage"
    help: "Print help for debug subcommands"
}

const PRQLC_EXPERIMENTAL_SUBCOMMANDS = {
    doc: "Generate documentation from PRQL source"
    highlight: "Syntax-highlight PRQL source"
    help: "Print help for experimental subcommands"
}

# Input or output path (`'-'` for stdin/stdout, or a file/directory path).
type prqlc-io-path = ["-" | path]

# Discover `let <name> =` pipelines in `.prql` files from the `input` argument.
def prqlc-pipelines [--input: string]: nothing -> table<pipeline: string, description: string> {
    let base = [{pipeline: "main", description: "Default main pipeline"}]
    let target = ($input | default "")
    if ($target | is-empty) or $target == "-" or not ($target | path exists) {
        return $base
    }
    let kind = (try { $target | path type } catch { "" })
    if $kind == "file" {
        let text = (try { open --raw $target } catch { return $base })
        let found = (
            $text
            | lines
            | parse --regex '^\s*let\s+(?<pipeline>[A-Za-z_][A-Za-z0-9_]*)\s*='
            | insert description $"Pipeline in ($target | path basename)"
        )
        return ($base | append $found | uniq-by pipeline)
    }
    if $kind == "dir" {
        let root = ($target | path expand)
        let files = (try { glob $"($root)/**/*.prql" | first 32 } catch { [] })
        let found = ($files | each {|f|
            let rel = (try { $f | path relative-to $root } catch { $f | path basename })
            let stem = ($rel | str replace --regex '\.prql$' '' | str replace --all '/' '.' | str replace --all '\' '.')
            let prefix = if $stem == "main" or ($stem | is-empty) { "" } else { $"($stem)." }
            let text = (try { open --raw $f } catch { "" })
            let defs = (
                $text
                | lines
                | parse --regex '^\s*let\s+(?<name>[A-Za-z_][A-Za-z0-9_]*)\s*='
                | each {|r| {pipeline: $"($prefix)($r.name)", description: $"Defined in ($rel)"} }
            )
            let mod_entry = if ($prefix | is-empty) { [] } else {
                [{pipeline: $stem, description: $"Module main in ($rel)"}]
            }
            $mod_entry | append $defs
        } | flatten)
        return ($base | append $found | uniq-by pipeline)
    }
    $base
}

# Pipeline identifier (discovered from `.prql` files or free-form dotted path).
type prqlc-main-path = string@prqlc-pipelines.pipeline | string

# PRQL compiler (`prqlc`) root command.
@global [--color]
export extern prqlc [
    --color: string@$PRQLC_COLORS # Control when to use ANSI color
    --help(-h) # Print help information
    --version(-V) # Print version information
]

# Parse PRQL into PL AST (YAML or JSON).
export extern "prqlc parse" [
    --format: string@$PRQLC_FORMATS # AST output serialization format
    --help(-h) # Print help information
    input?: prqlc-io-path # Input PRQL file, directory, or '-' for stdin
    output?: prqlc-io-path # Output file or '-' for stdout
    main_path?: prqlc-main-path # Identifier of the main pipeline
]

# Lex PRQL source into Lexer Representation tokens.
export extern "prqlc lex" [
    --format: string@$PRQLC_FORMATS # Token output serialization format
    --help(-h) # Print help information
    input?: prqlc-io-path # Input PRQL file or '-' for stdin
    output?: prqlc-io-path # Output file or '-' for stdout
    main_path?: prqlc-main-path # Identifier of the main pipeline
]

# Parse and format PRQL code in place or on stdio.
export extern "prqlc fmt" [
    --help(-h) # Print help information
    input?: prqlc-io-path # PRQL file, directory, or '-' for stdin/stdout
]

# Parse whole PRQL project and collect into a single PRQL file.
export extern "prqlc collect" [
    --help(-h) # Print help information
    input?: prqlc-io-path # Input PRQL directory, file, or '-' for stdin
    output?: prqlc-io-path # Output file or '-' for stdout
    main_path?: prqlc-main-path # Identifier of the main pipeline
]

# Parse, resolve, lower into RQ, and compile PRQL to SQL.
@example "Compile a specific `.prql` file to `stdout`" "prqlc compile <path_to_file_prql>"
@example "Compile a `.prql` file to a `.sql` file" "prqlc compile <path_to_source_prql> <path_to_target_sql>"
export extern "prqlc compile" [
    --hide-signature-comment # Omit compiler version signature comment
    --no-format # Emit unformatted dense SQL
    --target(-t): string@$PRQLC_TARGETS # SQL dialect target (`sql.any` or `sql.<dialect>`)
    --debug-log: path # Write compilation debug log (.json or .html)
    --help(-h) # Print help information
    input?: prqlc-io-path # Input PRQL file, directory, or '-' for stdin
    output?: prqlc-io-path # Output SQL file or '-' for stdout
    main_path?: prqlc-main-path # Identifier of the main pipeline
]

# Watch a directory or file and compile `.prql` files to `.sql`.
@example "Watch a directory and compile on file modification" "prqlc watch <path_to_directory>"
export extern "prqlc watch" [
    --no-format # Emit unformatted dense SQL
    --no-signature # Omit compiler version signature comment
    --help(-h) # Print help information
    path: path # Directory or `.prql` file to watch for changes
]

# Show all available compile target names.
export extern "prqlc list-targets" [
    --help(-h) # Print help information
]

# Start the PRQL Language Server Protocol server over stdio.
export extern "prqlc lsp" [
    --help(-h) # Print help information
]

# Print a shell completion script for a supported shell.
export extern "prqlc shell-completion" [
    --help(-h) # Print help information
    shell: string@$PRQLC_SHELLS # Target shell to generate completions for
]

# Debugging and inspection subcommands.
export extern "prqlc debug" [
    --help(-h) # Print help information
]

# Parse, resolve, and annotate source lines with inferred relation types.
export extern "prqlc debug annotate" [
    --help(-h) # Print help information
    input?: prqlc-io-path # Input PRQL file or '-' for stdin
    output?: prqlc-io-path # Output file or '-' for stdout
    main_path?: prqlc-main-path # Identifier of the main pipeline
]

# Output column-level lineage graph and AST nodes.
export extern "prqlc debug lineage" [
    --format: string@$PRQLC_FORMATS # Lineage graph serialization format
    --help(-h) # Print help information
    input?: prqlc-io-path # Input PRQL file, directory, or '-' for stdin
    output?: prqlc-io-path # Output file or '-' for stdout
    main_path?: prqlc-main-path # Identifier of the main pipeline
]

# Print PL AST data-structure memory sizes.
export extern "prqlc debug ast" [
    --help(-h) # Print help information
]

# Print JSON Schema for an intermediate representation (`pl`, `rq`, `lineage`).
export extern "prqlc debug json-schema" [
    (
        --ir-type: string@$PRQLC_IR_TYPES # Intermediate representation to emit schema for
        | --help(-h) # Print help information
    )
]

# Print help for a `prqlc debug` subcommand.
export extern "prqlc debug help" [
    subcommand?: string@$PRQLC_DEBUG_SUBCOMMANDS # Debug subcommand to inspect
]

# Experimental commands (documentation & syntax highlighting).
export extern "prqlc experimental" [
    --help(-h) # Print help information
]

# Generate Markdown or HTML documentation from PRQL source.
export extern "prqlc experimental doc" [
    --format: string@$PRQLC_DOC_FORMATS # Documentation output format
    --help(-h) # Print help information
    input?: prqlc-io-path # Input PRQL file, directory, or '-' for stdin
    output?: prqlc-io-path # Output file or '-' for stdout
    main_path?: prqlc-main-path # Identifier of the main pipeline
]

# Syntax-highlight PRQL source with ANSI escapes.
export extern "prqlc experimental highlight" [
    --help(-h) # Print help information
    input?: prqlc-io-path # Input PRQL file or '-' for stdin
    output?: prqlc-io-path # Output file or '-' for stdout
    main_path?: prqlc-main-path # Identifier of the main pipeline
]

# Print help for a `prqlc experimental` subcommand.
export extern "prqlc experimental help" [
    subcommand?: string@$PRQLC_EXPERIMENTAL_SUBCOMMANDS # Experimental subcommand to inspect
]

# Print help for `prqlc` or a subcommand path.
export extern "prqlc help" [
    subcommand?: string@$PRQLC_SUBCOMMANDS # Subcommand to show help for
    nested?: string # Nested debug or experimental subcommand
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
