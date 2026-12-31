# Completions for deno, the modern JavaScript, TypeScript, and WebAssembly runtime.
# Load with `use deno-completions.nu *`.

# --- Constant value sets --------------------------------------------------------------------------

const DENO_LOG_LEVELS = {
    debug: "Verbose debug and informational logs"
    info: "Standard informational output"
    warn: "Warnings and errors only"
    error: "Errors only"
}

const DENO_EXTS = {
    ts: "TypeScript module"
    tsx: "TypeScript JSX module"
    js: "JavaScript module"
    jsx: "JavaScript JSX module"
    mts: "ES module TypeScript"
    mjs: "ES module JavaScript"
    cts: "CommonJS TypeScript"
    cjs: "CommonJS JavaScript"
}

const DENO_COMPILE_TARGETS = {
    x86_64-unknown-linux-gnu: "Linux x86_64 (glibc)"
    aarch64-unknown-linux-gnu: "Linux ARM64 (glibc)"
    x86_64-pc-windows-msvc: "Windows x86_64 (MSVC)"
    aarch64-pc-windows-msvc: "Windows ARM64 (MSVC)"
    x86_64-apple-darwin: "macOS Intel (x86_64)"
    aarch64-apple-darwin: "macOS Apple Silicon (ARM64)"
}

const DENO_NODE_MODULES_MODES = {
    auto: "Automatically create and populate local node_modules"
    "true": "Alias for auto"
    manual: "Use existing local node_modules without automatic modification"
    none: "Resolve npm packages strictly from the global cache"
    "false": "Alias for none"
}

const DENO_LINKERS = {
    isolated: "Isolated symlinked store layout inside node_modules/.deno"
    hoisted: "Flat hoisted npm/yarn-compatible node_modules layout"
}

const DENO_SYS_INTERFACES = {
    hostname: "Deno.hostname() system hostname"
    osRelease: "Deno.osRelease() kernel release version"
    osUptime: "Deno.osUptime() system uptime"
    loadavg: "Deno.loadavg() load averages"
    networkInterfaces: "Deno.networkInterfaces() network adapters"
    systemMemoryInfo: "Deno.systemMemoryInfo() memory statistics"
    uid: "Deno.uid() user identifier"
    gid: "Deno.gid() group identifier"
    cpus: "os.cpus() processor information"
    homedir: "os.homedir() user home directory"
    getegid: "process.getegid() effective group ID"
    geteuid: "process.geteuid() effective user ID"
    statfs: "fs.statfs() filesystem statistics"
    userInfo: "os.userInfo() user account information"
}

const DENO_SHELLS = {
    bash: "Bourne Again SHell completions"
    fish: "Friendly Interactive SHell completions"
    powershell: "PowerShell completions"
    zsh: "Z shell completions"
    fig: "Fig completion spec"
}

const DENO_TEST_REPORTERS = {
    pretty: "Detailed human-readable test output (default)"
    dot: "Compact single-character dot output"
    junit: "JUnit XML test report"
    tap: "Test Anything Protocol output"
}

const DENO_PROSE_WRAP = {
    always: "Wrap prose if it exceeds line width"
    never: "Do not wrap prose"
    preserve: "Keep prose wrapping as written"
}

const DENO_AUDIT_LEVELS = {
    low: "Report low, moderate, high, and critical vulnerabilities"
    moderate: "Report moderate, high, and critical vulnerabilities"
    high: "Report high and critical vulnerabilities"
    critical: "Report critical vulnerabilities only"
}

const DENO_BUNDLE_FORMATS = {
    esm: "ECMAScript module bundle (default)"
    cjs: "CommonJS bundle"
    iife: "Immediately-invoked function expression bundle"
}

const DENO_BUNDLE_PLATFORMS = {
    deno: "Bundle targeting the Deno runtime"
    browser: "Bundle targeting web browsers"
    node: "Bundle targeting Node.js"
}

const DENO_BUNDLE_PACKAGES = {
    bundle: "Inline package imports into the bundle"
    external: "Leave package imports external"
}

const DENO_BUNDLE_SOURCEMAPS = {
    linked: "External .map file with sourceMappingURL comment"
    inline: "Inline base64 data URL sourcemap"
    external: "External .map file without sourceMappingURL comment"
}

const DENO_UPGRADE_CHANNELS = {
    stable: "Latest stable Deno release"
    lts: "Long-Term Support Deno release"
    rc: "Latest release candidate build"
    canary: "Latest commit canary build"
    alpha: "Alpha preview channel"
    beta: "Beta preview channel"
    pr: "Upgrade from a GitHub pull request number"
}

const DENO_BUMP_INCREMENTS = {
    patch: "Increment patch version (0.0.X)"
    minor: "Increment minor version (0.X.0)"
    major: "Increment major version (X.0.0)"
    pre: "Increment prerelease counter"
    prepatch: "Bump patch and begin prerelease"
    preminor: "Bump minor and begin prerelease"
    premajor: "Bump major and begin prerelease"
    prerelease: "Bump or advance prerelease version"
}

const DENO_LINT_TAGS = {
    recommended: "Default recommended Deno lint rule set"
    fresh: "Lint rules for Fresh web applications"
    jsr: "Lint rules for publishing packages to JSR"
    jsx: "Lint rules for JSX and Preact/React components"
    react: "Lint rules for React hooks and components"
}

# --- Dynamic project providers (`deno.json`, `deno.jsonc`, `package.json`) ------------------------

def deno-find-file [names: list<string>]: nothing -> string {
    mut dir = $env.PWD
    loop {
        for name in $names {
            let candidate = ($dir | path join $name)
            if ($candidate | path exists) {
                return $candidate
            }
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return ""
        }
        $dir = $parent
    }
    ""
}

def deno-parse-jsonc [file_path: string]: nothing -> record {
    if ($file_path | is-empty) { return {} }
    try {
        open --raw $file_path
        | lines
        | each {|line| $line | str replace -r '^\s*//.*$' '' }
        | str join "\n"
        | str replace -ra ',(\s*[}\]])' '$1'
        | from json
    } catch { {} }
}

