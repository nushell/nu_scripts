# Completions for Fortran Package Manager (`fpm`), modeled from `fortran-lang/fpm`
# `src/fpm_command_line.f90` (v0.12.0).

const FPM_PROFILES = {
    release: "Optimized release build profile"
    debug: "Debug symbols and runtime bounds/check flags"
}

const FPM_COMPILERS = {
    gfortran: "GNU Fortran compiler"
    ifx: "Intel LLVM Fortran compiler"
    ifort: "Intel Classic Fortran compiler"
    flang: "LLVM Flang Fortran compiler"
    "flang-new": "LLVM Flang compiler driver"
    nvfortran: "NVIDIA HPC SDK Fortran compiler"
    lfortran: "LFortran LLVM compiler"
    caf: "OpenCoarrays Coarray Fortran wrapper"
    nagfor: "NAG Fortran compiler"
    crayftn: "Cray Fortran compiler"
}

const FPM_C_COMPILERS = {
    gcc: "GNU C compiler"
    clang: "LLVM Clang C compiler"
    icx: "Intel LLVM C compiler"
    nvc: "NVIDIA HPC C compiler"
    cl: "Microsoft Visual C compiler"
}

const FPM_CXX_COMPILERS = {
    "g++": "GNU C++ compiler"
    "clang++": "LLVM Clang C++ compiler"
    icpx: "Intel LLVM C++ compiler"
    "nvc++": "NVIDIA HPC C++ compiler"
}

const FPM_ARCHIVERS = {
    ar: "Standard Unix archive utility"
    "llvm-ar": "LLVM archive utility"
    "gcc-ar": "GCC LTO-aware archive wrapper"
    lib: "Microsoft library manager"
}

const FPM_HELP_TOPICS = {
    fpm: "General fpm overview and environment variables"
    new: "Creating a new fpm project"
    build: "Compiling project libraries and executables"
    run: "Running project applications and examples"
    test: "Building and running unit tests"
    runner: "Using custom test and execution runners"
    install: "Installing built binaries, libraries, and modules"
    update: "Fetching and updating project dependencies"
    list: "Listing available fpm subcommands"
    clean: "Cleaning build directories and registry caches"
    publish: "Publishing package releases to the fpm registry"
    export: "Exporting package model and dependency metadata"
    help: "Displaying help pages"
    version: "Displaying fpm build and version metadata"
    manual: "Full manual concatenation for all fpm commands"
}

# Parse `fpm.toml` for package name, executables, examples, tests, dependencies, profiles, and features.
@refresh --watch [fpm.toml]
export def fpm-workspace []: nothing -> table<name: string, kind: string, description: string> {
    if not ("fpm.toml" | path exists) {
        return []
    }
    let doc = (try { open fpm.toml } catch { {} })
    mut rows = []
    let pkg_name = ($doc.name? | default "")
    if ($pkg_name | is-not-empty) {
        $rows = ($rows | append {name: $pkg_name, kind: "package", description: $"Package ($pkg_name)"})
    }
    let exes = ($doc.executable? | default [])
    for e in $exes {
        if ($e.name? | default "" | is-not-empty) {
            $rows = ($rows | append {name: $e.name, kind: "executable", description: $"Executable target (($e.'source-dir'? | default 'app'))"})
        }
    }
    if ($exes | is-empty) and ($pkg_name | is-not-empty) {
        $rows = ($rows | append {name: $pkg_name, kind: "executable", description: "Default package executable"})
    }
    for ex in ($doc.example? | default []) {
        if ($ex.name? | default "" | is-not-empty) {
            $rows = ($rows | append {name: $ex.name, kind: "example", description: $"Example target (($ex.'source-dir'? | default 'example'))"})
        }
    }
    for t in ($doc.test? | default []) {
        if ($t.name? | default "" | is-not-empty) {
            $rows = ($rows | append {name: $t.name, kind: "test", description: $"Test target (($t.'source-dir'? | default 'test'))"})
        }
    }
    for dep in (($doc.dependencies? | default {} | columns) ++ ($doc."dev-dependencies"? | default {} | columns) | uniq) {
        $rows = ($rows | append {name: $dep, kind: "dependency", description: "Declared dependency in fpm.toml"})
    }
    for prof in ($doc.profiles? | default {} | columns) {
        $rows = ($rows | append {name: $prof, kind: "profile", description: "Custom profile in fpm.toml"})
    }
    for feat in ($doc.features? | default {} | columns) {
        $rows = ($rows | append {name: $feat, kind: "feature", description: "Feature defined in fpm.toml"})
    }
    $rows
}

