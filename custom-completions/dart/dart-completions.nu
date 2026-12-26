# Completions for dart (flags from `dart --help --verbose`, Dart 3), in the completion language.
# Load with `use dart-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# The pubspec.yaml of the package in the working directory, or {} outside a package.
def dart-pubspec []: nothing -> record {
    if not ('pubspec.yaml' | path exists) { return {} }
    try { open pubspec.yaml | default {} } catch { {} }
}

# A dependency's constraint as written in pubspec.yaml: `^1.2.0`, `sdk: flutter`, `path: ../x`.
def dart-constraint []: any -> string {
    match ($in | describe -d | get type) {
        record => { $in | transpose key value | each {|kv| $"($kv.key): ($kv.value | to nuon | str trim -c '"')" } | str join ', ' }
        nothing => 'any'
        _ => ($in | into string)
    }
}

const DART_SUBCOMMANDS = {
    analyze: "Analyze Dart code in a directory"
    build: "Build a Dart application including native assets"
    compilation-server: "Control resident frontend compilers"
    compile: "Compile Dart to native, snapshot, JS, or Wasm formats"
    create: "Create a new Dart project"
    debug-adapter: "Run a Debug Adapter Protocol server"
    development-service: "Start Dart's development service (DDS)"
    devtools: "Open DevTools in a browser"
    doc: "Generate API documentation for a package"
    fix: "Apply automated fixes to Dart source code"
    format: "Idiomatically format Dart source code"
    help: "Display help information for dart commands"
    info: "Show diagnostic information about the installed tooling"
    install: "Install or upgrade a Dart CLI package globally"
    installed: "List globally installed Dart CLI packages"
    language-server: "Start the Dart analysis language server"
    mcp-server: "Start the Dart MCP server"
    migrate: "Perform SDK or workspace migration steps"
    pub: "Work with packages and pub.dev"
    run: "Run a Dart program from a file or package"
    test: "Run tests for a project"
    tooling-daemon: "Start Dart's Tooling Daemon (DTD)"
    uninstall: "Remove a globally installed Dart CLI package"
}

const DART_CREATE_TEMPLATES = {
    console: "A command-line application (default)"
    cli: "A command-line application with basic argument parsing"
    package: "A package containing shared Dart libraries"
    server-shelf: "A server app using package:shelf"
    web: "A web app that uses only core Dart libraries"
}

const DART_ANALYZE_FORMATS = {
    default: "Human-readable issues (default)"
    json: "JSON"
    machine: "One pipe-separated line per issue"
}

const DART_FORMAT_OUTPUTS = {
    write: "Overwrite the formatted files (default)"
    show: "Print the formatted code"
    json: "Print the code and selection as JSON"
    none: "Discard the output"
}

const DART_FORMAT_SHOW = {
    all: "Every file and directory visited"
    changed: "Only the files whose formatting changed (default)"
    none: "No file names"
}

const DART_FORMAT_SUMMARIES = {
    line: "A one-line summary (default)"
    none: "No summary"
    profile: "How long each file took to format"
}

const DART_VERBOSITY = {
    all: "Every message (default)"
    info: "Informational messages, warnings and errors"
    warning: "Warnings and errors"
    error: "Errors only"
}

const DART_TIMELINE_STREAMS = {
    all: "All timeline event streams"
    API: "Dart C embedding API calls"
    Compiler: "JIT and kernel compilation phases"
    CompilerVerbose: "Detailed compiler pass events"
    Dart: "Timeline events emitted via dart:developer"
    Debugger: "VM service and breakpoint activity"
    Embedder: "Host embedder timeline events"
    GC: "Garbage collection pauses and sweeps"
    Isolate: "Isolate lifecycle and message events"
    Microtask: "Microtask queue execution"
    VM: "Core VM lifecycle events"
}

const DART_TIMELINE_RECORDERS = {
    ring: "Bounded in-memory ring buffer (default)"
    endless: "Unbounded in-memory timeline buffer"
    startup: "Record startup events until buffer fills"
    systrace: "Forward events to the OS system tracer"
    file: "Stream JSON trace events to a file"
    perfettofile: "Stream Perfetto protobuf events to a file"
    callback: "Invoke embedder timeline callback"
    none: "Disable timeline recording"
}

const DART_TARGET_OS = {
    android: "Android"
    fuchsia: "Fuchsia"
    ios: "iOS"
    linux: "Linux"
    macos: "macOS"
    windows: "Windows"
}

const DART_TARGET_ARCH = {
    arm: "32-bit ARM"
    arm64: "64-bit ARM"
    ia32: "32-bit x86"
    riscv64: "64-bit RISC-V"
    x64: "64-bit x86"
}

const DART_SANITIZERS = {
    none: "No sanitizer (default)"
    asan: "AddressSanitizer"
    msan: "MemorySanitizer"
    tsan: "ThreadSanitizer"
}

const DART_JS_OPTIMIZATIONS = {
    "0": "No optimizations (for debugging the compiler)"
    "1": "Safe optimizations (default)"
    "2": "O1, minified, without implicit type checks"
    "3": "O2, trusting type annotations; omits more checks"
    "4": "O3, with more aggressive, possibly unsound optimizations"
}

const DART_WASM_OPTIMIZATIONS = {
    "0": "No optimizations"
    "1": "Basic optimizations"
    "2": "Default optimizations (default)"
    "3": "O2, without implicit type checks"
    "4": "O3, with more aggressive, possibly unsound optimizations"
}

const DART_TEST_PLATFORMS = {
    vm: "The Dart VM (default)"
    chrome: "Google Chrome"
    firefox: "Mozilla Firefox"
    safari: "Apple Safari"
    edge: "Microsoft Edge"
    node: "Node.js"
}

const DART_TEST_COMPILERS = {
    kernel: "Kernel snapshots (VM default)"
    source: "Dart source, run by the VM"
    exe: "A native executable"
    dart2js: "JavaScript (browser and Node default)"
    dart2wasm: "WebAssembly"
}

const DART_TEST_REPORTERS = {
    compact: "A single line, updated continuously"
    expanded: "A separate line for each update (default)"
    failures-only: "A line for each failing test, nothing for passing ones"
    github: "Annotations for GitHub Actions (the default there)"
    json: "Machine-readable JSON events"
    silent: "No output; only the exit code"
}

const DART_PUB_SECTIONS = {
    dev: "Add to dev_dependencies"
    override: "Add to dependency_overrides"
}

const DART_PUB_SOURCES = {
    hosted: "A package from pub.dev or another package server (default)"
    git: "A package in a Git repository"
    path: "A package on the local file system"
}

const DART_DEPS_STYLES = {
    tree: "A dependency tree (default)"
    list: "A flat list of each package's dependencies"
    compact: "A one-line list of packages and versions"
}

const DART_BUMP_PARTS = {
    breaking: "Bump to the next breaking version (major, or minor below 1.0.0)"
    major: "Bump the major version"
    minor: "Bump the minor version"
    patch: "Bump the patch version"
}

const DART_OUTDATED_MODES = {
    outdated: "Identify packages with newer resolvable versions (default)"
    null-safety: "Check null-safety migration status"
}

# The direct dependencies in pubspec.yaml, with their constraint and the version pubspec.lock
# resolved them to.
@refresh --watch [pubspec.yaml pubspec.lock]
def dart-dependencies []: nothing -> table<package: string, description: string> {
    let spec = dart-pubspec
    let locked = if ('pubspec.lock' | path exists) {
        try { open --raw pubspec.lock | from yaml | get -o packages | default {} } catch { {} }
    } else { {} }
    [[field section]; [dependencies dependency] [dev_dependencies 'dev dependency'] [dependency_overrides override]]
    | each {|s|
        $spec | get -o $s.field | default {} | transpose package constraint
        | each {|d|
            let version = $locked | get -o $d.package | get -o version
            let resolved = if $version == null { '' } else { $", resolved ($version)" }
            {package: $d.package, description: $"($s.section) ($d.constraint | dart-constraint)($resolved)"}
        }
    }
    | flatten
}

# Dart files below the working directory (four levels deep), as relative paths, so typing a
# directory such as `bin/` narrows to the scripts in it. Hidden and build directories are skipped.
@refresh --watch [. bin lib test tool example]
def dart-scripts []: nothing -> table<script: string, description: string> {
    try {
        glob --depth 4 --no-dir '**/*.dart' --exclude ['**/.*/**' '**/build/**']
        | each {|f| {script: ($f | path relative-to ('.' | path expand)), description: 'Dart script'} }
        | sort-by script
    } catch { [] }
}

# What `dart run` can run: Dart files of the package (bin/ first), then the executables of its
# dependencies (`dart run build_runner`).
@refresh --watch [. bin lib test pubspec.yaml]
def dart-run-targets []: nothing -> table<target: string, description: string> {
    let scripts = dart-scripts | each {|s| {target: $s.script, description: $s.description} }
    let deps = dart-dependencies | each {|d| {target: $d.package, description: $"Executable of ($d.description)"} }
    $scripts | sort-by {|s| not ($s.target | str starts-with 'bin/') } | append $deps
}

# The globally activated packages (`dart pub global list`), with their version and source.
@refresh 1min --watch [~/.pub-cache/global_packages]
def dart-global-packages []: nothing -> table<package: string, description: string> {
    let out = try { ^dart pub global list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | parse --regex '^(?<package>\S+) (?<description>.+)$'
}

# The package repositories pub holds a token for (`dart pub token list`).
@refresh 1min
def dart-pub-tokens []: nothing -> table<url: string> {
    let out = try { ^dart pub token list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it =~ '^https?://' | each {|url| {url: ($url | str trim)} }
}

# `-D`/`--define`: an environment declaration, NAME=VALUE.
type dart-define = [name: string "=" (value: string)?]

# The VM service address of `--observe` and `--enable-vm-service`: port[/address].
type dart-service-addr = [port: int ("/" host: string@hosts)?]

# A selection for `dart format --selection`: start:length.
type dart-selection = [start: int ":" length: int]

# A timeout for `dart test --timeout`: none, a duration (30s, 1m30s), or a factor (2x).
type dart-timeout = ["none"] | [(amount: int unit: string@[u ms s m h d x])+]

# A package for `dart pub add`: `[dev:|override:]package[:descriptor]`.
type dart-pub-add-package = [(section: string@$DART_PUB_SECTIONS ":")? package: string (":" descriptor: string)?]

# A dependency and one of its executables for `dart pub run`: `package[:executable]`.
type dart-pub-executable = [package: string@dart-dependencies.package (":" executable: string)?]

# A package and one of its executables for `dart pub global run`: `package[:executable]`.
type dart-global-executable = [package: string@dart-global-packages.package (":" executable: string)?]

# A test file reporter for `--file-reporter`: `reporter:path`.
type dart-file-reporter = [reporter: string@$DART_TEST_REPORTERS ":" file: path]

# Dart VM service and profiling options
type dart-vm-flags = (
    --[no-]enable-asserts  # Enable assert statements
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --observe[=]: dart-service-addr  # Enable the VM service and pause on exit ([port[/address]])
    --enable-vm-service[=]: dart-service-addr  # Enable the VM service ([port[/address]])
    --write-service-info: path  # Write VM service connection URI JSON to file
    --disable-service-auth-codes  # Disable VM service authentication codes
    --enable-service-port-fallback  # Fall back to a random port if the bind port is busy
    --timeline-streams: list<string@$DART_TIMELINE_STREAMS>  # Record events for selected timeline streams
    --timeline-recorder: string@$DART_TIMELINE_RECORDERS  # Select the VM timeline recorder backend
    --profile-microtasks  # Record timing and stack traces for microtasks
    --profile-startup  # Stop sampling profiler once the startup buffer fills
    --packages: path  # The package config file (default .dart_tool/package_config.json)
    --namespace: directory  # Root directory namespace visible to dart:io
    --root-certs-file: path  # PEM file of trusted root TLS certificates
    --root-certs-cache: directory  # Directory of cached trusted root TLS certificates
    --trace-loading  # Trace library and script loading
)

# Pub options
type dart-pub-common-flags = (
    --directory(-C): directory@cwd  # Run in this directory
    --[no-]color  # Use ANSI colors in output
    --[no-]trace  # Print stack traces on errors
    --verbose(-v)  # Print detailed pub log messages
    --help(-h)  # Print usage information
)

# --- dart -----------------------------------------------------------------------------------------

# Help or version instead of a command.
export extern dart [
    (
        --help(-h)  # Print usage information
        | --version  # Print the Dart SDK version
    )
]

# The Dart command-line tool: run a Dart script, or one of the commands below. The words after the
# script are its own.
@options-first
@global [--verbose --enable-analytics --disable-analytics --analytics --suppress-analytics --diagnostics]
export extern dart [
    script?: string@dart-scripts.script  # A Dart script to run
    ...args: string  # Arguments for the script
    --verbose(-v)  # Show additional command output
    (
        --enable-analytics  # Enable telemetry reporting
        | --disable-analytics  # Disable telemetry reporting
    )?
    --[no-]analytics  # Enable or disable analytics for this run
    --suppress-analytics  # Disallow analytics for this run without changing the setting
    --diagnostics  # Print internal diagnostics of the dart tool
    --enable-experiment*: list<string>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    ...dart-vm-flags
]

# Display help information for a Dart command.
export extern "dart help" [
    command?: string@$DART_SUBCOMMANDS  # Command to describe
    --verbose(-v)  # Show all options including hidden and verbose flags
    --help(-h)  # Print usage information
]

# Analyze Dart code in a directory.
export extern "dart analyze" [
    ...paths: path  # Directories or files to analyze (default: the working directory)
    --fatal-infos  # Treat info-level issues as fatal
    --[no-]fatal-warnings  # Treat warning-level issues as fatal (default)
    --format: string@$DART_ANALYZE_FORMATS  # How to print the issues
    --cache: directory  # Override the analysis driver cache location
    --[no-]memory  # Report memory usage statistics
    --packages: path  # Path to package_config.json
    --sdk-path: directory  # Path to the Dart SDK
    --[no-]plugins  # Run analyzer plugins
    (
        --trust-plugins  # Trust analyzer plugins for this run
        | --always-trust-plugins  # Always trust configured analyzer plugins
        | --never-trust-plugins  # Never run untrusted analyzer plugins
    )?
    --enable-experiment*: list<string>  # Experimental language features to enable
    --help(-h)  # Print usage information
]

# Build a Dart application, including its code assets.
export extern "dart build" [
    --help(-h)  # Print usage information
]

# Build a command-line application into a bundle with its native assets.
export extern "dart build cli" [
    --output(-o): directory  # Directory to write the bundle to (default build/cli)
    --target(-t): path  # The main Dart file in bin/ (default bin/<package>.dart)
    --packages(-p): path  # Path to package_config.json
    --define(-D)*: dart-define  # Define a compile-time environment declaration (NAME=VALUE)
    --enable-asserts  # Enable assert statements
    --depfile: path  # Write a Ninja-compatible dependency file
    --target-os: string@$DART_TARGET_OS  # Target operating system
    --target-arch: string@$DART_TARGET_ARCH  # Target CPU architecture
    --target-sanitizer: string@$DART_SANITIZERS  # Target runtime sanitizer
    --root-package: string  # Root package name in a workspace
    --enable-experiment*: list<string>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    --help(-h)  # Print usage information
]

# Control resident frontend compilers.
export extern "dart compilation-server" [
    --help(-h)  # Print usage information
]

# Start a resident frontend compiler.
export extern "dart compilation-server start" [
    --resident-compiler-info-file: path  # Info file used to communicate with the resident compiler
    --resident-server-info-file: path  # Legacy alias for --resident-compiler-info-file
    --help(-h)  # Print usage information
]

# Shut down a running resident frontend compiler.
export extern "dart compilation-server shutdown" [
    --resident-compiler-info-file: path  # Info file of the resident compiler to shut down
    --resident-server-info-file: path  # Legacy alias for --resident-compiler-info-file
    --help(-h)  # Print usage information
]

# Create a new Dart project.
@example "Initialize a new Dart project in a directory of the same name" "dart create <project_name>"
export extern "dart create" [
    directory?: directory  # Directory to create the project in
    --template(-t): string@$DART_CREATE_TEMPLATES  # The project template
    --[no-]pub  # Run `pub get` once the project is created (default)
    --force  # Create the project even if the directory already exists
    --list-templates  # List available project templates as JSON
    --help(-h)  # Print usage information
]

# Run a Debug Adapter Protocol (DAP) server for editors.
export extern "dart debug-adapter(debug_adapter)" [
    --[no-]ipv6  # Bind VM service and DAP sockets over IPv6
    --[no-]dds  # Enable Dart Development Service for debugged apps (default)
    --[no-]auth-codes  # Require VM service authentication codes (default)
    --[no-]test  # Use the package:test debug adapter
    --help(-h)  # Print usage information
]

# Start Dart's Development Service (DDS).
export extern "dart development-service" [
    --vm-service-uri: string  # Target VM service URI to proxy
    --bind-address: string@hosts  # Hostname or IP address for DDS to bind
    --bind-port: int  # TCP port for DDS to listen on
    --[no-]disable-service-auth-codes  # Disable VM service authentication codes
    --[no-]disable-service-origin-check  # Allow connections from any WebSocket origin
    --[no-]serve-devtools  # Host a local DevTools instance
    --devtools-server-address: string  # Redirect to an existing DevTools server URI
    --[no-]enable-service-port-fallback  # Fall back to any free port if bind-port is busy
    --google3-workspace-root: directory  # Workspace root for google3 URI resolution
    --app-name: string  # Application label displayed in DevTools
    --help(-h)  # Print usage information
]

# Open DevTools, optionally connected to a running application.
export extern "dart devtools" [
    uri?: string  # VM service URI of the application to connect to
    --host: string@hosts  # Hostname or address to bind DevTools on
    --port: int  # Port to serve DevTools on (0: any free port)
    --try-ports: int  # Number of consecutive ports to try if --port is busy
    --dds-host: string@hosts  # Hostname for the embedded DDS instance
    --dds-port: int  # Port for the embedded DDS instance
    --dtd-uri: string  # Existing Dart Tooling Daemon URI to connect to
    --dtd-exposed-uri: string  # Publicly reachable DTD URI exposed to clients
    --print-dtd  # Print the Dart Tooling Daemon address
    --[no-]launch-browser  # Open DevTools in a browser (default)
    --headless  # Launch Chrome in headless mode
    --machine  # Print JSON for tools
    --record-memory-profile: path  # Record a memory profile from the connected app to file
    --app-size-base: path  # Base app size JSON file to inspect in DevTools
    --app-size-test: path  # Comparison app size JSON file to diff against --app-size-base
    --disable-service-origin-check  # Allow cross-origin requests to the DevTools server
    --[no-]disable-cors  # Disable CORS headers on the DevTools server
    --[no-]allow-embedding  # Allow embedding DevTools inside an iframe (default)
    --enable-notifications  # Request browser notification permissions
    --verbose(-v)  # Print verbose server logs
    --version  # Print the DevTools version
    --help(-h)  # Print usage information
]

# Generate API documentation for a Dart package.
@at-most-one [--dry-run --validate-links]
export extern "dart doc" [
    directory?: directory  # The package directory (default: the working directory)
    --output(-o): directory  # Output directory (default doc/api)
    --dry-run  # Generate the documentation without writing it
    --validate-links  # Warn about broken links
    --sdk-docs  # Generate documentation for the Dart SDK itself
    --verbose(-v)  # Print verbose dartdoc progress
    --help(-h)  # Print usage information
]

# Serve a web application during local development (experimental).
export extern "dart experimental-serve" [
    entrypoint?: path  # Web entrypoint HTML or Dart file
    --hostname: string@hosts  # Hostname to bind the dev server on
    --port: int  # Port to bind the dev server on
    --help(-h)  # Print usage information
]

# Apply automated fixes to Dart source code.
@example "Apply automated fixes to the current project" "dart fix --apply"
export extern "dart fix" [
    path?: path  # The directory or file to fix (default: the working directory)
    (
        --apply  # Apply the proposed changes
        | --dry-run(-n)  # Show which changes would be made
        | --compare-to-golden  # Compare fixes against expected golden files
    )?
    --code*: list<string>  # Only fix issues with this diagnostic code
    --enable-experiment*: list<string>  # Experimental language features to enable
    --help(-h)  # Print usage information
]

# Idiomatically format Dart source code.
export extern "dart format" [
    ...paths: path  # Files or directories to format
    --output(-o): string@$DART_FORMAT_OUTPUTS  # Where to write the formatted output
    --show: string@$DART_FORMAT_SHOW  # Which file names to print
    --summary: string@$DART_FORMAT_SUMMARIES  # The summary to print after formatting
    --set-exit-if-changed  # Exit with code 1 if any file changed
    --line-length(-l --page-width): int  # Wrap lines longer than this (default 80)
    --indent(-i): int  # Spaces of leading indentation to add (default 0)
    --trailing-commas: string@[automate preserve]  # Trailing comma handling policy
    --language-version: string  # Language version of the code (`latest`, or 3.4)
    --enable-experiment*: list<string>  # Experimental language features to enable
    --follow-links  # Follow links to files and directories
    --selection: dart-selection  # Track this selection (start:length) through formatting
    --stdin-name: string  # The path to report for code read from stdin
    --verbose(-v)  # Show every option with --help
    --version  # Print the dart_style formatter version
    --help(-h)  # Print usage information
]

# Show diagnostic information about the installed tooling.
export extern "dart info" [
    --[no-]remove-file-paths  # Remove file paths from the output (default)
    --help(-h)  # Print usage information
]

# Dump environment and running Dart process diagnostics.
export extern "dart info dump" [
    --[no-]remove-file-paths  # Redact local file paths from output (default)
    --help(-h)  # Print usage information
]

# Record performance profiles from running Dart processes.
export extern "dart info record-performance" [
    --output-dir(-o): directory  # Directory to write recorded traces into
    --tag: string  # Filter processes by tag
    --record-new-processes  # Also record newly spawned Dart processes
    --record-only-new-processes  # Record only newly spawned Dart processes
    --enable-async-spans  # Capture asynchronous timeline spans
    --[no-]enable-profiler  # Enable CPU sampling profiler (default)
    --streams*: list<string@$DART_TIMELINE_STREAMS>  # Timeline streams to record
    --help(-h)  # Print usage information
]

# Install or upgrade a Dart CLI package globally.
export extern "dart install" [
    package: string  # Package name, Git URL, or local directory
    constraint?: string  # Version constraint for hosted packages
    --source(-s): string@$DART_PUB_SOURCES  # Package source (`hosted`, `git`, or `path`)
    --git-path: string  # Subdirectory of package inside the Git repository
    --git-ref: string  # Git branch, tag, or commit to check out
    --hosted-url(-u): string  # Custom hosted package repository URL
    --overwrite  # Overwrite existing binstubs with the same executable names
    --help(-h)  # Print usage information
]

# List globally installed Dart CLI packages.
export extern "dart installed" [
    --all(-a)  # Include packages with no active executables on PATH
    --help(-h)  # Print usage information
]

# Start the Dart analysis language server (LSP or legacy protocol).
export extern "dart language-server" [
    --protocol: string@[lsp analyzer]  # Wire protocol (`lsp` default, or `analyzer`)
    --lsp  # Use the Language Server Protocol
    --client-id: string  # Identifier of the connecting editor or IDE
    --client-version: string  # Version of the connecting editor or IDE
    --start-reason: string  # Reason the client started the server
    --dart-sdk: directory  # Override path to the Dart SDK
    --cache: directory  # Override path to the analysis cache directory
    --packages: path  # Path to package_config.json
    --port(--diagnostic-port): int  # Port for the diagnostic web server
    --protocol-traffic-log: path  # Log raw wire protocol traffic to file
    --session-log: path  # Log session events to file
    --performance-log: path  # Log server performance metrics to file
    --analysis-driver-log: path  # Log analysis driver activity to file
    --enable-experiment*: list<string>  # Experimental language features to enable
    --[no-]plugins  # Enable analyzer plugins
    (
        --trust-plugins  # Trust analyzer plugins for this session
        | --always-trust-plugins  # Always trust configured analyzer plugins
        | --never-trust-plugins  # Never run untrusted analyzer plugins
    )?
    --suppress-analytics  # Suppress telemetry for this language server session
    --help(-h)  # Print usage information
]

# Start the Dart Model Context Protocol (MCP) server.
export extern "dart mcp-server" [
    ...args: string  # Arguments forwarded to the Dart MCP server
    --experimental-mcp-server  # Acknowledge experimental MCP server flag
    --help(-h)  # Print usage information
]

# Perform automated SDK or workspace migrations.
export extern "dart migrate" [
    ...paths: path  # Package or workspace directories to migrate
    (
        --apply  # Apply migration edits to disk
        | --dry-run(-n)  # Report proposed migration edits without writing
    )?
    --target-sdk: string  # Target Dart SDK constraint
    --step*: list<string@[prepare bump cleanup all]>  # Migration phases to execute
    --help(-h)  # Print usage information
]

# Run a Dart program from a file or a package; the words after it are the program's.
@options-first
@example "Run a Dart file" "dart run <path_to_file_dart>"
export extern "dart run" [
    target?: string@dart-run-targets.target  # A Dart file, or `package[:executable]` (default: the package's own)
    ...args: string  # Arguments passed to the Dart program
    --eval(-e): string  # Evaluate a Dart expression and print the result
    --package-constraint(-P)*: string  # Ephemeral package dependency for --eval
    --offline  # Resolve ephemeral packages from cache only
    --resident(-r)  # Compile faster using a resident frontend compiler
    --resident-compiler-info-file: path  # Info file for the resident frontend compiler
    --[no-]quiet  # Suppress resident compiler status messages
    --[no-]pause-isolates-on-start  # Pause isolates on start, waiting for a debugger
    --[no-]pause-isolates-on-exit  # Pause isolates on exit, waiting for a debugger
    --[no-]pause-isolates-on-unhandled-exceptions  # Pause isolates on unhandled exceptions
    --[no-]warn-on-pause-with-no-debugger  # Warn when an isolate pauses with no debugger attached
    --[no-]dds  # Start Dart Development Service alongside VM service (default)
    --[no-]serve-devtools  # Serve DevTools when VM service is enabled (default)
    --[no-]serve-observatory  # Serve legacy Observatory UI
    --[no-]print-dtd  # Print Dart Tooling Daemon connection details
    --enable-experiment*: list<string>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    ...dart-vm-flags
    --help(-h)  # Print usage information
]

# Run tests for a project.
export extern "dart test" [
    ...paths: path  # Test files or directories (default test/)
    --name(-n)*: string  # Run only tests whose name matches this regular expression
    --plain-name(-N)*: string  # Run only tests whose name contains this text
    --tags(-t)*: string  # Run only tests with these tags (a boolean selector)
    --exclude-tags(-x)*: string  # Skip tests with these tags (a boolean selector)
    --[no-]run-skipped  # Run skipped tests instead of skipping them
    --platform(-p)*: list<string@$DART_TEST_PLATFORMS>  # Platforms to run the tests on
    --compiler(-c)*: list<string@$DART_TEST_COMPILERS>  # Compilers to run the tests with
    --preset(-P)*: list<string>  # A configuration preset from dart_test.yaml
    --concurrency(-j): int  # Number of test suites to run at once
    --total-shards: int  # Total number of test runner invocations (shards)
    --shard-index: int  # Index of this shard, from 0
    --shard-by-suite  # Partition shards at the test suite level
    --timeout: dart-timeout  # Default test timeout (30s, 2x, none)
    --suite-load-timeout: dart-timeout  # Timeout for loading a test suite
    --ignore-timeouts  # Ignore all timeouts (for debugging)
    --pause-after-load  # Pause before running tests, for debugging (browser tests)
    --debug  # Run VM and Chrome tests in debug mode
    --coverage: directory  # Collect coverage into this directory
    --coverage-path: path  # Write formatted LCOV coverage to this file
    --branch-coverage  # Collect branch-level coverage metrics
    --coverage-package*: string  # Restrict coverage to packages matching regex
    --[no-]chain-stack-traces  # Chain stack traces across asynchronous gaps
    --no-retry  # Do not rerun tests marked with retry
    --test-randomize-ordering-seed: string  # Shuffle tests with this seed (a 32-bit integer, or random)
    --[no-]fail-fast  # Stop after the first failure
    --reporter(-r): string@$DART_TEST_REPORTERS  # How to print the results
    --file-reporter: dart-file-reporter  # Also write results to a file (reporter:path)
    --verbose-trace  # Include core library frames in stack traces
    --js-trace  # Print raw JavaScript stack traces for browser tests
    --[no-]color  # Use terminal colors (default: when the output is a terminal)
    --version  # Print the test runner version
    --help(-h)  # Print usage information
]

# Start Dart's Tooling Daemon (DTD) for IDE and DevTools coordination.
export extern "dart tooling-daemon" [
    --port: int  # TCP port to bind DTD on (0 for ephemeral port)
    --machine  # Print daemon connection JSON for tools
    --unrestricted  # Allow unrestricted filesystem access over DTD
    --disable-service-auth-codes  # Disable URI secret authentication codes
    --list  # List active DTD instances
    --ping-interval: int  # WebSocket keepalive ping interval in seconds
    --help(-h)  # Print usage information
]

# Remove a globally installed Dart CLI package.
export extern "dart uninstall" [
    package: string@dart-global-packages.package  # Installed package to remove
    --help(-h)  # Print usage information
]

# --- dart compile ---------------------------------------------------------------------------------

# Compile Dart to various formats.
export extern "dart compile" [
    --help(-h)  # Print usage information
]

# Compile to a self-contained executable.
@example "Compile a Dart file to a native binary" "dart compile exe <path_to_file_dart>"
export extern "dart compile exe" [
    path: path  # The Dart entry point
    --output(-o): path  # The executable to write
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --packages(-p): path  # The package config file (default .dart_tool/package_config.json)
    --save-debugging-info(-S): path  # Strip debugging information and save it to this file
    --depfile: path  # Write a Ninja-compatible dependency file
    --recorded-uses: path  # Write recorded static resource uses JSON
    --enable-asserts  # Enable assert statements
    --target-os: string@$DART_TARGET_OS  # The operating system to compile for
    --target-arch: string@$DART_TARGET_ARCH  # The architecture to compile for
    --target-sanitizer: string@$DART_SANITIZERS  # Target runtime sanitizer
    --extra-gen-snapshot-options*: list<string>  # Extra flags forwarded to gen_snapshot
    --enable-experiment*: list<string>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    --help(-h)  # Print usage information
]

# Compile to an AOT snapshot, run with `dartaotruntime`.
export extern "dart compile aot-snapshot" [
    path: path  # The Dart entry point
    --output(-o): path  # The snapshot to write
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --packages(-p): path  # The package config file (default .dart_tool/package_config.json)
    --save-debugging-info(-S): path  # Strip debugging information and save it to this file
    --depfile: path  # Write a Ninja-compatible dependency file
    --recorded-uses: path  # Write recorded static resource uses JSON
    --enable-asserts  # Enable assert statements
    --target-os: string@$DART_TARGET_OS  # The operating system to compile for
    --target-arch: string@$DART_TARGET_ARCH  # The architecture to compile for
    --target-sanitizer: string@$DART_SANITIZERS  # Target runtime sanitizer
    --extra-gen-snapshot-options*: list<string>  # Extra flags forwarded to gen_snapshot
    --enable-experiment*: list<string>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    --help(-h)  # Print usage information
]

# Compile to a JIT snapshot, trained by running the program.
export extern "dart compile jit-snapshot" [
    path: path  # The Dart entry point
    ...args: string  # Arguments passed during the training run
    --output(-o): path  # The snapshot to write
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --packages(-p): path  # The package config file (default .dart_tool/package_config.json)
    --depfile: path  # Write a Ninja-compatible dependency file
    --enable-asserts  # Enable assert statements
    --enable-experiment*: list<string>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    --help(-h)  # Print usage information
]

# Compile to a portable kernel module.
export extern "dart compile kernel" [
    path: path  # The Dart entry point
    --output(-o): path  # The kernel module to write
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --packages(-p): path  # The package config file (default .dart_tool/package_config.json)
    --depfile: path  # Write a Ninja-compatible dependency file
    --[no-]link-platform  # Include the platform libraries in the module (default)
    --[no-]embed-sources  # Embed the source code in the module (default)
    --enable-asserts  # Enable assert statements
    --enable-experiment*: list<string>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    --help(-h)  # Print usage information
]

# Compile to JavaScript.
export extern "dart compile js" [
    path: path  # The Dart entry point
    --output(-o): path  # The JavaScript file to write (default out.js)
    "-O<level>": string@$DART_JS_OPTIMIZATIONS  # Optimization level (-O0 to -O4)
    --minify(-m)  # Minify the output
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --packages: path  # The package config file (default .dart_tool/package_config.json)
    --depfile: path  # Write a Ninja-compatible dependency file
    --[no-]source-maps  # Write a source map (default)
    --enable-asserts  # Enable assert statements
    --server-mode  # Compile for a server rather than a browser
    --csp  # Avoid eval and new Function for Content Security Policy
    --dump-info  # Emit size and dependency analysis file
    --stage: string@[cfe closed-world global-inference codegen-emit-js]  # Stop compilation after stage
    --enable-experiment*: list<string>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Filter compiler message verbosity
    --verbose(-v)  # Print more information
    --help(-h)  # Print usage information
]

# Compile to WebAssembly.
export extern "dart compile wasm" [
    path: path  # The Dart entry point
    --output(-o): path  # The .wasm file to write
    "-O<level>": string@$DART_WASM_OPTIMIZATIONS  # Optimization level (-O0 to -O4)
    --optimization-level: string@$DART_WASM_OPTIMIZATIONS  # Optimization level
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --packages(-p): path  # The package config file (default .dart_tool/package_config.json)
    --depfile: path  # Write a Ninja-compatible dependency file
    --recorded-uses: path  # Write recorded static resource uses JSON
    --[no-]minify  # Minify names (default at -O2 and above)
    --[no-]strip-wasm  # Strip the name section (default at -O2 and above)
    --[no-]source-maps  # Write a source map
    --[no-]enable-deferred-loading  # Split deferred imports into separate Wasm modules
    --standalone  # Generate a standalone Wasm module without JS runtime glue
    --print-wasm  # Print disassembled Wasm text representation
    --print-kernel  # Print intermediate Dart kernel IR
    --shared-memory: int  # Enable shared Wasm memory with max pages
    --phases*: list<string@[cfe tfa codegen opt]>  # Compiler phases to run
    --extra-compiler-option(-E)*: string  # Extra flag forwarded to dart2wasm
    --enable-asserts  # Enable assert statements
    --enable-experiment*: list<string>  # Experimental language features to enable
    --verbose(-v)  # Print more information
    --help(-h)  # Print usage information
]

# --- dart pub -------------------------------------------------------------------------------------

# Work with packages.
export extern "dart pub" [
    ...dart-pub-common-flags
]

# Add dependencies to pubspec.yaml.
export extern "dart pub add" [
    ...packages: [dart-pub-add-package]  # [dev:|override:]package[:descriptor]
    --dev(-d)  # Add as dev dependencies (deprecated: use the dev: prefix)
    --git-url: string  # Git repository URL for a Git dependency
    --git-ref: string  # Git branch, tag, or commit to depend on
    --git-path: string  # Path to the package inside the Git repository
    --git-tag-pattern: string  # Tag pattern containing `{{version}}` for Git tags
    --hosted-url: string  # URL of a custom hosted package server
    --path: directory  # Local filesystem path for a path dependency
    --sdk: string@[flutter]  # SDK source for an SDK-bundled package
    --[no-]example  # Also update example/ dependencies if present
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    ...dart-pub-common-flags
]

# Increase the version number of the current package.
export extern "dart pub bump" [
    part: string@$DART_BUMP_PARTS  # Which part of the version to increase
    --dry-run(-n)  # Report the new version without changing pubspec.yaml
    ...dart-pub-common-flags
]

# Print package dependencies.
@at-most-one [--json --style]
export extern "dart pub deps(dependencies tab)" [
    --style(-s): string@$DART_DEPS_STYLES  # How to print the dependencies
    --[no-]dev  # Include dev dependencies (default)
    --executables  # List the available executables
    --from-root  # Include workspace root dependencies only
    --json  # Print the dependencies as JSON
    ...dart-pub-common-flags
]

# Downgrade dependencies to their lowest allowed versions.
export extern "dart pub downgrade" [
    ...packages: string@dart-dependencies.package  # Dependencies to downgrade (default: all)
    --tighten  # Raise lower bounds in pubspec.yaml to the resolved versions
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    ...dart-pub-common-flags
]

# Get the current package's dependencies.
export extern "dart pub get(install)" [
    --enforce-lockfile  # Fail if pubspec.lock does not satisfy pubspec.yaml
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    ...dart-pub-common-flags
]

# Log in to pub.dev.
export extern "dart pub login" [
    ...dart-pub-common-flags
]

# Log out of pub.dev.
export extern "dart pub logout" [
    ...dart-pub-common-flags
]

# Find dependencies that can be upgraded.
export extern "dart pub outdated" [
    --mode: string@$DART_OUTDATED_MODES  # Analysis mode (`outdated` or `null-safety`)
    --[no-]dependency-overrides  # Show resolutions with dependency_overrides (default)
    --[no-]dev-dependencies  # Take dev dependencies into account (default)
    --[no-]prereleases  # Include prereleases in the latest versions
    --[no-]transitive  # Show transitive dependencies
    --[no-]up-to-date  # Include dependencies that are already at the latest version
    --show-all  # Include dependencies that are already up to date
    --json  # Print the results as JSON
    ...dart-pub-common-flags
]

# Publish the current package to pub.dev.
@at-most-one [--dry-run --force]
export extern "dart pub publish(lish lush)" [
    --dry-run(-n)  # Validate the package without publishing it
    --force(-f)  # Publish without asking for confirmation when there are no errors
    --skip-validation  # Publish without validating the package
    --ignore-warnings  # Proceed even when validation emits warnings
    --server: string  # Override hosted server URL to publish to
    --to-archive: path  # Write a .tar.gz archive instead of publishing
    --from-archive: path  # Publish this .tar.gz archive instead of the package
    --with-attestation: path  # Attach a provenance attestation bundle
    ...dart-pub-common-flags
]

# Remove dependencies from pubspec.yaml.
export extern "dart pub remove" [
    ...packages: string@dart-dependencies.package  # Dependencies to remove
    --[no-]precompile  # Precompile executables of direct dependencies
    --[no-]example  # Also update example/ package if present
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    ...dart-pub-common-flags
]

# Run an executable from the current package or an immediate dependency.
export extern "dart pub run" [
    executable: dart-pub-executable  # package[:executable]
    ...args: string  # Arguments passed to the executable
    --[no-]enable-asserts  # Enable assert statements
    --enable-experiment*: list<string>  # Experimental language features to enable
    ...dart-pub-common-flags
]

# Manage tokens for hosted pub repositories.
export extern "dart pub token" [
    ...dart-pub-common-flags
]

# Add a token for a pub repository.
export extern "dart pub token add" [
    url: string  # URL of the package repository
    --env-var: string@env  # Read the token from this environment variable when it is used
    ...dart-pub-common-flags
]

# List the pub repositories that have a token.
export extern "dart pub token list" [
    ...dart-pub-common-flags
]

# Remove the token of a pub repository.
export extern "dart pub token remove" [
    (
        url: string@dart-pub-tokens.url  # URL of the package repository
        | --all  # Remove every token
    )
    ...dart-pub-common-flags
]

# Download a package and unpack it in place.
export extern "dart pub unpack" [
    package: string  # package[:descriptor], e.g. foo:^1.2.0
    --output(-o): directory  # Directory to unpack the package into
    --force(-f)  # Overwrite an existing directory
    --[no-]resolve  # Run `pub get` in the unpacked package (default)
    ...dart-pub-common-flags
]

# Upgrade the current package's dependencies to their latest versions.
@example "Update an outdated project's dependencies to support null-safety" "dart pub upgrade --null-safety"
export extern "dart pub upgrade(update)" [
    ...packages: string@dart-dependencies.package  # Dependencies to upgrade (default: all)
    --major-versions  # Upgrade to the latest resolvable versions, updating pubspec.yaml
    --tighten  # Raise lower bounds in pubspec.yaml to the resolved versions
    --unlock-transitive  # Also upgrade the transitive dependencies of the named packages
    --[no-]null-safety  # Upgrade constraints to null-safe versions
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    ...dart-pub-common-flags
]

# Manage package uploaders on pub.dev (legacy; prefer pub.dev admin UI).
export extern "dart pub uploader" [
    operation: string@[add remove]  # Uploader action (`add` or `remove`)
    email: string  # Google account email of the uploader
    --package: string  # Package name (default: current pubspec name)
    --server: string  # Hosted package server URL
    ...dart-pub-common-flags
]

# Print the pub version.
export extern "dart pub version" [
    --help(-h)  # Print usage information
]

# Work with the pub workspace.
export extern "dart pub workspace" [
    ...dart-pub-common-flags
]

# List the packages of the workspace.
export extern "dart pub workspace list" [
    --json  # Print the packages as JSON
    ...dart-pub-common-flags
]

# --- dart pub cache -------------------------------------------------------------------------------

# Work with the system cache.
export extern "dart pub cache" [
    ...dart-pub-common-flags
]

# Install a package in the system cache.
export extern "dart pub cache add" [
    package: string  # The package to install
    --version(-v): string  # Version constraint
    --all  # Install every matching version
    ...dart-pub-common-flags
]

# Remove everything from the system cache.
export extern "dart pub cache clean" [
    --force(-f)  # Do not ask for confirmation
    ...dart-pub-common-flags
]

# Prune unused packages from the system pub cache.
export extern "dart pub cache gc" [
    --[no-]force(-f)  # Delete unused packages without confirmation
    --[no-]collect-recent  # Also collect recently fetched unused packages
    --[no-]dry-run  # List packages that would be removed without deleting
    ...dart-pub-common-flags
]

# List cached packages as JSON.
export extern "dart pub cache list" [
    ...dart-pub-common-flags
]

# Preload `.tar.gz` package archives into the system pub cache.
export extern "dart pub cache preload" [
    ...archives: path  # Package `.tar.gz` archives to preload
    ...dart-pub-common-flags
]

# Reinstall the cached packages.
export extern "dart pub cache repair" [
    --all  # Reinstall all cached packages
    ...dart-pub-common-flags
]

# --- dart pub global ------------------------------------------------------------------------------

# Work with global packages.
export extern "dart pub global" [
    ...dart-pub-common-flags
]

# Make a package's executables globally available.
export extern "dart pub global activate" [
    package: string  # The package name, Git URL or path (see --source)
    constraint?: string  # Version constraint
    --source(-s): string@$DART_PUB_SOURCES  # Where to find the package
    --git-path: string  # Path of the package in the Git repository
    --git-ref: string  # Git branch or commit to check out
    --hosted-url(-u): string  # The package server for a hosted package
    --executable(-x)*: string  # Executables to put on PATH (default: all)
    --no-executables  # Put no executables on PATH
    --overwrite  # Overwrite executables of other packages with the same name
    ...dart-pub-common-flags
]

# Remove a globally activated package.
export extern "dart pub global deactivate" [
    package: string@dart-global-packages.package  # The package to deactivate
    ...dart-pub-common-flags
]

# List the globally activated packages.
export extern "dart pub global list" [
    ...dart-pub-common-flags
]

# Run an executable of a globally activated package.
export extern "dart pub global run" [
    executable: dart-global-executable  # package[:executable]
    ...args: string  # Arguments passed to the executable
    --[no-]enable-asserts  # Enable assert statements
    --enable-experiment*: list<string>  # Experimental language features to enable
    ...dart-pub-common-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
