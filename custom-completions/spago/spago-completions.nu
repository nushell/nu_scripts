# Completions for spago, the PureScript package manager and build tool (from purescript/spago bin/src/Main.purs & Flags.purs).
# Load with `use spago-completions.nu *`.

# Locate the workspace root directory containing the top-level `spago.yaml` (preferring one with `workspace:`).
def spago-workspace-root []: nothing -> string {
    try {
        mut cur = $env.PWD
        mut nearest = ""
        mut ws_root = ""
        while true {
            let candidate = ($cur | path join "spago.yaml")
            if ($candidate | path exists) {
                if ($nearest | is-empty) { $nearest = $cur }
                let parsed = (try { open $candidate } catch { {} })
                if ($parsed.workspace? != null) {
                    $ws_root = $cur
                    break
                }
            }
            let parent = ($cur | path dirname)
            if $parent == $cur { break }
            $cur = $parent
        }
        if ($ws_root | is-not-empty) { $ws_root } else { $nearest }
    } catch { "" }
}

# Workspace packages discovered from `spago.yaml` files in the current workspace.
@refresh --watch [spago.yaml]
def spago-workspace-packages []: nothing -> table<value: string, path: string, description: string> {
    try {
        let root = (spago-workspace-root)
        if ($root | is-empty) { return [] }
        glob --depth 4 --no-dir ($root | path join "**" "spago.yaml") --exclude ["**/.spago/**" "**/node_modules/**" "**/output/**" "**/.*/**"]
        | each {|f|
            let cfg = (try { open $f } catch { {} })
            let name = ($cfg.package?.name? | default "")
            if ($name | is-empty) {
                null
            } else {
                let rel = ($f | path relative-to $root)
                {value: $name, path: $f, description: $"Workspace package in ($rel)"}
            }
        }
        | where $it != null
        | uniq-by value
        | sort-by value
    } catch { [] }
}

# Dependencies declared in `spago.yaml` for the selected `-p`/`--package` and `--test-deps` section.
@refresh --watch [spago.yaml]
def spago-project-deps [
    --package(-p): string
    --test-deps
]: nothing -> table<value: string, description: string> {
    try {
        let pkgs = (spago-workspace-packages)
        let target_file = if ($package != null) and ($package | is-not-empty) {
            let matched = ($pkgs | where value == $package)
            if ($matched | is-not-empty) { $matched.0.path } else { "" }
        } else if ("spago.yaml" | path exists) {
            "spago.yaml" | path expand
        } else if ($pkgs | is-not-empty) {
            $pkgs.0.path
        } else { "" }

        if ($target_file | is-empty) or not ($target_file | path exists) { return [] }
        let cfg = (open $target_file)
        let raw_deps = if $test_deps {
            $cfg.package?.test?.dependencies? | default []
        } else {
            $cfg.package?.dependencies? | default []
        }
        let section = if $test_deps { "test dependency" } else { "dependency" }
        $raw_deps
        | each {|item|
            let t = ($item | describe -d | get type)
            if $t == "string" {
                [{value: $item, description: $"Declared ($section)"}]
            } else if $t == "record" {
                $item | transpose k v | each {|kv| {value: $kv.k, description: $"Declared ($section), ($kv.v)"} }
            } else { [] }
        }
        | flatten
        | uniq-by value
        | sort-by value
    } catch { [] }
}

# Extra and workspace packages plus common PureScript registry packages for install/fetch/registry info.
@refresh --watch [spago.yaml spago.lock]
def spago-known-packages []: nothing -> table<value: string, description: string> {
    let from_ws = (
        try {
            let root = (spago-workspace-root)
            if ($root | is-empty) {
                []
            } else {
                let ws_cfg = (try { open ($root | path join "spago.yaml") } catch { {} })
                let extra = (
                    $ws_cfg.workspace?.extraPackages?
                    | default {}
                    | transpose value _
                    | each {|r| {value: $r.value, description: "Workspace extraPackages entry"} }
                )
                let lock_file = ($root | path join "spago.lock")
                let locked = if ($lock_file | path exists) {
                    let lk = (try { open $lock_file } catch { {} })
                    $lk.packages?
                    | default {}
                    | transpose value info
                    | each {|r|
                        let ver = ($r.info.version? | default "locked")
                        {value: $r.value, description: $"Locked dependency, ($ver)"}
                    }
                } else { [] }
                $extra | append $locked
            }
        } catch { [] }
    )
    let core = [
        {value: "aff", description: "Asynchronous effects monad for PureScript"}
        {value: "arrays", description: "Mutable and immutable JavaScript array operations"}
        {value: "avar", description: "Mutable asynchronous variables for Aff"}
        {value: "console", description: "Console logging effects"}
        {value: "control", description: "Control type classes (Alt, Plus, Alternative, MonadZero)"}
        {value: "datetime", description: "Date, Time, DateTime, and Duration types"}
        {value: "effect", description: "Base synchronous Effect monad"}
        {value: "either", description: "Either sum type and error combinators"}
        {value: "enums", description: "Enum and BoundedEnum type classes"}
        {value: "exceptions", description: "Synchronous Effect exception throwing and catching"}
        {value: "foldable-traversable", description: "Foldable, Traversable, and Bifoldable classes"}
        {value: "foreign-object", description: "Homogeneous string-keyed JavaScript objects"}
        {value: "halogen", description: "Type-safe component-based declarative UI library"}
        {value: "integers", description: "32-bit signed integer math and bitwise operations"}
        {value: "lists", description: "Strict and lazy linked list data structures"}
        {value: "maybe", description: "Maybe optional value type and combinators"}
        {value: "newtype", description: "Newtype deriving and unwrapping combinators"}
        {value: "node-fs", description: "Node.js filesystem bindings"}
        {value: "node-process", description: "Node.js process environment and stdio bindings"}
        {value: "ordered-collections", description: "Immutable Map and Set collections"}
        {value: "partial", description: "Explicitly tracked partial functions"}
        {value: "prelude", description: "Core PureScript type classes and operators"}
        {value: "profunctor", description: "Profunctor hierarchy"}
        {value: "quickcheck", description: "Property-based testing framework"}
        {value: "record", description: "Row-polymorphic record manipulation utilities"}
        {value: "refs", description: "Mutable references in Effect"}
        {value: "spec", description: "RSpec-inspired unit and asynchronous test framework"}
        {value: "strings", description: "UTF-16/code-point string manipulation"}
        {value: "transformers", description: "Standard monad transformers (ReaderT, StateT, ExceptT)"}
        {value: "tuples", description: "Pair and nested product types"}
    ]
    $from_ws | append $core | uniq-by value | sort-by value
}

