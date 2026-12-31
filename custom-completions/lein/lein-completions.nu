# Completions for lein, the Leiningen Clojure build and project automation tool.
#
# Modeled directly from leiningen-core/src/leiningen/core/main.clj and all 30
# built-in task namespaces under src/leiningen/*.clj.

const LEIN_TEMPLATES = {
    default: "General-purpose Clojure library skeleton (default)"
    app: "Runnable Clojure application skeleton with -main"
    plugin: "Leiningen plugin project skeleton"
    template: "Custom lein-new project template skeleton"
}

const LEIN_DEPS_CMDS = {
    ":tree": "Print full resolved project dependency hierarchy"
    ":plugin-tree": "Print resolved plugin dependency hierarchy"
    ":tree-data": "Print dependency hierarchy as EDN data"
    ":plugin-tree-data": "Print plugin dependency hierarchy as EDN data"
    ":verify": "Verify PGP signatures of all resolved dependencies"
    ":implicits": "List active implicit hooks and middleware"
    ":why": "Show dependency path explaining why an artifact is included"
    ":query": "Lookup artifact metadata and latest RELEASE version"
}

const LEIN_RELEASE_LEVELS = {
    ":major": "Increment major version and reset minor/patch"
    ":minor": "Increment minor version and reset patch"
    ":patch": "Increment patch version (default)"
    ":alpha": "Advance or start alpha pre-release qualifier"
    ":beta": "Advance or start beta pre-release qualifier"
    ":rc": "Advance or start release-candidate qualifier"
    ":release": "Strip SNAPSHOT or pre-release qualifier for release"
}

const LEIN_REPL_SUBCMDS = {
    ":start": "Start nREPL server and connect interactive client (default)"
    ":headless": "Start nREPL server only without interactive client"
    ":connect": "Connect interactive client to an existing nREPL server"
}

const LEIN_REPOS = {
    clojars: "Deploy to Clojars community repository"
    snapshots: "Deploy to configured snapshots repository"
    releases: "Deploy to configured releases repository"
}

const LEIN_TEST_SELECTORS = {
    ":all": "Run all tests ignoring default selector"
    ":only": "Run only the specified namespace or ns/var test"
    ":default": "Run tests matching the :default test selector"
    ":integration": "Run tests marked with ^:integration metadata"
}

const LEIN_PROJECT_KEYS = {
    version: "Project version string"
    name: "Project group/artifact identifier"
    group-id: "Maven groupId portion of project name"
    artifact-id: "Maven artifactId portion of project name"
    ":dependencies": "Project dependency vector"
    ":managed-dependencies": "Managed dependency versions vector"
    ":description": "Project summary string"
    ":url": "Project homepage URL"
}

const LEIN_CHANGE_FNS = {
    set: "Replace key value directly with readable Clojure literal"
    str: "Append strings to the existing value"
}

const LEIN_HELP_TOPICS = {
    change: "Rewrite project.clj by applying a function"
    check: "Check syntax and warn on reflection"
    classpath: "Print or save the classpath of the current project"
    clean: "Remove all files from project target-path"
    compile: "Compile Clojure source into .class files"
    deploy: "Build and deploy jar to remote repository"
    deps: "Download and examine dependencies"
    do: "Higher-order task to perform tasks in succession"
    help: "Display list of tasks or help for a given task"
    install: "Install current project jar and pom to local repository"
    jar: "Package project files into a jar file"
    javac: "Compile Java source files"
    new: "Generate project scaffolding from a template"
    plugin: "Deprecated Leiningen 1.x plugin notice"
    pom: "Write a pom.xml file to disk for Maven"
    release: "Perform :release-tasks workflow"
    repl: "Start or connect to an nREPL session"
    retest: "Run only test namespaces that failed last run"
    run: "Run project -main function with arguments"
    search: "Search Maven Central and Clojars for artifacts"
    show-profiles: "List available profiles or inspect a profile"
    static-classpath: "Compute classpath safely without evaluating code"
    test: "Run the project's clojure.test suite"
    trampoline: "Run a task without nesting JVMs"
    uberjar: "Package project and dependencies into standalone jar"
    update-in: "Transform project map in memory before running a task"
    upgrade: "Upgrade Leiningen installation"
    vcs: "Interact with version control system"
    version: "Print Leiningen and JVM versions"
    with-profile: "Apply a task under specified profile(s)"
    tutorial: "Read the Leiningen introductory tutorial"
    sample: "View annotated sample project.clj"
    readme: "Read the Leiningen README"
    profiles: "Documentation on Leiningen profiles"
    deploying: "Documentation on repository credentials and GPG"
    gpg: "Documentation on GPG setup for signing and verification"
    templates: "Documentation on authoring Leiningen templates"
}