# Tasks from deno.json / deno.jsonc and scripts from package.json.
@refresh --watch [deno.json deno.jsonc package.json]
export def deno-tasks []: nothing -> table<name: string, description: string> {
    let deno_cfg_path = (deno-find-file ["deno.json" "deno.jsonc"])
    let deno_rows = if ($deno_cfg_path | is-empty) {
        []
    } else {
        let cfg = (deno-parse-jsonc $deno_cfg_path)
        $cfg
        | get -o tasks
        | default {}
        | transpose name spec
        | each {|row|
            let desc = if ($row.spec | describe) =~ '^record' {
                let d = ($row.spec | get -o description | default "")
                let c = ($row.spec | get -o command | default "")
                if ($d | is-empty) { $c | into string } else { $"($d) — ($c)" }
            } else {
                $row.spec | into string
            }
            {name: $row.name, description: $desc}
        }
    }
    let seen = ($deno_rows | get name)
    let pkg_path = (deno-find-file ["package.json"])
    let pkg_rows = if ($pkg_path | is-empty) {
        []
    } else {
        try {
            open $pkg_path
            | get -o scripts
            | default {}
            | transpose name cmd
            | where {|r| not ($r.name in $seen) }
            | each {|r| {name: $r.name, description: $"package.json: ($r.cmd)"} }
        } catch { [] }
    }
    $deno_rows | append $pkg_rows
}

# Configured dependencies from deno.json/deno.jsonc imports and package.json dependencies.
@refresh --watch [deno.json deno.jsonc package.json]
export def deno-dependencies []: nothing -> table<name: string, description: string> {
    let deno_cfg_path = (deno-find-file ["deno.json" "deno.jsonc"])
    let import_rows = if ($deno_cfg_path | is-empty) {
        []
    } else {
        let cfg = (deno-parse-jsonc $deno_cfg_path)
        $cfg
        | get -o imports
        | default {}
        | transpose name target
        | each {|r| {name: $r.name, description: ($r.target | into string)} }
    }
    let seen = ($import_rows | get name)
    let pkg_path = (deno-find-file ["package.json"])
    let pkg_rows = if ($pkg_path | is-empty) {
        []
    } else {
        try {
            let pkg = (open $pkg_path)
            [dependencies devDependencies optionalDependencies]
            | each {|k|
                $pkg
                | get -o $k
                | default {}
                | transpose name ver
                | where {|r| not ($r.name in $seen) }
                | each {|r| {name: $r.name, description: $"($k): ($r.ver)"} }
            }
            | flatten
        } catch { [] }
    }
    $import_rows | append $pkg_rows
}

# --- Named choice types & reusable flag spreads ---------------------------------------------------

type deno-env-var = string@env | string
type deno-sys-name = string@$DENO_SYS_INTERFACES | string
type deno-dep-spec = string@deno-dependencies.name | string

# Granular `--unstable-*` feature flags
type deno-unstable-flags = (
    --unstable                                          # Enable deprecated umbrella unstable mode
    --unstable-bare-node-builtins                       # Resolve Node.js built-in modules without node: prefix
    --unstable-broadcast-channel                        # Enable BroadcastChannel web API
    --unstable-bundle                                   # Enable unstable Deno.bundle runtime API
    --unstable-byonm                                    # Bring-your-own node_modules resolution mode
    --unstable-cron                                     # Enable Deno.cron scheduled task API
    --unstable-detect-cjs                               # Automatically detect CommonJS in .js/.ts modules
    --unstable-ffi                                      # Enable Deno.dlopen Foreign Function Interface APIs
    --unstable-fs                                       # Enable unstable filesystem APIs
    --unstable-http                                     # Enable unstable HTTP APIs
    --unstable-kv                                       # Enable Deno.openKv key-value database API
    --unstable-lazy-dynamic-imports                     # Lazily load statically analyzable dynamic imports
    --unstable-lockfile-v5                              # Enable unstable lockfile v5 format
    --unstable-net                                      # Enable unstable network APIs
    --unstable-no-legacy-abort                          # Use non-legacy AbortSignal behavior in Deno.serve
    --unstable-node-globals                             # Expose Node.js globals (no-op in Deno 2+)
    --unstable-npm-lazy-caching                         # Download npm dependencies lazily on import
    --unstable-otel                                     # Enable OpenTelemetry tracing and metrics integration
    --unstable-process                                  # Enable unstable process APIs
    --unstable-raw-imports                              # Enable raw bytes module imports
    --unstable-sloppy-imports(--sloppy-imports)         # Probe file extensions and directory index files
    --unstable-subdomain-wildcards                      # Support subdomain wildcards in --allow-net
    --unstable-temporal                                 # Enable TC39 Temporal date/time API
    --unstable-tsgo                                     # Enable experimental TypeScript Go typechecker integration
    --unstable-unsafe-proto(--unsafe-proto)             # Enable Object.prototype.__proto__ access
    --unstable-vsock                                    # Enable AF_VSOCK socket APIs
    --unstable-webgpu                                   # Enable WebGPU graphics and compute APIs
    --unstable-worker-options                           # Enable unstable Web Worker permission options
)

# Sandbox permission flags (`--allow-*` / `--deny-*` require `=` when passing a filter list)
type deno-permission-flags = (
    --allow-all(-A)                                     # Grant all sandbox permissions
    --allow-read(-R)[=]*: list<path>                    # Allow filesystem read access (all, or comma-separated paths)
    --deny-read[=]*: list<path>                         # Deny filesystem read access
    --ignore-read[=]*: list<path>                       # Silently ignore unauthorized filesystem reads
    --allow-write(-W)[=]*: list<path>                   # Allow filesystem write access (all, or comma-separated paths)
    --deny-write[=]*: list<path>                        # Deny filesystem write access
    --allow-net(-N)[=]*: list<string>                   # Allow network access (all, or host[:port] allowlist)
    --deny-net[=]*: list<string>                        # Deny network access
    --allow-env(-E)[=]*: list<deno-env-var>             # Allow environment variable access (all, or variable names)
    --deny-env[=]*: list<deno-env-var>                  # Deny environment variable access
    --ignore-env[=]*: list<deno-env-var>                # Return undefined for unauthorized environment variables
    --allow-run[=]*: list<string>                       # Allow spawning subprocesses (all, or executable names)
    --deny-run[=]*: list<string>                        # Deny spawning subprocesses
    --allow-sys(-S)[=]*: list<deno-sys-name>            # Allow OS system info calls (all, or specific API names)
    --deny-sys[=]*: list<deno-sys-name>                 # Deny OS system info calls
    --allow-ffi(-F)[=]*: list<path>                     # Allow loading native dynamic libraries via FFI
    --deny-ffi[=]*: list<path>                          # Deny loading native dynamic libraries via FFI
    --allow-import(-I)[=]*: list<string>                # Allow importing code from remote hosts
    --deny-import[=]*: list<string>                     # Deny importing code from remote hosts
    --permission-set(-P)[=]: string                     # Apply named permission set from deno.json
    --no-prompt                                         # Never prompt interactively for missing permissions
)

