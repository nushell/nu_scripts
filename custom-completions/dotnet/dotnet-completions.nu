# Completions for dotnet (flags from `dotnet --help`, .NET SDK 9 and 10), in the completion language.
# Load with `use dotnet-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const DOTNET_QUIET_ENV = {
    DOTNET_NOLOGO: '1'
    DOTNET_CLI_TELEMETRY_OPTOUT: '1'
    DOTNET_SKIP_FIRST_TIME_EXPERIENCE: '1'
    DOTNET_GENERATE_ASPNET_CERTIFICATE: 'false'
    DOTNET_CLI_WORKLOAD_UPDATE_NOTIFY_DISABLE: '1'
    DOTNET_CLI_UI_LANGUAGE: 'en'
}

# Run the dotnet CLI quietly (no banner, telemetry or update checks); its stdout, or null on failure.
def dotnet-quiet [args: list<string>]: nothing -> any {
    let out = try { with-env $DOTNET_QUIET_ENV { ^dotnet ...$args | complete } } catch { return null }
    if $out.exit_code != 0 { return null }
    $out.stdout
}

# The rows of a table the CLI prints: a header, a rule of dashes, then rows aligned under the
# header's names (`dotnet new list`, `dotnet tool list`, `dotnet workload list`).
def dotnet-text-table [text: string]: nothing -> list<record> {
    let lines = $text | lines
    let rule = $lines | enumerate | where {|l| $l.item =~ '^\s*-{3,}[-\s]*$' } | get -o 0.index
    if $rule == null or $rule == 0 { return [] }
    let header = $lines | get ($rule - 1)
    mut starts = []
    mut from = 0
    for name in ($header | split row -r '\s{2,}' | str trim | where $it != '') {
        let start = $header | str index-of -g $name --range $from..
        $starts = $starts | append {name: $name, start: $start}
        $from = $start + ($name | str length -g)
    }
    let columns = $starts
    let columns = $columns | enumerate | each {|c| $c.item | insert end ($columns | get -o ($c.index + 1) | get -o start | default 100000) }
    $lines | skip ($rule + 1) | take while {|line| ($line | str trim) != '' }
    | each {|line| $columns | reduce -f {} {|c, row| $row | insert $c.name ($line | str substring -g $c.start..<($c.end) | str trim) } }
}