const LEIN_BUILTIN_PROFILES = {
    dev: "Development profile"
    test: "Test execution profile"
    uberjar: "Standalone uberjar packaging profile"
    repl: "Interactive REPL session profile"
    provided: "Compile-time provided dependencies profile"
    user: "User-wide ~/.lein/profiles.clj profile"
    system: "System-wide profile"
    base: "Base Leiningen runtime profile"
    default: "Composite default profile (:base :system :user :provided :dev)"
    production: "Production deployment profile"
    offline: "Offline dependency resolution profile"
    update: "Force snapshot update profile"
}

# Discover profile names declared in project.clj merged with built-in profiles.
@refresh --watch [project.clj]
def lein-profiles []: nothing -> table<value: string, description: string> {
    try {
        let builtin = (
            $LEIN_BUILTIN_PROFILES
            | transpose value description
        )
        let custom = (
            if ("project.clj" | path exists) {
                let raw = (open --raw project.clj)
                let parts = ($raw | split row ":profiles")
                let body = if ($parts | length) > 1 { $parts | skip 1 | str join ":profiles" } else { "" }
                $body
                | parse --regex '(?:^|\s|\{):(?<value>[A-Za-z0-9_.*+!-]+)\s*(?:\{|\^|\[:)'
                | where {|r| $r.value not-in ["dependencies" "plugins" "source-paths" "test-paths" "resource-paths" "jvm-opts" "global-vars" "env" "aliases" "repl-options"] }
                | each {|r| {value: $r.value, description: "Project profile (project.clj)"} }
            } else { [] }
        )
        ($custom ++ $builtin) | uniq-by value
    } catch {
        $LEIN_BUILTIN_PROFILES | transpose value description
    }
}

# Discover custom task aliases under :aliases in project.clj.
@refresh --watch [project.clj]
def lein-aliases []: nothing -> table<value: string, description: string> {
    try {
        if ("project.clj" | path exists) {
            let raw = (open --raw project.clj)
            let parts = ($raw | split row ":aliases")
            let body = if ($parts | length) > 1 { $parts | skip 1 | str join ":aliases" } else { "" }
            $body
            | parse --regex '"(?<value>[A-Za-z0-9_.*+!/-]+)"\s+(?:\[|")'
            | each {|r| {value: $r.value, description: "Project task alias (project.clj)"} }
            | uniq-by value
        } else { [] }
    } catch { [] }
}

# Discover Clojure namespaces from src/ and test/ directories.
@refresh --watch [src test]
def lein-namespaces []: nothing -> table<value: string, description: string> {
    try {
        [
            {root: "src", label: "Source namespace"}
            {root: "test", label: "Test namespace"}
        ]
        | each {|entry|
            if ($entry.root | path exists) {
                glob $"($entry.root)/**/*.clj*"
                | each {|f|
                    let ns_name = (
                        $f
                        | path relative-to ($entry.root | path expand)
                        | str replace --regex '\.cljc?$' ''
                        | str replace --all '\' '/'
                        | str replace --all '/' '.'
                        | str replace --all '_' '-'
                    )
                    {value: $ns_name, description: $entry.label}
                }
            } else { [] }
        }
        | flatten
        | uniq-by value
    } catch { [] }
}