# Remote import permissions for graph-only subcommands (`bundle`, `cache`, `check`, `doc`, `info`)
type deno-import-permission-flags = (
    --allow-import(-I)[=]*: list<string>                # Allow importing modules from remote hosts
    --deny-import[=]*: list<string>                     # Deny importing modules from remote hosts
)

# Module graph, config, lockfile, npm, and TLS resolution options
type deno-compile-flags = (
    --no-check[=]: string@[remote]                      # Skip type-checking (or pass =remote to skip remote modules)
    --import-map(--importmap): path                     # Load import map from local file or URL
    --no-remote                                         # Disallow resolving remote modules
    --no-npm                                            # Disallow resolving npm: specifiers
    --node-modules-dir[=]: string@$DENO_NODE_MODULES_MODES # Configure local node_modules management mode
    --vendor[=]: bool                                   # Toggle local vendor/ directory for remote modules
    --node-modules-linker=: string@$DENO_LINKERS # Set npm package linker mode (isolated or hoisted)
    --linker=: string@$DENO_LINKERS             # Alias for --node-modules-linker
    (
        --config(-c): path                              # Path to deno.json or tsconfig.json configuration file
        | --no-config                                   # Disable automatic deno.json discovery
    )?
    --reload(-r)[=]*: list<string>                      # Reload cached remote/npm modules (all, or module prefixes)
    --lock?: path                                       # Use specified lockfile (defaults to ./deno.lock)
    --no-lock                                           # Disable lockfile discovery and verification
    --frozen-lockfile(--frozen)[=]: bool                # Fail if lockfile would be modified
    --cert: path                                        # Load PEM Certificate Authority bundle
    --unsafely-ignore-certificate-errors[=]*: list<string> # Disable TLS verification (all, or comma-separated hosts)
    --min-dep-age(--minimum-dependency-age): string     # Minimum package publish age in minutes, ISO duration, or date
)

# Lockfile-only flags for commands without full deno-compile-flags
type deno-lock-flags = (
    --lock?: path                                       # Use specified lockfile
    --no-lock                                           # Disable lockfile discovery
    --frozen-lockfile(--frozen)[=]: bool                # Fail if lockfile is out of date
)

# V8 debugger inspector options
type deno-inspect-flags = (
    --inspect[=]: string                                # Start V8 inspector on optional host:port (default 127.0.0.1:9229)
    --inspect-brk[=]: string                            # Start inspector, wait for debugger, and break on start
    --inspect-wait[=]: string                           # Start inspector and wait for debugger before executing
    --inspect-publish-uid: string@[console http]        # Control how inspector WebSocket UID is published
)

# V8 runtime and module preloading options
type deno-runtime-misc-flags = (
    --cached-only                                       # Require all remote dependencies to already be cached
    --location: string                                  # Set globalThis.location URL for web APIs
    --v8-flags[=]*: list<string>                        # Pass comma-separated flags directly to V8
    --seed: int                                         # Seed Math.random() and Web Crypto PRNG for determinism
    --preload(--import)*: path                          # Execute module(s) before main entrypoint
    --require*: path                                    # Preload CommonJS module(s) before main entrypoint
    --conditions*: list<string>                         # Custom package.json conditional export names
)

# V8 CPU profiling options
type deno-cpu-prof-flags = (
    --cpu-prof                                          # Capture V8 CPU profile and write to disk on exit
    --cpu-prof-dir: directory                           # Output directory for CPU profile files
    --cpu-prof-name: string                             # Filename for generated CPU profile
    --cpu-prof-interval: int                            # Sampling interval in microseconds (default 1000)
    --cpu-prof-md                                       # Emit Markdown summary alongside CPU profile
    --cpu-prof-flamegraph                               # Emit SVG flamegraph alongside CPU profile
)

# npm lifecycle script execution permission
type deno-allow-scripts-flags = (
    --allow-scripts[=]*: list<deno-dep-spec>            # Allow npm lifecycle scripts (all, or specific packages)
)

# --- Root `deno` command --------------------------------------------------------------------------

# Global flags accepted before or after any deno subcommand.
@global
export extern deno [
    ...deno-unstable-flags
    --quiet(-q)                                         # Suppress diagnostic output
    --log-level(-L): string@$DENO_LOG_LEVELS            # Set log verbosity level
    --env-file(--env)[=]*: path                         # Load environment variables from .env file
    --help(-h)[=]: string@[unstable full]               # Print help information
]

# Print Deno version information.
export extern deno [
    (
        --version(-V)                                   # Print Deno, V8, and TypeScript versions
        | -v                                            # Short alias for --version
    )
]

# --- Execution subcommands (`run`, `watch`, `serve`, `task`, `repl`, `eval`, `x`) -----------------

