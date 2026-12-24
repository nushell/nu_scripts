# Completions for bun and bunx, the JavaScript & TypeScript runtime, bundler, test runner and package manager.
# Load with `use bun-completions.nu *`.

# --- Constant value sets --------------------------------------------------------------------------

const BUN_LOADERS = {
    js: "JavaScript loader"
    jsx: "JSX loader"
    ts: "TypeScript loader"
    tsx: "TSX loader"
    json: "JSON loader"
    jsonc: "JSON with comments loader"
    toml: "TOML loader"
    yaml: "YAML loader"
    css: "CSS stylesheet loader"
    html: "HTML template loader"
    text: "Plain text string loader"
    file: "External file asset path loader"
    dataurl: "Inline data: URL loader"
    base64: "Base64-encoded string loader"
    wasm: "WebAssembly module loader"
    napi: "Native Node-API addon loader"
    sh: "Bun Shell script loader"
    sqlite: "Embedded SQLite database loader"
}

const BUN_EXTS = [
    js jsx ts tsx mjs cjs mts cts json jsonc toml yaml yml
    txt text md mdx css html svg png wasm node graphql gql sql
]

const BUN_INSTALL_MODES = {
    auto: "Auto-install when node_modules is absent (default)"
    fallback: "Auto-install missing packages only"
    force: "Always auto-install packages"
    disable: "Disable runtime auto-install"
}

const BUN_DNS_ORDERS = {
    verbatim: "Return DNS addresses in resolver order (default)"
    ipv4first: "Prefer IPv4 addresses before IPv6"
    ipv6first: "Prefer IPv6 addresses before IPv4"
}

const BUN_UNHANDLED_REJECTIONS = {
    strict: "Raise an uncaught exception on unhandled rejection"
    throw: "Throw unhandled rejection as an error"
    warn: "Print a warning on unhandled rejection"
    none: "Silence unhandled rejections"
    warn-with-error-code: "Print warning and set non-zero exit code"
}

const BUN_SHELLS = {
    bun: "Use Bun's built-in cross-platform shell"
    system: "Use the system POSIX/cmd shell"
}

const BUN_BACKENDS = {
    clonefile: "Copy-on-write clonefile optimization (macOS default)"
    hardlink: "Hard-link files from the global cache (Linux/Windows default)"
    symlink: "Symlink packages from the global cache"
    copyfile: "Copy package files from the global cache"
}

const BUN_LINKERS = {
    hoisted: "Flat node_modules layout like npm/yarn"
    isolated: "Isolated pnpm-style symlink store layout"
}

const BUN_OMIT_TYPES = {
    dev: "Exclude devDependencies"
    optional: "Exclude optionalDependencies"
    peer: "Exclude peerDependencies"
}

const BUN_AUDIT_LEVELS = {
    low: "Report low, moderate, high, and critical advisories"
    moderate: "Report moderate, high, and critical advisories"
    high: "Report high and critical advisories"
    critical: "Report critical advisories only"
}

const BUN_PUBLISH_ACCESS = {
    public: "Publish scoped package as publicly readable"
    restricted: "Publish scoped package with restricted access"
}

const BUN_AUTH_TYPES = {
    web: "Browser-based web authentication (default)"
    legacy: "Prompt for one-time password in the terminal"
}

const BUN_BUILD_TARGETS = {
    browser: "Bundle for web browsers (default)"
    bun: "Bundle for the Bun runtime"
    node: "Bundle for Node.js"
    bun-linux-x64: "Standalone Linux x86_64 executable"
    bun-linux-x64-modern: "Standalone Linux x86_64 AVX2 executable"
    bun-linux-x64-baseline: "Standalone Linux x86_64 baseline executable"
    bun-linux-arm64: "Standalone Linux ARM64 executable"
    bun-linux-x64-musl: "Standalone Linux x86_64 musl executable"
    bun-linux-arm64-musl: "Standalone Linux ARM64 musl executable"
    bun-darwin-arm64: "Standalone macOS Apple Silicon executable"
    bun-darwin-x64: "Standalone macOS Intel executable"
    bun-darwin-x64-baseline: "Standalone macOS Intel baseline executable"
    bun-windows-x64: "Standalone Windows x86_64 executable"
    bun-windows-x64-modern: "Standalone Windows x86_64 AVX2 executable"
    bun-windows-x64-baseline: "Standalone Windows x86_64 baseline executable"
    bun-windows-arm64: "Standalone Windows ARM64 executable"
}

const BUN_BUILD_FORMATS = {
    esm: "ECMAScript module output (default)"
    cjs: "CommonJS module output"
    iife: "Immediately-invoked function expression output"
}

const BUN_SOURCEMAPS = {
    none: "Do not emit sourcemaps (default)"
    linked: "Emit external .map file with sourceMappingURL comment"
    inline: "Embed base64 sourcemap inline"
    external: "Emit external .map file without sourceMappingURL comment"
}

const BUN_PACKAGES_MODES = {
    bundle: "Bundle imported dependencies into output (default)"
    external: "Treat package dependencies as external imports"
}

const BUN_JSX_RUNTIMES = {
    automatic: "React 17+ jsx-runtime transform (default)"
    classic: "Classic React.createElement transform"
}

const BUN_TEST_REPORTERS = {
    junit: "JUnit XML test report (use with --reporter-outfile)"
    dots: "Compact dot reporter"
}

const BUN_COVERAGE_REPORTERS = {
    text: "Human-readable coverage summary in terminal"
    lcov: "LCOV coverage file in coverage directory"
}

const BUN_TEST_ENVS = {
    node: "Node/Bun environment without DOM (default)"
    jsdom: "Simulated DOM via jsdom"
    happy-dom: "Simulated DOM via happy-dom"
}

const BUN_VERSION_INCREMENTS = {
    patch: "Increment patch version (x.y.Z)"
    minor: "Increment minor version (x.Y.0)"
    major: "Increment major version (X.0.0)"
    prepatch: "Increment patch and start prerelease"
    preminor: "Increment minor and start prerelease"
    premajor: "Increment major and start prerelease"
    prerelease: "Increment prerelease identifier"
    from-git: "Read version from latest git tag"
}

const BUN_CACHE_ACTIONS = {
    rm: "Clear the entire global package cache"
    prune: "Remove unused or old global cache entries"
    pack: "Pack lockfile dependencies into cache"
    unpack: "Unpack cached dependencies"
}

const BUN_LINT_FORMATS = {
    pretty: "Human-readable diagnostics with code snippets (default)"
    stylish: "Compact ESLint-style table per file"
    json: "JSON diagnostics output"
    json-with-metadata: "JSON diagnostics with rule metadata"
    unix: "Single-line file:line:col output"
    github: "GitHub Actions workflow annotations"
    gitlab: "GitLab Code Quality JSON report"
    agent: "Compact format for AI coding agents"
    checkstyle: "Checkstyle XML output"
    junit: "JUnit XML output"
    sarif: "SARIF static analysis JSON report"
}

const BUN_LINT_CATEGORIES = {
    all: "All built-in lint rules"
    correctness: "Code that is outright wrong or useless"
    suspicious: "Code that is most likely wrong"
    pedantic: "Strict lints that may have occasional false positives"
    perf: "Code that could be written to run faster"
    style: "Idiomatic style rules"
    restriction: "Rules disallowing specific language or API features"
    nursery: "Experimental lints under active development"
}

const BUN_AOT_EXPLAIN = {
    slow: "List code that compiled to a slow path"
    json: "Machine-readable JSON report"
    guards: "Report runtime type guards"
    guards-json: "JSON report of runtime type guards"
    trim: "Report APIs retained and removed by --trim"
    allocations: "Report heap allocations in compiled code"
}

# --- Dynamic project providers --------------------------------------------------------------------

def bun-find-package-json []: nothing -> string {
    mut dir = $env.PWD
    loop {
        let candidate = ($dir | path join "package.json")
        if ($candidate | path exists) {
            return $candidate
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return ""
        }
        $dir = $parent
    }
    ""
}