# The projects a solution (.sln or .slnx) lists, relative to the working directory.
def dotnet-solution-members [solution: string]: nothing -> list<string> {
    let text = try { open --raw $solution } catch { return [] }
    let dir = $solution | path dirname
    $text | parse --regex '"(?<path>[^"]+\.(?:cs|fs|vb)proj)"' | get path
    | each {|p|
            let file = $dir | path join ($p | str replace -a '\' '/') | path expand
            try { $file | path relative-to $env.PWD } catch { $file }
        }
}

# The project files a command acts on: PROJECT itself, the projects of a solution or directory,
# or those of the working directory (where dotnet looks when no project is given).
def dotnet-project-files [project?: string]: nothing -> list<string> {
    let target = $project | default '.'
    if not ($target | path exists) { return [] }
    if ($target | path type) == dir {
        let projects = glob ($target | path join '*.{csproj,fsproj,vbproj}')
        if ($projects | is-not-empty) { return $projects }
        return (glob ($target | path join '*.{sln,slnx}') | each {|s| dotnet-solution-members $s } | flatten)
    }
    if ($target | path parse | get extension) in [sln slnx] { dotnet-solution-members $target } else { [$target] }
}

# The elements named TAG in the property and item groups of a project file.
def dotnet-project-elements [file: string, tag: string]: nothing -> list<record> {
    let project = try { open --raw $file | from xml } catch { return [] }
    $project.content? | default [] | where {|group| $group.tag? in [PropertyGroup ItemGroup] }
    | get content | flatten | where tag? == $tag
}

# The text inside an XML element.
def dotnet-element-text []: record -> string {
    $in.content? | default [] | where tag? == null | get -o content | str join | str trim
}

# The local tools of the manifest (.config/dotnet-tools.json) in the working directory or above it.
def dotnet-local-tools []: nothing -> list<record> {
    let parts = $env.PWD | path split
    let manifest = 0..<($parts | length) | each {|up| $parts | drop $up | path join }
        | each {|dir| [($dir | path join .config dotnet-tools.json) ($dir | path join dotnet-tools.json)] }
        | flatten | where { path exists } | get -o 0
    if $manifest == null { return [] }
    try {
        open $manifest | get -o tools | default {} | transpose package tool
        | each {|t| {package: $t.package, version: ($t.tool.version? | default ''), commands: ($t.tool.commands? | default [])} }
    } catch { [] }
}

const DOTNET_CONFIGURATIONS = [[value description];
    [Debug "Unoptimized, with full debugging information (default)"]
    [Release "Optimized for deployment"]
]

const DOTNET_VERBOSITY = [[value description];
    [quiet "Errors only"]
    [minimal "Errors, warnings and a summary (default)"]
    [normal "Also the main build steps"]
    [detailed "Also every target and task"]
    [diagnostic "Everything, with the evaluation details"]
]

const DOTNET_TERMINAL_LOGGER = [[value description];
    [auto "Use the terminal logger when the terminal supports it (default)"]
    [on "Always use the terminal logger"]
    [off "Use the classic console logger"]
]

# Target frameworks dotnet knows, newest first.
const DOTNET_FRAMEWORKS = [[value description];
    [net10.0 ".NET 10"]
    [net9.0 ".NET 9"]
    [net8.0 ".NET 8"]
    [net7.0 ".NET 7"]
    [net6.0 ".NET 6"]
    [netstandard2.1 ".NET Standard 2.1"]
    [netstandard2.0 ".NET Standard 2.0"]
    [net481 ".NET Framework 4.8.1"]
    [net48 ".NET Framework 4.8"]
    [net472 ".NET Framework 4.7.2"]
    [net462 ".NET Framework 4.6.2"]
]

# Portable runtime identifiers.
const DOTNET_RUNTIMES = [[value description];
    [win-x64 "Windows, 64-bit x86"]
    [win-x86 "Windows, 32-bit x86"]
    [win-arm64 "Windows, 64-bit ARM"]
    [linux-x64 "Linux (glibc), 64-bit x86"]
    [linux-arm64 "Linux (glibc), 64-bit ARM"]
    [linux-arm "Linux (glibc), 32-bit ARM"]
    [linux-musl-x64 "Linux (musl, Alpine), 64-bit x86"]
    [linux-musl-arm64 "Linux (musl, Alpine), 64-bit ARM"]
    [linux-bionic-arm64 "Linux (Bionic, Android-like), 64-bit ARM"]
    [osx-x64 "macOS, Intel"]
    [osx-arm64 "macOS, Apple silicon"]
    [ios-arm64 "iOS devices"]
    [iossimulator-arm64 "iOS simulator, Apple silicon"]
    [maccatalyst-arm64 "Mac Catalyst, Apple silicon"]
    [android-arm64 "Android, 64-bit ARM"]
    [android-x64 "Android, 64-bit x86"]
    [browser-wasm "WebAssembly in the browser"]
    [wasi-wasm "WebAssembly System Interface"]
    [freebsd-x64 "FreeBSD, 64-bit x86"]
]

const DOTNET_ARCHS = [[value description];
    [x64 "64-bit x86"] [x86 "32-bit x86"] [arm64 "64-bit ARM"] [arm "32-bit ARM"]
]

const DOTNET_OSES = [[value description];
    [win "Windows"] [linux "Linux (glibc)"] [linux-musl "Linux (musl, Alpine)"] [osx "macOS"]
    [ios "iOS"] [maccatalyst "Mac Catalyst"] [android "Android"] [browser "WebAssembly in the browser"]
    [freebsd "FreeBSD"]
]

const DOTNET_ROLL_FORWARD = [[value description];
    [LatestPatch "The highest patch of the requested minor version"]
    [Minor "The lowest higher minor version if the requested one is missing (default)"]
    [LatestMinor "The highest minor version"]
    [Major "The lowest higher major version if the requested one is missing"]
    [LatestMajor "The highest major version"]
    [Disable "Only the requested version"]
]

# MSBuild properties that are often set from the command line (Configuration and
# RuntimeIdentifier have their own values in `dotnet-property`).
const DOTNET_MSBUILD_PROPERTIES = [[value description];
    [Version "Package and assembly version"]
    [VersionPrefix "The version without its suffix"]
    [VersionSuffix "The prerelease suffix of the version"]
    [TargetFramework "Target framework"]
    [Platform "Target platform (AnyCPU, x64)"]
    [AssemblyName "Name of the output assembly"]
    [OutputPath "Output directory"]
    [BaseOutputPath "Base output directory (default bin/)"]
    [SelfContained "Include the .NET runtime with the app"]
    [PublishAot "Compile ahead of time to native code"]
    [PublishSingleFile "Publish a single executable"]
    [PublishTrimmed "Trim unused code"]
    [PublishReadyToRun "Precompile the assemblies (ReadyToRun)"]
    [InvariantGlobalization "Run without culture data"]
    [TreatWarningsAsErrors "Fail the build on warnings"]
    [Nullable "Nullable reference types (enable, disable, warnings, annotations)"]
    [LangVersion "Language version"]
    [DefineConstants "Conditional compilation symbols"]
    [DebugType "Debugging symbols (portable, embedded, none)"]
    [ContinuousIntegrationBuild "Deterministic paths for CI builds"]
    [GeneratePackageOnBuild "Create the NuGet package on every build"]
    [PackageVersion "Version of the NuGet package"]
    [PackageOutputPath "Directory for the NuGet package"]
    [ContainerRepository "Image name for the PublishContainer target"]
    [ContainerImageTag "Image tag for the PublishContainer target"]
]

const DOTNET_TEMPLATE_TYPES = [[value description];
    [project "Projects"] [item "Items such as config files"] [solution "Solutions"]
]

const DOTNET_LANGUAGES = [[value description]; ["C#" "C#"] ["F#" "F#"] [VB "Visual Basic"]]

const DOTNET_NEW_COLUMNS = [[value description];
    [author "Template author"] [language "Template languages"] [tags "Template tags"] [type "Template type"]
]

const DOTNET_TEST_LOGGERS = [[value description];
    [console "Results on the console"]
    [trx "A Visual Studio test results (.trx) file"]
    [html "An HTML report"]
]

const DOTNET_TEST_COLLECTORS = [[value description];
    ["XPlat Code Coverage" "Coverlet code coverage (Cobertura)"]
    ["Code Coverage" "Microsoft code coverage"]
]

const DOTNET_DUMP_TYPES = [[value description]; [full "A full dump"] [mini "A minidump"] [none "No dump"]]

const DOTNET_FORMAT_SEVERITIES = [[value description];
    [info "Info, warnings and errors"] [warn "Warnings and errors (default)"] [error "Errors only"]
]

const DOTNET_REFERENCE_COMMANDS = [[value description];
    [package "A NuGet package reference"]
    [reference "A project-to-project reference"]
]

const DOTNET_SLN_COMMANDS = [[value description];
    [add "Add projects to the solution"]
    [list "List the projects in the solution"]
    [remove "Remove projects from the solution"]
    [migrate "Convert the solution to .slnx"]
]

const DOTNET_WATCH_COMMANDS = [[value description];
    [run "Build and run the project (default)"]
    [test "Run the tests"]
    [build "Build the project"]
]

const DOTNET_NUGET_CACHES = [[value description];
    [all "Every cache"]
    [http-cache "Downloaded package metadata"]
    [global-packages "Extracted packages (~/.nuget/packages)"]
    [temp "Temporary files"]
    [plugins-cache "Credential plugin results"]
]

const DOTNET_WORKLOADS = [[value description];
    [maui "All .NET MAUI platforms"]
    [maui-android ".NET MAUI for Android"]
    [maui-ios ".NET MAUI for iOS"]
    [maui-maccatalyst ".NET MAUI for Mac Catalyst"]
    [maui-windows ".NET MAUI for Windows"]
    [android ".NET for Android"]
    [ios ".NET for iOS"]
    [maccatalyst ".NET for Mac Catalyst"]
    [macos ".NET for macOS"]
    [tvos ".NET for tvOS"]
    [wasm-tools "WebAssembly build tools"]
    [wasm-experimental "Experimental WebAssembly tools"]
    [wasi-experimental "Experimental WASI tools"]
]

# Project and solution files below the working directory (four levels deep), as relative paths;
# bin/, obj/ and hidden directories are skipped, and the glob's reads refresh the rows.
@refresh once
def dotnet-projects []: nothing -> table<path: string, kind: string, description: string> {
    let kinds = {csproj: 'C# project', fsproj: 'F# project', vbproj: 'Visual Basic project', sln: 'Solution', slnx: 'Solution (XML)'}
    try {
        glob --depth 4 --no-dir '**/*.{csproj,fsproj,vbproj,sln,slnx}' --exclude ['**/bin/**' '**/obj/**' '**/node_modules/**' '**/.*/**']
        | each {|f|
                let ext = $f | path parse | get extension
                {path: ($f | path relative-to $env.PWD), kind: (if $ext in [sln slnx] { 'solution' } else { 'project' }), description: ($kinds | get $ext)}
            }
        | sort-by kind path
    } catch { [] }
}

# The target frameworks of the project (or of the working directory's projects), then the
# frameworks dotnet knows.
@refresh once
def dotnet-frameworks [--project: string]: nothing -> table<framework: string, description: string> {
    let declared = dotnet-project-files $project | each {|file|
            dotnet-project-elements $file TargetFramework | append (dotnet-project-elements $file TargetFrameworks)
            | each { dotnet-element-text | split row ';' } | flatten | str trim
            | where {|f| $f != '' and not ($f starts-with '$') }
            | each {|f| {framework: $f, description: $"Target of ($file | path basename)"} }
        }
        | flatten
    $declared | append ($DOTNET_FRAMEWORKS | rename framework) | uniq-by framework
}

# The package and project references of the project (or of the working directory's projects);
# `command` says which (package or reference).
@refresh once
def dotnet-references [--project: string]: nothing -> table<reference: string, command: string, description: string> {
    dotnet-project-files $project | each {|file|
        let name = $file | path basename
        let packages = dotnet-project-elements $file PackageReference | where {|e| $e.attributes.Include? != null }
            | each {|e|
                    let version = $e.attributes.Version? | default ($e.content | where tag? == Version | get -o 0 | default {} | dotnet-element-text)
                    {reference: $e.attributes.Include, command: package, description: ([$version $"in ($name)"] | where $it != '' | str join ' ')}
                }
        let projects = dotnet-project-elements $file ProjectReference | where {|e| $e.attributes.Include? != null }
            | each {|e| {reference: ($e.attributes.Include | str replace -a '\' '/'), command: reference, description: $"Referenced by ($name)"} }
        $packages | append $projects
    }
    | flatten | uniq-by reference
}

# The projects a solution can take (`command` add: the projects below the working directory) or
# lists (`command` remove), for the solution given or the one in the working directory.
@refresh once
def dotnet-sln-projects [--solution: string]: nothing -> table<path: string, command: string, description: string> {
    let solutions = if ($solution | is-empty) { glob '*.{sln,slnx}' } else { [$solution] }
    let members = $solutions | each {|s|
            dotnet-solution-members $s | each {|p| {path: $p, command: remove, description: $"In ($s | path basename)"} }
        }
        | flatten
    dotnet-projects | where kind == project | each {|p| {path: $p.path, command: add, description: $p.description} }
    | append $members
}

# The projects a project can reference, for the `reference` command of `dotnet add PROJECT`.
@refresh once
def dotnet-reference-targets []: nothing -> table<reference: string, command: string, description: string> {
    dotnet-projects | where kind == project | each {|p| {reference: $p.path, command: reference, description: $p.description} }
}

# The launch profiles in Properties/launchSettings.json of the project.
@refresh once
def dotnet-launch-profiles [--project: string]: nothing -> table<profile: string, description: string> {
    dotnet-project-files $project | each {|file|
        let settings = $file | path dirname | path join Properties launchSettings.json
        if not ($settings | path exists) { return [] }
        try { open --raw $settings | from json | get -o profiles | default {} | transpose profile settings } catch { [] }
        | each {|p| {profile: $p.profile, description: ([$p.settings.commandName? $p.settings.applicationUrl?] | compact --empty | str join ', ')} }
    }
    | flatten | uniq-by profile
}

# The installed SDKs (`dotnet --list-sdks`).
@refresh once
def dotnet-sdks []: nothing -> table<sdk: string, description: string> {
    dotnet-quiet [--list-sdks] | default '' | lines | parse --regex '^(?<sdk>\S+) \[(?<description>.*)\]$'
}

# The installed versions of the shared runtime (`dotnet --list-runtimes`).
@refresh once
def dotnet-runtimes []: nothing -> table<runtime: string, description: string> {
    dotnet-quiet [--list-runtimes] | default '' | lines
    | parse --regex '^(?<framework>Microsoft\.NETCore\.App) (?<runtime>\S+) \[(?<location>.*)\]$'
    | each {|r| {runtime: $r.runtime, description: $"($r.framework) in ($r.location)"} }
}

# The installed templates (`dotnet new list`), one row per short name and language, so
# `--language` and `--type` narrow them.
@refresh once
def dotnet-templates []: nothing -> table<template: string, language: string, type: string, description: string> {
    let text = dotnet-quiet [new list --columns-all]
    if $text == null { return [] }
    dotnet-text-table $text | each {|t|
        let languages = $t.Language? | default '' | str replace -a -r '[\[\]]' '' | split row ',' | str trim | where $it != ''
        $t.'Short Name' | split row ',' | str trim | each {|short|
            $languages | default -e [''] | each {|language|
                {template: $short, language: $language, type: ($t.Type? | default ''), description: ($"($t.'Template Name') ($t.Language? | default '')" | str trim)}
            }
        }
        | flatten
    }
    | flatten
}

# The tools of the local manifest, or with `--global` the user's global tools.
@refresh --watch [.config/dotnet-tools.json ~/.dotnet/tools/.store]
def dotnet-tools [--global]: nothing -> table<package: string, description: string> {
    if $global {
        dotnet-text-table (dotnet-quiet [tool list --global] | default '')
        | each {|t| {package: $t.'Package Id', description: $"($t.Version) \(($t.Commands))"} }
    } else {
        dotnet-local-tools | each {|t| {package: $t.package, description: $"($t.version) \(($t.commands | str join ', '))"} }
    }
}

# The commands of the local tools, for `dotnet tool run`.
@refresh --watch [.config/dotnet-tools.json]
def dotnet-tool-commands []: nothing -> table<command: string, description: string> {
    dotnet-local-tools | each {|t| $t.commands | each {|c| {command: $c, description: $"($t.package) ($t.version)"} } } | flatten
}

# The installed workloads (`dotnet workload list`).
@refresh 1min
def dotnet-installed-workloads []: nothing -> table<workload: string, description: string> {
    dotnet-text-table (dotnet-quiet [workload list] | default '')
    | each {|w| {workload: $w.'Installed Workload Id', description: $w.'Installation Source'} }
}

# The package sources of the NuGet.Config in the working directory and of the user.
@refresh once
def dotnet-nuget-sources []: nothing -> table<source: string, description: string> {
    let user = if $nu.os-info.name == windows {
        $env.APPDATA? | default '' | path join NuGet NuGet.Config
    } else {
        $nu.home-dir | path join .nuget NuGet NuGet.Config
    }
    [nuget.config NuGet.Config NuGet.config $user] | where { path exists } | each {|file|
        let config = try { open --raw $file | from xml } catch { return [] }
        let sections = $config.content? | default [] | where tag? != null
        let disabled = $sections | where tag == disabledPackageSources | get -o 0.content | default []
            | where tag? == add | each {|a| $a.attributes.key? }
        $sections | where tag == packageSources | get -o 0.content | default [] | where tag? == add
        | each {|s|
                let off = if $s.attributes.key in $disabled { ' (disabled)' } else { '' }
                {source: $s.attributes.key, description: $"($s.attributes.value? | default '')($off)"}
            }
    }
    | flatten | uniq-by source
}

# An MSBuild property, NAME=VALUE (`-p:Configuration=Release`).
type dotnet-property = ["Configuration=" string@$DOTNET_CONFIGURATIONS]
    | ["RuntimeIdentifier=" string@$DOTNET_RUNTIMES]
    | [name: string@$DOTNET_MSBUILD_PROPERTIES "=" (value: string@none)?]

# An environment variable for the app, NAME=VALUE.
type dotnet-env = [name: string@env "=" (value: string@none)?]

# A test logger and its options: `trx;LogFileName=results.trx`, `console;verbosity=detailed`.
type dotnet-logger = [
    logger: string@$DOTNET_TEST_LOGGERS
    (";" ("verbosity=" string@$DOTNET_VERBOSITY | "LogFileName=" path | "LogFilePrefix=" string@none))*
]

# --- dotnet ---------------------------------------------------------------------------------------

# Information about dotnet instead of a command.
export extern dotnet [
    (
        --help(-h)  # Show help
        | --version  # Print the version of the SDK in use
        | --info  # Print information about the .NET installation
        | --list-sdks  # List the installed SDKs
        | --list-runtimes  # List the installed runtimes
    )
]

# The .NET CLI: run an app, or one of the commands below.
export extern dotnet [
    app?: path  # The application (.dll) to run
    ...app_arguments: string@none  # Arguments for the application
    --diagnostics(-d)  # Print diagnostic output
    --additionalprobingpath*: directory  # Another directory to probe for assemblies
    --additional-deps: path  # An additional .deps.json file
    --depsfile: path  # The app's .deps.json file
    --runtimeconfig: path  # The app's .runtimeconfig.json file
    --fx-version: string@dotnet-runtimes.runtime  # The shared runtime version to run on
    --roll-forward: string@$DOTNET_ROLL_FORWARD  # How to pick a newer runtime when the requested one is missing
]

# Show the help of a command.
export extern "dotnet help" [
    command?: string@none  # The command to show help for
    --help(-h)  # Show help
]

# Build a project and its dependencies.
@at-most-one [--runtime --arch]
@at-most-one [--runtime --os]
export extern "dotnet build" [
    project?: string@dotnet-projects.path  # Project, solution or C# file (default: the one in the working directory)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration
    --framework(-f): string@dotnet-frameworks.framework  # Target framework (one the project targets)
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime identifier
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --os: string@$DOTNET_OSES  # Target operating system
    --use-current-runtime  # Target the SDK's own runtime
    --[no-]self-contained  # Include the .NET runtime with the app
    --output(-o): directory  # Output directory
    --artifacts-path: directory  # Put every build output under this directory
    --version-suffix: string@none  # Value of $(VersionSuffix)
    --no-restore  # Do not restore before building
    --no-dependencies  # Do not build project-to-project references
    --no-incremental  # Rebuild everything
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source for the restore
    --force  # Re-resolve every dependency in the restore
    --property(-p)*: dotnet-property  # Set an MSBuild property (NAME=VALUE)
    "-p:<property>"*: dotnet-property  # Set an MSBuild property (-p:NAME=VALUE)
    "--property:<property>"*: dotnet-property  # Set an MSBuild property (--property:NAME=VALUE)
    --verbosity(-v): string@$DOTNET_VERBOSITY  # MSBuild verbosity
    --tl  # Use the terminal logger
    "--tl:<mode>": string@$DOTNET_TERMINAL_LOGGER  # When to use the terminal logger
    --interactive  # Allow prompts, such as for authentication
    --disable-build-servers  # Do not use persistent build servers
    --nologo  # Do not print the startup banner
    --help(-h)  # Show help
]

# Shut down the build servers started by builds.
export extern "dotnet build-server" [
    --help(-h)  # Show help
]

# Shut down build servers (all of them unless some are named).
export extern "dotnet build-server shutdown" [
    --msbuild  # Shut down the MSBuild node reuse servers
    --vbcscompiler  # Shut down the C# and Visual Basic compiler server
    --razor  # Shut down the Razor build server
    --help(-h)  # Show help
]

# Clean the build outputs of a project.
export extern "dotnet clean" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration
    --framework(-f): string@dotnet-frameworks.framework  # Target framework (one the project targets)
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime identifier
    --output(-o): directory  # Output directory to clean
    --artifacts-path: directory  # The artifacts directory to clean
    --property(-p)*: dotnet-property  # Set an MSBuild property (NAME=VALUE)
    "-p:<property>"*: dotnet-property  # Set an MSBuild property (-p:NAME=VALUE)
    --verbosity(-v): string@$DOTNET_VERBOSITY  # MSBuild verbosity
    --tl  # Use the terminal logger
    "--tl:<mode>": string@$DOTNET_TERMINAL_LOGGER  # When to use the terminal logger
    --interactive  # Allow prompts, such as for authentication
    --nologo  # Do not print the startup banner
    --help(-h)  # Show help
]

# Apply the code style of .editorconfig to a project or solution.
export extern "dotnet format" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --diagnostics*: string@none  # Only fix these diagnostic ids
    --exclude-diagnostics*: string@none  # Do not fix these diagnostic ids
    --severity: string@$DOTNET_FORMAT_SEVERITIES  # Lowest severity to fix
    --verify-no-changes  # Fail if formatting would change files, without changing them
    --include*: path  # Only format these files or directories
    --exclude*: path  # Do not format these files or directories
    --include-generated  # Also format generated code
    --no-restore  # Do not restore before formatting
    --binarylog: path  # Write an MSBuild binary log to this file
    --report: path  # Write a JSON report to this file or directory
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Fix whitespace only.
export extern "dotnet format whitespace" [
    project?: string@dotnet-projects.path  # Project or solution (or a directory with --folder)
    --folder  # Treat the argument as a plain directory, without a project
    --include*: path  # Only format these files or directories
    --exclude*: path  # Do not format these files or directories
    --verify-no-changes  # Fail if formatting would change files, without changing them
    --report: path  # Write a JSON report to this file or directory
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Fix code style issues.
export extern "dotnet format style" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --diagnostics*: string@none  # Only fix these diagnostic ids
    --exclude-diagnostics*: string@none  # Do not fix these diagnostic ids
    --severity: string@$DOTNET_FORMAT_SEVERITIES  # Lowest severity to fix
    --include*: path  # Only format these files or directories
    --exclude*: path  # Do not format these files or directories
    --verify-no-changes  # Fail if formatting would change files, without changing them
    --no-restore  # Do not restore before formatting
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Fix analyzer issues.
export extern "dotnet format analyzers" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --diagnostics*: string@none  # Only fix these diagnostic ids
    --exclude-diagnostics*: string@none  # Do not fix these diagnostic ids
    --severity: string@$DOTNET_FORMAT_SEVERITIES  # Lowest severity to fix
    --include*: path  # Only format these files or directories
    --exclude*: path  # Do not format these files or directories
    --verify-no-changes  # Fail if formatting would change files, without changing them
    --no-restore  # Do not restore before formatting
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Run MSBuild directly.
export extern "dotnet msbuild" [
    project?: path        # The project or solution file (default: the one in the current directory)
    ...switches: string@none  # MSBuild switches, like -t:Target or -p:Name=Value
]

# Create a NuGet package.
export extern "dotnet pack" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration (default Release)
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime identifier
    --output(-o): directory  # Directory for the packages
    --artifacts-path: directory  # Put every build output under this directory
    --version-suffix: string@none  # Value of $(VersionSuffix)
    --include-symbols  # Also create symbols packages
    --include-source  # Include the source files in the symbols package
    --serviceable(-s)  # Mark the package serviceable
    --no-build  # Pack without building first (implies --no-restore)
    --no-restore  # Do not restore before building
    --property(-p)*: dotnet-property  # Set an MSBuild property (NAME=VALUE)
    "-p:<property>"*: dotnet-property  # Set an MSBuild property (-p:NAME=VALUE)
    --verbosity(-v): string@$DOTNET_VERBOSITY  # MSBuild verbosity
    --tl  # Use the terminal logger
    "--tl:<mode>": string@$DOTNET_TERMINAL_LOGGER  # When to use the terminal logger
    --interactive  # Allow prompts, such as for authentication
    --nologo  # Do not print the startup banner
    --help(-h)  # Show help
]

# Publish an app and its dependencies for deployment.
@at-most-one [--runtime --arch]
@at-most-one [--runtime --os]
export extern "dotnet publish" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration (default Release)
    --framework(-f): string@dotnet-frameworks.framework  # Target framework (one the project targets)
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime identifier
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --os: string@$DOTNET_OSES  # Target operating system
    --use-current-runtime  # Target the SDK's own runtime
    --[no-]self-contained  # Include the .NET runtime with the app
    --output(-o): directory  # Output directory
    --artifacts-path: directory  # Put every build output under this directory
    --manifest*: path  # Exclude the packages listed in this target manifest
    --version-suffix: string@none  # Value of $(VersionSuffix)
    --no-build  # Publish without building first (implies --no-restore)
    --no-restore  # Do not restore before building
    --no-dependencies  # Do not build project-to-project references
    --property(-p)*: dotnet-property  # Set an MSBuild property (NAME=VALUE)
    "-p:<property>"*: dotnet-property  # Set an MSBuild property (-p:NAME=VALUE)
    "--property:<property>"*: dotnet-property  # Set an MSBuild property (--property:NAME=VALUE)
    --verbosity(-v): string@$DOTNET_VERBOSITY  # MSBuild verbosity
    --tl  # Use the terminal logger
    "--tl:<mode>": string@$DOTNET_TERMINAL_LOGGER  # When to use the terminal logger
    --interactive  # Allow prompts, such as for authentication
    --disable-build-servers  # Do not use persistent build servers
    --nologo  # Do not print the startup banner
    --help(-h)  # Show help
]

# Restore the dependencies and tools of a project.
@at-most-one [--locked-mode --force-evaluate]
export extern "dotnet restore" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to restore from
    --packages: directory  # Directory for the restored packages
    --configfile: path  # The NuGet.Config to use
    --runtime(-r)*: string@$DOTNET_RUNTIMES  # Runtime to restore packages for
    --use-current-runtime  # Restore for the SDK's own runtime
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --os: string@$DOTNET_OSES  # Target operating system
    --force(-f)  # Re-resolve every dependency, even when the last restore succeeded
    --no-http-cache  # Do not cache HTTP requests
    --ignore-failed-sources  # Treat failing sources as warnings
    --disable-parallel  # Restore one project at a time
    --no-dependencies  # Do not restore project-to-project references
    --use-lock-file  # Write and use packages.lock.json
    --locked-mode  # Fail if packages.lock.json would change
    --lock-file-path: path  # Where to write the lock file
    --force-evaluate  # Re-evaluate every dependency even with a lock file
    --artifacts-path: directory  # Put every build output under this directory
    --property(-p)*: dotnet-property  # Set an MSBuild property (NAME=VALUE)
    "-p:<property>"*: dotnet-property  # Set an MSBuild property (-p:NAME=VALUE)
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --tl  # Use the terminal logger
    "--tl:<mode>": string@$DOTNET_TERMINAL_LOGGER  # When to use the terminal logger
    --interactive  # Allow prompts, such as for authentication
    --disable-build-servers  # Do not use persistent build servers
    --help(-h)  # Show help
]

# Build and run a project.
@at-most-one [--launch-profile --no-launch-profile]
@at-most-one [--project --file]
@at-most-one [--runtime --arch]
@at-most-one [--runtime --os]
export extern "dotnet run" [
    --project: string@dotnet-projects.path(kind: project)  # The project to run (default: the one in the working directory)
    --file: path  # A file-based C# app to run
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration
    --framework(-f): string@dotnet-frameworks.framework  # Target framework (one the project targets)
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime identifier
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --os: string@$DOTNET_OSES  # Target operating system
    --[no-]self-contained  # Include the .NET runtime with the app
    --launch-profile: string@dotnet-launch-profiles.profile  # Launch profile from launchSettings.json
    --no-launch-profile  # Ignore launchSettings.json
    --environment(-e)*: dotnet-env  # Set an environment variable for the app (NAME=VALUE)
    --no-build  # Run without building first
    --no-restore  # Do not restore before building
    --no-dependencies  # Do not build project-to-project references
    --property(-p)*: dotnet-property  # Set an MSBuild property (NAME=VALUE)
    "-p:<property>"*: dotnet-property  # Set an MSBuild property (-p:NAME=VALUE)
    --verbosity(-v): string@$DOTNET_VERBOSITY  # MSBuild verbosity
    --tl  # Use the terminal logger
    "--tl:<mode>": string@$DOTNET_TERMINAL_LOGGER  # When to use the terminal logger
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
    --
    ...app_arguments: string@none  # Arguments for the app
]

# Run the tests of a project or solution.
@at-most-one [--runtime --arch]
@at-most-one [--runtime --os]
export extern "dotnet test" [
    project?: string@dotnet-projects.path  # Project, solution, directory or test .dll (default: the working directory)
    --filter: string@none  # Only run the tests matching this expression (FullyQualifiedName~Foo)
    --list-tests(-t)  # List the tests instead of running them
    --settings(-s): path  # The .runsettings file
    --logger(-l)*: dotnet-logger  # A logger for the results (trx;LogFileName=out.trx)
    --results-directory: directory  # Directory for the test results
    --collect*: string@$DOTNET_TEST_COLLECTORS  # Enable a data collector
    --blame  # Find the test that crashes the test host
    --blame-crash  # Collect a crash dump when the test host crashes
    --blame-crash-dump-type: string@$DOTNET_DUMP_TYPES  # Kind of crash dump
    --blame-hang  # Collect a hang dump when a test exceeds --blame-hang-timeout
    --blame-hang-dump-type: string@$DOTNET_DUMP_TYPES  # Kind of hang dump
    --blame-hang-timeout: string@none  # Per-test timeout for hang dumps (90s, 5min)
    --diag(-d): path  # Write diagnostic logs to this file
    --test-adapter-path*: directory  # Directory of extra test adapters
    --environment(-e)*: dotnet-env  # Set an environment variable for the test host (NAME=VALUE)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration
    --framework(-f): string@dotnet-frameworks.framework  # Target framework (one the project targets)
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime identifier
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --os: string@$DOTNET_OSES  # Target operating system
    --output(-o): directory  # Directory of the binaries to run
    --artifacts-path: directory  # Put every build output under this directory
    --no-build  # Test without building first (implies --no-restore)
    --no-restore  # Do not restore before building
    --property(-p)*: dotnet-property  # Set an MSBuild property (NAME=VALUE)
    "-p:<property>"*: dotnet-property  # Set an MSBuild property (-p:NAME=VALUE)
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --tl  # Use the terminal logger
    "--tl:<mode>": string@$DOTNET_TERMINAL_LOGGER  # When to use the terminal logger
    --interactive  # Allow prompts, such as for authentication
    --nologo  # Do not print the startup banner
    --help(-h)  # Show help
    --
    ...runsettings: string@none  # RunSettings overrides (MSTest.DeploymentEnabled=false)
]

# Run a command whenever the source files change.
@at-most-one [--quiet --verbose]
export extern "dotnet watch" [
    command?: string@$DOTNET_WATCH_COMMANDS  # The dotnet command to run (default run)
    ...command_arguments: string@none  # Arguments for the command
    --project: string@dotnet-projects.path(kind: project)  # The project to watch
    --list  # List the watched files and exit
    --no-hot-reload  # Restart instead of applying changes with hot reload
    --non-interactive  # Never prompt; restart on rude edits
    --quiet(-q)  # Only print errors
    --verbose  # Print more output
    --help(-h)  # Show help
]

# --- dotnet new -----------------------------------------------------------------------------------

# Create a project, file or solution from a template.
export extern "dotnet new" [
    template?: string@dotnet-templates.template  # The template's short name
    --output(-o): directory  # Where to create the output (default: the working directory)
    --name(-n): string@none  # Name of the output (default: the directory name)
    (
        --language: string@$DOTNET_LANGUAGES  # The template's language
        | -lang: string@$DOTNET_LANGUAGES  # The template's language
    )?
    --type: string@$DOTNET_TEMPLATE_TYPES  # The template's type
    --framework(-f): string@$DOTNET_FRAMEWORKS  # Target framework (for templates that take one)
    --project: string@dotnet-projects.path(kind: project)  # The project to evaluate the template in
    --dry-run  # Show what would be created, without creating it
    --force  # Overwrite existing files
    --no-update-check  # Do not check for template package updates
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --diagnostics(-d)  # Print diagnostic output
    --help(-h)  # Show help
]

# Create a global.json that pins the SDK.
export extern "dotnet new globaljson" [
    --sdk-version: string@dotnet-sdks.sdk  # The SDK version to pin
    --roll-forward: string@$DOTNET_ROLL_FORWARD  # How to pick a newer SDK when that one is missing
    --output(-o): directory  # Where to create global.json (default: the working directory)
    --force  # Overwrite an existing global.json
    --dry-run  # Show what would be created, without creating it
    --help(-h)  # Show help
]

# Show details of a template package.
export extern "dotnet new details" [
    package: string@none  # The template package id
    --interactive  # Allow prompts, such as for authentication
    --add-source*: string@dotnet-nuget-sources.source  # Another NuGet source to search
    --help(-h)  # Show help
]

# Install a template package.
export extern "dotnet new install" [
    ...packages: string@none  # NuGet package ids (id@version), .nupkg files or directories
    --force  # Install even if the package conflicts with another
    --interactive  # Allow prompts, such as for authentication
    --add-source*: string@dotnet-nuget-sources.source  # Another NuGet source to install from
    --help(-h)  # Show help
]

# List the installed templates.
export extern "dotnet new list" [
    template?: string@dotnet-templates.template  # Only list templates whose name contains this text
    --author: string@none  # Only templates by this author
    (
        --language: string@$DOTNET_LANGUAGES  # Only templates in this language
        | -lang: string@$DOTNET_LANGUAGES  # Only templates in this language
    )?
    --type: string@$DOTNET_TEMPLATE_TYPES  # Only templates of this type
    --tag: string@none  # Only templates with this tag
    --columns: list<string@$DOTNET_NEW_COLUMNS>  # Columns to show
    --columns-all  # Show every column
    --ignore-constraints  # Also list templates whose constraints are not met
    --output(-o): directory  # List the templates that can be created in this directory
    --help(-h)  # Show help
]

# Search NuGet.org for templates.
export extern "dotnet new search" [
    template?: string@none  # Text to search for
    --author: string@none  # Only templates by this author
    (
        --language: string@$DOTNET_LANGUAGES  # Only templates in this language
        | -lang: string@$DOTNET_LANGUAGES  # Only templates in this language
    )?
    --type: string@$DOTNET_TEMPLATE_TYPES  # Only templates of this type
    --tag: string@none  # Only templates with this tag
    --package: string@none  # Only templates in this package
    --columns: list<string@$DOTNET_NEW_COLUMNS>  # Columns to show
    --columns-all  # Show every column
    --help(-h)  # Show help
]

# Uninstall a template package (without one, list the installed packages).
export extern "dotnet new uninstall" [
    package?: string@none  # The template package id or path
    --help(-h)  # Show help
]

# Update the installed template packages.
export extern "dotnet new update" [
    --check-only  # Only check for updates
    --interactive  # Allow prompts, such as for authentication
    --add-source*: string@dotnet-nuget-sources.source  # Another NuGet source to search
    --help(-h)  # Show help
]

# --- dotnet package and reference -----------------------------------------------------------------

# Add a package or project reference to a project.
export extern "dotnet add" [
    project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    command?: string@$DOTNET_REFERENCE_COMMANDS  # What to add
    ...references: string@dotnet-reference-targets.reference  # The projects to reference (with `reference`)
    --help(-h)  # Show help
]

# Add a NuGet package reference to the project.
@at-most-one [--version --prerelease]
export extern "dotnet add package" [
    package: string@none  # The package id
    --version(-v): string@none  # The package version
    --prerelease  # Allow prerelease versions
    --framework(-f): string@dotnet-frameworks.framework  # Only add it for this target framework
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    --package-directory: directory  # Directory to restore the package to
    --no-restore  # Add the reference without restoring
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# Add project-to-project references to the project.
export extern "dotnet add reference" [
    ...references: string@dotnet-projects.path(kind: project)  # The projects to reference
    --framework(-f): string@dotnet-frameworks.framework  # Only add them for this target framework
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# List the package or project references of a project.
export extern "dotnet list" [
    project: string@dotnet-projects.path  # The project or solution (default: the one in the working directory)
    command?: string@$DOTNET_REFERENCE_COMMANDS  # What to list
    --help(-h)  # Show help
]

# List the package references of the project or solution.
@at-most-one [--outdated --deprecated --vulnerable]
export extern "dotnet list package" [
    --outdated  # Only packages with newer versions
    --deprecated  # Only deprecated packages
    --vulnerable  # Only packages with known vulnerabilities
    --include-transitive  # Include transitive packages
    --include-prerelease  # Consider prerelease versions (with --outdated)
    --highest-patch  # Only consider newer patches (with --outdated)
    --highest-minor  # Only consider newer minor versions (with --outdated)
    --framework(-f)*: string@dotnet-frameworks.framework  # Only this target framework
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to check against
    --config: path  # The NuGet.Config to use
    --format: string@[console json]  # Output format
    --output-version: int@none  # Version of the JSON output
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# List the project-to-project references of the project.
export extern "dotnet list reference" [
    --help(-h)  # Show help
]

# Remove a package or project reference from a project.
export extern "dotnet remove" [
    project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    command?: string@$DOTNET_REFERENCE_COMMANDS  # What to remove
    ...references: string@dotnet-references.reference  # The packages or projects to remove
    --help(-h)  # Show help
]

# Remove a NuGet package reference from the project.
export extern "dotnet remove package" [
    package: string@dotnet-references.reference(command: package)  # The package id
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# Remove project-to-project references from the project.
export extern "dotnet remove reference" [
    ...references: string@dotnet-references.reference(command: reference)  # The referenced projects
    --framework(-f): string@dotnet-frameworks.framework  # Only remove them for this target framework
    --help(-h)  # Show help
]

# Manage the NuGet package references of a project.
export extern "dotnet package" [
    --help(-h)  # Show help
]

# Add a NuGet package reference to a project.
@at-most-one [--version --prerelease]
export extern "dotnet package add" [
    package: string@none  # The package id (id@version also works)
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --version(-v): string@none  # The package version
    --prerelease  # Allow prerelease versions
    --framework(-f): string@dotnet-frameworks.framework  # Only add it for this target framework
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    --package-directory: directory  # Directory to restore the package to
    --no-restore  # Add the reference without restoring
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# List the package references of a project or solution.
@at-most-one [--outdated --deprecated --vulnerable]
export extern "dotnet package list" [
    --project: string@dotnet-projects.path  # The project or solution (default: the one in the working directory)
    --outdated  # Only packages with newer versions
    --deprecated  # Only deprecated packages
    --vulnerable  # Only packages with known vulnerabilities
    --include-transitive  # Include transitive packages
    --include-prerelease  # Consider prerelease versions (with --outdated)
    --framework(-f)*: string@dotnet-frameworks.framework  # Only this target framework
    --format: string@[console json]  # Output format
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Remove a NuGet package reference from a project.
export extern "dotnet package remove" [
    package: string@dotnet-references.reference(command: package)  # The package id
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# Search the NuGet sources for packages.
export extern "dotnet package search" [
    term?: string@none  # Text to search for
    --source*: string@dotnet-nuget-sources.source  # NuGet source to search
    --exact-match  # Only the package with exactly this id
    --prerelease  # Include prerelease versions
    --take: int@none  # Number of results (default 20)
    --skip: int@none  # Number of results to skip
    --format: string@[table json]  # Output format
    --verbosity: string@[minimal normal detailed]  # Detail of the JSON output
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# Manage the project-to-project references of a project.
export extern "dotnet reference" [
    --help(-h)  # Show help
]

# Add project-to-project references to a project.
export extern "dotnet reference add" [
    ...references: string@dotnet-projects.path(kind: project)  # The projects to reference
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --framework(-f): string@dotnet-frameworks.framework  # Only add them for this target framework
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# List the project-to-project references of a project.
export extern "dotnet reference list" [
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --help(-h)  # Show help
]

# Remove project-to-project references from a project.
export extern "dotnet reference remove" [
    ...references: string@dotnet-references.reference(command: reference)  # The referenced projects
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --framework(-f): string@dotnet-frameworks.framework  # Only remove them for this target framework
    --help(-h)  # Show help
]

# --- dotnet sln -----------------------------------------------------------------------------------

# Manage the projects of a solution file.
@alias [solution]
export extern "dotnet sln" [
    solution: string@dotnet-projects.path(kind: solution)  # The solution file (default: the one in the working directory)
    command?: string@$DOTNET_SLN_COMMANDS  # What to do
    ...projects: string@dotnet-sln-projects.path  # The projects to add or remove
    --help(-h)  # Show help
]

# Add projects to the solution.
@at-most-one [--in-root --solution-folder]
export extern "dotnet sln add" [
    ...projects: string@dotnet-sln-projects.path(command: add)  # The projects to add
    --in-root  # Put the projects at the root of the solution
    --solution-folder(-s): string@none  # The solution folder to put them in
    --include-references  # Also add the projects they reference
    --help(-h)  # Show help
]

# List the projects in the solution.
export extern "dotnet sln list" [
    --solution-folders  # List the solution folders instead
    --help(-h)  # Show help
]

# Convert the solution to the XML (.slnx) format.
export extern "dotnet sln migrate" [
    --help(-h)  # Show help
]

# Remove projects from the solution.
export extern "dotnet sln remove" [
    ...projects: string@dotnet-sln-projects.path(command: remove)  # The projects to remove
    --help(-h)  # Show help
]

# --- dotnet tool ----------------------------------------------------------------------------------

# Install, update, run and list .NET tools.
export extern "dotnet tool" [
    --help(-h)  # Show help
]

# Install a tool.
@at-most-one [--version --prerelease]
export extern "dotnet tool install" [
    package: string@none  # The tool's package id (id@version also works)
    (
        --global(-g)  # Install for the current user, on PATH
        | --local  # Install in the local tool manifest (default)
        | --tool-path: directory  # Install in this directory
    )?
    --version: string@none  # The version to install
    --prerelease  # Allow prerelease versions
    --framework: string@$DOTNET_FRAMEWORKS  # Target framework to install the tool for
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --tool-manifest: path  # The local tool manifest
    --create-manifest-if-needed  # Create a local manifest if there is none
    --allow-downgrade  # Allow installing an older version
    --allow-roll-forward  # Let the tool run on a newer runtime
    --add-source*: string@dotnet-nuget-sources.source  # Another NuGet source
    --configfile: path  # The NuGet.Config to use
    --disable-parallel  # Restore one project at a time
    --ignore-failed-sources  # Treat failing sources as warnings
    --no-http-cache  # Do not cache HTTP requests
    --interactive  # Allow prompts, such as for authentication
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# List the installed tools.
export extern "dotnet tool list" [
    package?: string@dotnet-tools.package  # Only this tool
    (
        --global(-g)  # The tools of the current user
        | --local  # The tools of the local manifest (default)
        | --tool-path: directory  # The tools in this directory
    )?
    --format: string@[table json]  # Output format
    --help(-h)  # Show help
]

# Install the tools of the local tool manifest.
export extern "dotnet tool restore" [
    --tool-manifest: path  # The local tool manifest
    --add-source*: string@dotnet-nuget-sources.source  # Another NuGet source
    --configfile: path  # The NuGet.Config to use
    --disable-parallel  # Restore one project at a time
    --ignore-failed-sources  # Treat failing sources as warnings
    --no-http-cache  # Do not cache HTTP requests
    --interactive  # Allow prompts, such as for authentication
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Run a local tool.
export extern "dotnet tool run" [
    command: string@dotnet-tool-commands.command  # The tool's command
    ...tool_arguments: string@none  # Arguments for the tool
    --allow-roll-forward  # Let the tool run on a newer runtime
    --help(-h)  # Show help
]

# Search NuGet.org for tools.
export extern "dotnet tool search" [
    term: string@none  # Text to search for
    --detail  # Show details of each result
    --prerelease  # Include prerelease versions
    --take: int@none  # Number of results
    --skip: int@none  # Number of results to skip
    --help(-h)  # Show help
]

# Uninstall a tool.
export extern "dotnet tool uninstall" [
    package: string@dotnet-tools.package  # The tool's package id
    (
        --global(-g)  # A tool of the current user
        | --local  # A tool of the local manifest (default)
        | --tool-path: directory  # A tool in this directory
    )?
    --tool-manifest: path  # The local tool manifest
    --help(-h)  # Show help
]

# Update tools.
@at-most-one [--version --prerelease]
export extern "dotnet tool update" [
    package?: string@dotnet-tools.package  # The tool's package id
    --all  # Update every tool
    (
        --global(-g)  # A tool of the current user
        | --local  # A tool of the local manifest (default)
        | --tool-path: directory  # A tool in this directory
    )?
    --version: string@none  # The version to update to
    --prerelease  # Allow prerelease versions
    --allow-downgrade  # Allow an older version
    --framework: string@$DOTNET_FRAMEWORKS  # Target framework to install the tool for
    --tool-manifest: path  # The local tool manifest
    --add-source*: string@dotnet-nuget-sources.source  # Another NuGet source
    --configfile: path  # The NuGet.Config to use
    --disable-parallel  # Restore one project at a time
    --ignore-failed-sources  # Treat failing sources as warnings
    --no-http-cache  # Do not cache HTTP requests
    --interactive  # Allow prompts, such as for authentication
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# --- dotnet workload ------------------------------------------------------------------------------

# Manage optional workloads.
export extern "dotnet workload" [
    (
        --info  # Show information about the installed workloads
        | --version  # Show the workload set version
    )?
    --help(-h)  # Show help
]

# Delete leftover workload packs.
export extern "dotnet workload clean" [
    --all  # Also remove the workloads of other SDK versions
    --help(-h)  # Show help
]

# Configure how workloads update.
export extern "dotnet workload config" [
    --update-mode: string@[workload-set manifests]  # Update to workload sets or to the latest manifests
    --help(-h)  # Show help
]

# Show the history of workload installs and updates.
export extern "dotnet workload history" [
    --help(-h)  # Show help
]

# Install workloads.
export extern "dotnet workload install" [
    ...workloads: string@$DOTNET_WORKLOADS  # The workloads to install
    --version: string@none  # The workload set version to install
    --include-previews  # Allow prerelease workload manifests
    --skip-manifest-update  # Do not update the workload manifests
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    --configfile: path  # The NuGet.Config to use
    --temp-dir: directory  # Temporary directory for downloads
    --disable-parallel  # Download one package at a time
    --ignore-failed-sources  # Treat failing sources as warnings
    --no-http-cache  # Do not cache HTTP requests
    --interactive  # Allow prompts, such as for authentication
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# List the installed workloads.
export extern "dotnet workload list" [
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Reinstall the installed workloads.
export extern "dotnet workload repair" [
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    --configfile: path  # The NuGet.Config to use
    --interactive  # Allow prompts, such as for authentication
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Install the workloads a project needs.
export extern "dotnet workload restore" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    --configfile: path  # The NuGet.Config to use
    --skip-manifest-update  # Do not update the workload manifests
    --interactive  # Allow prompts, such as for authentication
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Search for workloads.
export extern "dotnet workload search" [
    term?: string@none  # Text to search for
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Uninstall workloads.
export extern "dotnet workload uninstall" [
    ...workloads: string@dotnet-installed-workloads.workload  # The workloads to uninstall
    --help(-h)  # Show help
]

# Update the installed workloads.
export extern "dotnet workload update" [
    --version: string@none  # The workload set version to update to
    --include-previews  # Allow prerelease workload manifests
    --from-previous-sdk  # Also update the workloads of the previous SDK
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    --configfile: path  # The NuGet.Config to use
    --temp-dir: directory  # Temporary directory for downloads
    --disable-parallel  # Download one package at a time
    --ignore-failed-sources  # Treat failing sources as warnings
    --no-http-cache  # Do not cache HTTP requests
    --interactive  # Allow prompts, such as for authentication
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# --- dotnet nuget ---------------------------------------------------------------------------------

# Manage NuGet sources, caches and packages.
export extern "dotnet nuget" [
    --help(-h)  # Show help
]

# Add a configuration.
export extern "dotnet nuget add" [
    --help(-h)  # Show help
]

# Add a NuGet source.
export extern "dotnet nuget add source" [
    source: string@none  # The source's URL or directory
    --name(-n): string@none  # Name of the source
    --username(-u): string@users  # User name for an authenticated source
    --password(-p): string@none  # Password for an authenticated source
    --store-password-in-clear-text  # Store the password unencrypted
    --valid-authentication-types: list<string@[basic negotiate kerberos ntlm digest]>  # Authentication types to try
    --protocol-version: string@["2" "3"]  # NuGet protocol version
    --allow-insecure-connections  # Allow an HTTP source
    --configfile: path  # The NuGet.Config to change
    --help(-h)  # Show help
]

# Delete or unlist a package on a server.
export extern "dotnet nuget delete" [
    package: string@none  # The package id
    version: string@none  # The package version
    --source(-s): string@dotnet-nuget-sources.source  # The server
    --api-key(-k): string@none  # API key for the server
    --non-interactive  # Do not ask for confirmation
    --no-service-endpoint  # Do not append api/v2/package to the source URL
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# Disable a configuration.
export extern "dotnet nuget disable" [
    --help(-h)  # Show help
]

# Disable a NuGet source.
export extern "dotnet nuget disable source" [
    name: string@dotnet-nuget-sources.source  # Name of the source
    --configfile: path  # The NuGet.Config to change
    --help(-h)  # Show help
]

# Enable a configuration.
export extern "dotnet nuget enable" [
    --help(-h)  # Show help
]

# Enable a NuGet source.
export extern "dotnet nuget enable source" [
    name: string@dotnet-nuget-sources.source  # Name of the source
    --configfile: path  # The NuGet.Config to change
    --help(-h)  # Show help
]

# List configurations.
export extern "dotnet nuget list" [
    --help(-h)  # Show help
]

# List the NuGet sources.
export extern "dotnet nuget list source" [
    --format: string@[detailed short]  # Output format
    --configfile: path  # The NuGet.Config to read
    --help(-h)  # Show help
]

# Show or clear the NuGet caches.
export extern "dotnet nuget locals" [
    cache: string@$DOTNET_NUGET_CACHES  # Which cache
    (
        --clear(-c)  # Clear the cache
        | --list(-l)  # Show where the cache is
    )
    --force-english-output  # Print the output in English
    --help(-h)  # Show help
]

# Push a package to a server.
export extern "dotnet nuget push" [
    package: path  # The .nupkg file (wildcards allowed)
    --source(-s): string@dotnet-nuget-sources.source  # The server
    --api-key(-k): string@none  # API key for the server
    --symbol-source: string@none  # The symbol server
    --symbol-api-key: string@none  # API key for the symbol server
    --skip-duplicate  # Treat a package that already exists as a warning
    --no-symbols(-n)  # Do not push symbols
    --no-service-endpoint  # Do not append api/v2/package to the source URL
    --timeout(-t): int@none  # Timeout in seconds (default 300)
    --disable-buffering(-d)  # Do not buffer the upload
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
]

# Remove a configuration.
export extern "dotnet nuget remove" [
    --help(-h)  # Show help
]

# Remove a NuGet source.
export extern "dotnet nuget remove source" [
    name: string@dotnet-nuget-sources.source  # Name of the source
    --configfile: path  # The NuGet.Config to change
    --help(-h)  # Show help
]

# Update a configuration.
export extern "dotnet nuget update" [
    --help(-h)  # Show help
]

# Update a NuGet source.
export extern "dotnet nuget update source" [
    name: string@dotnet-nuget-sources.source  # Name of the source
    --source(-s): string@none  # The new URL or directory
    --username(-u): string@users  # User name for an authenticated source
    --password(-p): string@none  # Password for an authenticated source
    --store-password-in-clear-text  # Store the password unencrypted
    --valid-authentication-types: list<string@[basic negotiate kerberos ntlm digest]>  # Authentication types to try
    --protocol-version: string@["2" "3"]  # NuGet protocol version
    --allow-insecure-connections  # Allow an HTTP source
    --configfile: path  # The NuGet.Config to change
    --help(-h)  # Show help
]

# Show why a package is in a project's dependency graph.
export extern "dotnet nuget why" [
    project: string@dotnet-projects.path  # The project or solution
    package: string@dotnet-references.reference(command: package)  # The package id
    --framework(-f)*: string@dotnet-frameworks.framework  # Only this target framework
    --help(-h)  # Show help
]

# --- dotnet sdk and dev-certs ---------------------------------------------------------------------

# Manage the .NET SDK installation.
export extern "dotnet sdk" [
    --help(-h)  # Show help
]

# Check for SDK and runtime updates.
export extern "dotnet sdk check" [
    --help(-h)  # Show help
]

# Create and manage development certificates.
export extern "dotnet dev-certs" [
    --help(-h)  # Show help
]

# Create, trust, export or clean the ASP.NET Core HTTPS development certificate.
@at-most-one [--check --clean --import]
@at-most-one [--password --no-password]
export extern "dotnet dev-certs https" [
    --check(-c)  # Check for a valid certificate
    --clean  # Remove every development certificate
    --import(-i): path  # Import this certificate (with --clean)
    --trust(-t)  # Trust the certificate
    --export-path: path  # Export the certificate to this file
    --format: string@[Pfx Pem]  # Format of the exported certificate
    --password(-p): string@none  # Password of the exported certificate
    --no-password  # Export a PEM key without a password
    --check-trust-machine-readable  # Print the trust check as JSON
    --verbose(-v)  # Print more output
    --quiet(-q)  # Print only errors
    --help(-h)  # Show help
]