# Run a JavaScript or TypeScript program, or a deno.json task.
@options-first
@example "Run a file securely" "deno run <path_to_file_ts>"
@example "Run a file with explicit permissions or allow all (only if you trust the source)" "deno run <--allow-env_--allow-net_--allow-write_--allow-all> <jsr_deno_deployctl>"
export extern "deno run" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    ...deno-cpu-prof-flags
    ...deno-allow-scripts-flags
    --check[=]: string@[all]                            # Type-check local modules (or =all including remote)
    (
        --watch[=]*: list<path>                         # Restart process on file changes
        | --hmr(--watch-hmr)[=]*: list<path>            # Hot-replace modified modules in place
    )?
    --watch-exclude[=]*: list<path>                     # Exclude files or globs from watch mode
    --no-clear-screen                                   # Keep terminal output across watch restarts
    --ext: string@$DENO_EXTS                            # Content type override for stdin or extensionless script
    --no-code-cache                                     # Disable V8 bytecode caching
    --coverage[=]: directory                            # Write V8 coverage profile data into directory
    (
        --use-env-proxy                                 # Respect HTTP_PROXY/HTTPS_PROXY in node:http
        | --no-use-env-proxy                            # Ignore environment proxy variables in node:http
    )?
    script: string@deno-tasks.name | path               # Script path, URL, '-' for stdin, or task name
    ...args: string                                     # Arguments passed to Deno.args
]

# Run a program with file watching and hot module replacement enabled.
@options-first
export extern "deno watch" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    ...deno-cpu-prof-flags
    ...deno-allow-scripts-flags
    --check[=]: string@[all]                            # Type-check local modules (or =all)
    --watch-exclude[=]*: list<path>                     # Exclude files or globs from watch mode
    --no-clear-screen                                   # Keep terminal output across watch restarts
    --ext: string@$DENO_EXTS                            # Content type override for script
    --no-code-cache                                     # Disable V8 bytecode caching
    script: path                                        # Script path or URL to watch
    ...args: string                                     # Arguments passed to Deno.args
]

# Run an HTTP server module exporting `default { fetch }`.
@options-first
export extern "deno serve" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    ...deno-cpu-prof-flags
    ...deno-allow-scripts-flags
    --port: int                                         # TCP port to listen on (default 8000, 0 for random)
    --host: string                                      # Hostname or IP interface to bind
    --open                                              # Open server URL in default browser
    --parallel                                          # Spawn multiple worker threads across CPU cores
    --check[=]: string@[all]                            # Enable type-checking (or =all)
    (
        --watch[=]*: list<path>                         # Restart server on file changes
        | --watch-hmr[=]*: list<path>                   # Hot-replace modules on file changes
    )?
    --watch-exclude[=]*: list<path>                     # Exclude files or globs from watch mode
    --no-clear-screen                                   # Do not clear terminal on watch restart
    --ext: string@$DENO_EXTS                            # Content type override for entrypoint
    --no-code-cache                                     # Disable V8 bytecode caching
    script: path                                        # Server entrypoint module
    ...args: string                                     # Arguments forwarded to server script
]

# Run a task defined in deno.json, deno.jsonc, or package.json.
@options-first
export extern "deno task" [
    ...deno-lock-flags
    --config(-c): path                                  # Path to deno.json or deno.jsonc
    --cwd: directory@cwd                                # Working directory to run task in
    (
        --recursive(-r)                                 # Run task across all workspace packages including root
        | --members                                     # Run task across workspace members excluding root
        | --filter(-f): string                          # Filter workspace packages by name or pattern
    )?
    --eval                                              # Evaluate positional string directly as a task command
    --if-present                                        # Exit 0 when task is missing
    --no-prefix                                         # Omit package/task prefix on concurrent task output
    --jobs(-j --concurrency): int                       # Maximum parallel tasks to execute
    --node-modules-dir[=]: string@$DENO_NODE_MODULES_MODES # Configure local node_modules mode
    task?: string@deno-tasks.name | string              # Task name to execute (omit to list available tasks)
    ...args: string                                     # Additional arguments appended to task command
]

# Start an interactive Deno Read-Eval-Print Loop.
export extern "deno repl" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    --eval: string                                      # Evaluate JS/TS code when REPL starts
    --eval-file*: list<path>                            # Evaluate comma-separated files when REPL starts
    --json                                              # Enable JSON wire mode
]

# Evaluate a JavaScript or TypeScript snippet from the command line.
@options-first
export extern "deno eval" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    ...deno-cpu-prof-flags
    --print(-p)                                         # Print evaluated expression result to stdout
    --ext: string@$DENO_EXTS                            # Language mode for snippet (default ts)
    --check[=]: string@[all]                            # Type-check snippet before executing
    code: string                                        # JavaScript or TypeScript code to evaluate
    ...args: string                                     # Arguments exposed via Deno.args
]

# Execute a binary package from npm or JSR without permanently installing it.
@options-first
export extern "deno x" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    ...deno-allow-scripts-flags
    --yes(-y)                                           # Skip confirmation prompts
    --package(-p): string                               # Package providing the executable
    --ignore-scripts[=]*: list<string>                  # Skip npm lifecycle scripts
    --install-alias?: string                            # Install short shell alias (defaults to dx)
    --check[=]: string@[all]                            # Type-check before running
    package?: string                                    # Package or command to execute
    ...args: string                                     # Arguments forwarded to command
]

# --- Dependency management (`add`, `install`, `uninstall`, `remove`, `outdated`, `update`, `audit`)

# Add JSR or npm dependencies to deno.json or package.json.
export extern "deno add" [
    ...deno-compile-flags
    ...deno-allow-scripts-flags
    ...deno-import-permission-flags
    (
        --dev(-D)                                       # Add to devDependencies
        | --save-optional(-O)                           # Add to optionalDependencies
        | --no-save                                     # Install without saving to manifest
    )?
    --save-exact(--exact)                               # Pin exact version without ^ prefix
    --unscoped                                          # Register import alias without @scope/ prefix
    (
        --npm                                           # Treat unprefixed names as npm packages
        | --jsr                                         # Treat unprefixed names as JSR packages
    )?
    --lockfile-only                                     # Update lockfile without populating node_modules
    --package-json                                      # Write dependencies to package.json instead of deno.json
    ...packages: string                                 # Package specifiers (e.g. jsr:@std/path, npm:zod@3)
]

