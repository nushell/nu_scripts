# Completions for Ada Alire (`alr`), modeled from `alire-project/alire`
# `src/alr/alr-commands*.ads` and `.adb` (Alire 2.0).

const ALR_COLORS = {
    always: "Always emit ANSI colors"
    auto: "Emit ANSI colors only when attached to a TTY"
    never: "Disable ANSI colors"
}

const ALR_FORMATS = {
    json: "Structured JSON output (implies -n and -q)"
    toml: "Structured TOML output (implies -n and -q)"
    yaml: "Structured YAML output (implies -n and -q)"
}

const ALR_STOP_STAGES = {
    fetch: "Stop after fetching crate dependencies"
    post-fetch: "Stop after running post-fetch action hooks"
    generation: "Stop after generating crate config and project files"
    build: "Run through full compilation (default)"
}

const ALR_PROFILES = {
    release: "Optimized release build profile"
    validation: "Checks, assertions, and optimizations enabled"
    development: "Debug symbols and all runtime checks enabled"
}

const ALR_ACTION_CMD_OR_MOMENT = {
    list: "List actions declared in the workspace"
    run: "Run a named or lifecycle action"
    trigger: "Manually trigger an action hook"
    post-fetch: "Trigger post-fetch lifecycle actions"
    pre-build: "Trigger pre-build lifecycle actions"
    post-build: "Trigger post-build lifecycle actions"
    test: "Trigger test lifecycle actions"
}

const ALR_DEPENDENTS = {
    direct: "Show only direct reverse dependencies"
    shortest: "Show shortest dependency chain from each dependent"
    all: "Show all transitive reverse dependency paths"
}

const ALR_TOOLCHAINS = {
    gnat_native: "Native GNAT Ada compiler toolchain"
    gnat_arm_elf: "Bare-metal ARM ELF GNAT cross-compiler"
    gnat_riscv64_elf: "Bare-metal RISC-V 64 ELF GNAT cross-compiler"
    gnat_avr_elf: "Bare-metal AVR ELF GNAT cross-compiler"
    gnat_xtensa_esp32_elf: "ESP32 Xtensa GNAT cross-compiler"
    gnat_external: "System/externally installed GNAT compiler"
    gprbuild: "AdaCore GPRbuild multi-language project builder"
}

const ALR_SETTINGS_KEYS = {
    "cache.dir": "Directory where downloaded releases are cached"
    "dependencies.dir": "Directory where shared dependencies are stored"
    "editor.cmd": "Command template launched by `alr edit`"
    "index.auto_community": "Automatically configure the community index"
    "solver.autopin": "Automatically pin resolved versions"
    "toolchain.assistant": "Run interactive toolchain assistant when unset"
    "toolchain.use.gnat": "Selected GNAT compiler crate"
    "toolchain.use.gprbuild": "Selected GPRbuild crate"
    "user.email": "Author/maintainer email for `alr init` and `alr publish`"
    "user.github_login": "GitHub username for `alr init` and `alr publish`"
    "user.name": "Author/maintainer full name"
    "warning.caret": "Treat caret/tilde pin warnings as errors or info"
    "warning.old_index": "Warn when community index format is outdated"
}

# Read `alire.toml` for crate name, executables, `[[depends-on]]`, `[[pins]]`, and `[[actions]]`.
@refresh --watch [alire.toml]
export def alr-workspace []: nothing -> table<name: string, kind: string, description: string> {
    if not ("alire.toml" | path exists) {
        return []
    }
    let doc = (try { open alire.toml } catch { {} })
    mut rows = []
    let crate_name = ($doc.name? | default "")
    if ($crate_name | is-not-empty) {
        let desc = ($doc.description? | default $"Root crate ($crate_name)")
        $rows = ($rows | append {name: $crate_name, kind: "crate", description: $desc})
    }
    for exe in ($doc.executables? | default []) {
        $rows = ($rows | append {name: $exe, kind: "executable", description: "Workspace executable in alire.toml"})
    }
    for dep_tbl in ($doc."depends-on"? | default []) {
        for col in ($dep_tbl | columns) {
            let ver = ($dep_tbl | get $col | into string)
            $rows = ($rows | append {name: $col, kind: "dependency", description: $"Dependency (($ver))"})
        }
    }
    for pin_tbl in ($doc.pins? | default []) {
        for col in ($pin_tbl | columns) {
            $rows = ($rows | append {name: $col, kind: "pin", description: "Pinned dependency in alire.toml"})
        }
    }
    for act in ($doc.actions? | default []) {
        let act_type = ($act.type? | default "")
        let act_name = ($act.name? | default "")
        if ($act_name | is-not-empty) {
            $rows = ($rows | append {name: $act_name, kind: "action", description: $"Action (($act_type | default 'custom'))"})
        } else if ($act_type | is-not-empty) {
            $rows = ($rows | append {name: $act_type, kind: "action", description: $"Lifecycle action (($act_type))"})
        }
    }
    $rows | uniq-by name kind
}