# Scripts declared in package.json.
@refresh --watch [package.json]
export def bun-scripts []: nothing -> table<name: string, description: string> {
    let manifest_path = (bun-find-package-json)
    if ($manifest_path | is-empty) { return [] }
    try {
        open $manifest_path
        | get -o scripts
        | default {}
        | transpose name description
        | each {|row| {name: $row.name, description: ($row.description | into string)} }
    } catch { [] }
}

# Dependencies declared across dependencies, devDependencies, peerDependencies, and optionalDependencies.
@refresh --watch [package.json]
export def bun-dependencies []: nothing -> table<name: string, version: string, kind: string, description: string> {
    let manifest_path = (bun-find-package-json)
    if ($manifest_path | is-empty) { return [] }
    try {
        let pkg = (open $manifest_path)
        [dependencies devDependencies peerDependencies optionalDependencies]
        | each {|kind|
            $pkg
            | get -o $kind
            | default {}
            | transpose name version
            | each {|row|
                let ver = ($row.version | into string)
                {name: $row.name, version: $ver, kind: $kind, description: $"($kind) (($ver))"}
            }
        }
        | flatten
    } catch { [] }
}

# Executables installed in node_modules/.bin.
@refresh --watch [node_modules/.bin]
def bun-bins []: nothing -> table<name: string, description: string> {
    try {
        %ls ($env.PWD | path join "node_modules/.bin")
        | each {|entry| {name: ($entry.name | path basename), description: "node_modules/.bin executable"} }
    } catch { [] }
}

# Runnable targets for `bun run` and bare `bun`: package.json scripts and local binaries.
@refresh --watch [package.json node_modules/.bin]
def bun-run-targets []: nothing -> table<name: string, description: string> {
    let scripts = (bun-scripts)
    let seen = ($scripts | get name)
    let bins = (bun-bins | where {|b| not ($b.name in $seen) })
    $scripts | append $bins
}

# Workspace package names from package.json workspaces.
@refresh --watch [package.json]
def bun-workspaces []: nothing -> table<name: string, description: string> {
    let manifest_path = (bun-find-package-json)
    if ($manifest_path | is-empty) { return [] }
    try {
        let root = ($manifest_path | path dirname)
        let spec = (open $manifest_path | get -o workspaces | default [])
        let patterns = if ($spec | describe) =~ '^record' {
            $spec | get -o packages | default []
        } else {
            $spec
        }
        $patterns
        | each {|pat| try { glob --no-file ($root | path join $pat) } catch { [] } }
        | flatten
        | each {|dir|
            let rel = (try { $dir | path relative-to $root } catch { $dir })
            let pkg_name = (try { open ($dir | path join "package.json") | get name } catch { $rel })
            {name: $pkg_name, description: $rel}
        }
    } catch { [] }
}

# Top-level fields in package.json for `bun pm pkg`.
@refresh --watch [package.json]
def bun-pkg-fields []: nothing -> table<field: string, description: string> {
    let manifest_path = (bun-find-package-json)
    if ($manifest_path | is-empty) { return [] }
    try {
        open $manifest_path
        | transpose field val
        | each {|row| {field: $row.field, description: ($row.val | to json --raw | str substring 0..60)} }
    } catch { [] }
}

# --- Word sequences & shared flag spreads ---------------------------------------------------------

type bun-loader = ["." (ext: string@$BUN_EXTS | ext: text) (":" | "=") loader: string@$BUN_LOADERS]

type bun-define = [key: text (":" | "=") value: text]

type bun-pkg-spec = [package: string@bun-dependencies.name ("@" version: string)?] | path | string
type bun-dep-name = string@bun-dependencies.name | string
type bun-workspace-filter = string@bun-workspaces.name | string
type bun-env-inline = string@[inline disable] | string

# Runtime and transpiler options shared across bun, bun run, bun test, and bun repl
type bun-runtime-flags = (
    --watch                                             # Restart process automatically on file change
    --watch-kill-signal: string@signals                 # Signal sent when --watch restarts the process
    --hot                                               # Enable hot module reloading in Bun runtime
    --no-clear-screen                                   # Do not clear terminal screen on --watch or --hot reload
    --smol                                              # Use less memory by running garbage collection more frequently
    --preload(-r)*: path                                # Import module before other modules are loaded
    --require*: string                                  # Preload CommonJS/ESM module (Node.js compatibility)
    --import*: string                                   # Preload ESM module (Node.js compatibility)
    --inspect?: string                                  # Activate Bun's debugger on optional host:port
    --inspect-wait?: string                             # Activate debugger and wait for connection before executing
    --inspect-brk?: string                              # Activate debugger and break on first line
    --if-present                                        # Exit cleanly if the entrypoint or script does not exist
    --no-install                                        # Disable automatic package installation in runtime
    --install: string@$BUN_INSTALL_MODES                # Configure runtime auto-install behavior
    -i                                                  # Auto-install missing dependencies during execution
    --prefer-offline                                    # Resolve cached packages from disk without staleness checks
    --prefer-latest                                     # Always check registry for latest matching package versions
    --port: int                                         # Default port for Bun.serve
    --origin(-u): string                                # Default URL origin for Bun runtime
    --conditions*: string                               # Custom package.json export conditions to resolve
    --fetch-preconnect*: string                         # Preconnect to URL while loading code
    --max-http-header-size: int                         # Maximum HTTP header size in bytes
    --dns-result-order: string@$BUN_DNS_ORDERS          # Default DNS lookup result ordering
    --expose-gc                                         # Expose global gc() function
    --no-deprecation                                    # Suppress deprecation warnings
    --throw-deprecation                                 # Throw errors on deprecation warnings
    --no-warnings                                       # Silence all process warnings
    --trace-warnings                                    # Print stack traces for process warnings
    --redirect-warnings: path                           # Write process warnings to file
    --title: string                                     # Set process title
    --zero-fill-buffers                                 # Zero-fill newly allocated unsafe buffers
    --redis-preconnect                                  # Preconnect to $REDIS_URL at startup
    --sql-preconnect                                    # Preconnect to PostgreSQL at startup
    --no-addons                                         # Disallow native Node-API addons and bun:ffi cc()
    --no-ffi-cc                                         # Disallow bun:ffi runtime C compilation
    --unhandled-rejections: string@$BUN_UNHANDLED_REJECTIONS # Configure unhandled promise rejection behavior
    --console-depth: int                                # Default object inspection depth for console.log
    --user-agent: string                                # Default User-Agent header for fetch()
    --main-fields*: string                              # Package.json main fields to resolve
    --preserve-symlinks                                 # Preserve symlinks when resolving modules
    --preserve-symlinks-main                            # Preserve symlinks when resolving main entrypoint
    --extension-order*: string                          # Module resolution file extension order
    --tsconfig-override: path                           # Path to custom tsconfig.json
    --define(-d)*: bun-define                           # Substitute K:V or K=V constant while parsing
    --drop*: string                                     # Strip calls to specified global or property (e.g. console)
    --feature*: string                                  # Enable compile-time dead-code elimination feature flag
    --loader(-l)*: bun-loader                           # Map file extension to loader (.ext:loader)
    --no-macros                                         # Disable Bun macros execution
    --jsx-factory: string                               # Classic JSX element factory function
    --jsx-fragment: string                              # Classic JSX fragment factory function
    --jsx-import-source: string                         # Module specifier for automatic JSX runtime
    --jsx-runtime: string@$BUN_JSX_RUNTIMES             # JSX transform runtime mode
    --jsx-side-effects                                  # Treat JSX elements as having side effects
    --ignore-dce-annotations                            # Ignore @__PURE__ tree-shaking annotations
    --check                                             # Type-check TypeScript before running
    --aot                                               # Check and compile with Bun AOT semantics
    --cpu-prof                                          # Write V8-compatible CPU profile on exit
    --cpu-prof-name: string                             # Filename for CPU profile output
    --cpu-prof-dir: directory                           # Directory for CPU profile output
    --cpu-prof-md                                       # Output CPU profile in Markdown format
    --cpu-prof-interval: int                            # CPU profiler sampling interval in microseconds
    --heap-prof                                         # Write heap profile on exit
    --heap-prof-name: string                            # Filename for heap profile output
    --heap-prof-dir: directory                          # Directory for heap profile output
    --heap-prof-md                                      # Output heap profile in Markdown format
    --heap-prof-interval: int                           # Heap profiler sampling interval in bytes
    --use-system-ca                                     # Trust system certificate authority store
    --use-openssl-ca                                    # Trust OpenSSL default CA store
    --use-bundled-ca                                    # Trust Bun's bundled CA store
    --env-file*: path                                   # Load environment variables from specified .env file
    --no-env-file                                       # Disable automatic .env file loading
    --cwd: directory@cwd                                # Change working directory before running
    --config(-c)?: path                                 # Path to bunfig.toml configuration file
    --bun(-b)                                           # Force execution with Bun runtime instead of Node.js
    --shell: string@$BUN_SHELLS                         # Shell used for package.json scripts
    --filter(-F)*: bun-workspace-filter  # Run script across matching workspace packages
    --workspaces                                        # Run script across all workspace packages
    --parallel                                          # Run workspace scripts concurrently
    --sequential                                        # Run workspace scripts sequentially
    --no-exit-on-error                                  # Continue workspace scripts when one fails
    --no-orphans                                        # Terminate child processes on exit
    --silent                                            # Suppress printing the script command header
    --elide-lines: int                                  # Maximum output lines shown per filtered workspace script
)