# Install project dependencies locally, or install an executable script globally.
@options-first
export extern "deno install(i)" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    ...deno-allow-scripts-flags
    --global(-g)                                        # Install package or script as a global CLI executable
    --name(-n): string                                  # Executable binary name (with --global)
    --root: directory                                   # Installation root prefix (with --global)
    --force(-f)                                         # Overwrite existing global executable
    --compile                                           # Compile global script into a standalone binary
    (
        --dev(-D)                                       # Add package to devDependencies
        | --save-optional(-O)                           # Add package to optionalDependencies
        | --no-save                                     # Install without saving to config
        | --prod(--production)                          # Install production dependencies only
    )?
    --skip-types                                        # Skip @types/* packages (with --prod)
    --entrypoint(-e)                                    # Cache dependencies of given entrypoint file(s)
    --lockfile-only                                     # Only update deno.lock without installing files
    (
        --npm                                           # Default bare package names to npm
        | --jsr                                         # Default bare package names to JSR
    )?
    --save-exact(--exact)                               # Pin exact version without ^ range
    --unscoped                                          # Omit @scope/ prefix in import map key
    --package-json                                      # Manage dependencies in package.json
    --os: string                                        # Target OS for optional npm dependencies
    --arch: string                                      # Target CPU architecture for optional npm dependencies
    --check[=]: string@[all]                            # Type-check installed script
    ...cmd: string                                      # Packages to install, or global script URL/path and default args
]

# Uninstall a dependency from the project or remove a global executable.
export extern "deno uninstall" [
    ...deno-compile-flags
    --global(-g)                                        # Remove a globally installed executable
    --root: directory                                   # Global installation root directory
    --lockfile-only                                     # Update lockfile only
    --package-json                                      # Remove dependency from package.json
    ...packages: deno-dep-spec                          # Package or global executable names to uninstall
]

# Remove dependencies from deno.json / package.json.
export extern "deno remove(rm)" [
    ...deno-compile-flags
    --global(-g)                                        # Remove globally installed executable
    --root: directory                                   # Global installation root directory
    --lockfile-only                                     # Update lockfile only
    --package-json                                      # Remove dependency from package.json
    ...packages: deno-dep-spec                          # Package names to remove
]

# Find and optionally update outdated JSR and npm dependencies.
export extern "deno outdated" [
    ...deno-compile-flags
    --recursive(-r)                                     # Check across all workspace members
    (
        --compatible                                    # Only show updates satisfying current semver ranges
        | --latest                                      # Show latest versions ignoring semver ranges
    )?
    --update(-u)                                        # Update manifests and lockfile to newer versions
    --interactive(-i)                                   # Interactively pick packages to update (requires --update)
    --lockfile-only                                     # Only update deno.lock
    ...filters: deno-dep-spec                           # Optional package names or wildcard filters
]

# Update dependencies to newer compatible or latest versions.
export extern "deno update" [
    ...deno-compile-flags
    --recursive(-r)                                     # Update across all workspace members
    (
        --compatible                                    # Restrict updates to declared semver ranges
        | --latest                                      # Upgrade to latest versions ignoring semver ranges
    )?
    --interactive(-i)                                   # Interactively pick dependencies to update
    --lockfile-only                                     # Only update deno.lock
    ...filters: deno-dep-spec                           # Optional package names or wildcard filters
]

# Audit installed dependencies for known security vulnerabilities.
export extern "deno audit" [
    ...deno-lock-flags
    --level(--audit-level --severity): string@$DENO_AUDIT_LEVELS  # Minimum vulnerability severity level
    --ignore-unfixable                                  # Ignore advisories without an available upstream fix
    --ignore-registry-errors                            # Exit 0 if vulnerability database is unreachable
    --socket                                            # Query Socket.dev supply-chain security database
    --fix                                               # Upgrade vulnerable packages automatically
    --ignore[=]*: list<string>                          # Ignore comma-separated CVE/GHSA advisory IDs
    action?: string@[fix]                               # Optional sub-action (e.g. fix)
]

# Install dependencies in CI with a frozen lockfile.
export extern "deno ci" [
    --prod(--production)                                # Install production dependencies only
    --skip-types                                        # Skip @types/* packages (with --prod)
]

# List dependencies declared in deno.json or package.json.
export extern "deno list" [
    --depth: int                                        # Maximum dependency tree depth
    (
        --prod                                          # List production dependencies only
        | --dev                                         # List development dependencies only
    )?
    --recursive(-r)                                     # Include all workspace members
    ...filters: deno-dep-spec                           # Optional package filters
]

# Show why a dependency package is present in the project.
export extern "deno why" [
    ...deno-lock-flags
    package: deno-dep-spec                              # Package name (and optional @version)
]

# Link a local JSR package directory into the project for development.
export extern "deno link" [
    ...deno-lock-flags
    --lockfile-only                                     # Update lockfile only
    ...paths: directory                                 # Local package directory paths to link
]

# Unlink a previously linked local package.
export extern "deno unlink" [
    ...deno-lock-flags
    --lockfile-only                                     # Update lockfile only
    ...packages: deno-dep-spec                          # Linked package names or directory paths
]

# Approve npm packages to run postinstall lifecycle scripts.
export extern "deno approve-scripts(approve-builds)" [
    ...deno-compile-flags
    --lockfile-only                                     # Update lockfile only
    ...packages: deno-dep-spec                          # npm package specifiers to approve
]

# --- Testing, benchmarking, typechecking, linting, formatting & docs ------------------------------

# Run tests using Deno's built-in test runner.
@options-first
export extern "deno test" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    ...deno-allow-scripts-flags
    --doc                                               # Evaluate code blocks in JSDoc and Markdown
    --no-run                                            # Cache and type-check test modules without running them
    --coverage[=]: directory                            # Collect coverage profile data into directory
    --coverage-raw-data-only                            # Collect raw V8 coverage without rendering report
    --coverage-threshold: int                           # Minimum coverage percentage (0-100) required to pass
    --clean                                             # Empty coverage directory before running tests
    --fail-fast[=]: int                                 # Stop after N failures (defaults to 1)
    --filter: string                                    # Filter tests by name substring or /regex/
    --shuffle[=]: int                                   # Randomize test execution order with optional seed
    --parallel                                          # Run test modules concurrently across CPU cores
    --sanitize-ops                                      # Verify async ops complete before test finishes
    --sanitize-resources                                # Verify opened resources close before test finishes
    --update-snapshots(-u)                              # Update t.assertSnapshot() snapshot files
    --trace-leaks                                       # Capture allocation stacks for leaked ops/resources
    --watch[=]*: list<path>                             # Re-run tests automatically on file change
    --watch-exclude[=]*: list<path>                     # Exclude files or globs from watch mode
    --no-clear-screen                                   # Do not clear screen on watch re-run
    --reporter: string@$DENO_TEST_REPORTERS             # Test output reporter format
    --junit-path: path                                  # Write JUnit XML test report to path
    --hide-stacktraces                                  # Omit error stack traces in failure summaries
    --retry: int                                        # Retry failing tests up to N times
    --repeats: int                                      # Repeat each test N times
    --shard: string                                     # Execute shard index/total (e.g. 1/4)
    --changed[=]: string                                # Run only test modules affected since git ref
    --related*: path                                    # Run test modules related to specified source files
    --ignore[=]*: list<path>                            # Ignore comma-separated files or directories
    --permit-no-files                                   # Exit 0 when no test files are found
    --ext: string@$DENO_EXTS                            # Content type override
    --check[=]: string@[all]                            # Configure type-checking mode
    ...files: path                                      # Test files, directories, or "--" script args
]

