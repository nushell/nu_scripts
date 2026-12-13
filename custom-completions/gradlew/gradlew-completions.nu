# Completions for the Gradle wrapper (`./gradlew`, or `gradlew` on PATH), written in the
# completion language.
#
# Tasks are Gradle's lifecycle and help tasks, the tasks the build scripts register, and
# `:project:task` for the projects settings.gradle(.kts) includes; the scripts are read, never run
# (`./gradlew tasks` is far too slow to run while typing). Options that Gradle can switch off take
# their `--no-` form; `-Dname=value` and `-Pname=value` are glued properties, `-P` offering those of
# gradle.properties.

# Resolve the active Gradle root directory from `--project-dir` (`-p`) or `--settings-file` (`-c`).
def gradlew-root-dir [project_dir?: string, settings_file?: string]: nothing -> string {
    if ($project_dir | is-not-empty) {
        $project_dir
    } else if ($settings_file | is-not-empty) {
        $settings_file | path dirname
    } else {
        '.'
    }
}

# Extract custom task names declared in a `build.gradle` or `build.gradle.kts` file.
def gradlew-custom-tasks [build_file: string]: nothing -> list<string> {
    if not ($build_file | path exists) { return [] }
    let raw = try { open --raw $build_file } catch { return [] }
    let clean = $raw | str replace -a -r '(?s)/\*.*?\*/' '' | str replace -a -r '//[^\n]*' ''
    let registered = $clean | parse --regex 'tasks\s*\.\s*(?:register|create)\s*(?:<[^>]+>)?\s*\(\s*["''](?<t>[A-Za-z_][\w-]*)["'']' | get t
    let delegated = $clean | parse --regex '\bval\s+(?<t>[A-Za-z_]\w*)\s+by\s+tasks\s*\.\s*(?:registering|creating)\b' | get t
    let groovy_paren = $clean | parse --regex '(?m)^\s*task\s*\(\s*["''](?<t>[A-Za-z_][\w-]*)["'']' | get t
    let groovy_bare = $clean | parse --regex '(?m)^\s*task\s+(?<t>[A-Za-z_]\w*)\b' | get t
    $registered | append $delegated | append $groovy_paren | append $groovy_bare | uniq
}

# Gradle's built-in lifecycle, JVM, Android, reporting, and setup tasks.
const GRADLE_TASKS = [[value description];
    [build "Assemble and test this project"]
    [assemble "Assemble the outputs of this project"]
    [check "Run all verification checks"]
    [test "Run the unit tests"]
    [clean "Delete the build directory"]
    [classes "Assemble main classes"]
    [testClasses "Assemble test classes"]
    [jar "Assemble a JAR archive containing the main classes"]
    [javadoc "Generate Javadoc API documentation for the main source code"]
    [sourcesJar "Assemble a JAR archive containing the main sources"]
    [javadocJar "Assemble a JAR archive containing the main Javadoc"]
    [run "Run this project as a JVM application"]
    [bootRun "Run this project as a Spring Boot application"]
    [bootJar "Assemble an executable Spring Boot fat JAR"]
    [bootBuildImage "Build an OCI image using Cloud Native Buildpacks"]
    [installDist "Install the project distribution into build/install"]
    [distZip "Bundle the project as a distribution ZIP"]
    [distTar "Bundle the project as a distribution TAR"]
    [shadowJar "Create a combined JAR of project and runtime dependencies"]
    [spotlessCheck "Check that source code satisfies formatting steps"]
    [spotlessApply "Apply code formatting steps to source code in-place"]
    [jacocoTestReport "Generate code coverage report for the test task"]
    [installDebug "Install the Debug build on a connected device (Android)"]
    [assembleDebug "Assemble the Debug build outputs (Android)"]
    [assembleRelease "Assemble the Release build outputs (Android)"]
    [bundleRelease "Assemble the Release Android App Bundle"]
    [connectedAndroidTest "Run instrumentation tests on connected devices (Android)"]
    [lint "Run Android lint checks on all variants"]
    [dependencies "Display all dependencies declared in the project"]
    [dependencyInsight "Display the insight into a specific dependency"]
    [buildEnvironment "Display all buildscript dependencies declared in root project"]
    [javaToolchains "Display the detected Java toolchains"]
    [outgoingVariants "Display the outgoing variants of the project"]
    [resolvableConfigurations "Display the configurations that can be resolved"]
    [artifactTransforms "Display the Artifact Transforms that can be executed"]
    [projects "Display the sub-projects of the root project"]
    [properties "Display the properties of the project"]
    [tasks "Display the tasks runnable from the project"]
    [components "Display the components produced by the project"]
    [model "Display the configuration model of the project"]
    [help "Display a help message (use --task <name> for task details)"]
    [init "Initialize a new Gradle build"]
    [wrapper "Generate Gradle wrapper files"]
    [publish "Publish all publications produced by this project"]
    [publishToMavenLocal "Publish all Maven publications to the local Maven cache"]
]

