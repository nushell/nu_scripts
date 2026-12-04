# Completions for dart (flags from `dart --help`, Dart 3), in the completion language.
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

const DART_CREATE_TEMPLATES = [[value description];
    [console "A command-line application (default)"]
    [cli "A command-line application with basic argument parsing"]
    [package "A package containing shared Dart libraries"]
    [server-shelf "A server app using package:shelf"]
    [web "A web app that uses only core Dart libraries"]
]

const DART_ANALYZE_FORMATS = [[value description];
    [default "Human-readable issues (default)"]
    [json "JSON"]
    [machine "One pipe-separated line per issue"]
]

const DART_FORMAT_OUTPUTS = [[value description];
    [write "Overwrite the formatted files (default)"]
    [show "Print the formatted code"]
    [json "Print the code and selection as JSON"]
    [none "Discard the output"]
]

const DART_FORMAT_SHOW = [[value description];
    [all "Every file and directory visited"]
    [changed "Only the files whose formatting changed (default)"]
    [none "No file names"]
]

const DART_FORMAT_SUMMARIES = [[value description];
    [line "A one-line summary (default)"]
    [none "No summary"]
    [profile "How long each file took to format"]
]

const DART_VERBOSITY = [[value description];
    [all "Every message (default)"]
    [info "Informational messages, warnings and errors"]
    [warning "Warnings and errors"]
    [error "Errors only"]
]

const DART_TARGET_OS = [[value description];
    [android "Android"] [fuchsia "Fuchsia"] [ios "iOS"] [linux "Linux"] [macos "macOS"] [windows "Windows"]
]

const DART_TARGET_ARCH = [[value description];
    [arm "32-bit ARM"] [arm64 "64-bit ARM"] [ia32 "32-bit x86"] [riscv64 "64-bit RISC-V"] [x64 "64-bit x86"]
]

const DART_JS_OPTIMIZATIONS = [[value description];
    ["0" "No optimizations (for debugging the compiler)"]
    ["1" "Safe optimizations (default)"]
    ["2" "O1, minified, without implicit type checks"]
    ["3" "O2, trusting type annotations; omits more checks"]
    ["4" "O3, with more aggressive, possibly unsound optimizations"]
]

const DART_WASM_OPTIMIZATIONS = [[value description];
    ["0" "No optimizations"]
    ["1" "Basic optimizations"]
    ["2" "Default optimizations (default)"]
    ["3" "O2, without implicit type checks"]
    ["4" "O3, with more aggressive, possibly unsound optimizations"]
]

const DART_TEST_PLATFORMS = [[value description];
    [vm "The Dart VM (default)"]
    [chrome "Google Chrome"]
    [firefox "Mozilla Firefox"]
    [safari "Apple Safari"]
    [edge "Microsoft Edge"]
    [node "Node.js"]
]

const DART_TEST_COMPILERS = [[value description];
    [kernel "Kernel snapshots (VM default)"]
    [source "Dart source, run by the VM"]
    [exe "A native executable"]
    [dart2js "JavaScript (browser and Node default)"]
    [dart2wasm "WebAssembly"]
]

const DART_TEST_REPORTERS = [[value description];
    [compact "A single line, updated continuously"]
    [expanded "A separate line for each update (default)"]
    [failures-only "A line for each failing test, nothing for passing ones"]
    [github "Annotations for GitHub Actions (the default there)"]
    [json "Machine-readable JSON events"]
    [silent "No output; only the exit code"]
]

const DART_PUB_SECTIONS = [[value description];
    [dev "Add to dev_dependencies"]
    [override "Add to dependency_overrides"]
]

const DART_PUB_SOURCES = [[value description];
    [hosted "A package from pub.dev or another package server (default)"]
    [git "A package in a Git repository"]
    [path "A package on the local file system"]
]

const DART_DEPS_STYLES = [[value description];
    [tree "A dependency tree (default)"]
    [list "A flat list of each package's dependencies"]
    [compact "A one-line list of packages and versions"]
]

const DART_BUMP_PARTS = [[value description];
    [breaking "Bump to the next breaking version (major, or minor below 1.0.0)"]
    [major "Bump the major version"]
    [minor "Bump the minor version"]
    [patch "Bump the patch version"]
]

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