# Run benchmarks using Deno's built-in benchmark runner.
@options-first
export extern "deno bench" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    --filter: string                                    # Run benchmarks matching string or /regex/
    --json                                              # Emit benchmark results as JSON
    --no-run                                            # Cache benchmark modules without running
    --permit-no-files                                   # Exit 0 when no benchmark files are found
    --watch[=]*: list<path>                             # Re-run benchmarks on file change
    --watch-exclude[=]*: list<path>                     # Exclude paths from watch mode
    --no-clear-screen                                   # Keep terminal output on watch restart
    --ignore[=]*: list<path>                            # Ignore specified files or directories
    --check[=]: string@[all]                            # Configure type-checking mode
    --ext: string@$DENO_EXTS                            # Content type override
    ...files: path                                      # Benchmark files or directories
]

# Render coverage reports from collected coverage profile data.
export extern "deno coverage" [
    --ignore[=]*: list<path>                            # Ignore coverage files
    --include[=]*: list<string>                         # Regex patterns of source files to include
    --exclude[=]*: list<string>                         # Regex patterns of source files to exclude
    (
        --lcov                                          # Output LCOV report format
        | --html                                        # Write HTML coverage site into directory
        | --detailed                                    # Print line-by-line coverage in terminal
    )?
    --threshold: int                                    # Fail if coverage percentage is below threshold
    --output: path                                      # Output file (for --lcov) or directory (for --html)
    ...files: path                                      # Coverage profile directories or files (default coverage/)
]

# Type-check TypeScript and JavaScript modules without executing them.
export extern "deno check" [
    ...deno-compile-flags
    ...deno-runtime-misc-flags
    ...deno-import-permission-flags
    --all                                               # Type-check remote modules and npm packages too
    (
        --doc                                           # Type-check code blocks in JSDoc alongside source
        | --doc-only                                    # Type-check code blocks in JSDoc and Markdown only
    )?
    --check-js                                          # Enable type-checking for .js files
    --desktop                                           # Include deno desktop type definitions
    --no-code-cache                                     # Disable V8 code cache
    --watch[=]*: list<path>                             # Re-check on file changes
    --watch-exclude[=]*: list<path>                     # Exclude paths from watch mode
    --no-clear-screen                                   # Keep terminal output on watch re-check
    ...files: path                                      # Entrypoint files to type-check
]

# Download and compile remote dependencies into Deno's local cache.
export extern "deno cache" [
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-import-permission-flags
    ...deno-allow-scripts-flags
    --check[=]: string@[all]                            # Also type-check modules (or =all)
    --ext: string@$DENO_EXTS                            # Content type override
    ...files: path                                      # Module entrypoints or URLs to cache
]

# Lint JavaScript and TypeScript source files.
export extern "deno lint" [
    ...deno-import-permission-flags
    --rules                                             # Print list of available lint rules
    --fix                                               # Automatically apply safe lint fixes
    --rules-tags[=]*: list<string@$DENO_LINT_TAGS | string>  # Activate lint rule tags (e.g. recommended, jsr, react)
    --rules-include[=]*: list<string>                   # Explicitly include comma-separated rule names
    --rules-exclude[=]*: list<string>                   # Explicitly exclude comma-separated rule names
    (
        --json                                          # Output diagnostics as JSON
        | --compact                                     # Output single-line compact diagnostics
    )?
    --ignore[=]*: list<path>                            # Ignore files or directories
    --watch[=]*: list<path>                             # Re-lint automatically on file change
    --watch-exclude[=]*: list<path>                     # Exclude paths from watch mode
    --no-clear-screen                                   # Keep terminal output on watch re-lint
    --permit-no-files                                   # Exit 0 when no matching files are found
    (
        --config(-c): path                              # Path to deno.json / deno.jsonc
        | --no-config                                   # Ignore deno.json lint configuration
    )?
    --ext: string@$DENO_EXTS                            # Content type when linting stdin
    ...files: path                                      # Files or directories to lint (or '-' for stdin)
]

# Format TypeScript, JavaScript, JSON, Markdown, HTML, CSS, YAML, and SQL files.
@example "Format specific files or directories" "deno fmt <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Check formatting without modifying files" "deno fmt --check <path_to_file_or_directory>"
@example "Watch for changes and automatically format files" "deno fmt --watch <path_to_file_or_directory>"
@example "Format files while ignoring a specific directory" "deno fmt --ignore=<path_to_ignored_directory> <path_to_directory>"
export extern "deno fmt" [
    --check                                             # Check if files are formatted without modifying them
    --fail-fast                                         # Exit immediately on first unformatted file (requires --check)
    --permit-no-files                                   # Exit 0 when no matching files are found
    --watch[=]*: list<path>                             # Re-format automatically on file change
    --watch-exclude[=]*: list<path>                     # Exclude paths from watch mode
    --no-clear-screen                                   # Keep terminal output on watch re-format
    --ext: string@[ts tsx js jsx md json jsonc css html yaml yml sql astro svelte vue] # Content type for stdin
    --ignore[=]*: list<path>                            # Ignore specified files or directories
    --use-tabs[=]: bool                                 # Indent with tabs instead of spaces
    --line-width: int                                   # Maximum line width before wrapping
    --indent-width: int                                 # Number of spaces per indentation level
    --single-quote[=]: bool                             # Prefer single quotes in JS/TS
    --prose-wrap: string@$DENO_PROSE_WRAP               # Markdown prose wrapping policy
    --no-semicolons[=]: bool                            # Omit semicolons where ASI permits
    (
        --config(-c): path                              # Path to deno.json / deno.jsonc
        | --no-config                                   # Ignore deno.json fmt configuration
    )?
    --no-editorconfig                                   # Ignore .editorconfig files
    --unstable-component                                # Format Svelte, Vue, Astro, and Angular components
    --unstable-sql                                      # Format SQL files
    --unstable-css                                      # Format CSS, SCSS, and Less files
    --unstable-html                                     # Format HTML files
    --unstable-yaml                                     # Format YAML files
    ...files: path                                      # Files or directories to format (or '-' for stdin)
]