# Common Gradle `-D` JVM/build system properties (`org.gradle.*`).
const GRADLE_SYSTEM_PROPS = {
    "org.gradle.jvmargs": "JVM arguments for the Gradle daemon"
    "org.gradle.java.home": "JDK installation directory used to run Gradle"
    "org.gradle.daemon": "Enable or disable the Gradle daemon (true or false)"
    "org.gradle.daemon.idletimeout": "Milliseconds before an idle daemon stops"
    "org.gradle.caching": "Enable or disable the build cache (true or false)"
    "org.gradle.caching.debug": "Log individual input property hashes for build cache keys"
    "org.gradle.configuration-cache": "Enable or disable the configuration cache (true or false)"
    "org.gradle.configuration-cache.problems": "How configuration cache handles problems (fail or warn)"
    "org.gradle.unsafe.isolated-projects": "Enable project isolation (true or false)"
    "org.gradle.parallel": "Build independent projects in parallel (true or false)"
    "org.gradle.workers.max": "Maximum number of concurrent Gradle workers"
    "org.gradle.console": "Console output type (plain, colored, auto, rich, verbose)"
    "org.gradle.warning.mode": "Warning display mode (all, fail, summary, none)"
    "org.gradle.logging.level": "Default Gradle log level (quiet, warn, lifecycle, info, debug)"
    "org.gradle.vfs.watch": "Enable file-system watching (true or false)"
    "org.gradle.configureondemand": "Configure only requested projects (true or false)"
    "org.gradle.continue": "Continue execution after a task failure (true or false)"
    "org.gradle.priority": "Daemon scheduling priority (normal or low)"
    "org.gradle.welcome": "When to display the Gradle welcome message (once or never)"
    "org.gradle.dependency.verification": "Dependency verification mode (strict, lenient, off)"
    "org.gradle.problems.report": "Generate the HTML problems report (true or false)"
    "org.gradle.debug": "Wait for a debugger on port 5005 in the daemon (true or false)"
    "org.gradle.java.installations.paths": "Comma-separated JDK toolchain installation paths"
    "org.gradle.java.installations.fromEnv": "Environment variables pointing to JDK toolchains"
    "org.gradle.java.installations.auto-detect": "Auto-detect installed JDK toolchains (true or false)"
    "org.gradle.java.installations.auto-download": "Auto-download missing JDK toolchains (true or false)"
}

# Included sub-projects parsed from `settings.gradle(.kts)` (both `include(":a", ":b")` and `include 'a', 'b'`).
export def gradlew-projects [--project-dir: string, --settings-file: string]: nothing -> list<string> {
    let candidates = if ($settings_file | is-not-empty) {
        [$settings_file]
    } else {
        let root = gradlew-root-dir $project_dir $settings_file
        [($root | path join settings.gradle.kts) ($root | path join settings.gradle)]
    }
    let found = $candidates | where {|f| $f | path exists }
    if ($found | is-empty) { return [] }
    let raw = try { open --raw ($found | first) } catch { return [] }
    let clean = $raw | str replace -a -r '(?s)/\*.*?\*/' '' | str replace -a -r '//[^\n]*' ''
    let paren_bodies = $clean | parse --regex '(?s)\binclude\s*\((?<b>[^)]*)\)' | get b
    let bare_bodies = $clean | parse --regex '(?m)^\s*include\s+(?!\()(?<b>[^\n;]+)' | get b
    $paren_bodies | append $bare_bodies
    | each {|body|
            $body | parse --regex '["''](?<p>:?[\w:.-]+)["'']' | get p
            | each {|p| if ($p | str starts-with ':') { $p } else { $":($p)" } }
        }
    | flatten
    | uniq
}