# Package manager flags shared across install, add, remove, update, link, unlink, patch, publish, and info
type bun-pm-common-flags = (
    --config(-c): path                                  # Path to bunfig.toml configuration file
    --yarn(-y)                                          # Write a yarn v1 lockfile (yarn.lock)
    --production(-p --prod)                             # Skip devDependencies
    --no-save                                           # Do not update package.json or write a lockfile
    --save                                              # Update package.json and save lockfile
    --ca*: string                                       # Inline PEM Certificate Authority signing certificate
    --cafile: path                                      # Path to Certificate Authority bundle file
    --dry-run                                           # Preview changes without modifying disk
    --frozen-lockfile                                   # Disallow any changes to lockfile
    --force(-f)                                         # Refetch latest metadata from registry and reinstall
    --cache-dir: directory                              # Custom directory path for package cache
    --no-cache                                          # Bypass manifest and tarball cache
    --silent                                            # Suppress all install log output
    --quiet                                             # Minimal output
    --verbose                                           # Verbose installation logging
    --no-progress                                       # Disable interactive progress bar
    --no-summary                                        # Suppress completion summary line
    --no-verify                                         # Skip package integrity checksum verification
    --ignore-scripts                                    # Skip lifecycle scripts during install
    --trust                                             # Trust lifecycle scripts and add to trustedDependencies
    --global(-g)                                        # Operate on global package installation
    --cwd: directory@cwd                                # Run package manager in specified working directory
    --backend: string@$BUN_BACKENDS                     # Filesystem backend strategy for installing files
    --registry: string                                  # Override default npm registry URL
    --concurrent-scripts: int                           # Maximum concurrent lifecycle script jobs
    --network-concurrency: int                          # Maximum concurrent network requests
    --save-text-lockfile                                # Save human-readable bun.lock text lockfile
    --omit*: string@$BUN_OMIT_TYPES                     # Exclude dev, optional, or peer dependencies
    --lockfile-only                                     # Generate or update lockfile without installing node_modules
    --linker: string@$BUN_LINKERS                       # node_modules layout strategy (hoisted or isolated)
    --offline                                           # Resolve and install strictly from local cache
    --prefer-offline                                    # Prefer cached package metadata when available
    --minimum-release-age: int                          # Only install package versions published at least N seconds ago
    --cpu*: string                                      # Override target CPU architecture for optional dependencies
    --os*: string                                       # Override target OS for optional dependencies
    --libc*: string                                     # Override target libc (glibc, musl) for optional dependencies
    --help(-h)                                          # Display help message
)

# Bundler and compiler options shared by bun build and bun compile
type bun-bundler-flags = (
    --production                                        # Set NODE_ENV=production and enable minification
    --bytecode                                          # Precompile bundle into JSC bytecode cache
    --bytecode-depth: int                               # Nested function depth to compile to bytecode
    --no-optimize-bytecode                              # Skip build-time bytecode optimization passes
    --watch                                             # Rebuild automatically on file change
    --no-clear-screen                                   # Keep terminal output on --watch rebuild
    --target: string@$BUN_BUILD_TARGETS                 # Execution target environment or cross-compile platform
    --outdir: directory                                 # Output directory for generated chunks
    --outfile: path                                     # Output file path for single-entry bundle or binary
    --metafile?: path                                   # Write JSON build metadata graph
    --metafile-md?: path                                # Write Markdown module graph summary
    --sourcemap?: string@$BUN_SOURCEMAPS                # Sourcemap emission mode
    --banner: string                                    # Banner text prepended to bundled output
    --footer: string                                    # Footer text appended to bundled output
    --format: string@$BUN_BUILD_FORMATS                 # Output module format (esm, cjs, iife)
    --root: directory                                   # Root directory for multi-entrypoint paths
    --splitting                                         # Enable code splitting across shared chunks
    --no-split-require                                  # Keep CommonJS require() targets in calling chunk
    --no-module-preload                                 # Omit modulepreload links in browser HTML builds
    --min-chunk-size: int                               # Minimum byte threshold for folding small chunks
    --public-path: string                               # Prefix prepended to asset and chunk import URLs
    --external(-e)*: bun-dep-name # Keep module external from bundle (supports * wildcards)
    --allow-unresolved*: string                         # Allow unresolved dynamic imports matching glob
    --reject-unresolved                                 # Fail build on any unresolved dynamic specifier
    --packages: string@$BUN_PACKAGES_MODES              # Bundle dependencies or leave all packages external
    --entry-naming: string                              # Naming template for entry chunks
    --chunk-naming: string                              # Naming template for split chunks
    --asset-naming: string                              # Naming template for bundled assets
    --react-fast-refresh                                # Emit React Fast Refresh transform hooks
    --react-compiler                                    # Optimize React components with React Compiler
    --no-bundle                                         # Transpile individual files without bundling
    --check                                             # Type-check entrypoints and imports before emitting
    --dts                                               # Emit .d.ts TypeScript declarations alongside output
    --emit-dce-annotations                              # Re-emit @__PURE__ annotations in output
    --minify                                            # Enable syntax, whitespace, and identifier minification
    --minify-syntax                                     # Minify syntax and fold constants
    --minify-whitespace                                 # Remove whitespace and newlines
    --minify-identifiers                                # Rename local identifiers to short names
    --keep-names                                        # Preserve function and class .name properties when minifying
    --css-chunking                                      # Merge shared CSS across multiple entrypoints
    --conditions*: string                               # Custom package.json export conditions
    --app                                               # Build full-stack production app with Bun Bake
    --env: bun-env-inline             # Inline environment variables (inline, disable, or PREFIX_*)
    --define(-d)*: bun-define                           # Substitute K:V or K=V constant while bundling
    --drop*: string                                     # Strip calls to specified identifier
    --feature*: string                                  # Enable dead-code elimination feature flag
    --loader(-l)*: bun-loader                           # Map file extension to loader (.ext:loader)
    --tsconfig-override: path                           # Use specified tsconfig.json
    --windows-hide-console                              # Hide console window on compiled Windows executable
    --windows-icon: path                                # Assign .ico icon to compiled Windows executable
    --windows-title: string                             # Product name metadata for Windows executable
    --windows-publisher: string                         # Publisher metadata for Windows executable
    --windows-version: string                           # Version string metadata for Windows executable
    --windows-description: string                       # File description metadata for Windows executable
    --windows-copyright: string                         # Copyright metadata for Windows executable
    --compile-exec-argv: string                         # Prepend runtime flags to compiled binary execArgv
    --compile-autoload-dotenv                           # Autoload .env in standalone executable
    --no-compile-autoload-dotenv                        # Disable .env autoloading in standalone executable
    --compile-autoload-bunfig                           # Autoload bunfig.toml in standalone executable
    --no-compile-autoload-bunfig                        # Disable bunfig.toml autoloading in standalone executable
    --compile-autoload-tsconfig                         # Autoload tsconfig.json at runtime in standalone executable
    --no-compile-autoload-tsconfig                      # Disable tsconfig.json autoloading in standalone executable
    --compile-autoload-package-json                     # Autoload package.json at runtime in standalone executable
    --no-compile-autoload-package-json                  # Disable package.json autoloading in standalone executable
    --compile-executable-path: path                     # Local Bun binary path to use for cross-compilation
    --asset*: path                                      # Embed file or directory into compiled executable
    --explain?: string@$BUN_AOT_EXPLAIN                 # Print AOT slow-path, guard, or trim report
    --aot-huge-heap                                     # Remove 32 GB per-thread heap limit in AOT binary
    --aot-allow-code-from-disk                          # Allow runtime import()/require() from disk in AOT binary
    --aot-harden*: string@[proof-checks ignore-told-ranges] # Enable extra AOT memory safety checks
    --aot-order*: path                                  # Layout AOT code using recorded profile order files
    --aot-record-order                                  # Build AOT executable that records execution order
    --no-compile-function-source                        # Omit function source text from AOT executable
    --compile-in-place                                  # Reference local disk modules in-place for fast local AOT
    --trim                                              # Strip unused Bun and Node.js built-in APIs from binary
    --trim-locales*: string                             # Retain only specified ICU locales (e.g. en,de-AT)
    --obfuscate                                         # Strip function names and source locations into .map
    --compile-inspector                                 # Embed debugger support in AOT executable
    --disallow-code-generation-from-strings?: string@[strict] # Forbid eval() and new Function() in binary
    --help(-h)                                          # Display help message
)