# Generate and display documentation for a module or built-in Deno APIs.
export extern "deno doc" [
    ...deno-compile-flags
    ...deno-import-permission-flags
    (
        --json                                          # Output documentation AST in JSON format
        | --html                                        # Generate static HTML documentation site
    )?
    --private                                           # Include non-exported private symbols
    --lint                                              # Check documentation for missing types or broken JSDoc
    --name: string                                      # Library name used in generated HTML site
    --output: directory                                 # Output directory for generated HTML documentation
    --category-docs: path                               # Path to JSON mapping categories to Markdown docs
    --symbol-redirect-map: path                         # Path to JSON external symbol URL redirect map
    --default-symbol-map: path                          # Path to JSON default symbol map
    --strip-trailing-html                               # Strip .html extensions from generated links (with --html)
    --filter: string                                    # Dot-separated symbol path to inspect
    --builtin                                           # Show documentation for built-in global APIs
    ...source_files: path                               # Module files or URLs to document
]

# Show cache locations or inspect a module's dependency graph and sizes.
export extern "deno info" [
    ...deno-compile-flags
    ...deno-import-permission-flags
    --json                                              # Output module graph and cache metadata as JSON
    file?: path                                         # Optional module path, npm:/jsr: specifier, or URL
]

# Print runtime TypeScript `.d.ts` type declarations to stdout.
export extern "deno types" []

# --- Bundling, compiling, transpiling, packaging & publishing -------------------------------------

# Compile a script and its dependencies into a self-contained native executable.
@options-first
@example "Compile the script, imported dependencies, and runtime into a self contained executable" "deno compile <path_to_file_ts>"
export extern "deno compile" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    --output(-o): path                                  # Output file path for compiled executable
    --target: string@$DENO_COMPILE_TARGETS              # Cross-compilation OS/architecture target triple
    --no-terminal                                       # Hide console window on Windows GUI executables
    --icon: path                                        # Assign .ico icon on Windows executables
    --include*: path                                    # Embed additional file or directory in executable VFS
    --exclude*: path                                    # Exclude path from embedded VFS
    --no-code-cache                                     # Omit precompiled V8 bytecode cache from binary
    --ext: string@$DENO_EXTS                            # Content type override for entrypoint
    --self-extracting                                   # Extract embedded filesystem on first run
    --bundle                                            # Bundle entrypoint with esbuild before embedding
    --minify                                            # Minify bundled output (requires --bundle)
    --app-name: string                                  # Application identifier for self-extracting cache
    --exclude-unused-npm                                # Embed only npm packages reachable from module graph
    --check[=]: string@[all]                            # Type-check before compiling
    --watch[=]*: list<path>                             # Recompile automatically on file change
    --watch-exclude[=]*: list<path>                     # Exclude paths from watch mode
    --no-clear-screen                                   # Keep terminal output on watch recompile
    source_file: path                                   # Entrypoint script path or URL
    ...args: string                                     # Default arguments baked into compiled executable
]

# Bundle a module and its dependencies into JavaScript output.
export extern "deno bundle" [
    ...deno-compile-flags
    ...deno-import-permission-flags
    ...deno-allow-scripts-flags
    --output(-o): path                                  # Output file path for single bundle
    --outdir: directory                                 # Output directory for bundled chunks
    --format: string@$DENO_BUNDLE_FORMATS               # Output module format (esm, cjs, iife)
    --packages: string@$DENO_BUNDLE_PACKAGES            # Bundle packages or keep external
    --platform: string@$DENO_BUNDLE_PLATFORMS           # Target execution platform (deno, browser, node)
    --sourcemap[=]: string@$DENO_BUNDLE_SOURCEMAPS      # Emit sourcemaps (linked, inline, external)
    --external*: string                                 # Mark module specifiers as external
    --watch                                             # Watch files and rebuild on changes
    --minify                                            # Minify bundled code
    --keep-names                                        # Preserve function and class names when minifying
    --code-splitting                                    # Split shared code across chunks
    --inline-imports[=]: bool                           # Inline imported modules into entrypoint
    --declaration                                       # Generate .d.ts declarations alongside bundle
    --check[=]: string@[all]                            # Type-check before bundling
    ...files: path                                      # Entrypoint module(s) to bundle
]

# Transpile TypeScript, JSX, and TSX files to plain JavaScript.
export extern "deno transpile" [
    ...deno-compile-flags
    --output(-o): path                                  # Single output file path
    --outdir: directory                                 # Output directory for transpiled files
    --source-map: string@[inline external none] | string # Source map generation mode
    --declaration                                       # Emit .d.ts declaration files
    ...files: path                                      # Source files to transpile
]

# Publish the current package or workspace to JSR.
export extern "deno publish" [
    ...deno-compile-flags
    --token: string                                     # JSR authentication token
    --dry-run                                           # Run all publish validations without uploading
    --allow-slow-types                                  # Allow publishing exports without fast-check explicit types
    --allow-dirty                                       # Allow publishing from an uncommitted git working tree
    --no-provenance                                     # Disable OIDC SLSA provenance attestation
    --set-version: string                               # Override version string in deno.json when publishing
    --check[=]: string@[all]                            # Configure type-checking level
]

