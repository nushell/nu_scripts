# Completions for purs, the PureScript compiler and IDE toolset (from purescript/purescript app/Main.hs & app/Command/*.hs).
# Load with `use purs-completions.nu *`.

# PureScript source files (`*.purs`) below the working directory.
@refresh once
def purs-source-files []: nothing -> table<value: string, description: string> {
    try {
        glob --depth 5 --no-dir "**/*.purs" --exclude ["**/.spago/**" "**/output/**" "**/bower_components/**" "**/node_modules/**" "**/.*/**"]
        | each {|f| {value: ($f | path relative-to $env.PWD), description: "PureScript module"} }
        | sort-by value
    } catch { [] }
}

const PURS_CODEGEN_TARGETS = {
    js: "Generate ES module JavaScript output (default)"
    sourcemaps: "Generate JavaScript source maps (implies js)"
    corefn: "Generate CoreFn intermediate representation JSON"
    docs: "Generate module documentation JSON in output directory"
}

const PURS_DOC_FORMATS = {
    html: "Multi-page HTML documentation (default, generated-docs/html)"
    markdown: "Markdown documentation files (generated-docs/md)"
    etags: "Emacs TAGS symbol index file"
    ctags: "Vi/Vim tags symbol index file"
}

const PURS_IDE_LOG_LEVELS = {
    all: "Log both debug messages and performance timings"
    debug: "Log verbose IDE server protocol debug messages"
    perf: "Log command execution performance timings"
    none: "Suppress IDE server log output"
}

type purs-source-glob = string@purs-source-files | glob

# Shared PureScript input glob flags (from app/SharedCLI.hs)
type purs-glob-flags = (
    --source-globs-file: path  # File containing a line-separated list of input `.purs` globs
    --exclude-files(-x)*: glob  # Glob pattern of `.purs` files to exclude from input
)

# The PureScript compiler and tools.
export extern purs [
    --version  # Show the PureScript compiler version number
    --help(-h)  # Show this help text
]

# Compile PureScript source files.
export extern "purs compile" [
    --output(-o): directory  # Output directory for compiled artifacts (default `output`)
    --verbose-errors(-v)  # Display verbose compiler error messages
    --comments(-c)  # Include source comments in generated JavaScript code
    --codegen(-g): list<string@$PURS_CODEGEN_TARGETS>  # Comma-separated codegen targets
    --no-prefix(-p)  # Do not include generated-by comment header in output files
    --json-errors  # Print warnings and errors as JSON
    ...purs-glob-flags
    --help(-h)  # Show help for purs compile
    ...globs: purs-source-glob  # Input `.purs` files or glob patterns (e.g. `"src/**/*.purs"`)
]

# Generate documentation packages in JSON format for upload to Pursuit.
export extern "purs publish" [
    --manifest: path  # Package manifest file (e.g. `bower.json` or `purs.json`)
    --resolutions: path  # Dependency resolutions file
    --compile-output: directory  # Compiler output directory containing docs.json (default `output`)
    --dry-run  # Validate package without producing output or requiring a git tag
    --help(-h)  # Show help for purs publish
]

# Bundle compiled PureScript modules (removed in v0.15.0; prints bundler migration guide).
export extern "purs bundle" [
    --help(-h)  # Show help for purs bundle
]

# Generate documentation or editor tag indices from PureScript source files.
export extern "purs docs" [
    --format: string@$PURS_DOC_FORMATS  # Output documentation format
    --output(-o): path  # Destination directory or tag file path
    --compile-output: directory  # Compiler output directory (default `output`)
    --hierarchy-images  # Include type class hierarchy diagrams in generated documentation
    ...purs-glob-flags
    --help(-h)  # Show help for purs docs
    ...globs: purs-source-glob  # Input `.purs` files or glob patterns
]

# Generate a GraphViz directed graph of PureScript type classes.
export extern "purs hierarchy" [
    --output(-o): directory  # Output directory for generated `.dot` files
    --help(-h)  # Show help for purs hierarchy
    file?: purs-source-glob  # Input `.purs` file or glob pattern (default `main.purs`)
]

# Start or query a PureScript IDE (`psc-ide`) server process.
export extern "purs ide" [
    --help(-h)  # Show help for purs ide
]

# Start a `purs ide` background server process.
export extern "purs ide server" [
    --directory(-d): directory@cwd  # Working directory for the IDE server
    --output-directory: directory  # Compiled PureScript output directory (default `output/`)
    --port(-p): int  # TCP port on localhost to listen on (default 4242)
    --log-level: string@$PURS_IDE_LOG_LEVELS  # Server logging verbosity
    --editor-mode  # Only load files changed by editor notifications (deprecated default)
    --no-watch  # Disable filesystem watcher (deprecated default)
    --polling  # Use filesystem polling (deprecated)
    ...purs-glob-flags
    --help(-h)  # Show help for purs ide server
    ...globs: purs-source-glob  # Input `.purs` source globs
]

# Connect to a running `purs ide` server on localhost and send one JSON command from stdin.
export extern "purs ide client" [
    --port(-p): int  # TCP port of the running IDE server (default 4242)
    --help(-h)  # Show help for purs ide client
]

# Enter PureScript interactive REPL mode (PSCi).
@at-most-one [--port --node-path]
@at-most-one [--port --node-opts]
export extern "purs repl" [
    --port(-p): int  # Legacy browser REPL port (incompatible with --node-path / --node-opts)
    --node-path: string@command | path  # Path or command name of the Node.js executable
    --node-opts: string  # Space-separated command-line flags passed to Node.js
    ...purs-glob-flags
    --help(-h)  # Show help for purs repl
    ...globs: purs-source-glob  # Input `.purs` files or glob patterns
]

# Output the JSON module dependency graph for PureScript source files.
export extern "purs graph" [
    --json-errors  # Print compiler diagnostics to stderr as JSON
    ...purs-glob-flags
    --help(-h)  # Show help for purs graph
    ...globs: purs-source-glob  # Input `.purs` files or glob patterns
]