# Flags for bunx and `bun x`
type bunx-flags = (
    --bun(-b)                                           # Force package executable to run on Bun instead of Node.js
    --package(-p): bun-dep-name # Specify npm package to install when binary name differs
    --no-install                                        # Fail instead of installing if package is not cached/local
    --cwd: directory@cwd                                # Set working directory
    --env-file*: path                                   # Load environment variables from specified file
    --minimum-release-age: int                          # Only install packages published at least N seconds ago
    --registry: string                                  # Install from custom npm registry URL
    --ca*: string                                       # Inline PEM Certificate Authority certificate
    --cafile: path                                      # Path to Certificate Authority bundle file
    --use-system-ca                                     # Trust system CA store during installation
    --use-openssl-ca                                    # Trust OpenSSL default CA store during installation
    --use-bundled-ca                                    # Trust Bun's bundled CA store during installation
    --trust                                             # Allow lifecycle scripts for package and its dependencies
    --ignore-scripts                                    # Skip all lifecycle scripts during installation
    --verbose                                           # Verbose installation logging
    --silent                                            # Suppress installation output
    --help(-h)                                          # Display help message
)

# --- Root `bun` and `bunx` declarations -----------------------------------------------------------

# Fast all-in-one JavaScript and TypeScript runtime, bundler, test runner, and package manager.
@options-first
@example "Send text as feedback" 'bun feedback "<Feedback_text>"'
@example "Send one or more files as feedback" "bun feedback <path_to_file1> <path_to_file2>"
@example "Send feedback with email address attached" "bun feedback <path_to_file_text> -e <email_address>"
export extern bun [
    ...bun-runtime-flags
    --eval(-e): string                                  # Evaluate argument as a JS/TS script and exit
    --print(-p): string                                 # Evaluate argument as a JS/TS script, print result, and exit
    --interactive                                       # Start an interactive REPL session
    --version(-v)                                       # Print Bun version and exit
    --revision                                          # Print Bun version with git revision and exit
    --help(-h)                                          # Display help menu and exit
    script?: string@bun-run-targets.name | path       # Script name, binary, or JS/TS entrypoint file
    ...args: string                                     # Arguments forwarded to the script or entrypoint
]

# Execute an npm package executable (CLI), auto-installing if needed.
@options-first
@example "Download and execute a package from the registry" 'bunx <package_name> "<command_argument>"'
@example "Check the version of a locally installed package (if found)" "bunx <package_name> --version"
@example "Force an executable to run with the Bun runtime (instead of Node)" "bunx --bun <package_name>"
@example "Execute a binary that has a different name than its package" "bunx -p <package_name> <command>"
@example "Download and execute a specific version of a package" 'bunx <package_name_version> "<command_argument>"'
export extern bunx [
    ...bunx-flags
    package: bun-pkg-spec                             # Package or binary to execute (pkg[@version])
    ...args: string                                     # Arguments forwarded to the package executable
]

# Execute an npm package executable (CLI), auto-installing if needed.
@options-first
export extern "bun x" [
    ...bunx-flags
    package: bun-pkg-spec                             # Package or binary to execute (pkg[@version])
    ...args: string                                     # Arguments forwarded to the package executable
]

# --- Runtime & execution subcommands --------------------------------------------------------------

# Run a JavaScript/TypeScript file, package.json script, or workspace command.
@options-first
@example "Run a script defined in `package.json`" "bun run <script_name>"
@example "Run a JavaScript or TypeScript file directly" "bun run <path_to_file_ts>"
@example 'Run a file in "watch" mode (restarts automatically when the file changes)' "bun run --watch <path_to_file_ts>"
@example "Run a file using a specific configuration file" "bun run -c <path_to_bunfig_toml> <path_to_file_ts>"
@example "Run a JavaScript file or a `package.json` script" "bun run <path_to_file_script_name>"
export extern "bun run" [
    ...bun-runtime-flags
    --help(-h)                                          # Display help message
    script?: string@bun-run-targets.name | path       # Script name, package bin, or source file to run
    ...args: string                                     # Arguments passed through to the script
]

# Open an interactive Bun JavaScript/TypeScript REPL.
export extern "bun repl" [
    ...bun-runtime-flags
    --eval(-e): string                                  # Evaluate script before entering or exiting REPL
    --print(-p): string                                 # Evaluate script and print result
    --help(-h)                                          # Display help message
]

# Execute a shell script directly using Bun's built-in cross-platform shell.
@example "Run a simple command" 'bun exec "echo hello"'
@example "Run a command with flags" 'bun exec "ls -la"'
@example "Run a command containing quotes" 'bun exec "echo \"hello friends\""'
@example "Run a combined shell command" 'bun exec "mkdir test && cd test"'
@example "Run a script file" "bun exec <path_to_script>"
export extern "bun exec" [
    --no-env-file                                       # Disable automatic .env loading
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    script: string@(script sh)                        # Shell command string to execute
    ...args: string                                     # Positional arguments for the shell script
]

# Evaluate an inline JavaScript or TypeScript snippet.
export extern "bun eval" [
    ...bun-runtime-flags
    --print(-p)                                         # Print the evaluated expression result
    --help(-h)                                          # Display help message
    code: string                                      # JavaScript or TypeScript code to evaluate
    ...args: string                                     # Arguments exposed via Bun.argv / process.argv
]

# Run matching test files with Bun's built-in test runner.
@example "Run a specific test file or directory" "bun test <path_to_file_test_ts>"
@example 'Run tests in "watch" mode (re-runs automatically on file changes)' "bun test --watch"
@example "Run tests and generate a code coverage report" "bun test --coverage"
export extern "bun test" [
    ...bun-runtime-flags
    --timeout: int                                      # Per-test timeout in milliseconds (default 5000)
    --update-snapshots(-u)                              # Update snapshot files
    --rerun-each: int                                   # Re-run each test file N times
    --retry: int                                        # Default retry count for failing tests
    --only                                              # Run only tests marked with test.only()
    --todo                                              # Execute tests marked with test.todo()
    --pass-with-no-tests                                # Exit 0 when no matching test files are found
    --concurrent                                        # Run all tests concurrently by default
    --randomize                                         # Randomize test execution order
    --seed: int                                         # Random seed used with --randomize
    --coverage                                          # Generate code coverage report
    --coverage-reporter*: string@$BUN_COVERAGE_REPORTERS # Coverage output format (text, lcov)
    --coverage-dir: directory                           # Output directory for coverage artifacts
    --bail?: int                                        # Stop test run after N failures (default 1)
    --test-name-pattern(-t --grep): string              # Only run tests whose name matches regex
    --reporter: string@$BUN_TEST_REPORTERS              # Test result reporter format
    --reporter-outfile: path                            # Output file path for test reporter
    --reporter-junit-suites: string@[nested flat]       # Describe-block layout for JUnit XML output
    --dots                                              # Shorthand for --reporter=dots
    --only-failures                                     # Display only failed tests
    --max-concurrency: int                              # Maximum concurrent tests running at once
    --path-ignore-patterns*: string                     # Glob patterns of test paths to ignore
    --changed?: string                                  # Only run tests affected since git ref
    --isolate?: string@[modules]                        # Run each test file in an isolated global or module scope
    --no-isolate                                        # Share global and module registry across parallel files
    --parallel-delay: int                               # Delay in ms before spawning extra parallel workers
    --files-from*: path                                 # Read newline-delimited test file paths from file
    --shard: string                                     # Execute shard index/total (e.g. 1/3)
    --timings*: path                                    # JSON per-file duration files for shard balancing
    --update-timings                                    # Write measured durations back to --timings file
    --environment: string@$BUN_TEST_ENVS                # DOM environment (node, jsdom, happy-dom)
    --globals?: string@[bun vitest]                     # Test globals provider mode
    --react-compiler                                    # Transform components under test with React Compiler
    --help(-h)                                          # Display help message
    ...patterns: path                                   # Test file paths or substring filter patterns
]