const SPAGO_BUNDLE_TYPES = {
    app: "Application bundle invoking Main.main on startup (default)"
    module: "ES module bundle exporting top-level PureScript bindings"
}

const SPAGO_PLATFORMS = {
    browser: "Bundle targeting browser ES runtime (default)"
    node: "Bundle targeting Node.js runtime"
}

const SPAGO_DOC_FORMATS = {
    html: "Searchable HTML documentation (default)"
    markdown: "Markdown documentation files"
    etags: "Emacs TAGS symbol index"
    ctags: "Vi/Vim tags symbol index"
}

type spago-any-pkg = string@spago-known-packages.value | string

# Shared Spago compiler and build options
type spago-build-common-flags = (
    --purs-args*: string  # Extra arguments forwarded to `purs compile`
    --backend-args*: string  # Extra arguments forwarded to an alternative codegen backend
    --output: directory  # Output directory for compiled PureScript artifacts
    --pedantic-packages  # Fail build on redundant or undeclared transitive package imports
    --strict  # Promote project compiler warnings to errors
    (
        --verbose-stats  # Show per-warning-type counts in build summary
        | --censor-stats  # Suppress warning and error summary statistics
    )?
    --pure  # Use package versions from `spago.lock` without re-solving
)

# Print version or top-level help for Spago.
export extern spago [
    (
        --version(-v)  # Show the current Spago version
        | --help(-h)  # Show this help text
    )
]

# PureScript package manager and build tool.
@global
export extern spago [
    (
        --verbose(-v)  # Enable additional debug logging (such as underlying purs commands)
        | --quiet(-q)  # Suppress all Spago logging output
    )?
    --no-color(--monochrome)  # Force logging without ANSI color escape sequences
    --offline  # Work strictly from local cache without network access
    --refresh  # Force refresh of the PureScript Registry bypassing local cache
    --migrate  # Migrate `spago.yaml` configuration to the latest schema
    --package(-p): string@spago-workspace-packages.value | string  # Select the workspace subpackage to operate on
    --help(-h)  # Show command help text
]

# Initialise a new PureScript workspace or subpackage.
export extern "spago init" [
    --package-set: string  # Explicit Registry package set version to initialize with
    (
        --subpackage: string  # Initialize a named subpackage inside the current workspace
        | --name: string  # Custom package name for a new workspace root project
    )?
    --use-solver  # Configure Registry version solver instead of a fixed package set
]

# Download project dependencies and optionally add new packages to `spago.yaml`.
export extern "spago fetch" [
    --ensure-ranges  # Add explicit version bounds for all dependencies in `spago.yaml`
    --test-deps  # Add new packages to the `test.dependencies` section
    --pure  # Resolve strictly from existing `spago.lock`
    ...packages: spago-any-pkg  # Package names to add and fetch
]

# Fetch and compile the project's dependencies (and optionally add new packages).
export extern "spago install" [
    --purs-args*: string  # Extra arguments forwarded to `purs compile`
    --backend-args*: string  # Extra arguments forwarded to an alternative backend
    --output: directory  # Output directory for compiled artifacts
    --pedantic-packages  # Check for redundant or missing packages in configuration
    --ensure-ranges  # Add explicit version bounds for all dependencies in `spago.yaml`
    --test-deps  # Add new packages to the `test.dependencies` section
    --pure  # Resolve strictly from existing `spago.lock`
    ...packages: spago-any-pkg  # Package names to add and install
]