# What `dart run` can run: Dart files of the package (bin/ first), then the executables of its
# dependencies (`dart run build_runner`).
@refresh --watch [bin pubspec.yaml]
def dart-run-targets []: nothing -> table<target: string, description: string> {
    let scripts = dart-scripts | each {|s| {target: $s.script, description: $s.description} }
    let deps = dart-dependencies | each {|d| {target: $d.package, description: $"Executable of ($d.description)"} }
    $scripts | sort-by {|s| not ($s.target starts-with 'bin/') } | append $deps
}

# Dart files below the working directory (four levels deep), as relative paths, so typing a
# directory such as `bin/` narrows to the scripts in it. Hidden and build directories are skipped;
# the glob's reads refresh the rows.
@refresh once
def dart-scripts []: nothing -> table<script: string, description: string> {
    try {
        glob --depth 4 --no-dir '**/*.dart' --exclude ['**/.*/**' '**/build/**']
        | each {|f| {script: ($f | path relative-to $env.PWD), description: 'Dart script'} }
        | sort-by script
    } catch { [] }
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
def dart-pub-tokens []: nothing -> table<url: string, description: string> {
    let out = try { ^dart pub token list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it =~ '^https?://' | each {|url| {url: ($url | str trim), description: 'Package repository'} }
}

# `-D`/`--define`: an environment declaration, NAME=VALUE.
type dart-define = [name: string@none "=" (value: string@none)?]

# A package for `dart pub add`: `[dev:|override:]package[:descriptor]`.
type dart-pub-add-package = [(section: string@$DART_PUB_SECTIONS ":")? package: string@none (":" descriptor: string@none)?]

# A package and one of its executables for `dart pub global run`: `package[:executable]`.
type dart-global-executable = [package: string@dart-global-packages.package (":" executable: string@none)?]

# A test file reporter for `--file-reporter`: `reporter:path`.
type dart-file-reporter = [reporter: string@$DART_TEST_REPORTERS ":" file: path]

# --- dart -----------------------------------------------------------------------------------------

# Help or version instead of a command.
export extern dart [
    (
        --help(-h)  # Print usage information
        | --version  # Print the Dart SDK version
    )
]

# The Dart command-line tool: run a Dart script, or one of the commands below.
export extern dart [
    script?: string@dart-scripts.script  # A Dart script to run
    ...script_arguments: string@none  # Arguments for the script
    --verbose(-v)  # Show additional command output
    (
        --enable-analytics  # Enable telemetry reporting
        | --disable-analytics  # Disable telemetry reporting
    )?
    --suppress-analytics  # Disallow analytics for this run without changing the setting
    --[no-]enable-asserts  # Enable assert statements
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --observe[=]: string@none  # Enable the VM service and pause on exit ([port[/address]])
    --packages: path  # The package config file (default .dart_tool/package_config.json)
]

# Analyze Dart code in a directory.
export extern "dart analyze" [
    ...paths: path  # Directories or files to analyze (default: the working directory)
    --fatal-infos  # Treat info-level issues as fatal
    --[no-]fatal-warnings  # Treat warning-level issues as fatal (default)
    --format: string@$DART_ANALYZE_FORMATS  # How to print the issues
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
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    --help(-h)  # Print usage information
]

# Create a new Dart project.
export extern "dart create" [
    directory: directory  # Directory to create the project in
    --template(-t): string@$DART_CREATE_TEMPLATES  # The project template
    --[no-]pub  # Run `pub get` once the project is created (default)
    --force  # Create the project even if the directory already exists
    --help(-h)  # Print usage information
]

# Open DevTools, optionally connected to a running application.
export extern "dart devtools" [
    uri?: string@none  # VM service URI of the application to connect to
    --[no-]launch-browser  # Open DevTools in a browser (default)
    --port(-p): int@none  # Port to serve DevTools on (0: any free port)
    --machine  # Print JSON for tools
    --help(-h)  # Print usage information
]

# Generate API documentation for a Dart package.
export extern "dart doc" [
    directory?: directory  # The package directory (default: the working directory)
    --output(-o): directory  # Output directory (default doc/api)
    --dry-run  # Generate the documentation without writing it
    --validate-links  # Warn about broken links
    --help(-h)  # Print usage information
]

# Apply automated fixes to Dart source code.
export extern "dart fix" [
    path?: path  # The directory or file to fix (default: the working directory)
    (
        --apply  # Apply the proposed changes
        | --dry-run(-n)  # Show which changes would be made
    )
    --code*: string@none  # Only fix issues with this diagnostic code
    --help(-h)  # Print usage information
]

# Idiomatically format Dart source code.
export extern "dart format" [
    ...paths: path  # Files or directories to format
    --output(-o): string@$DART_FORMAT_OUTPUTS  # Where to write the formatted output
    --show: string@$DART_FORMAT_SHOW  # Which file names to print
    --summary: string@$DART_FORMAT_SUMMARIES  # The summary to print after formatting
    --set-exit-if-changed  # Exit with code 1 if any file changed
    --line-length(-l): int@none  # Wrap lines longer than this (default 80)
    --indent(-i): int@none  # Spaces of leading indentation to add (default 0)
    --language-version: string@none  # Language version of the code (`latest`, or 3.4)
    --enable-experiment*: list<string@none>  # Experimental language features to enable
    --follow-links  # Follow links to files and directories
    --selection: string@none  # Track this selection (start:length) through formatting
    --stdin-name: string@none  # The path to report for code read from stdin
    --verbose(-v)  # Show every option with --help
    --help(-h)  # Print usage information
]

# Show diagnostic information about the installed tooling.
export extern "dart info" [
    --[no-]remove-file-paths  # Remove file paths from the output (default)
    --help(-h)  # Print usage information
]

# Run a Dart program from a file or a package.
export extern "dart run" [
    target?: string@dart-run-targets.target  # A Dart file, or `package[:executable]` (default: the package's own)
    ...program_arguments: string@none  # Arguments for the program
    --[no-]enable-asserts  # Enable assert statements
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --observe[=]: string@none  # Enable the VM service and pause on exit ([port[/address]])
    --enable-vm-service[=]: string@none  # Enable the VM service ([port[/address]])
    --[no-]pause-isolates-on-start  # Pause isolates on start, waiting for a debugger
    --[no-]pause-isolates-on-exit  # Pause isolates on exit, waiting for a debugger
    --[no-]pause-isolates-on-unhandled-exceptions  # Pause isolates on unhandled exceptions
    --enable-experiment*: list<string@none>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    --help(-h)  # Print usage information
]

# Run tests for a project.
export extern "dart test" [
    ...paths: path  # Test files or directories (default test/)
    --name(-n)*: string@none  # Run only tests whose name matches this regular expression
    --plain-name(-N)*: string@none  # Run only tests whose name contains this text
    --tags(-t)*: string@none  # Run only tests with these tags (a boolean selector)
    --exclude-tags(-x)*: string@none  # Skip tests with these tags (a boolean selector)
    --[no-]run-skipped  # Run skipped tests instead of skipping them
    --platform(-p)*: list<string@$DART_TEST_PLATFORMS>  # Platforms to run the tests on
    --compiler(-c)*: list<string@$DART_TEST_COMPILERS>  # Compilers to run the tests with
    --preset(-P)*: string@none  # A configuration preset from dart_test.yaml
    --concurrency(-j): int@none  # Number of test suites to run at once
    --total-shards: int@none  # Total number of test runner invocations (shards)
    --shard-index: int@none  # Index of this shard, from 0
    --timeout: string@none  # Default test timeout (30s, 2x, none)
    --ignore-timeouts  # Ignore all timeouts (for debugging)
    --pause-after-load  # Pause before running tests, for debugging (browser tests)
    --debug  # Run VM and Chrome tests in debug mode
    --coverage: directory  # Collect coverage into this directory
    --[no-]chain-stack-traces  # Chain stack traces across asynchronous gaps
    --no-retry  # Do not rerun tests marked with retry
    --test-randomize-ordering-seed: string@none  # Shuffle tests with this seed (a 32-bit integer, or random)
    --fail-fast  # Stop after the first failure
    --reporter(-r): string@$DART_TEST_REPORTERS  # How to print the results
    --file-reporter: dart-file-reporter  # Also write results to a file (reporter:path)
    --verbose-trace  # Include core library frames in stack traces
    --js-trace  # Print raw JavaScript stack traces for browser tests
    --[no-]color  # Use terminal colors (default: when the output is a terminal)
    --help(-h)  # Print usage information
]

# --- dart compile ---------------------------------------------------------------------------------

# Compile Dart to various formats.
export extern "dart compile" [
    --help(-h)  # Print usage information
]

# Compile to a self-contained executable.
export extern "dart compile exe" [
    path: path  # The Dart entry point
    --output(-o): path  # The executable to write
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --packages(-p): path  # The package config file (default .dart_tool/package_config.json)
    --save-debugging-info(-S): path  # Strip debugging information and save it to this file
    --target-os: string@$DART_TARGET_OS  # The operating system to compile for
    --target-arch: string@$DART_TARGET_ARCH  # The architecture to compile for
    --enable-experiment*: list<string@none>  # Experimental language features to enable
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
    --target-os: string@$DART_TARGET_OS  # The operating system to compile for
    --target-arch: string@$DART_TARGET_ARCH  # The architecture to compile for
    --enable-experiment*: list<string@none>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    --help(-h)  # Print usage information
]

# Compile to a JIT snapshot, trained by running the program.
export extern "dart compile jit-snapshot" [
    path: path  # The Dart entry point
    ...training_arguments: string@none  # Arguments for the training run
    --output(-o): path  # The snapshot to write
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --packages(-p): path  # The package config file (default .dart_tool/package_config.json)
    --enable-asserts  # Enable assert statements
    --enable-experiment*: list<string@none>  # Experimental language features to enable
    --verbosity: string@$DART_VERBOSITY  # Which compiler messages to print
    --help(-h)  # Print usage information
]

# Compile to a portable kernel module.
export extern "dart compile kernel" [
    path: path  # The Dart entry point
    --output(-o): path  # The kernel module to write
    --define(-D)*: dart-define  # Define an environment declaration (NAME=VALUE)
    --packages(-p): path  # The package config file (default .dart_tool/package_config.json)
    --[no-]link-platform  # Include the platform libraries in the module (default)
    --[no-]embed-sources  # Embed the source code in the module (default)
    --enable-experiment*: list<string@none>  # Experimental language features to enable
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
    --[no-]source-maps  # Write a source map (default)
    --enable-asserts  # Enable assert statements
    --server-mode  # Compile for a server rather than a browser
    --csp  # Avoid eval and new Function for Content Security Policy
    --enable-experiment*: list<string@none>  # Experimental language features to enable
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
    --[no-]minify  # Minify names (default at -O2 and above)
    --[no-]strip-wasm  # Strip the name section (default at -O2 and above)
    --[no-]source-maps  # Write a source map
    --enable-asserts  # Enable assert statements
    --enable-experiment*: list<string@none>  # Experimental language features to enable
    --verbose(-v)  # Print more information
    --help(-h)  # Print usage information
]

# --- dart pub -------------------------------------------------------------------------------------

# Work with packages.
export extern "dart pub" [
    --verbose(-v)  # Show every log message
    --help(-h)  # Print usage information
]

# Add dependencies to pubspec.yaml.
export extern "dart pub add" [
    ...packages: [dart-pub-add-package]  # [dev:|override:]package[:descriptor]
    --dev(-d)  # Add as dev dependencies (deprecated: use the dev: prefix)
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Increase the version number of the current package.
export extern "dart pub bump" [
    part: string@$DART_BUMP_PARTS  # Which part of the version to increase
    --dry-run(-n)  # Report the new version without changing pubspec.yaml
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Print package dependencies.
@at-most-one [--json --style]
export extern "dart pub deps" [
    --style(-s): string@$DART_DEPS_STYLES  # How to print the dependencies
    --[no-]dev  # Include dev dependencies (default)
    --executables  # List the available executables
    --json  # Print the dependencies as JSON
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Downgrade dependencies to their lowest allowed versions.
export extern "dart pub downgrade" [
    ...packages: string@dart-dependencies.package  # Dependencies to downgrade (default: all)
    --tighten  # Raise lower bounds in pubspec.yaml to the resolved versions
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Get the current package's dependencies.
export extern "dart pub get" [
    --enforce-lockfile  # Fail if pubspec.lock does not satisfy pubspec.yaml
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Log in to pub.dev.
export extern "dart pub login" [
    --help(-h)  # Print usage information
]

# Log out of pub.dev.
export extern "dart pub logout" [
    --help(-h)  # Print usage information
]

# Find dependencies that can be upgraded.
export extern "dart pub outdated" [
    --[no-]dependency-overrides  # Show resolutions with dependency_overrides (default)
    --[no-]dev-dependencies  # Take dev dependencies into account (default)
    --[no-]prereleases  # Include prereleases in the latest versions
    --[no-]transitive  # Show transitive dependencies
    --[no-]up-to-date  # Include dependencies that are already at the latest version
    --show-all  # Include dependencies that are already up to date
    --json  # Print the results as JSON
    --[no-]color  # Color the output (default: when the output is a terminal)
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Publish the current package to pub.dev.
@at-most-one [--dry-run --force]
export extern "dart pub publish" [
    --dry-run(-n)  # Validate the package without publishing it
    --force(-f)  # Publish without asking for confirmation when there are no errors
    --skip-validation  # Publish without validating the package
    --to-archive: path  # Write a .tar.gz archive instead of publishing
    --from-archive: path  # Publish this .tar.gz archive instead of the package
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Remove dependencies from pubspec.yaml.
export extern "dart pub remove" [
    ...packages: string@dart-dependencies.package  # Dependencies to remove
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Manage tokens for hosted pub repositories.
export extern "dart pub token" [
    --help(-h)  # Print usage information
]

# Add a token for a pub repository.
export extern "dart pub token add" [
    url: string@none  # URL of the package repository
    --env-var: string@env  # Read the token from this environment variable when it is used
    --help(-h)  # Print usage information
]

# List the pub repositories that have a token.
export extern "dart pub token list" [
    --help(-h)  # Print usage information
]

# Remove the token of a pub repository.
export extern "dart pub token remove" [
    url?: string@dart-pub-tokens.url  # URL of the package repository
    --all  # Remove every token
    --help(-h)  # Print usage information
]

# Download a package and unpack it in place.
export extern "dart pub unpack" [
    package: string@none  # package[:descriptor], e.g. foo:^1.2.0
    --output(-o): directory  # Directory to unpack the package into
    --force(-f)  # Overwrite an existing directory
    --[no-]resolve  # Run `pub get` in the unpacked package (default)
    --help(-h)  # Print usage information
]

# Upgrade the current package's dependencies to their latest versions.
export extern "dart pub upgrade" [
    ...packages: string@dart-dependencies.package  # Dependencies to upgrade (default: all)
    --major-versions  # Upgrade to the latest resolvable versions, updating pubspec.yaml
    --tighten  # Raise lower bounds in pubspec.yaml to the resolved versions
    --unlock-transitive  # Also upgrade the transitive dependencies of the named packages
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Work with the pub workspace.
export extern "dart pub workspace" [
    --help(-h)  # Print usage information
]

# List the packages of the workspace.
export extern "dart pub workspace list" [
    --json  # Print the packages as JSON
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# --- dart pub cache -------------------------------------------------------------------------------

# Work with the system cache.
export extern "dart pub cache" [
    --help(-h)  # Print usage information
]

# Install a package in the system cache.
export extern "dart pub cache add" [
    package: string@none  # The package to install
    --version: string@none  # Version constraint
    --all  # Install every matching version
    --help(-h)  # Print usage information
]

# Remove everything from the system cache.
export extern "dart pub cache clean" [
    --force(-f)  # Do not ask for confirmation
    --help(-h)  # Print usage information
]

# Reinstall the cached packages.
export extern "dart pub cache repair" [
    --help(-h)  # Print usage information
]

# --- dart pub global ------------------------------------------------------------------------------

# Work with global packages.
export extern "dart pub global" [
    --help(-h)  # Print usage information
]

# Make a package's executables globally available.
export extern "dart pub global activate" [
    package: string@none  # The package name, Git URL or path (see --source)
    constraint?: string@none  # Version constraint
    --source(-s): string@$DART_PUB_SOURCES  # Where to find the package
    --git-path: string@none  # Path of the package in the Git repository
    --git-ref: string@none  # Git branch or commit to check out
    --hosted-url(-u): string@none  # The package server for a hosted package
    --executable(-x)*: string@none  # Executables to put on PATH (default: all)
    --no-executables  # Put no executables on PATH
    --overwrite  # Overwrite executables of other packages with the same name
    --help(-h)  # Print usage information
]

# Remove a globally activated package.
export extern "dart pub global deactivate" [
    package: string@dart-global-packages.package  # The package to deactivate
    --help(-h)  # Print usage information
]

# List the globally activated packages.
export extern "dart pub global list" [
    --help(-h)  # Print usage information
]

# Run an executable of a globally activated package.
export extern "dart pub global run" [
    executable: dart-global-executable  # package[:executable]
    ...executable_arguments: string@none  # Arguments for the executable
    --[no-]enable-asserts  # Enable assert statements
    --enable-experiment*: list<string@none>  # Experimental language features to enable
    --help(-h)  # Print usage information
]