# --- Package management subcommands ---------------------------------------------------------------

# Install dependencies from package.json, or install specified packages.
@example "Install a single package (this is an alias for `bun add`)" "bun i <package_name>@<version>"
@example "Install a package globally" "bun i -g <package_name>"
@example "Install only production dependencies (skips `devDependencies`)" "bun i -p"
@example "Install dependencies exactly from the `bun.lockb` lockfile (frozen lockfile)" "bun i --frozen-lockfile"
@example "Force re-download all packages from the registry, ignoring the cache" "bun i -f"
export extern "bun install(i ci)" [
    ...bun-pm-common-flags
    --dev(-D)                                           # Save added dependency to devDependencies
    -d                                                  # Save added dependency to devDependencies
    --optional(-O)                                      # Save added dependency to optionalDependencies
    --peer                                              # Save added dependency to peerDependencies
    --save-prod(-P)                                     # Save added dependency to dependencies
    --exact(-E)                                         # Pin exact version instead of ^semver range
    --filter(-F)*: bun-workspace-filter  # Install dependencies only for matching workspaces
    --analyze(-a)                                       # Bundle-analyze files and install discovered imports
    --only-missing                                      # Only add dependencies not already listed in package.json
    --catalog?: string                                  # Save version to root catalog (or named --catalog=NAME)
    ...packages: bun-pkg-spec                           # Optional package specifiers to install
]

# Add packages to package.json and install them.
@example "Install a single package" "bun a <package>"
@example "Install multiple packages" "bun a <package1> <package2>"
@example "Install from a Git repository" "bun a <git_url>"
@example "Install a specific version" "bun a <package>@<version>"
@example "Install from local file or directory" "bun a file:<path_to_file_or_directory>"
@example "Add a dev dependency" "bun a -d <package>"
@example "Add a package globally" "bun a -g <package>"
@example "Add a dependency to `package.json`" "bun a <module_name>"
export extern "bun add(a)" [
    ...bun-pm-common-flags
    --dev(-D)                                           # Add dependency to devDependencies
    -d                                                  # Add dependency to devDependencies
    --optional(-O)                                      # Add dependency to optionalDependencies
    --peer                                              # Add dependency to peerDependencies
    --save-prod(-P)                                     # Add dependency to dependencies
    --exact(-E)                                         # Pin exact version instead of ^semver range
    --filter(-F)*: bun-workspace-filter  # Add packages to matching workspaces
    --analyze                                           # Analyze source files and install discovered imports
    --only-missing                                      # Skip packages already present in package.json
    --catalog?: string                                  # Record version in package.json catalog
    ...packages: bun-pkg-spec                           # Package specifiers (pkg[@version], url, or path)
]

# Remove dependencies from package.json and node_modules.
@example "Remove a dependency" "bun rm <package_name>"
@example "Remove multiple dependencies" "bun rm <package_name1> <package_name2>"
@example "Remove a globally installed package" "bun rm -g <package_name>"
@example "Remove a dependency without updating the `package.json` file" "bun rm --no-save <package_name>"
@example "Simulate running the command without actually removing packages" "bun rm --dry-run <package_name>"
@example "Remove a dependency from `package.json`" "bun rm <module_name>"
export extern "bun remove(rm r uninstall)" [
    ...bun-pm-common-flags
    --filter(-F)*: bun-workspace-filter  # Remove packages from matching workspaces
    ...packages: string@bun-dependencies.name | string  # Installed package names to remove
]

# Update dependencies to their newest versions.
@example "Update to the latest version, regardless of its compatibility" "bun update --latest"
@example "Update a specific dependency" "bun update <package_name>"
@example "Update a dependency to a specific version" "bun update <package_name>@<version>"
@example "Update packages interactively" "bun update -i"
@example "Update dependencies recursively across all workspaces" "bun update -r"
@example "Update dependencies interactively and recursively" "bun update -i -r"
export extern "bun update(up)" [
    ...bun-pm-common-flags
    --latest                                            # Update to latest versions ignoring package.json ranges
    --interactive(-i)                                   # Interactively choose outdated packages to update
    --filter(-F)*: bun-workspace-filter  # Update packages in matching workspaces
    --recursive(-r)                                     # Update packages across all workspaces
    --dev(-D)                                           # Update devDependencies only
    -d                                                  # Update devDependencies only
    --no-optional                                       # Skip updating optionalDependencies
    --exact(-E)                                         # Write exact versions to package.json
    ...packages: bun-pkg-spec                           # Specific packages or patterns to update
]

# List outdated dependencies in the current project or workspaces.
@example "Check if a specific package is outdated" "bun outdated <package>"
@example "List outdated dependencies matching a `glob` pattern" 'bun outdated "<pattern>"'
@example "Show outdated dependencies for specific workspaces" 'bun outdated -F "<workspace_pattern>"'
@example "Recursively check all workspaces in a monorepo" "bun outdated -r"
export extern "bun outdated" [
    ...bun-pm-common-flags
    --filter(-F)*: bun-workspace-filter  # Filter workspace packages
    --recursive(-r)                                     # Check outdated packages across all workspaces
    ...packages: string@bun-dependencies.name | string  # Package name or glob filter patterns
]

# Register current package as linkable, or link a registered package into node_modules.
@example "Link a package locally to a project" "bun link <package_name>"
@example "Link a package in a specific directory" "bun link --cwd <path_to_package>"
@example "Simulate linking without actually doing it" "bun link --dry-run"
@example "Display help" "bun link -h"
export extern "bun link" [
    ...bun-pm-common-flags
    ...packages: string@bun-dependencies.name | string  # Registered package name(s) to link
]

# Unregister the current directory as a linkable package or unlink dependencies.
@example "Unregister a package in a specific directory" "bun unlink --cwd <path_to_package>"
@example "Simulate unregistering without actually doing it" "bun unlink --dry-run"
@example "Display help" "bun unlink -h"
export extern "bun unlink" [
    ...bun-pm-common-flags
    ...packages: string@bun-dependencies.name | string  # Optional linked package names to unlink
]

# Pack and publish package to an npm registry.
@example "Publish a package from a specific directory" "bun publish <path_to_package_directory>"
@example "Publish a scoped package with specific access level" "bun publish --access <public_restricted>"
@example "Publish a package to a custom registry" "bun publish --registry <registry>"
@example "Simulate what would be published without uploading" "bun publish --dry-run"
@example "Publish a package with a specific distribution tag" "bun publish --tag <tag_name>"
@example "Publish with a one-time password for 2FA-enabled accounts" "bun publish --otp <one_time_password>"
@example "Publish using a specific authentication type" "bun publish --auth-type <web_legacy>"
export extern "bun publish" [
    ...bun-pm-common-flags
    --access: string@$BUN_PUBLISH_ACCESS                # Access level for scoped packages (public, restricted)
    --tag: string                                       # Dist-tag for published release (default "latest")
    --otp: string                                       # 2FA one-time password
    --auth-type: string@$BUN_AUTH_TYPES                 # 2FA authentication flow (web, legacy)
    --gzip-level: int                                   # Tarball gzip compression level (0-9)
    --tolerate-republish                                # Exit 0 if package version is already published
    --filter(-F)*: bun-workspace-filter  # Publish matching workspace packages
    --recursive(-r)                                     # Publish all unpublished workspace package versions
    dist?: path                                       # Optional directory or .tgz tarball to publish
]

