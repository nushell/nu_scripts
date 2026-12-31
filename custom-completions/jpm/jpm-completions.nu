# Completions for jpm, the Janet Project Manager and native/bytecode build tool.
#
# Modeled directly from jpm/jpm/cli.janet (argpeg `=`-attached long flags and
# shorthand-mapping `-vlsnut`), jpm/jpm/config.janet, and jpm/jpm/commands.janet.

const JPM_OPT_LEVELS = {
    "0": "No C/C++ compiler optimization (-O0)"
    "1": "Basic C/C++ compiler optimization (-O1)"
    "2": "Standard release C/C++ optimization (-O2)"
    "3": "Aggressive C/C++ compiler optimization (-O3)"
}

const JPM_BUILD_TYPES = {
    release: "Optimized release build preset"
    debug: "Unoptimized debug build with symbols"
    develop: "Development build with debug symbols and optimizations"
}

const JPM_HELP_TOPICS = {
    build: "Build all artifacts declared in project.janet"
    clean: "Remove generated build/ artifacts and temp files"
    install: "Install project or remote/local bundles"
    uninstall: "Uninstall installed Janet packages"
    test: "Run tests in test/ directory"
    deps: "Install all dependencies declared in project.janet"
    run: "Run a phony task/rule defined in project.janet"
    rules: "List all build rules in project.janet"
    tasks: "List all phony task rules in project.janet"
    rule-tree: "Print dependency DAG of build rules"
    quickbin: "Compile a Janet script with main into standalone binary"
    debug-repl: "Open REPL with project.janet build rules loaded"
    repl: "Open Janet REPL in project module environment"
    exec: "Run arbitrary command in jpm tree environment"
    janet: "Run janet interpreter in jpm tree environment"
    show-paths: "Display resolved installation and build paths"
    show-config: "Display full active jpm configuration dictionary"
    save-config: "Write active jpm configuration to file"
    configure: "Save project configuration options to options.janet"
    list-installed: "List packages installed in active jpm tree"
    list-pkgs: "List available packages in pkglist registry"
    update-pkgs: "Update remote package listing bundle"
    update-installed: "Upgrade all installed packages in active tree"
    clear-cache: "Delete git repository download cache"
    clear-manifest: "Delete installation manifest records"
    make-lockfile: "Write lockfile.jdn from currently installed packages"
    load-lockfile: "Install exact package versions from lockfile.jdn"
    new-project: "Scaffold a new pure-Janet library/app project"
    new-c-project: "Scaffold a new Janet C native-module project"
    new-exe-project: "Scaffold a new standalone executable Janet project"
}

# Parse phony tasks and rule targets declared in local project.janet.
@refresh --watch [project.janet]
def jpm-rules []: nothing -> table<value: string, description: string, kind: string> {
    try {
        if ("project.janet" | path exists) {
            let raw = (open --raw project.janet)
            let phonies = (
                $raw
                | parse --regex '\(\s*phony\s+"(?<value>[^"]+)"'
                | each {|r| {value: $r.value, description: "Phony task (project.janet)", kind: "task"} }
            )
            let rules = (
                $raw
                | parse --regex '\(\s*rule\s+"(?<value>[^"]+)"'
                | each {|r| {value: $r.value, description: "Build target rule (project.janet)", kind: "rule"} }
            )
            let built = [
                {value: "build", description: "Built-in build rule", kind: "task"}
                {value: "clean", description: "Built-in clean rule", kind: "task"}
                {value: "install", description: "Built-in install rule", kind: "task"}
                {value: "test", description: "Built-in test rule", kind: "task"}
            ]
            ($phonies ++ $rules ++ $built) | uniq-by value
        } else { [] }
    } catch { [] }
}

# Global jpm configuration switches (cli.janet parses `--key=val` or boolean `--key` / `-vlsnut`).
type jpm-config-flags = (
    --verbose(-v)                                                           # Verbose output and compiler warning flags
    --local(-l)                                                             # Use project-local ./jpm_tree package directory
    --silent(-s)                                                            # Quiet subprocess and build status output
    --nocolor(-n)                                                           # Disable ANSI colors in debug REPL
    --update-pkgs(-u)                                                       # Refresh package listing before running command
    --test(-t)                                                              # Run package test suites during installation
    --offline                                                               # Do not fetch remote git repositories
    --auto-shebang                                                          # Add shebang header to installed Janet scripts
    --no-core                                                               # Omit core library in static binary builds
    --is-msvc                                                               # Use MSVC compiler flag conventions
    --use-batch-shell                                                       # Use cmd.exe batch shell rules on Windows
    --tree=: directory                                               # Install and resolve modules in custom tree dir
    --binpath=: directory                                            # Directory to install executables and scripts
    --libpath=: directory                                            # Directory containing libjanet static/shared libs
    --headerpath=: directory                                         # Directory containing janet.h C headers
    --modpath=: directory                                            # Directory tree where Janet modules are installed
    --manpath=: directory                                            # Directory where manpages are installed
    --buildpath=: directory                                          # Output directory for intermediate build files
    --dest-dir=: directory                                           # Staging prefix prepended to installed paths
    --config-file=: path                                            # Load jpm configuration dictionary from file
    --pkglist=: string | path                                # Package listing repo URL or local path
    --optimize=: string@$JPM_OPT_LEVELS                            # Default C/C++ optimization level (0..3)
    --build-type=: string@$JPM_BUILD_TYPES                          # Build configuration preset (release/debug/develop)
    --workers=: int                                                # Number of parallel build worker processes
    --janet=: string@command                                         # Janet interpreter executable to spawn
    --cc=: string@command                                       # C compiler executable for native modules
    --c++=: string@command                                      # C++ compiler executable for native modules
    --cc-link=: string@command                                    # C linker executable for native modules
    --c++-link=: string@command                                   # C++ linker executable for native modules
    --ar=: string@command                                       # Static library archiver executable
    --gitpath=: string@command                                       # Git executable used by jpm
    --tarpath=: string@command                                       # Tar executable used by jpm
    --curlpath=: string@command                                      # Curl executable used by jpm
    --cflags=: list<string>                                        # Comma-separated extra C compiler flags
    --cppflags=: list<string>                                      # Comma-separated extra C++ compiler flags
    --ldflags=: list<string>                                       # Comma-separated OS library linker flags
    --lflags=: list<string>                                        # Comma-separated extra linker flags
)