# A profile, optionally added (`+`) to or removed (`-`) from the defaults.
type lein-profile-item = [("+" | "-")? profile: string@lein-profiles]

# Automate Clojure projects without setting your hair on fire.
export extern lein [
    -o                                                                      # Run task offline (+offline profile)
    -U                                                                      # Force update of snapshot dependencies (+update)
    --help(-h -help -?)                                                     # Display Leiningen help
    --version(-v -version)                                                  # Print Leiningen and JVM version
    alias?: string@lein-aliases                                             # Custom project task alias from project.clj
    ...args: string                                                         # Arguments passed to custom project alias
]

# Rewrite project.clj by applying a function to a key or nested key path.
export extern "lein change" [
    key: string@$LEIN_PROJECT_KEYS | string                                 # Project key or colon-separated key path
    fn: string@$LEIN_CHANGE_FNS | string                                    # Transformation function or 'set'
    ...args: string                                                         # Readable Clojure literal arguments
]

# Check Clojure syntax and warn on Java reflection.
export extern "lein check" [
]

# Print or write the resolved classpath of the current project.
export extern "lein classpath(cp)" [
    output_file?: path                                                      # Optional file to write classpath string into
]

# Print or write the project classpath safely without loading plugins or code.
export extern "lein static-classpath" [
    output_file?: path                                                      # Optional file to write classpath string into
]

# Remove all generated files from the project's target-path.
export extern "lein clean" [
]

# Compile Clojure source namespaces into JVM .class files.
export extern "lein compile" [
    ...namespaces: string@[":all"] | string@lein-namespaces | string        # Namespaces, regexes, or :all to AOT compile
]

# Build jar and deploy to Clojars or a configured remote repository.
export extern "lein deploy" [
    repository?: string@$LEIN_REPOS | string                                # Target repository identifier (e.g. clojars)
    identifier?: string                                                     # Optional explicit group/artifact coordinate
    version?: string                                                        # Optional explicit artifact version
    ...files: path                                                          # Optional explicit jar and pom files
]

# Download, verify, and inspect project or plugin dependencies.
export extern "lein deps" [
    command?: string@$LEIN_DEPS_CMDS                                        # Dependency inspection subcommand
    artifact?: string                                                       # Target group/artifact for :why or :query
    version?: string                                                        # Target version string for :query
]

# Perform comma-separated Leiningen tasks in succession.
export extern "lein do" [
    ...tasks: string@(argv-of lein)                                         # Comma-separated Leiningen tasks and arguments
]

# Display a list of tasks or detailed help for a specific task or guide.
export extern "lein help(halp)" [
    topic?: string@$LEIN_HELP_TOPICS | string                               # Task or guide topic name
    subtask?: string                                                        # Optional subtask name (e.g. vcs tag)
]

# Install jar and pom of current project into local Maven repository (~/.m2).
export extern "lein install" [
]

# Package all project files into a jar archive.
export extern "lein jar" [
]

# Compile Java source files in :java-source-paths.
export extern "lein javac" [
    ...options: string                                                      # Extra options passed to javac
]

# Generate new Clojure project scaffolding from a template.
@example "Generate scaffolding for a new project based on a template" "lein new <template_name> <project_name>"
export extern "lein new" [
    --to-dir: directory                                                     # Target output directory for generated project
    --force                                                                 # Overwrite existing output directory
    --snapshot                                                              # Use latest SNAPSHOT version of template
    --template-version: string                                              # Pin specific template version
    --show?: string@$LEIN_TEMPLATES | string                                # Display details about a template
    --help                                                                  # Print lein new usage help
    template?: string@$LEIN_TEMPLATES | string                              # Template name (or project name for default)
    name?: string                                                           # New project name
    --
    ...template_args: string                                                # Arguments forwarded to the project template
]

# Deprecated Leiningen 1.x plugin management command.
export extern "lein plugin" [
    ...args: string                                                         # Legacy plugin arguments
]