type fpm-profile-val = string@$FPM_PROFILES | string@fpm-workspace.name(kind: profile) | [custom: string]
type fpm-feature-val = string@fpm-workspace.name(kind: feature) | [custom: string]
type fpm-compiler-val = string@$FPM_COMPILERS | [custom: string]
type fpm-c-compiler-val = string@$FPM_C_COMPILERS | [custom: string]
type fpm-cxx-compiler-val = string@$FPM_CXX_COMPILERS | [custom: string]
type fpm-archiver-val = string@$FPM_ARCHIVERS | [custom: string]
type fpm-target-any = string@fpm-workspace.name(kind: executable) | string@fpm-workspace.name(kind: example) | string@fpm-workspace.name(kind: test) | [custom: string]

# Common fpm options shared across subcommands
type fpm-common-flags = (
    --directory(-C): directory@cwd                        # Change working directory before running fpm
    --verbose                                             # Enable verbose diagnostic output
    --help(-h)                                            # Show subcommand help and exit
    --version(-V)                                         # Show fpm version information and exit
)

# Compiler and build configuration options (`compiler_args` in `fpm_command_line.f90`)
type fpm-compiler-flags = (
    (
        --profile: fpm-profile-val                        # Select build profile (release, debug, or custom; mutually exclusive with --features)
        | --features: list<fpm-feature-val>               # Comma-separated feature set to enable (mutually exclusive with --profile)
    )?
    --no-prune                                            # Disable unused module tree pruning
    --compiler: fpm-compiler-val                          # Fortran compiler executable name or path
    --c-compiler: fpm-c-compiler-val                      # C compiler executable name or path
    --cxx-compiler: fpm-cxx-compiler-val                  # C++ compiler executable name or path
    --archiver: fpm-archiver-val                          # Static library archiver executable name or path
    --flag*: string                                       # Additional Fortran compiler flags
    --c-flag*: string                                     # Additional C compiler flags
    --cxx-flag*: string                                   # Additional C++ compiler flags
    --link-flag*: string                                  # Additional linker flags
    --build-dir: directory                                # Build output directory (default: build)
    --jobs(-j)?: int                                      # Number of parallel compilation threads
    --config-file: path                                   # Path to custom global fpm configuration file
)

# Target selection and runner options (`run_args` in `fpm_command_line.f90`)
type fpm-run-flags = (
    --target: list<fpm-target-any>                        # Target name(s) to build and run
    --list                                                # List matching targets without building or running them
    --runner?: string                                     # Prefix runner command to launch binaries under (e.g. mpiexec, gdb, valgrind)
    --runner-args: string                                 # Arguments passed directly to the runner command
)

# Fortran Package Manager and build system.
export extern fpm [
    --directory(-C): directory@cwd                        # Change working directory before running fpm
    --list                                                # List all fpm subcommands with brief summaries
    --verbose                                             # Enable verbose output
    --help(-h)                                            # Show help text and exit
    --version(-V)                                         # Show fpm version information and exit
]

# Create a new Fortran project directory from standard fpm layout templates.
@at-most-one [--full --bare]
@at-most-one [--full --src]
@at-most-one [--full --lib]
@at-most-one [--full --app]
@at-most-one [--full --test]
@at-most-one [--full --example]
@at-most-one [--bare --src]
@at-most-one [--bare --lib]
@at-most-one [--bare --app]
@at-most-one [--bare --test]
@at-most-one [--bare --example]
export extern "fpm new" [
    ...fpm-common-flags
    --src                                                 # Generate library sources directory `src/`
    --lib                                                 # Generate library sources directory (alias for --src)
    --app                                                 # Generate executable application directory `app/`
    --test                                                # Generate unit test directory `test/`
    --example                                             # Generate example programs directory `example/`
    --backfill                                            # Populate missing directories in an existing project
    --full                                                # Generate full layout (`src/`, `app/`, `test/`, `example/`)
    --bare                                                # Generate minimal `fpm.toml` manifest only
    name?: string                                         # New project directory and package name (optional only with --backfill)
]