# Tasks to offer: built-in tasks, custom tasks from root and subproject build scripts, and `:project:task` selectors.
export def gradlew-tasks [--project-dir: string, --settings-file: string, --build-file: string]: nothing -> table<value: string, description: string> {
    let root = gradlew-root-dir $project_dir $settings_file
    let root_scripts = if ($build_file | is-not-empty) {
        [$build_file]
    } else {
        [($root | path join build.gradle.kts) ($root | path join build.gradle)]
    }
    let root_custom = $root_scripts | where {|f| $f | path exists }
        | each {|f|
                let label = $f | path basename
                gradlew-custom-tasks $f | each {|t| {value: $t, description: $"Custom task in ($label)"} }
            }
        | flatten

    let projects = gradlew-projects --project-dir $project_dir --settings-file $settings_file
    let per_project = $projects | each {|p|
        let std = [build test clean assemble check] | each {|t| {value: $"($p):($t)", description: $"($t) in ($p)"} }
        let sub_rel = $p | str trim -l -c ':' | str replace -a ':' '/'
        let sub_scripts = [($root | path join $sub_rel build.gradle.kts) ($root | path join $sub_rel build.gradle)]
            | where {|f| $f | path exists }
        let sub_custom = $sub_scripts
            | each {|f|
                    gradlew-custom-tasks $f | each {|t|
                        [
                            {value: $"($p):($t)", description: $"Custom task in ($p)"}
                            {value: $t, description: $"Custom task in ($p)"}
                        ]
                    } | flatten
                }
            | flatten
        $std | append $sub_custom
    } | flatten

    $GRADLE_TASKS | append $root_custom | append $per_project | uniq-by value
}

# Project property keys declared in `gradle.properties`, for `-P` and `--project-prop`.
export def gradlew-project-props [--project-dir: string]: nothing -> table<value: string, description: string> {
    let root = if ($project_dir | is-not-empty) { $project_dir } else { '.' }
    let files = [
        {file: ($root | path join gradle.properties), label: 'gradle.properties'}
        {file: ($nu.home-dir | path join .gradle gradle.properties), label: '~/.gradle/gradle.properties'}
    ]
    $files | where {|s| $s.file | path exists }
    | each {|s|
            try {
                open --raw $s.file | lines
                | where {|l|
                        let trimmed = $l | str trim
                        $trimmed != '' and not ($trimmed | str starts-with '#') and not ($trimmed | str starts-with '!')
                    }
                | parse --regex '^\s*(?<k>[A-Za-z0-9_.-]+)\s*[=:]\s*(?<v>.*)$'
                | where {|r| not ($r.k | str starts-with 'org.gradle.') and not ($r.k | str starts-with 'systemProp.') }
                | each {|r| {value: $r.k, description: $"($r.v | str trim) \(($s.label))"} }
            } catch { [] }
        }
    | flatten
    | uniq-by value
}

# A `-D` / `--system-prop` JVM or Gradle system property (`name` or `name=value`).
type gradlew-system-prop = [name: string@$GRADLE_SYSTEM_PROPS ("=" (value: string)?)?]
    | [name: string ("=" (value: string)?)?]

# A `-P` / `--project-prop` Gradle project property (`name` or `name=value`).
type gradlew-project-prop = [name: string@gradlew-project-props.value ("=" (value: string)?)?]
    | [name: string ("=" (value: string)?)?]

# Help, version and daemon control
type gradlew-info-flags = (
    (
        --help(-h)  # Print help
        | -?  # Print help
        | --version(-v)  # Print the version and exit
        | --status  # Show the running and recently stopped daemons
        | --stop  # Stop the Gradle daemon if it is running
    )
)