# Janet Project Manager for building native/bytecode projects and managing packages.
@global
export extern jpm [
    ...jpm-config-flags
]

# Build all native, script, and image targets declared in project.janet.
export extern "jpm build" [
]

# Delete build/ directory and generated artifacts.
export extern "jpm clean" [
]

# Print jpm command and option help.
export extern "jpm help" [
]

# Install current project or named remote/git/local Janet packages.
export extern "jpm install" [
    ...repos: path | string                                                 # Package names, git URLs, or local directories
]

# Uninstall installed Janet packages (or current project if none given).
export extern "jpm uninstall" [
    ...pkgs: string                                                         # Installed package names to remove
]

# Run all test scripts in the project's test/ directory.
export extern "jpm test" [
    ...files: path                                                          # Optional specific test files to run
]

# Install all dependencies declared in project.janet.
export extern "jpm deps" [
]

# Launch a debug REPL with project.janet rules and jpm environment loaded.
export extern "jpm debug-repl" [
]

# Launch a Janet REPL configured with the active jpm module tree.
export extern "jpm repl" [
]

# Run a phony task or build target rule from project.janet.
export extern "jpm run" [
    (...rules: string@jpm-rules | string)+                                  # Rule or phony task names in project.janet
]

# List all build rules currently registered in project.janet.
export extern "jpm rules" [
]

# List all phony task names defined in project.janet.
export extern "jpm tasks" [
]

# Print the dependency tree of build rules in project.janet.
export extern "jpm rule-tree" [
    root?: string@jpm-rules | string                                        # Optional root rule to inspect
    depth?: int                                                             # Optional maximum tree depth
]

# Display resolved installation, header, library, and module paths.
export extern "jpm show-paths" [
]

# Print the full resolved jpm configuration dictionary.
export extern "jpm show-config" [
]

# Save the active jpm configuration dictionary to a file.
export extern "jpm save-config" [
    path: path                                                              # Output configuration file (.jdn / .janet)
]

# Save current CLI configuration overrides into ./options.janet.
export extern "jpm configure" [
]

# List all packages installed in the active jpm module tree.
export extern "jpm list-installed" [
    search?: string                                                         # Optional substring filter
]

# List all packages registered in the package listing bundle.
export extern "jpm list-pkgs" [
    search?: string                                                         # Optional substring filter
]

# Clear jpm's cached git repository clones.
export extern "jpm clear-cache" [
]

# Clear all package installation manifests in the active tree.
export extern "jpm clear-manifest" [
]

# Update the local package listing bundle from upstream.
export extern "jpm update-pkgs" [
]

# Reinstall and upgrade all installed packages in the active tree.
export extern "jpm update-installed" [
]

# Generate a lockfile (default lockfile.jdn) from installed package manifests.
export extern "jpm make-lockfile" [
    filename?: path                                                         # Output lockfile path (default lockfile.jdn)
]

# Install exact package revisions recorded in a lockfile (default lockfile.jdn).
export extern "jpm load-lockfile" [
    filename?: path                                                         # Input lockfile path (default lockfile.jdn)
]

# Compile a Janet script with a main function into a standalone native executable.
export extern "jpm quickbin" [
    entry: path                                                             # Entry Janet source file defining (main ...)
    output: path                                                            # Destination executable file path
]

# Execute an external command with jpm's PATH, JANET_PATH, and tree env configured.
export extern "jpm exec" [
    ...command: string@command                                              # Command and arguments to run
]

# Invoke the configured Janet interpreter inside the active jpm tree environment.
export extern "jpm janet" [
    ...args: string@(argv-of janet)                                         # Arguments forwarded to janet
]

# Scaffold a new pure-Janet project directory.
export extern "jpm new-project" [
    name: string                                                            # New project name
]

# Scaffold a new Janet project containing a C native module.
export extern "jpm new-c-project" [
    name: string                                                            # New C-extension project name
]

# Scaffold a new Janet project configured to build a standalone executable.
export extern "jpm new-exe-project" [
    name: string                                                            # New executable project name
]