# Compile package library, executables, and optional tests.
export extern "fpm build" [
    ...fpm-common-flags
    ...fpm-compiler-flags
    --list                                                # List all build targets without compiling
    --show-model                                          # Print the resolved internal package model
    --dump?: path                                         # Dump resolved package model TOML to file (default: fpm_model.toml)
    --tests                                               # Also compile test executables
]

# Build and run package executables or example programs.
export extern "fpm run" [
    ...fpm-common-flags
    ...fpm-compiler-flags
    ...fpm-run-flags
    --all                                                 # Run all matching executables or examples
    --example                                             # Run `[[example]]` targets instead of `[[executable]]` targets
    ...targets: string@fpm-workspace.name(kind: executable) | string@fpm-workspace.name(kind: example) | string  # Target binary or example names to run
    --
    ...args: string                                       # Command-line arguments passed to the target executable
]

# Build and execute Fortran project tests.
export extern "fpm test" [
    ...fpm-common-flags
    ...fpm-compiler-flags
    ...fpm-run-flags
    ...targets: string@fpm-workspace.name(kind: test) | string  # Specific `[[test]]` target names to run
    --
    ...args: string                                       # Command-line arguments passed to the test binaries
]

# Install compiled Fortran executables, libraries, and `.mod` files.
export extern "fpm install" [
    ...fpm-common-flags
    ...fpm-compiler-flags
    --no-rebuild                                          # Install existing build artifacts without rebuilding
    --prefix: directory                                   # Installation prefix directory
    --list                                                # List installable targets without installing
    --test                                                # Also build and install test binaries
    --libdir: directory                                   # Library installation subdirectory under prefix (default: lib)
    --bindir: directory                                   # Binary installation subdirectory under prefix (default: bin)
    --testdir: directory                                  # Test installation subdirectory under prefix (default: test)
    --includedir: directory                               # Module/header installation subdirectory under prefix (default: include)
]

# Fetch and update project dependencies declared in `fpm.toml`.
export extern "fpm update" [
    ...fpm-common-flags
    --fetch-only                                          # Download dependencies without resolving full project tree
    --clean                                               # Remove previously cached dependency checkouts before updating
    --dump?: path                                         # Dump resolved dependency manifest to file (default: fpm_dependencies.toml)
    --config-file: path                                   # Path to custom global fpm configuration file
    ...packages: string@fpm-workspace.name(kind: dependency) | string  # Specific dependency names to update
]

# List available fpm subcommands.
export extern "fpm list" [
    ...fpm-common-flags
    --list                                                # Include detailed subcommand option synopses
]

# Delete build artifacts and optional dependency or registry caches.
@at-most-one [--skip --test]
@at-most-one [--skip --apps]
@at-most-one [--skip --examples]
@at-most-one [--all --test]
@at-most-one [--all --apps]
@at-most-one [--all --examples]
export extern "fpm clean" [
    ...fpm-common-flags
    ...fpm-compiler-flags
    (
        --skip                                            # Clean build directory without prompting, keeping dependencies
        | --all                                           # Clean entire build directory including dependencies without prompting
    )?
    --registry-cache                                      # Delete downloaded fpm registry cache
    --registry                                            # Clean registry cache (shorthand)
    --cache                                               # Clean cached package archives
    --test                                                # Clean only compiled test executables
    --apps                                                # Clean only compiled application executables
    --examples                                            # Clean only compiled example executables
]

# Export resolved manifest, build model, and dependency metadata files.
export extern "fpm export" [
    ...fpm-common-flags
    ...fpm-compiler-flags
    --manifest: path                                      # Write resolved package manifest to file
    --model: path                                         # Write resolved build model to file
    --dependencies: path                                  # Write resolved dependency lock data to file
]

# Publish the current package release to an fpm package registry.
export extern "fpm publish" [
    ...fpm-common-flags
    ...fpm-compiler-flags
    --show-package-version                                # Print package version without uploading
    --show-upload-data                                    # Print upload metadata archive details without publishing
    --dry-run                                             # Validate and stage release locally without uploading
    --token: string                                       # Registry authentication token
    --list                                                # List buildable targets during pre-publish validation
    --show-model                                          # Show package model during pre-publish validation
    --tests                                               # Build tests during pre-publish check
]

# Show documentation for fpm subcommands and manual topics.
export extern "fpm help" [
    ...fpm-common-flags
    ...topics: string@$FPM_HELP_TOPICS                    # Help or manual topic names
]