# Write a pom.xml file to disk for Maven interoperability.
export extern "lein pom" [
    output_file?: path                                                      # Optional destination path for pom.xml
]

# Execute configured :release-tasks for a semantic version bump level.
export extern "lein release" [
    level?: string@$LEIN_RELEASE_LEVELS                                     # Semantic version increment level
]

# Start an interactive nREPL session, headless server, or client connection.
export extern "lein repl" [
    subcommand?: string@$LEIN_REPL_SUBCMDS                                  # REPL mode (:start, :headless, :connect)
    ...opts: string@[":host" ":port" ":socket" ":transport" ":greeting-fn"] | string # REPL connection key/value options
]

# Re-run only test namespaces that failed during the previous test run.
export extern "lein retest" [
    ...selectors: string@$LEIN_TEST_SELECTORS | string@lein-namespaces | string # Test selectors or namespaces
]

# Run the project's -main function or a specified namespace/function.
@example "Run the project's `-main` function with optional args" "lein run <args>"
export extern "lein run" [
    --quote-args                                                            # Quote arguments instead of stringifying
    -m: string@lein-namespaces | string                                     # Namespace or ns/fn entrypoint to invoke
    --
    ...args: string                                                         # Command-line arguments passed to -main
]

# Search Maven Central and Clojars for published artifacts.
export extern "lein search" [
    query: string                                                           # Search query string or coordinate fragment
]

# List all available Leiningen profiles or pretty-print a named profile.
export extern "lein show-profiles" [
    profile?: string@lein-profiles | string                                 # Optional profile name to inspect
]

# Run the project's test suite with optional namespaces and test selectors.
export extern "lein test" [
    ...tests: string@$LEIN_TEST_SELECTORS | string@lein-namespaces | path | string # Test namespaces, files, or :selectors
]

# Run a task without nesting the project's JVM inside Leiningen's JVM.
export extern "lein trampoline" [
    ...task: string@(argv-of lein)                                          # Leiningen task and arguments to trampoline
]

# Package project files and all dependencies into a standalone executable jar.
export extern "lein uberjar" [
    main?: string@lein-namespaces | string                                  # Optional main namespace override
]

# Transform the in-memory project map before invoking a chained task after --.
export extern "lein update-in" [
    key_path: string                                                        # Colon-separated key path (e.g. :repl-options:port)
    fn: string                                                              # Resolvable Clojure function symbol
    ...args_and_task: string                                                # Function args followed by '--' and task
]

# Upgrade Leiningen to a specified version or the latest stable release.
export extern "lein upgrade" [
    version?: string                                                        # Optional target Leiningen version
]

# Interact with the project's version control system.
export extern "lein vcs" [
]

# Abort if uncommitted changes exist in the working tree.
export extern "lein vcs assert-committed" [
]

# Commit changes in the current repository.
export extern "lein vcs commit" [
    message?: string                                                        # Optional commit message format string
]

# Push commits and tags to the remote repository.
export extern "lein vcs push" [
    remote?: string                                                         # Optional git remote name
]

# Apply a version control tag for the current project version.
@at-most-one [--sign --no-sign]
@at-most-one [--annotate --no-annotate]
export extern "lein vcs tag" [
    --sign(-s)                                                              # GPG-sign the created tag (default)
    --no-sign                                                               # Skip GPG-signing the tag
    --annotate                                                              # Create an annotated release tag (default)
    --no-annotate                                                           # Create a lightweight non-annotated tag
    prefix?: string                                                         # Optional tag name prefix (default 'v')
]

# Print version information for Leiningen and the active JVM.
export extern "lein version" [
]

# Apply a Leiningen task with the specified profile list (+foo,-bar or foo,bar).
export extern "lein with-profile(with-profiles)" [
    profiles: list<lein-profile-item>                                       # Comma-separated profiles (optionally +/- prefixed)
    ...task: string@(argv-of lein)                                          # Leiningen task and arguments to execute
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