# Create a .tgz tarball of the package.
export extern "deno pack" [
    --output(-o): path                                  # Output path for generated tarball
    --dry-run                                           # List packed files without writing tarball
    --allow-slow-types                                  # Skip fast-check type extraction
    --allow-dirty                                       # Allow packing with uncommitted git changes
    --set-version: string                               # Override package version in packed manifest
    --no-source-maps                                    # Omit source maps from output
    --ignore[=]*: list<path>                            # Ignore files matching patterns
    (
        --config(-c): path                              # Path to deno.json / deno.jsonc
        | --no-config                                   # Disable config auto-discovery
    )?
    ...files: path                                      # Optional file patterns to include
]

# Update package version in deno.json / package.json.
export extern "deno bump-version" [
    (
        --workspace(-w)                                 # Bump every package in the workspace
        | --no-workspace                                # Only bump manifest in current directory
    )?
    --dry-run                                           # Print planned version bumps without writing files
    --start: string                                     # Starting git ref for commit analysis
    --base: string                                      # Base branch or commit
    --import-map: path                                  # Update versions in import map too
    --release-notes: path                               # Write generated release notes to file
    --config(-c): path                                  # Path to deno.json / deno.jsonc
    increment?: string@$DENO_BUMP_INCREMENTS | string   # Semver increment keyword or explicit version
]

# --- Tooling, scaffolding, cache maintenance, Jupyter, LSP & upgrades -----------------------------

# Initialize a new Deno project in the current or specified directory.
@options-first
export extern "deno init" [
    (
        --lib                                           # Scaffold an example library project
        | --serve                                       # Scaffold an HTTP server project for deno serve
        | --empty                                       # Scaffold a minimal main.ts + deno.json project
        | --npm                                         # Run an npm create-* initializer
        | --jsr                                         # Run a JSR initializer package
    )?
    --yes(-y)                                           # Accept prompts and run initializer with full permissions
    ...args: string                                     # Target folder or template initializer arguments
]

# Create a new project from a JSR or npm template.
export extern "deno create" [
    (
        --npm                                           # Resolve bare template name from npm
        | --jsr                                         # Resolve bare template name from JSR
    )?
    --yes(-y)                                           # Bypass confirmation prompts
    package: string                                     # Template package name
]

# Clear Deno's global module and compilation cache.
export extern "deno clean" [
    --except(-e)                                        # Keep cache entries needed by positional entrypoints
    --dry-run                                           # Print cache items that would be deleted
    --node-modules-dir[=]: string@$DENO_NODE_MODULES_MODES # Configure local node_modules cleanup
    --vendor[=]: bool                                   # Toggle vendor directory handling
    --node-modules-linker=: string@$DENO_LINKERS # Set npm linker mode
    ...except_paths: path                               # Entrypoint files whose cached dependencies to retain
]

# Manage and run the Deno kernel for Jupyter notebooks.
export extern "deno jupyter" [
    (
        --install                                       # Install Deno Jupyter kernelspec
        | --kernel                                      # Launch Jupyter kernel (requires --conn)
    )?
    --name(-n): string                                  # Kernelspec internal identifier
    --display(-d): string                               # Display name shown in Jupyter UI
    --conn: path                                        # Path to Jupyter connection JSON file
    --force                                             # Overwrite existing kernelspec (with --install)
]

# Start the Deno Language Server Protocol (LSP) server over stdio.
export extern "deno lsp" []

# Generate shell completion scripts for deno.
export extern "deno completions" [
    --dynamic                                           # Emit dynamic completion registration hook
    shell: string@$DENO_SHELLS                          # Target shell
]

# Upgrade the deno executable to the latest or specified version.
export extern "deno upgrade" [
    --dry-run                                           # Check and download without replacing binary
    --force(-f)                                         # Reinstall even if already at target version
    (
        --canary                                        # Upgrade to latest canary commit build
        | --release-candidate(--rc)                     # Upgrade to latest release candidate
        | --version: string                             # Upgrade to specific semver version
    )?
    --output(-o): path                                  # Write upgraded binary to custom path
    --cert: path                                        # Custom PEM CA certificate file
    --unsafely-ignore-certificate-errors*: list<string> # Disable TLS certificate verification
    --pr: int                                           # Upgrade from build artifact of GitHub PR number
    --checksum: string                                  # Expected SHA-256 checksum of archive
    --branch: string                                    # Upgrade from CI build of git branch
    --no-delta                                          # Download full archive instead of binary delta patch
    channel_or_version?: string@$DENO_UPGRADE_CHANNELS | string # Target version, commit SHA, channel, or 'pr'
    pr_number?: int                                     # Pull request number when first positional is 'pr'
]

# Compile a script into a native desktop webview application.
@options-first
export extern "deno desktop" [
    ...deno-permission-flags
    ...deno-compile-flags
    ...deno-inspect-flags
    ...deno-runtime-misc-flags
    ...deno-cpu-prof-flags
    ...deno-allow-scripts-flags
    --check[=]: string@[all]                            # Type-check before building
    --inspect-renderer[=]: string                       # Renderer debugger host:port
    --include*: path                                    # Embed extra file or folder
    --exclude*: path                                    # Exclude path from bundle
    --exclude-unused-npm                                # Embed only reachable npm packages
    --output(-o): path                                  # Output application path
    --target: string@$DENO_COMPILE_TARGETS              # Target platform triple
    --all-targets                                       # Build for all supported desktop targets
    --no-code-cache                                     # Disable V8 bytecode cache
    --icon: path                                        # Application icon path
    --hmr                                               # Enable Hot Module Replacement
    --backend: string                                   # Desktop webview backend
    --compress?: string@[xz lzma zstd]                  # Binary compression algorithm
    --ext: string@$DENO_EXTS                            # Content type override
    ...script_args: path                                # Desktop entrypoint and forwarded arguments
]

# Deploy an application to Deno Deploy.
@options-first
export extern "deno deploy" [
    ...args: string                                     # Arguments forwarded to Deno Deploy CLI
]

# Run a workload in Deno Sandbox mode.
@options-first
export extern "deno sandbox" [
    ...args: string                                     # Arguments forwarded to sandbox runner
]

# Show help for a Deno subcommand.
export extern "deno help" [
    subcommand?: string                                 # Subcommand name to display help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