type alr-crate-or-wildcard = string@alr-workspace.name(kind: crate) | string@alr-workspace.name(kind: dependency) | string@["*"] | [custom: string]
type alr-crate-profile = [crate: alr-crate-or-wildcard "=" profile: string@$ALR_PROFILES]

# Ada LIbrary REpository (`alr`) package manager and toolchain driver.
@global
@example "Display top-level help and list all available commands" "alr help"
@example "Display help for a specific subcommand" "alr help <subcommand>"
@example "Show the rules for how crate names and versions must be formatted" "alr help identifiers"
@example "Display version" "alr --version"
@example "Add a dependency to the project" "alr add <crate>"
export extern alr [
    --config(-c): directory                               # Override Alire configuration folder path (legacy alias for --settings)
    --settings(-s): directory                             # Override Alire settings and cache directory location
    --chdir(-C): directory@cwd                            # Change working directory before executing command
    --force(-f)                                           # Keep going after recoverable situations
    --help(-h)                                            # Display command help
    --non-interactive(-n)                                 # Assume default answers for all interactive prompts
    --format?: string@$ALR_FORMATS                        # Emit structured output for tables (json, toml, yaml)
    (--color[=]: string@$ALR_COLORS | --no-color)?        # Configure ANSI color output
    --no-tty                                              # Disable terminal control characters in output
    --prefer-oldest                                       # Prefer oldest compatible versions during dependency resolution
    (--quiet(-q) | --verbose(-v)*)?                       # Limit output to errors (-q) or increase verbosity (-v, -vv)
    --debug(-d)?: string                                  # Enable debug log messages (optionally filtered by channel)
    --version                                             # Display Alire version and exit
]

# List or manually trigger crate action hooks.
export extern "alr action" [
    --recursive(-r)                                       # List or trigger actions across dependencies too
    action?: string@$ALR_ACTION_CMD_OR_MOMENT | string@alr-workspace.name(kind: action) | string  # Sub-operation (list, run, trigger), moment, or action name
    target?: string@alr-workspace.name(kind: action) | string@$ALR_ACTION_CMD_OR_MOMENT | string  # Target action name or moment when using run/trigger
]

# Build the library or executables of the current Ada crate.
@example "Compile the project" "alr build <--release_--development_--validation>"
export extern "alr build" [
    (
        --release                                         # Set root crate build profile to Release
        | --validation                                    # Set root crate build profile to Validation
        | --development                                   # Set root crate build profile to Development (default)
    )?
    --stop-after: string@$ALR_STOP_STAGES                 # Stop build pipeline after the specified stage
    --profiles: list<alr-crate-profile>                   # Comma-separated `<crate>=<profile>` or `*=<profile>` overrides
    --
    ...gprbuild_args: string                              # Extra switches forwarded directly to gprbuild
]

# Inspect and manage Alire's download and release caches.
export extern "alr cache" []

# Clean generated build artifacts, downloaded caches, or temporary files.
export extern "alr clean" [
    --cache                                               # Delete cached release downloads
    --temp                                                # Delete dangling temporary files
    --
    ...gprclean_args: string                              # Extra switches forwarded directly to gprclean
]

# Manage local or global Alire settings (legacy alias for `alr settings`).
export extern "alr config" [
    (--global | --local)?                                 # Operate on global or workspace-local configuration
    (--list | --get | --set | --unset)?                   # List, read, write, or delete a configuration key
    --show-origin                                         # Show where each listed setting value originates
    --builtin                                             # Restrict operation to built-in Alire settings
    --builtins-doc                                        # Print Markdown documentation for all built-in settings
    key?: string@$ALR_SETTINGS_KEYS | string              # Setting key name or regular expression
    value?: string                                        # New value when using --set
]

# Start the configured code editor with the Alire build environment loaded.
export extern "alr edit" [
    --project: path                                       # Select specific `.gpr` project file when crate defines several
    --select-editor                                       # Launch interactive editor selector
]

# Execute an arbitrary command inside the Alire build environment.
export extern "alr exec" [
    -P?: int                                              # Append `-P <project_file>` to the executed command switches
    --
    ...command: string@command                            # Executable and arguments to run in project context
]

# Execute an arbitrary command inside the Alire build environment (without `--` separator).
export extern "alr exec" [
    -P?: int                                              # Append `-P <project_file>` to the executed command switches
    ...command: string@command                            # Executable and arguments to run in project context
]