# Gradle options
type gradlew-build-flags = (
    (
        --quiet(-q)  # Log errors only
        | --warn(-w)  # Log warnings and errors
        | --info(-i)  # Log at info level
        | --debug(-d)  # Log at debug level
    )?
    (
        --stacktrace(-s)  # Print the stacktrace of exceptions
        | --full-stacktrace(-S)  # Print the full stacktrace of exceptions
    )?
    --[no-]build-cache  # Use the Gradle build cache
    --[no-]configuration-cache  # Use the configuration cache
    --configuration-cache-problems: string@[fail warn]  # How the configuration cache handles problems
    --[no-]configure-on-demand  # Configure only the projects needed (incubating)
    --[no-]continue  # Keep running tasks after a task fails
    --[no-]daemon  # Run the build in the Gradle daemon
    --foreground  # Start the Gradle daemon in the foreground
    --[no-]parallel  # Build projects in parallel
    --[no-]problems-report  # Write the HTML problems report
    --property-upgrade-report  # Report the properties to upgrade (experimental)
    --[no-]scan  # Create a build scan
    --[no-]watch-fs  # Watch the file system for changes
    --console: string@[plain colored auto rich verbose]  # Kind of console output
    --warning-mode: string@[all fail summary none]  # Which warnings to show
    --priority: string@[normal low]  # Scheduling priority of the daemon
    --max-workers: int  # Number of concurrent workers
    --dry-run(-m)  # Run with every task action disabled
    --continuous(-t)  # Run the tasks again when their inputs change
    --rerun-tasks  # Ignore the results of earlier runs
    --profile  # Profile the build's execution time
    (
        --offline  # Build without network access
        | --refresh-dependencies(-U)  # Refresh the state of dependencies
    )?
    --system-prop*: gradlew-system-prop  # Set a JVM system property: name=value
    -D<property>*: gradlew-system-prop  # Set a JVM system property: -Dname=value
    --project-prop*: gradlew-project-prop  # Set a project property: name=value
    -P<property>*: gradlew-project-prop  # Set a project property: -Pname=value
    --project-dir(-p): directory  # Directory Gradle starts in
    --project-cache-dir: directory  # Project-specific cache directory
    --gradle-user-home(-g): directory  # Gradle user home (default ~/.gradle)
    --init-script(-I)*: path  # Initialization script to run
    --include-build*: directory  # Include this build in the composite
    --build-file(-b): path  # Build file to use (deprecated)
    --settings-file(-c): path  # Settings file to use (deprecated)
    --no-rebuild(-a)  # Do not rebuild project dependencies
    --dependency-verification(-F): string@[strict lenient off]  # Dependency verification mode
    --write-verification-metadata(-M): list<string@[sha256 sha512 pgp]>  # Write dependency checksums
    --export-keys  # Export the public keys used for verification
    --refresh-keys  # Refresh the public keys used for verification
    --update-locks: list<string>  # Update these modules in the dependency lock
    --write-locks  # Save dependency resolution for locked configurations
    --show-version(-V)  # Print the version and continue
    --exclude-task(-x)*: string@gradlew-tasks.value  # Leave this task out
    --rerun  # Run the task before it again, even if up to date
    --tests*: string  # Test classes or methods to run (test tasks)
    --fail-fast  # Stop at the first failed test (test tasks)
    --debug-jvm  # Wait for a debugger on port 5005 (test and run tasks)
    --task: string@gradlew-tasks.value  # Task to describe (help)
    --configuration: string  # Configuration to inspect (dependencies, dependencyInsight)
    --dependency: string  # Dependency to explain (dependencyInsight)
)

# --- ./gradlew and gradlew ------------------------------------------------------------------------

# Print help or the version, or control the daemon.
export extern "./gradlew" [
    ...gradlew-info-flags
]

# Run Gradle tasks through the project's wrapper.
export extern "./gradlew" [
    ...gradlew-build-flags
    ...tasks: string@gradlew-tasks.value  # Tasks to run
]

# Print help or the version, or control the daemon.
export extern gradlew [
    ...gradlew-info-flags
]

# Run Gradle tasks through the wrapper on PATH.
export extern gradlew [
    ...gradlew-build-flags
    ...tasks: string@gradlew-tasks.value  # Tasks to run
]