# Prepare an installed package in node_modules for patching, or commit edits.
@example "Prepare a package for patching" "bun patch <package>"
@example "Prepare a specific version of a package" "bun patch <package>@<version>"
@example "Prepare a package located at a specific path" "bun patch <path_to_package>"
@example "Generate a patch file for changes made to a package" "bun patch --commit <path_to_package>"
@example "Generate a patch file and store it in a custom directory" "bun patch --commit <path_to_package> --patches-dir <path_to_directory>"
export extern "bun patch" [
    ...bun-pm-common-flags
    --commit                                            # Generate patch file from modified package directory
    --patches-dir: directory                            # Directory where generated .patch files are stored
    package: bun-pkg-spec                             # Package name[@version] or path in node_modules
]

# Generate a .patch file from an edited package directory and register patchedDependencies.
export extern "bun patch-commit" [
    ...bun-pm-common-flags
    --patches-dir: directory                            # Directory where generated .patch files are stored
    package: path | string@bun-dependencies.name | string # Path or package name of edited dependency
]

# Deduplicate overlapping dependency versions in bun.lock and reinstall.
export extern "bun dedupe" [
    ...bun-pm-common-flags
    --check                                             # Exit 1 if duplicates exist without modifying lockfile
]

# Remove extraneous packages not referenced by bun.lock from node_modules.
export extern "bun prune" [
    --production(--prod)                                # Also prune packages needed only by devDependencies
    --omit*: string@$BUN_OMIT_TYPES                     # Dependency groups to prune
    --dry-run                                           # Preview packages that would be removed
    --check                                             # Exit 1 if extraneous packages exist
    --os*: string                                       # Prune for target operating system
    --cpu*: string                                      # Prune for target CPU architecture
    --libc*: string                                     # Prune for target libc
    --linker: string@$BUN_LINKERS                       # Assume hoisted or isolated layout
    --filter(-F)*: bun-workspace-filter  # Prune matching workspaces only
    --silent                                            # Suppress log output
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Audit installed packages against security vulnerability advisories.
@example "Show only vulnerabilities at or above a specific severity level" "bun audit --audit-level <low_moderate_high_critical>"
@example "Audit only production dependencies" "bun audit --prod"
@example "Ignore a specific CVE ID" "bun audit --ignore <CVE-XXXX-YYYY>"
@example "Output the raw JSON report" "bun audit --json"
export extern "bun audit" [
    --json                                              # Output audit report as JSON
    --audit-level: string@$BUN_AUDIT_LEVELS             # Minimum severity threshold to report
    --ignore*: string                                   # Ignore advisory by GHSA or numeric ID
    --production(--prod)                                # Skip packages used only by devDependencies
    --omit*: string@$BUN_OMIT_TYPES                     # Skip packages used only by specified groups
    --dry-run                                           # Preview fixes without modifying lockfile
    --latest                                            # Allow major/range-breaking upgrades when fixing
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Upgrade vulnerable packages in bun.lock to safe versions.
export extern "bun audit fix" [
    --dry-run                                           # Show changes without modifying files
    --latest                                            # Also apply fixes outside declared semver ranges
    --production(--prod)                                # Skip devDependencies
    --omit*: string@$BUN_OMIT_TYPES                     # Skip specified dependency groups
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Explain why an installed package is present in the dependency graph.
@example "Explain why a specific package is installed" "bun why <package_name>"
@example "Explain why all packages matching a pattern are installed" 'bun why "<pattern>"'
@example "Explain why packages from a specific organization are installed" 'bun why "@<organization>/*"'
@example "Show only top-level dependencies" "bun why <package_name> --top"
@example "Limit the dependency tree depth" "bun why <package_name> --depth <number>"
export extern "bun why" [
    --top                                               # Show only top-level dependents
    --depth: int                                        # Limit dependency tree display depth
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    ...packages: string@bun-dependencies.name | string  # Package name or glob pattern (e.g. @types/*)
]

# Display registry metadata and versions for an npm package.
export extern "bun info" [
    ...bun-pm-common-flags
    --json                                              # Format metadata output as JSON
    package: bun-pkg-spec                             # Package name[@version] to inspect
    property?: string                                 # Optional metadata field path (e.g. versions, dist-tags)
]

# --- `bun pm` subcommands -------------------------------------------------------------------------

# Package manager inspection, cache, trust, tarball, and manifest utilities.
@example "Scan dependencies for vulnerabilities" "bun pm scan"
export extern "bun pm" [
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Print the path to the local or global bin directory.
@example "Get the path to the global `bin` directory" "bun pm bin -g"
export extern "bun pm bin" [
    --global(-g)                                        # Print global bin directory path
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# List installed dependencies in the current project or global store.
@example "List all transitive dependencies" "bun pm ls -a"
export extern "bun pm ls(list)" [
    --all                                               # List the entire transitive dependency tree
    --depth: int@[0]                                    # Limit tree depth (0 = direct dependencies)
    --trusted                                           # List only trusted dependencies
    --production(--prod)                                # Exclude devDependencies
    --omit*: string@$BUN_OMIT_TYPES                     # Exclude specified dependency groups
    --global(-g)                                        # List globally installed packages
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    ...packages: string@bun-dependencies.name | string  # Optional package names to filter
]

# Print or manage Bun's global package cache.
@example "Clear the global module cache" "bun pm cache rm"
export extern "bun pm cache" [
    --max-age: int                                      # Remove cache entries older than N days (with prune)
    --dry-run                                           # Preview cache entries to remove without deleting
    --cache-dir: directory                              # Override global cache directory
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    action?: string@$BUN_CACHE_ACTIONS                # Optional cache action
]

# Generate and print the hash of the current lockfile.
export extern "bun pm hash" [
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Print the canonical string input used to hash the lockfile.
export extern "bun pm hash-string" [
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Print the hash currently stored inside the lockfile.
export extern "bun pm hash-print" [
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Migrate an npm, Yarn, or pnpm lockfile to bun.lock without installing.
export extern "bun pm migrate" [
    --force(-f)                                         # Overwrite existing bun.lock
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# List untrusted dependencies whose lifecycle scripts were skipped.
export extern "bun pm untrusted" [
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Run lifecycle scripts for dependencies and add them to trustedDependencies.
@example "Trust a specific dependency and add it to `trustedDependencies`" "bun pm trust <dependency_name>"
@example "Trust all currently untrusted dependencies" "bun pm trust --all"
export extern "bun pm trust" [
    --all                                               # Trust all currently untrusted dependencies
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    ...packages: string@bun-dependencies.name | string  # Package names to trust
]

# Print Bun's default trusted dependencies list.
export extern "bun pm default-trusted" [
    --help(-h)                                          # Display help message
]

# Create a .tgz tarball of the current workspace package.
@example "Simulate packing, running all steps without writing the tarball to disk" "bun pm pack --dry-run"
@example "Save the tarball to a specific directory" "bun pm pack --destination <path_to_directory>"
@example "Set an exact filename for the tarball" "bun pm pack --filename <filename>"
@example "Skip prepack, postpack, and prepare scripts" "bun pm pack --ignore-scripts"
@example "Set the `gzip` compression level (0-9, default: 9)" "bun pm pack --gzip-level 5"
@example "Output only the tarball filename and suppress verbose logs" "bun pm pack --quiet"
export extern "bun pm pack" [
    --dry-run                                           # List files that would be packed without writing tarball
    --destination: directory                            # Directory where tarball will be written
    --filename: path                                    # Exact output path/filename for the tarball
    --ignore-scripts                                    # Skip prepack/pack/postpack lifecycle scripts
    --gzip-level: int                                   # Gzip compression level (0-9)
    --quiet(-q)                                         # Print only the generated tarball filename
    --verbose                                           # Verbose pack output
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Bump package.json version and optionally create a git commit and tag.
@example "Set a specific version" "bun pm version <9_0_1>"
@example "Bump the version using a semantic version type" "bun pm version <major_minor_patch_premajor_preminor_prepatch_prerelease>"
@example "Set the version based on Git tags" "bun pm version from-git"
export extern "bun pm version" [
    --no-git-tag-version                                # Do not create a git commit and tag
    --git-tag-version                                   # Create a git commit and tag
    --allow-same-version                                # Allow setting version equal to current version
    --message(-m): string                               # Custom git commit and tag message (%s = version)
    --preid: string                                     # Prerelease identifier (e.g. alpha, beta, rc)
    --force(-f)                                         # Bypass dirty git working tree check
    --dry-run                                           # Preview new version without writing
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    increment?: string@$BUN_VERSION_INCREMENTS | string # Version increment keyword or explicit semver
]

# Print the currently authenticated npm registry username.
export extern "bun pm whoami" [
    --registry: string                                  # Query username against specific registry URL
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# List installed dependencies grouped by software license.
export extern "bun pm licenses" [
    --json                                              # Output license report as JSON
    --production(--prod)                                # Exclude devDependencies
    --dev(-D)                                           # Include only devDependencies tree
    --omit*: string@$BUN_OMIT_TYPES                     # Exclude specified dependency groups
    --long                                              # Include author, description, and homepage
    --filter(-F)*: bun-workspace-filter  # Filter to matching workspaces
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Explain why a package is installed (alias of `bun why`).
export extern "bun pm why" [
    --top                                               # Show only top-level dependents
    --depth: int                                        # Maximum dependency chain depth
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    ...packages: string@bun-dependencies.name | string  # Package name or glob pattern
]

# View package metadata from the registry (alias of `bun info`).
export extern "bun pm view" [
    --json                                              # Format metadata output as JSON
    --registry: string                                  # Registry URL override
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    package: bun-pkg-spec                             # Package name[@version]
    property?: string                                 # Optional field path
]

# Read and modify package.json fields.
export extern "bun pm pkg" [
    --json                                              # Parse/emit values as JSON
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
]

# Read one or more fields from package.json.
@example "Get a single property" "bun pm pkg get <property>"
@example "Get multiple properties" "bun pm pkg get <property1> <property2> <property3>"
@example "Get nested property" "bun pm pkg get <property>.<attribute>"
export extern "bun pm pkg get" [
    --json                                              # Output values as JSON
    --cwd: directory@cwd                                # Set working directory
    ...fields: string@bun-pkg-fields.field | string     # Dot-separated package.json property names
]

# Set one or more key=value fields in package.json.
@example "Set a property" 'bun pm pkg set <property>="<value>"'
export extern "bun pm pkg set" [
    --json                                              # Parse field values as JSON literals
    --cwd: directory@cwd                                # Set working directory
    ...pairs: [(field: string@bun-pkg-fields.field | field: text) "=" value: text] # key=value assignments
]

# Delete one or more fields from package.json.
@example "Delete a property" "bun pm pkg delete <property>"
export extern "bun pm pkg delete" [
    --cwd: directory@cwd                                # Set working directory
    ...fields: string@bun-pkg-fields.field | string     # Dot-separated package.json property names
]

# Auto-fix common anomalies in package.json.
export extern "bun pm pkg fix" [
    --cwd: directory@cwd                                # Set working directory
]

# Compare differences between two package versions or directories.
export extern "bun pm diff" [
    --json                                              # Output diff in JSON format
    --stat                                              # Show diffstat summary
    --name-only                                         # Show changed file names only
    --git                                               # Emit git-compatible diff headers
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    ...specs: bun-pkg-spec                              # Package specs or paths to compare
]

# Prefetch lockfile packages into the local cache.
export extern "bun pm fetch" [
    ...bun-pm-common-flags
]

# --- Bundler, AOT compiler, typechecker, linter & formatter ---------------------------------------

# Transpile and bundle JavaScript, TypeScript, JSX, and CSS entrypoints.
@example "Bundle an entry point to a single output file" "bun build <path_to_entry_ts> --outfile <path_to_output_js>"
@example "Bundle multiple entry points to an output directory" "bun build <path_to_entry1_ts> <path_to_entry2_ts> --outdir <path_to_dist>"
@example "Bundle with source maps for debugging" "bun build <path_to_entry_ts> --outfile <path_to_output_js> --sourcemap"
@example "Bundle with minification for production" "bun build <path_to_entry_ts> --outfile <path_to_output_js> --minify"
@example "Bundle with a specific target environment" "bun build <path_to_entry_ts> --outfile <path_to_output_js> --target <browser_bun_node>"
@example "Bundle to a standalone executable" "bun build <path_to_entry_ts> --compile --outfile <path_to_executable>"
@example "Watch for file changes and rebuild automatically" "bun build <path_to_entry_ts> --outfile <path_to_output_js> --watch"
@example "Bundle with external dependencies not included in the output" "bun build <path_to_entry_ts> --outfile <path_to_output_js> -e <react_react-dom>"
export extern "bun build" [
    ...bun-bundler-flags
    --compile                                           # Produce a standalone executable binary
    --aot                                               # Compile JS/TS ahead of time to native machine code
    --library                                           # Build publishable package output with .d.ts and package.json
    ...entrypoints: path                                # Source files to bundle
]

# Compile TypeScript and JavaScript ahead of time into a standalone native executable.
export extern "bun compile" [
    ...bun-bundler-flags
    --no-aot                                            # Bundle JS without AOT machine-code compilation
    --no-script                                         # Run compiler even if package.json defines a "compile" script
    ...entrypoints: string@bun-run-targets.name | path  # Entrypoint file or installed binary name
]

# Type-check a TypeScript project using tsconfig.json.
export extern "bun check" [
    --project(-p --tsconfig-override): path             # Path to tsconfig.json or project directory
    --build(-b)                                         # Check referenced composite projects like tsc -b
    --pretty?: bool                                     # Format diagnostics with source context and colors
    --no-pretty                                         # Emit single-line plain diagnostics
    --all                                               # Display all errors without grouping duplicates
    --threads: int                                      # Worker thread count
    --no-follow-imports                                 # Report diagnostics only in explicitly named files
    --timing                                            # Print load and type-check phase timings
    --aot                                               # Also check AOT compilation constraints
    --explain?: string@$BUN_AOT_EXPLAIN                 # Report AOT slow paths, guards, or trim details
    --define(-d)*: bun-define                           # Substitute compile-time constants
    --trim                                              # Check with AOT unused-API trimming enabled
    --no-script                                         # Run typechecker even if package.json defines a "check" script
    --strict                                            # Enable TypeScript strict mode override
    --noEmit                                            # Do not emit output files
    --skipLibCheck                                      # Skip type checking .d.ts declaration files
    --help(-h)                                          # Display help message
    ...files: path                                      # Files or directories to type-check
]

# Find and fix problems in JavaScript and TypeScript.
export extern "bun lint" [
    --config(-c): path                                  # Configuration file path
    --no-config-lookup                                  # Do not search for config files
    --rule*: string                                     # Configure rule severity (e.g. 'no-console: error')
    --rules                                             # List all built-in lint rules
    --explain: string                                   # Show documentation for a rule
    --init                                              # Add a [lint] section to bunfig.toml
    --global*: string                                   # Declare global variables
    --no-inline-config                                  # Ignore inline disable comments
    --report-unused-disable-directives                  # Report unused eslint-disable comments
    --print-config: path                                # Print resolved configuration for file and exit
    --doctor                                            # Report native rule coverage
    --allow-unsupported                                 # Warn instead of failing on unsupported config items
    --staged                                            # Lint git-staged files only
    --changed?: string                                  # Lint files changed relative to git ref
    --ignore-pattern*: string                           # Glob pattern of files to skip
    --ignore-path: path                                 # Path to ignore file
    --no-ignore                                         # Lint ignored files too
    --ext*: string                                      # Additional file extensions to lint
    --stdin                                             # Read source from standard input
    --stdin-filename: path                              # Virtual filename for --stdin
    --list-files                                        # Print files that would be linted and exit
    --no-error-on-unmatched-pattern                     # Do not fail when pattern matches no files
    --cwd: directory@cwd                                # Set working directory
    --format(-f): string@$BUN_LINT_FORMATS              # Diagnostic output reporter format
    --all                                               # Show every diagnostic without grouping
    --output-file(-o): path                             # Write lint report to file
    --quiet                                             # Report errors only
    --silent                                            # Suppress diagnostic output
    --max-warnings: int                                 # Fail if warning count exceeds threshold
    --deny-warnings                                     # Fail if any warnings are reported
    --[no-]color                                        # Force or disable ANSI colors
    --timing                                            # Print phase execution timings
    --fix                                               # Automatically apply safe fixes
    --fix-dry-run                                       # Compute fixes without writing files
    --fix-type*: string@[directive problem suggestion layout] # Restrict fixes to specific rule types
    --fix-suggestions                                   # Apply suggestion fixes
    --fix-dangerously                                   # Apply all fixes including potentially behavior-changing ones
    --[no-]type-aware                                   # Enable or disable type-aware lint rules
    --tsconfig(--project -p): path                      # Path to tsconfig.json for type-aware linting
    --type-check                                        # Report TypeScript type errors alongside lints
    --threads: int                                      # Number of worker threads
    --allow(-A)*: string@$BUN_LINT_CATEGORIES | string  # Turn off rule or category
    --warn(-W)*: string@$BUN_LINT_CATEGORIES | string   # Set rule or category to warning
    --deny(-D)*: string@$BUN_LINT_CATEGORIES | string   # Set rule or category to error
    --import-plugin                                     # Enable import plugin rules
    --react-plugin                                      # Enable react plugin rules
    --jsdoc-plugin                                      # Enable jsdoc plugin rules
    --jest-plugin                                       # Enable jest plugin rules
    --vitest-plugin                                     # Enable vitest plugin rules
    --jsx-a11y-plugin                                   # Enable jsx-a11y plugin rules
    --nextjs-plugin                                     # Enable nextjs plugin rules
    --react-perf-plugin                                 # Enable react-perf plugin rules
    --promise-plugin                                    # Enable promise plugin rules
    --node-plugin                                       # Enable node plugin rules
    --vue-plugin                                        # Enable vue plugin rules
    --disable-unicorn-plugin                            # Disable unicorn plugin rules
    --disable-oxc-plugin                                # Disable oxc plugin rules
    --disable-typescript-plugin                         # Disable typescript plugin rules
    --no-script                                         # Run built-in linter even if package.json has a "lint" script
    --help(-h)                                          # Display help message
    ...files: path                                      # Files, directories, or globs to lint
]

# Format JavaScript, TypeScript, CSS, HTML, JSON, YAML, and Markdown files.
export extern "bun fmt" [
    --config: path                                      # Configuration file path
    --no-config                                         # Do not search for formatter config files
    --no-editorconfig                                   # Ignore .editorconfig settings
    --init                                              # Add a [fmt] section to bunfig.toml
    --doctor                                            # Report native formatter coverage
    --write(-w)                                         # Format files in place (default)
    --check(-c)                                         # Exit 1 if any file needs formatting without writing
    --list-different(-l)                                # Print paths of unformatted files and exit 1
    --print-width: int                                  # Line wrap width (default 80)
    --tab-width: int                                    # Spaces per indentation level (default 2)
    --use-tabs                                          # Indent with tabs instead of spaces
    --no-semi                                           # Omit semicolons where ASI applies
    --single-quote                                      # Use single quotes instead of double quotes
    --jsx-single-quote                                  # Use single quotes in JSX attributes
    --quote-props: string@[as-needed consistent preserve] # Object property quoting mode
    --trailing-comma: string@[all es5 none]             # Trailing comma policy
    --no-bracket-spacing                                # Omit spaces inside object literal braces
    --bracket-same-line                                 # Put closing > of multi-line JSX/HTML on last line
    --arrow-parens: string@[always avoid]               # Parentheses around sole arrow function parameter
    --prose-wrap: string@[preserve always never]        # Markdown prose wrapping policy
    --end-of-line: string@[lf crlf cr auto]             # Line ending style
    --sort-imports                                      # Sort and group import statements
    --sort-tailwindcss                                  # Sort Tailwind CSS utility classes
    --sort-package-json                                 # Sort keys in package.json
    --staged                                            # Format git-staged files and re-stage
    --changed?: string                                  # Format files changed since git ref
    --stdin-filepath: path                              # Format stdin using this virtual file path
    --ignore-path*: path                                # Ignore file paths
    --ignore-pattern*: string                           # Glob pattern of files to ignore
    --ignore-unknown(-u)                                # Skip files with unrecognized extensions
    --cwd: directory@cwd                                # Set working directory
    --log-level: string@[silent error warn log debug]   # Logging verbosity
    --[no-]color                                        # Force or disable ANSI colors
    --threads: int                                      # Number of worker threads
    --no-script                                         # Run built-in formatter even if package.json has a "fmt" script
    --help(-h)                                          # Display help message
    ...files: path                                      # Files, directories, or patterns to format
]

# --- Project scaffolding, upgrades & completions --------------------------------------------------

# Initialize a new Bun project in the current or specified directory.
@example "Initialize in a specific directory" "bun init <path_to_directory>"
@example "Initialize with a specific project name" "bun init -n <project_name>"
@example "Initialize a project with default prompts" "bun init -y"
@example "Initialize a minimal project" "bun init -m"
@example "Initialize a React project" "bun init -r"
@example "Initialize a React project with Tailwind CSS" "bun init --react=tailwind"
export extern "bun init" [
    --yes(-y)                                           # Accept all default prompts non-interactively
    --minimal(-m)                                       # Initialize minimal TypeScript definitions only
    --react(-r)[=]: string@[tailwind shadcn]            # Initialize a React project (optionally tailwind or shadcn)
    --use-system-ca                                     # Trust system CA store during package installation
    --use-openssl-ca                                    # Trust OpenSSL default CA store
    --use-bundled-ca                                    # Trust Bun's bundled CA store
    --cwd: directory@cwd                                # Set working directory
    --help(-h)                                          # Display help message
    folder?: directory                                # Target folder to initialize
]

# Scaffold a new project from a React component, npm create-* template, or GitHub repo.
@options-first
@example "Create a new project from an official template interactively" "bun c <template>"
@example "Create a new project from an official template in a new directory" "bun c <template> <path_to_destination>"
@example "Create a new project from a GitHub repository template" "bun c <https_github_com_username_repo> <path_to_destination>"
@example "Create a new project from a local template" "bun c <path_to_template> <path_to_destination>"
@example "Create a new project, overwriting the destination directory if it exists" "bun c <template> <path_to_destination> --force"
@example "Create a new project without initializing a Git repository automatically" "bun c <template> <path_to_destination> --no-git"
@example "Create a new project without installing dependencies automatically" "bun c <template> <path_to_destination> --no-install"
export extern "bun create(c)" [
    --force(-f)                                         # Overwrite existing destination files
    --no-install                                        # Skip installing dependencies
    --no-git                                            # Do not initialize a git repository
    --open                                              # Open project or start dev server after creation
    --help(-h)                                          # Display help message
    template: path | string                           # Template name, GitHub org/repo, or .jsx/.tsx component
    dest?: path                                       # Destination folder
    ...args: string                                     # Arguments forwarded to create-<template>
]

# Upgrade Bun to the latest stable or canary release.
@example "Upgrade to the latest canary build" "bun upgrade --canary"
@example "Switch back to the latest stable version" "bun upgrade --stable"
export extern "bun upgrade" [
    --canary                                            # Install the latest canary build of Bun
    --stable                                            # Switch back to the latest stable release of Bun
    --profile                                           # Install profiling-enabled build of Bun
    --use-system-ca                                     # Trust system CA store for download
    --use-openssl-ca                                    # Trust OpenSSL CA store for download
    --use-bundled-ca                                    # Trust Bun's bundled CA store for download
    --help(-h)                                          # Display help message
]

# Install shell completions for Bun.
export extern "bun completions" [
    --help(-h)                                          # Display help message
]

# Open Bun's community Discord invite in the browser.
export extern "bun discord" [
    --help(-h)                                          # Display help message
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