# Fetch and deploy a published crate release into a directory.
export extern "alr get" [
    --build(-b)                                           # Compile crate immediately after downloading
    --dirname                                             # Print deployment folder name
    --only(-o)                                            # Retrieve requested crate only, without dependencies
    crate?: string                                        # Crate milestone or version constraint (e.g. `hello^1.0`)
]

# Manage crate catalog indexes used by the current Alire configuration.
@requires [--add] [--name]
export extern "alr index" [
    --add: string                                         # Add a crate index from URL or local path (requires --name)
    --name: string                                        # User-assigned identifier for the added index
    --before: string                                      # Insert index with priority ahead of named index
    --del: string                                         # Remove a configured index by name
    --list                                                # List configured indexes (default)
    --update-all                                          # Pull latest updates for all configured git indexes
    --reset-community                                     # Add or reset the official community index
    --check                                               # Run diagnostic validation on index manifests
]

# Initialize a new Ada binary or library crate.
@example "Create a binary or library project" "alr init <--bin_--lib> <project_name>"
export extern "alr init" [
    (
        --bin                                             # Create an executable binary crate
        | --lib                                           # Create a reusable library crate
    )
    --in-place                                            # Create Alire files directly in the current directory
    --no-skel                                             # Do not generate sample `.gpr` and Ada skeleton source files
    --no-test                                             # Do not generate a companion test crate skeleton
    --github[=]: bool                                     # Generate README and GitHub Actions workflow templates
    crate: string                                         # Valid Ada crate identifier for the new project
]

# Install compiled crates into a persistent binary/library prefix.
export extern "alr install" [
    --prefix: directory                                   # Target installation prefix directory (default: ~/.alire)
    --info                                                # Display status and installed crates in the prefix
    ...crates: string                                     # Crate milestones to build and install
]

# Pin workspace dependencies to exact versions, local paths, or git commits.
export extern "alr pin" [
    --all                                                 # Pin the complete current dependency solution
    --unpin                                               # Remove an existing pin for a dependency
    --use: string                                         # Pin dependency to a local directory or git repository URL
    --commit: string                                      # Exact git commit hash to pin in repository
    --branch: string                                      # Git branch to track in repository
    --subdir: path                                        # Relative path to nested crate inside git repository
    crate?: string@alr-workspace.name(kind: dependency) | string@alr-workspace.name(kind: pin) | string  # Crate name or `crate=version`
]

# Print environment variable exports needed for building outside `alr`.
export extern "alr printenv" [
    (
        --unix                                            # Emit POSIX Bourne/bash `export VAR="val"` syntax (default)
        | --powershell                                    # Emit Windows PowerShell `$env:VAR = "val"` syntax
        | --wincmd                                        # Emit Windows `cmd.exe` `SET VAR=val` syntax
        | --cmd                                           # Alias for Windows CMD environment export format
    )?
    --details                                             # Print origin details for each exported variable
    --last-build[=]: bool                                 # Use profiles from the last build instead of manifest defaults
]

# Assist with packaging and submitting a crate release to an Alire index.
export extern "alr publish" [
    --tar                                                 # Create and publish a source tarball from a local directory
    --manifest: path                                      # Use a manifest file other than `./alire.toml`
    --skip-build                                          # Skip the verification build step
    (
        --skip-submit                                     # Generate index manifest without opening an online pull request
        | --for-private-index                             # Skip community-specific checks and online PR submission
    )?
    --cancel: int                                         # Close an open community index pull request by number
    --reason: string                                      # Message explaining why a pull request is being cancelled
    --request-review: int                                 # Mark draft PR ready and request review by PR number
    --status                                              # Check status of the crate's latest community index PR
    --trusted-sites                                       # Print list of trusted git hosting domains
    url?: string                                          # Source archive or git origin URL
    commit?: string                                       # Commit reference in remote git repository
]

# Build and launch an executable produced by the current crate.
export extern "alr run" [
    --list                                                # List executables declared by the current crate
    --args(-a): string                                    # POSIX-quoted argument string passed to the executable
    --skip-build(-s)                                      # Launch existing binary without running `alr build` first
    executable?: string@alr-workspace.name(kind: executable) | string  # Executable target name to run
]

# Search configured indexes for crate names, properties, and releases.
export extern "alr search" [
    --crates                                              # Restrict search and output to crate names and descriptions
    --external                                            # Include externally provided system packages in results
    --external-detect                                     # Probe host OS for externally installed packages
    --full                                                # Show all release versions instead of newest only
    --list                                                # List all available crates/releases without a search query
    --solve                                               # Check dependency solvability for listed releases
    term?: string                                         # Substring or keyword to search for
]

# Download and replace the `alr` executable with a newer release.
export extern "alr self-update" [
    --location: path                                      # Destination path for the updated `alr` binary
    --nightly                                             # Install the latest nightly build instead of stable
    --release: string                                     # Specific Alire semantic version tag to download
]

