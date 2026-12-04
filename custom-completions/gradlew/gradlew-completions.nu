# Completions for the Gradle wrapper (`./gradlew`), written in the completion language.
#
# Tasks are Gradle's lifecycle and help tasks, plus `:project:task` for the main tasks of every
# project settings.gradle(.kts) includes (`./gradlew tasks` is far too slow to run while typing).
# Options that Gradle can switch off take their `--no-` form; `-Dname=value` and `-Pname=value`
# are glued properties.

# Gradle's lifecycle, build and help tasks.
const gradle_tasks = [
    [value description];
    [build "Assemble and test this project"]
    [assemble "Assemble the outputs of this project"]
    [check "Run all checks"]
    [test "Run the unit tests"]
    [clean "Delete the build directory"]
    [jar "Assemble a jar archive"]
    [javadoc "Generate Javadoc API documentation"]
    [run "Run this project as a JVM application"]
    [bootRun "Run this project as a Spring Boot application"]
    [installDebug "Install the Debug build (Android)"]
    [assembleDebug "Assemble the Debug build (Android)"]
    [assembleRelease "Assemble the Release build (Android)"]
    [lint "Run lint (Android)"]
    [dependencies "Display the declared dependencies"]
    [dependencyInsight "Explain why a dependency is selected"]
    [projects "Display the sub-projects"]
    [properties "Display the properties"]
    [tasks "Display the runnable tasks"]
    [help "Display a help message"]
    [init "Initialize a new Gradle build"]
    [wrapper "Generate Gradle wrapper files"]
    [buildEnvironment "Display the buildscript dependencies"]
    [publish "Publish all publications"]
    [publishToMavenLocal "Publish to the local Maven repository"]
]

# The projects settings.gradle(.kts) includes, such as `:app` or `:lib:core`.
@refresh --watch [settings.gradle.kts settings.gradle]
export def gradlew-projects []: nothing -> list<string> {
    let settings = [settings.gradle.kts settings.gradle] | where {|f| $f | path exists }
    if ($settings | is-empty) { return [] }
    try { open --raw ($settings | first) | parse --regex `["'](?<p>:[\w:.-]+)["']` | get p | uniq } catch { [] }
}

# The tasks to offer: Gradle's own, then build/test/clean/assemble of every included project.
@refresh --watch [settings.gradle.kts settings.gradle]
export def gradlew-tasks []: nothing -> table<value: string, description: string> {
    let per_project = gradlew-projects | each {|p|
        [build test clean assemble] | each {|t| {value: $"($p):($t)", description: $"($t) in ($p)"} }
    }
    $gradle_tasks ++ ($per_project | flatten)
}

# Run Gradle tasks through the project's wrapper.
export extern "./gradlew" [
    (
        --quiet(-q)                                     # Log errors only
        | --warn(-w)                                    # Log warnings and errors
        | --info(-i)                                    # Log at info level
        | --debug(-d)                                   # Log at debug level
    )?
    (
        --stacktrace(-s)                                # Print the stacktrace of exceptions
        | --full-stacktrace(-S)                         # Print the full stacktrace of exceptions
    )?
    --[no-]build-cache                                  # Use the Gradle build cache
    --[no-]configuration-cache                          # Use the configuration cache
    --configuration-cache-problems: string@[fail warn]  # How the configuration cache handles problems
    --[no-]configure-on-demand                          # Configure only the projects needed (incubating)
    --[no-]continue                                     # Keep running tasks after a task fails
    --[no-]daemon                                       # Run the build in the Gradle daemon
    --foreground                                        # Start the Gradle daemon in the foreground
    --[no-]parallel                                     # Build projects in parallel
    --[no-]scan                                         # Create a build scan
    --[no-]watch-fs                                     # Watch the file system for changes
    --console: string@[plain auto rich verbose]         # Kind of console output
    --warning-mode: string@[all fail summary none]      # Which warnings to show
    --priority: string@[normal low]                     # Scheduling priority of the daemon
    --max-workers: int                                  # Number of concurrent workers
    --dry-run(-m)                                       # Run with every task action disabled
    --continuous(-t)                                    # Run the tasks again when their inputs change
    --rerun-tasks                                       # Ignore the results of earlier runs
    --profile                                           # Profile the build's execution time
    (
        --offline                                       # Build without network access
        | --refresh-dependencies(-U)                    # Refresh the state of dependencies
    )?
    "-D<property>": string@none                         # Set a JVM system property: -Dname=value
    "-P<property>": string@none                         # Set a project property: -Pname=value
    --project-dir(-p): directory                        # Directory Gradle starts in
    --project-cache-dir: directory                      # Project-specific cache directory
    --gradle-user-home(-g): directory                   # Gradle user home (default ~/.gradle)
    --init-script(-I)*: path                            # Initialization script to run
    --include-build*: directory                         # Include this build in the composite
    --build-file(-b): path                              # Build file to use (deprecated)
    --settings-file(-c): path                           # Settings file to use (deprecated)
    --no-rebuild(-a)                                    # Do not rebuild project dependencies
    --dependency-verification(-F): string@[strict lenient off]  # Dependency verification mode
    --write-verification-metadata(-M): list<string@[sha256 sha512 pgp]>  # Write dependency checksums
    --export-keys                                       # Export the public keys used for verification
    --refresh-keys                                      # Refresh the public keys used for verification
    --update-locks: list<string@none>                   # Update these modules in the dependency lock
    --write-locks                                       # Save dependency resolution for locked configurations
    --show-version(-V)                                  # Print the version and continue
    --exclude-task(-x)*: string@gradlew-tasks           # Leave this task out
    ...tasks: string@gradlew-tasks                      # Tasks to run
]

# Print help or the version, or control the daemon.
export extern "./gradlew" [
    (
        --help(-h)       # Print help
        | --version(-v)  # Print the version and exit
        | --status       # Show the running and recently stopped daemons
        | --stop         # Stop the Gradle daemon if it is running
    )
]