# Remove dependencies from the selected package's `spago.yaml`.
export extern "spago uninstall" [
    --test-deps  # Remove packages from `test.dependencies` rather than main `dependencies`
    (...packages: string@spago-project-deps.value | string)+  # Declared dependencies to remove
]

# Compile the PureScript project and its dependencies.
export extern "spago build" [
    ...spago-build-common-flags
    --ensure-ranges  # Add explicit version bounds for all dependencies in `spago.yaml`
    --json-errors  # Output compiler warnings and errors as JSON
]

# Compile and execute the PureScript application entry point with Node.js.
export extern "spago run" [
    ...spago-build-common-flags
    --main(-m): string  # Entry-point PureScript module to run (default `Main`)
    --ensure-ranges  # Add explicit version bounds for all dependencies in `spago.yaml`
    --
    ...args: string  # Command-line arguments forwarded to the running script
]

# Compile and run the project's test suite.
export extern "spago test" [
    ...spago-build-common-flags
    --main(-m): string  # Test entry-point PureScript module (default `Test.Main`)
    --
    ...args: string  # Command-line arguments forwarded to the test runner
]

# Bundle the compiled PureScript project into a single file via esbuild.
export extern "spago bundle" [
    ...spago-build-common-flags
    --minify  # Minify the generated JavaScript bundle
    --source-maps  # Emit a `.map` source map alongside the bundle
    --module: string  # Entry-point PureScript module to bundle (default `Main`)
    --bundle-type: string@$SPAGO_BUNDLE_TYPES  # Bundle format (`app` invokes `main`, `module` re-exports)
    --outfile: path  # Destination file path for the bundle (default `./index.js`)
    --platform: string@$SPAGO_PLATFORMS  # Target execution platform (`browser` or `node`)
    --bundler-args*: string  # Extra arguments forwarded directly to esbuild
    --force  # Overwrite target bundle file even if not originally created by Spago
    --ensure-ranges  # Add explicit version bounds for all dependencies in `spago.yaml`
]

# List all source file globs for the project and its transitive dependencies.
export extern "spago sources" [
    --json  # Format the list of source globs as JSON
]

# Start an interactive PureScript REPL (`purs repl`) loaded with project sources.
export extern "spago repl" [
    --purs-args*: string  # Extra arguments forwarded to `purs repl`
    --backend-args*: string  # Extra arguments forwarded to an alternative backend
]

# Publish the selected package to the PureScript Registry.
export extern "spago publish" [
]

# Upgrade the workspace to the latest package set or solver dependency bounds.
export extern "spago upgrade" [
    --package-set: string  # Specific Registry package set version to upgrade to
]

# Generate documentation for the project and its dependencies.
export extern "spago docs" [
    --format(-f): string@$SPAGO_DOC_FORMATS  # Documentation output format
    --open(-o)  # Open generated HTML documentation in the default browser
    --deps-only  # Build documentation for dependencies only
]

# Authenticate as package owner via SSH public key for Registry operations.
export extern "spago auth" [
    -i: path  # Path to the SSH public key used to authenticate package ownership
]

# Query and interact with the PureScript Registry.
export extern "spago registry" [
]

# Search for package names in the PureScript Registry.
export extern "spago registry search" [
    --json  # Format search results as JSON
    package: string  # Search query or package substring
]

# Query the PureScript Registry for package metadata and published versions.
export extern "spago registry info" [
    --json  # Format package info as JSON
    package: spago-any-pkg  # Registry package name to inspect
]

# List available PureScript Registry package sets.
export extern "spago registry package-sets" [
    --json  # Format package sets list as JSON
    --latest  # Only show the latest package set for each PureScript compiler release
]

# Transfer a Registry package you own to a new Git repository location.
export extern "spago registry transfer" [
    -i: path  # Path to the SSH private key used to sign the transfer operation
]

# Generate module or package dependency graphs.
export extern "spago graph" [
]

# Generate a dependency graph of the project's PureScript modules.
export extern "spago graph modules" [
    --dot  # Format the module graph in GraphViz DOT notation
    --json  # Format the module graph as JSON
    --topo  # Output modules sorted topologically
]

# Generate a dependency graph of the project's PureScript packages.
export extern "spago graph packages" [
    --dot  # Format the package graph in GraphViz DOT notation
    --json  # Format the package graph as JSON
    --topo  # Output packages sorted topologically
]

# List packages, dependencies, or Spago cache paths.
export extern "spago ls" [
]

# List direct or transitive dependencies of the selected project.
export extern "spago ls deps" [
    --json  # Format dependency list as JSON
    --transitive  # Include all transitive dependencies
    --pure  # Read strictly from existing `spago.lock`
]

# List all packages available in the workspace's local package set.
export extern "spago ls packages" [
    --json  # Format package set table as JSON
    --pure  # Read strictly from existing `spago.lock`
]

# List global cache, Registry, and workspace paths used by Spago.
export extern "spago ls paths" [
    --json  # Format paths output as JSON
]