# Print environment setup commands (alias for `alr printenv`).
export extern "alr setenv" [
    (
        --unix                                            # Emit POSIX shell export statements
        | --powershell                                    # Emit PowerShell environment assignments
        | --wincmd                                        # Emit Windows CMD `SET` statements
        | --cmd                                           # Alias for Windows CMD export statements
    )?
    --details                                             # Show variable origin details
]

# List, read, modify, or unset workspace or global Alire settings.
export extern "alr settings" [
    (--global | --local)?                                 # Target global user config or local crate workspace settings
    (--list | --get | --set | --unset)?                   # Operation to perform on settings
    --show-origin                                         # Display config scope origin in `--list`
    --builtin                                             # Operate only on built-in Alire setting keys
    --builtins-doc                                        # Print Markdown reference of built-in settings
    key?: string@$ALR_SETTINGS_KEYS | string              # Setting key name (or regex filter with `--list`)
    value?: string                                        # Value to assign when `--set` is specified
]

# Display metadata, dependencies, externals, or reverse dependents of a crate.
export extern "alr show" [
    --tree                                                # Display full resolved dependency tree
    --graph                                               # Render ASCII dependency graph
    --dependents[=]: string@$ALR_DEPENDENTS               # Show reverse dependent crates (direct, shortest, all)
    --detail                                              # Show detailed dependency constraints and properties
    --solve                                               # Run solver and report complete dependency solution
    --external                                            # Show external package definitions for the crate
    --external-detect                                     # Detect host-installed external packages for the crate
    --system                                              # Filter metadata to current host platform/environment
    --jekyll                                              # Render crate summary in Jekyll web catalog format
    --nested                                              # Display nested sub-crates inside the workspace
    crate?: string@alr-workspace.name(kind: crate) | string@alr-workspace.name(kind: dependency) | string  # Crate or milestone to inspect
]

# Build and run crate test suites or test runners.
export extern "alr test" [
    --jobs(-j): int                                       # Maximum parallel test jobs (0 uses CPU count)
    --id: string                                          # Select a specific test runner by identifier
    --here                                                # Do not search parent folders for an enclosing test crate
    --legacy                                              # Force running legacy `[[actions]]` test hooks
    --list                                                # List matching tests without running them
    --build-only                                          # Stop immediately after compiling test binaries
    --build-arg(-B)*: string                              # Extra switch forwarded to GPRbuild
    ...tests: string                                      # Optional test name filters or crate arguments
]

# Configure, install, or select preferred GNAT and GPRbuild toolchains.
export extern "alr toolchain" [
    --select                                              # Select preferred toolchain releases or run interactive assistant
    --install: string@$ALR_TOOLCHAINS | string            # Download and install a toolchain crate milestone
    --uninstall: string@$ALR_TOOLCHAINS | string          # Remove an installed toolchain crate
    (
        --assistant                                       # Launch interactive toolchain selection assistant
        | --disable-assistant                             # Disable automatic interactive selection assistant
    )?
    --local                                               # Store toolchain configuration in the local workspace
    ...releases: string@$ALR_TOOLCHAINS | string          # Toolchain milestones (e.g. `gnat_native^14`, `gprbuild`)
]

# Update workspace dependencies to newer compatible releases.
export extern "alr update" [
    --online                                              # Refresh remote indexes before solving dependency updates
    ...crates: string@alr-workspace.name(kind: dependency) | string  # Specific dependencies to update (all if omitted)
]

# Display Alire version, platform, index, and environment diagnostics.
export extern "alr version" []

# Watch workspace sources and rebuild or re-run automatically on changes.
export extern "alr watch" [
    ...args: string                                       # Optional watch target or build arguments
]

# Add, remove, pin, or inspect crate dependencies in `alire.toml`.
export extern "alr with" [
    (
        --del                                             # Remove specified dependencies from `alire.toml`
        | --from                                          # Import dependencies from `with` clauses in `.gpr` files
    )?
    --use: string                                         # Pin added dependency to local path or git URL
    --commit: string                                      # Pin git dependency to a specific commit reference
    --branch: string                                      # Track a specific git branch for `--use` repository
    --subdir: path                                        # Relative subdirectory of crate inside `--use` repository
    --graph                                               # Print ASCII dependency graph
    --Graph                                               # Print ASCII dependency graph (capitalized alias)
    --solve                                               # Print complete resolved dependency solution
    --tree                                                # Print hierarchical dependency tree
    --versions                                            # Compare pinned/solved versions against latest available
    ...crates: string@alr-workspace.name(kind: dependency) | string  # Dependency specs, crate names, or `.gpr` paths (with `--from`)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
