# Completions for dotnet (.NET SDK 9 and 10 CLI), in the completion language.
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
    let target = if ($project | is-empty) { '.' } else { $project }
    if not ($target | path exists) { return [] }
    if ($target | path type) == dir {
        let projects = try { glob ($target | path join '*.{csproj,fsproj,vbproj}') } catch { [] }
        if ($projects | is-not-empty) { return $projects }
        return ((try { glob ($target | path join '*.{sln,slnx}') } catch { [] }) | each {|s| dotnet-solution-members $s } | flatten)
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

const DOTNET_CONFIGURATIONS = {
    Debug: "Unoptimized, with full debugging information (default)"
    Release: "Optimized for deployment"
}

const DOTNET_VERBOSITY = {
    quiet: "Errors only"
    q: "Errors only (short)"
    minimal: "Errors, warnings and a summary (default)"
    m: "Errors, warnings and a summary (short)"
    normal: "Also the main build steps"
    n: "Also the main build steps (short)"
    detailed: "Also every target and task"
    d: "Also every target and task (short)"
    diagnostic: "Everything, with the evaluation details"
    diag: "Everything, with evaluation details (short)"
}

const DOTNET_TERMINAL_LOGGER = {
    auto: "Use the terminal logger when the terminal supports it (default)"
    on: "Always use the terminal logger"
    off: "Use the classic console logger"
}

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
const DOTNET_RUNTIMES = {
    win-x64: "Windows, 64-bit x86"
    win-x86: "Windows, 32-bit x86"
    win-arm64: "Windows, 64-bit ARM"
    linux-x64: "Linux (glibc), 64-bit x86"
    linux-arm64: "Linux (glibc), 64-bit ARM"
    linux-arm: "Linux (glibc), 32-bit ARM"
    linux-musl-x64: "Linux (musl, Alpine), 64-bit x86"
    linux-musl-arm64: "Linux (musl, Alpine), 64-bit ARM"
    linux-bionic-arm64: "Linux (Bionic, Android-like), 64-bit ARM"
    osx-x64: "macOS, Intel"
    osx-arm64: "macOS, Apple silicon"
    ios-arm64: "iOS devices"
    iossimulator-arm64: "iOS simulator, Apple silicon"
    maccatalyst-arm64: "Mac Catalyst, Apple silicon"
    android-arm64: "Android, 64-bit ARM"
    android-x64: "Android, 64-bit x86"
    browser-wasm: "WebAssembly in the browser"
    wasi-wasm: "WebAssembly System Interface"
    freebsd-x64: "FreeBSD, 64-bit x86"
}

const DOTNET_ARCHS = {
    x64: "64-bit x86"
    x86: "32-bit x86"
    arm64: "64-bit ARM"
    arm: "32-bit ARM"
}

const DOTNET_OSES = {
    win: "Windows"
    linux: "Linux (glibc)"
    linux-musl: "Linux (musl, Alpine)"
    osx: "macOS"
    ios: "iOS"
    maccatalyst: "Mac Catalyst"
    android: "Android"
    browser: "WebAssembly in the browser"
    freebsd: "FreeBSD"
}

const DOTNET_ROLL_FORWARD = {
    LatestPatch: "The highest patch of the requested minor version"
    Minor: "The lowest higher minor version if the requested one is missing (default)"
    LatestMinor: "The highest minor version"
    Major: "The lowest higher major version if the requested one is missing"
    LatestMajor: "The highest major version"
    Disable: "Only the requested version"
}

# MSBuild properties that are often set from the command line (Configuration and
# RuntimeIdentifier have their own values in `dotnet-property`).
const DOTNET_MSBUILD_PROPERTIES = {
    Version: "Package and assembly version"
    VersionPrefix: "The version without its suffix"
    VersionSuffix: "The prerelease suffix of the version"
    TargetFramework: "Target framework"
    Platform: "Target platform (AnyCPU, x64)"
    AssemblyName: "Name of the output assembly"
    OutputPath: "Output directory"
    BaseOutputPath: "Base output directory (default bin/)"
    SelfContained: "Include the .NET runtime with the app"
    PublishAot: "Compile ahead of time to native code"
    PublishSingleFile: "Publish a single executable"
    PublishTrimmed: "Trim unused code"
    PublishReadyToRun: "Precompile the assemblies (ReadyToRun)"
    InvariantGlobalization: "Run without culture data"
    TreatWarningsAsErrors: "Fail the build on warnings"
    WarningsAsErrors: "Specific warning codes to treat as errors"
    NoWarn: "Warning codes to suppress"
    Nullable: "Nullable reference types (enable, disable, warnings, annotations)"
    LangVersion: "Language version"
    DefineConstants: "Conditional compilation symbols"
    DebugType: "Debugging symbols (portable, embedded, none)"
    ContinuousIntegrationBuild: "Deterministic paths for CI builds"
    Deterministic: "Produce deterministic outputs"
    GeneratePackageOnBuild: "Create the NuGet package on every build"
    PackageVersion: "Version of the NuGet package"
    PackageOutputPath: "Directory for the NuGet package"
    ContainerRepository: "Image name for the PublishContainer target"
    ContainerImageTag: "Image tag for the PublishContainer target"
}

const DOTNET_MSBUILD_TARGETS = {
    Build: "Compile the project and its dependencies"
    Rebuild: "Clean and rebuild the project from scratch"
    Clean: "Delete intermediate and final build outputs"
    Restore: "Restore NuGet packages and project assets"
    Pack: "Create a NuGet (.nupkg) package"
    Publish: "Publish the application for deployment"
    PublishContainer: "Publish the application as an OCI container image"
    VSTest: "Run tests via the VSTest target"
}

const DOTNET_CLP_PARAMS = {
    PerformanceSummary: "Show time spent in tasks, targets and projects"
    Summary: "Show error and warning summary at the end"
    NoSummary: "Avoid showing error and warning summary at the end"
    ErrorsOnly: "Show only errors"
    WarningsOnly: "Show only warnings"
    ShowTimestamp: "Display the Timestamp as a prefix to any message"
    ShowEventId: "Show eventId for started events, finished events, and messages"
    ForceNoAlign: "Do not align the text to the size of the console buffer"
    DisableConsoleColor: "Use the default console colors for all logging messages"
    ForceConsoleColor: "Use ANSI console colors even if console does not support it"
}

const DOTNET_TEMPLATE_TYPES = {
    project: "Projects"
    item: "Items such as config files"
    solution: "Solutions"
}

const DOTNET_LANGUAGES = {
    "C#": "C#"
    "F#": "F#"
    VB: "Visual Basic"
}

const DOTNET_NEW_COLUMNS = {
    author: "Template author"
    language: "Template languages"
    tags: "Template tags"
    type: "Template type"
}

const DOTNET_TEST_LOGGERS = {
    console: "Results on the console"
    trx: "A Visual Studio test results (.trx) file"
    html: "An HTML report"
    junit: "A JUnit XML test report"
    nunit: "An NUnit XML test report"
    xunit: "An xUnit XML test report"
}

const DOTNET_TEST_COLLECTORS = {
    "XPlat Code Coverage": "Coverlet code coverage (Cobertura)"
    "Code Coverage": "Microsoft code coverage"
}

const DOTNET_DUMP_TYPES = {
    full: "A full dump"
    mini: "A minidump"
    none: "No dump"
}

const DOTNET_FORMAT_SEVERITIES = {
    info: "Info, warnings and errors"
    warn: "Warnings and errors (default)"
    error: "Errors only"
}

const DOTNET_REFERENCE_COMMANDS = {
    package: "A NuGet package reference"
    reference: "A project-to-project reference"
}

const DOTNET_SLN_COMMANDS = {
    add: "Add projects to the solution"
    list: "List the projects in the solution"
    remove: "Remove projects from the solution"
    migrate: "Convert the solution to .slnx"
}

const DOTNET_WATCH_COMMANDS = {
    run: "Build and run the project (default)"
    test: "Run the tests"
    build: "Build the project"
}

const DOTNET_NUGET_CACHES = {
    all: "Every cache"
    http-cache: "Downloaded package metadata"
    global-packages: "Extracted packages (~/.nuget/packages)"
    temp: "Temporary files"
    plugins-cache: "Credential plugin results"
}

const DOTNET_WORKLOADS = {
    maui: "All .NET MAUI platforms"
    maui-android: ".NET MAUI for Android"
    maui-ios: ".NET MAUI for iOS"
    maui-maccatalyst: ".NET MAUI for Mac Catalyst"
    maui-windows: ".NET MAUI for Windows"
    android: ".NET for Android"
    ios: ".NET for iOS"
    maccatalyst: ".NET for Mac Catalyst"
    macos: ".NET for macOS"
    tvos: ".NET for tvOS"
    wasm-tools: "WebAssembly build tools"
    wasm-experimental: "Experimental WebAssembly tools"
    wasi-experimental: "Experimental WASI tools"
    aspire: ".NET Aspire workload"
}

# F# Interactive constants for `dotnet fsi`.
const DOTNET_FS_SIGN = {
    "+": "Enable option"
    "-": "Disable option"
}
const DOTNET_FS_DEBUG_TYPES = {
    portable: "Cross-platform portable PDB"
    embedded: "Portable PDB embedded into emitted dynamic assemblies"
    full: "Full debug symbols"
    pdbonly: "Generate PDB symbols only"
}
const DOTNET_FS_LANG_VERSIONS = {
    "?": "Display the allowed values for language version and exit"
    default: "Default stable language version"
    latest: "Latest released language version"
    latestmajor: "Latest released major language version"
    preview: "Enable preview language features"
    "4.6": "F# 4.6"
    "4.7": "F# 4.7"
    "5.0": "F# 5.0"
    "6.0": "F# 6.0"
    "7.0": "F# 7.0"
    "8.0": "F# 8.0"
    "9.0": "F# 9.0"
    "10.0": "F# 10.0"
}

# Project and solution files below the working directory (four levels deep), as relative paths;
# bin/, obj/ and hidden directories are skipped, and the glob's reads refresh the rows.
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
def dotnet-sln-projects [--solution: string]: nothing -> table<path: string, command: string, description: string> {
    let solutions = if ($solution | is-empty) { try { glob '*.{sln,slnx}' } catch { [] } } else { [$solution] }
    let members = $solutions | each {|s|
            dotnet-solution-members $s | each {|p| {path: $p, command: remove, description: $"In ($s | path basename)"} }
        }
        | flatten
    dotnet-projects | where kind == project | each {|p| {path: $p.path, command: add, description: $p.description} }
    | append $members
}

# The projects a project can reference, for the `reference` command of `dotnet add PROJECT`.
def dotnet-reference-targets []: nothing -> table<reference: string, command: string, description: string> {
    dotnet-projects | where kind == project | each {|p| {reference: $p.path, command: reference, description: $p.description} }
}

# The launch profiles in Properties/launchSettings.json of the project.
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
    | [name: string@$DOTNET_MSBUILD_PROPERTIES "=" (value: string)?]
    | [name: string "=" (value: string)?]

# An environment variable for the app, NAME=VALUE.
type dotnet-env = [name: string@env "=" (value: string)?]

# A custom JWT claim assignment, TYPE=VALUE.
type dotnet-jwt-claim = [type: string "=" (value: string)?]

# An F# Interactive script/source path or `@<file>` response file.
type dotnet-fsi-input = path | ["@" rsp: path]

# An F# source path mapping entry: `<localDir>=<mappedSourcePath>`.
type dotnet-fsi-pathmap = [from: directory "=" to: string]

# A test logger and its options: `trx;LogFileName=results.trx`, `console;verbosity=detailed`.
type dotnet-logger = [
    logger: string@$DOTNET_TEST_LOGGERS
    (";" ("verbosity=" string@$DOTNET_VERBOSITY | "LogFileName=" path | "LogFilePrefix=" string | [key: string "=" (val: string)?]))*
] | [
    logger: string
    (";" [key: string "=" (val: string)?])*
]

# MSBuild evaluation, property, and terminal logger options
type dotnet-msbuild-flags = (
    --property(-p)*: dotnet-property  # Set an MSBuild property (NAME=VALUE)
    "-p:"*: dotnet-property  # Set an MSBuild property (-p:NAME=VALUE)
    "--property:"*: dotnet-property  # Set an MSBuild property (--property:NAME=VALUE)
    "/p:"*: dotnet-property  # Set an MSBuild property (/p:NAME=VALUE)
    --restoreProperty*: dotnet-property  # Set an MSBuild property for restore only (NAME=VALUE)
    "-rp:"*: dotnet-property  # Set an MSBuild property for restore only (-rp:NAME=VALUE)
    --target(-t)*: string@$DOTNET_MSBUILD_TARGETS  # Build these MSBuild targets
    "-t:"*: list<string@$DOTNET_MSBUILD_TARGETS>  # Build these MSBuild targets (-t:Target)
    --getProperty*: string@$DOTNET_MSBUILD_PROPERTIES  # Print the evaluated value of an MSBuild property
    --getItem*: string  # Print the evaluated items of an MSBuild item type
    --getTargetResult*: string@$DOTNET_MSBUILD_TARGETS  # Print the output items of an MSBuild target
    --getResultOutputFile: path  # Write --getProperty/--getItem/--getTargetResult output to a file
    --tl  # Use the terminal logger
    "--tl:": string@$DOTNET_TERMINAL_LOGGER  # When to use the terminal logger
    --disable-build-servers  # Do not use persistent build servers
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
)

# Target framework, runtime, and build output options
type dotnet-target-flags = (
    --framework(-f): string@dotnet-frameworks.framework  # Target framework (one the project targets)
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime identifier (RID)
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --os: string@$DOTNET_OSES  # Target operating system
    (
        --use-current-runtime  # Target the SDK's own runtime
        | --ucr  # Target the SDK's own runtime
    )?
    (
        --[no-]self-contained  # Include the .NET runtime with the app
        | --sc  # Include the .NET runtime with the app
    )?
    --output(-o): directory  # Output directory for built artifacts
    --artifacts-path: directory  # Root artifacts path for all build outputs
    --version-suffix: string  # Value of $(VersionSuffix)
    --no-restore  # Do not execute an implicit restore before building
    --no-dependencies  # Do not build project-to-project references
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set the MSBuild verbosity level
    (
        --nologo  # Do not print the startup banner
        | --no-logo  # Do not print the startup banner
    )?
)

# NuGet configuration, caching, and restore transport options
type dotnet-nuget-http-flags = (
    --configfile: path  # The NuGet.Config file to use
    --no-cache  # Do not cache packages and HTTP requests
    --no-http-cache  # Do not cache NuGet HTTP requests
    --ignore-failed-sources  # Treat package source failures as warnings
    --disable-parallel  # Prevent restoring multiple projects in parallel
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set the verbosity level
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
)

# Code formatting diagnostic and file filter options
type dotnet-format-flags = (
    --diagnostics*: string  # Space-separated list of diagnostic IDs to fix
    --exclude-diagnostics*: string  # Space-separated list of diagnostic IDs to ignore
    --severity: string@$DOTNET_FORMAT_SEVERITIES  # Minimum severity of diagnostics to fix
    --verify-no-changes  # Fail if formatting would change files, without changing them
    --include*: path  # Only format these files or directories
    --exclude*: path  # Do not format these files or directories
    --framework(-f): string@dotnet-frameworks.framework  # Target framework to evaluate when formatting
    --no-restore  # Do not execute an implicit restore before formatting
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set the verbosity level
    --help(-h)  # Show help
)

# Interactive and help options
type dotnet-interactive-flags = (
    --interactive  # Allow prompts, such as for authentication
    --help(-h)  # Show help
)

# --- dotnet ---------------------------------------------------------------------------------------

# Information about dotnet instead of a command.
@example "Update the database to a specified migration" "dotnet ef database update <migration>"
@example "Drop the database" "dotnet ef database drop"
@example "List available `DbContext` types" "dotnet ef dbcontext list"
@example "Generate code for a `DbContext` and entity types for a database" "dotnet ef dbcontext scaffold <connection_string> <provider>"
@example "Add a new migration" "dotnet ef migrations add <name>"
@example "Remove the last migration, rolling back the code changes that were done for the latest migration" "dotnet ef migrations remove"
@example "List available migrations" "dotnet ef migrations list"
@example "Generate an SQL script from migrations range" "dotnet ef migrations script <from_migration> <to_migration>"
@example "Run a packaged dotnet application (only needs the runtime, the rest of the commands require the .NET Core SDK installed)" "dotnet <path_to_application_dll>"
export extern dotnet [
    (
        --help(-h)  # Show help
        | -?  # Show CLI help
        | --version  # Print the version of the SDK in use
        | --info  # Print information about the .NET installation
        | --list-sdks  # List the installed SDKs
        | --list-runtimes  # List the installed runtimes
        | --cli-schema  # Print the JSON schema of the dotnet CLI command tree
    )
]

# The .NET CLI: run an app, or one of the commands below. The words after the app are its own.
@options-first
export extern dotnet [
    app?: path  # The application (.dll) to run
    ...args: string  # Arguments for the application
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
    ...command: string  # The command to show help for
    --help(-h)  # Show help
]

# Return tab-completion candidates from the .NET CLI parser.
export extern "dotnet complete" [
    line: string  # Partial command line to complete
    --position: int  # Cursor character offset within the command line
    --help(-h)  # Show command help
]

# Parse and print the tokenization/parse tree of a dotnet CLI invocation.
export extern "dotnet parse" [
    ...tokens: string  # Command-line tokens for the dotnet parser to inspect
    --help(-h)  # Show command help
]

# Build a project and its dependencies.
@at-most-one [--runtime --arch]
@at-most-one [--runtime --os]
@example "Compile a .NET project or solution in debug mode" "dotnet build <path_to_project_or_solution>"
@example "Compile in release mode" "dotnet build -c <Release>"
@example "Compile without restoring dependencies" "dotnet build --no-restore"
@example "Compile with a specific verbosity level" "dotnet build -v <quiet_minimal_normal_detailed_diagnostic>"
@example "Compile for a specific runtime" "dotnet build -r <runtime_identifier>"
@example "Specify the output directory" "dotnet build -o <path_to_directory>"
export extern "dotnet build" [
    project?: string@dotnet-projects.path  # Project, solution or C# file (default: the one in the working directory)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration
    ...dotnet-target-flags
    ...dotnet-msbuild-flags
    --no-incremental  # Rebuild everything
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source for the restore
    --packages: directory  # Directory to restore packages into
    --configfile: path  # NuGet configuration file to use
    --no-cache  # Do not cache packages and HTTP requests
    --no-http-cache  # Do not cache NuGet HTTP requests
    --ignore-failed-sources  # Treat package source failures as warnings
    --disable-parallel  # Prevent restoring multiple projects in parallel
    --force  # Re-resolve every dependency in the restore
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
    --runtime(-r): string@$DOTNET_RUNTIMES  # Specific target runtime outputs to clean
    --output(-o): directory  # Output directory to clean
    --artifacts-path: directory  # The artifacts directory to clean
    --verbosity(-v): string@$DOTNET_VERBOSITY  # MSBuild verbosity
    (
        --nologo  # Do not print the startup banner
        | --no-logo  # Do not print the startup banner
    )?
    ...dotnet-msbuild-flags
]

# Delete cached build artifacts created for file-based C# apps (`dotnet run app.cs`).
export extern "dotnet clean file-based-apps" [
    --dry-run  # List what would be removed, without removing it
    --days: int  # Only remove cached artifacts unused for at least this many days
    --automatic  # Run automatic background cleanup checks
    --help(-h)  # Show command help
]

# Download and execute a .NET tool from NuGet without permanently installing it (.NET 10+).
export extern "dotnet dnx" [
    package: string  # NuGet tool package ID (package@version also supported)
    ...args: string  # Arguments forwarded to the executed tool
    --version: string  # Specific package version or version range to execute
    --yes(-y)  # Automatically accept prompts without confirmation
    --allow-roll-forward  # Allow the tool to run on a newer major .NET runtime version
    --prerelease  # Allow prerelease tool package versions
    --source*: string@dotnet-nuget-sources.source  # Replace NuGet package sources to use
    --add-source*: string@dotnet-nuget-sources.source  # Add an extra NuGet package source
    ...dotnet-nuget-http-flags
]

# Apply the code style of .editorconfig to a project or solution.
export extern "dotnet format" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    ...dotnet-format-flags
    --include-generated  # Also format generated code
    --binarylog: path  # Write an MSBuild binary log to this file
    --report: path  # Write a JSON report to this file or directory
]

# Fix whitespace only.
export extern "dotnet format whitespace" [
    project?: string@dotnet-projects.path  # Project or solution (or a directory with --folder)
    --folder  # Treat the argument as a plain directory, without a project
    --include*: path  # Only format these files or directories
    --exclude*: path  # Do not format these files or directories
    --verify-no-changes  # Fail if formatting would change files, without changing them
    --include-generated  # Include generated source files
    --report: path  # Write a JSON report to this file or directory
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Fix code style issues.
export extern "dotnet format style" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    ...dotnet-format-flags
    --binarylog: path  # Log all project or solution load events to a `.binlog` file
    --report: path  # Write a JSON formatting report to the given file or directory
]

# Fix analyzer issues.
export extern "dotnet format analyzers" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    ...dotnet-format-flags
    --binarylog: path  # Log all project or solution load events to a `.binlog` file
    --report: path  # Write a JSON formatting report to the given file or directory
]

# Display F# Interactive help, version, or language versions and exit.
export extern "dotnet fsi" [
    (
        --help(-h)  # Display F# Interactive usage help
        | -?  # Display F# Interactive usage help
        | --full-help  # Display full F# Interactive usage including advanced flags
        | --version  # Display F# Interactive version banner and exit
        | "--langversion:?"  # Display supported F# language versions and exit
    )
]

# Start F# Interactive (`fsi`) or execute an F# script (`.fsx`).
export extern "dotnet fsi" [
    ...scripts: dotnet-fsi-input  # F# script files (.fsx, .fs), @response-file, and arguments
    "--use:"*: path  # Use the given file on startup as initial input
    "--load:"*: path  # `#load` the given file on startup
    "--reference:"*: path  # Reference a compiled assembly (.dll)
    -r*: path  # Short form of --reference:
    "--compilertool:"*: path  # Directory or package path containing type providers or tools
    (
        --usesdkrefs  # Use .NET SDK reference assemblies
        | "--usesdkrefs<sign>": string@$DOTNET_FS_SIGN  # Toggle .NET SDK reference assemblies (+ or -)
    )*
    (
        --debug(-g)  # Emit debug information
        | "--debug<sign>": string@$DOTNET_FS_SIGN  # Emit debug information (+ or -)
        | "-g<sign>": string@$DOTNET_FS_SIGN  # Short form of --debug[+|-]
        | "--debug:": string@$DOTNET_FS_DEBUG_TYPES  # Debug symbol format
    )*
    (
        --optimize(-O)  # Enable F# compiler optimizations
        | "--optimize<sign>": string@$DOTNET_FS_SIGN  # Toggle optimizations (+ or -)
        | "-O<sign>": string@$DOTNET_FS_SIGN  # Short form of --optimize[+|-]
    )*
    (
        --tailcalls  # Enable `.tail` call instructions
        | "--tailcalls<sign>": string@$DOTNET_FS_SIGN  # Toggle `.tail` call instructions (+ or -)
    )*
    (
        --deterministic  # Produce deterministic dynamic assemblies
        | "--deterministic<sign>": string@$DOTNET_FS_SIGN  # Toggle deterministic codegen (+ or -)
    )*
    (
        --realsig  # Emit public signatures directly into assembly metadata
        | "--realsig<sign>": string@$DOTNET_FS_SIGN  # Toggle real-signature code generation (+ or -)
    )*
    "--pathmap:"*: list<dotnet-fsi-pathmap>  # Map physical paths to source path names (`dir=mapped,...`)
    (
        --crossoptimize  # Enable cross-module optimizations
        | "--crossoptimize<sign>": string@$DOTNET_FS_SIGN  # Toggle cross-module optimizations (+ or -)
    )*
    --reflectionfree  # Avoid reflection-based constructs in generated IL code
    (
        --warnaserror  # Treat all warnings as errors
        | "--warnaserror<sign>": string@$DOTNET_FS_SIGN  # Toggle global warnings-as-errors (+ or -)
    )*
    "--warnaserror:"*: list<int>  # Treat specific warning numbers as errors
    "--warnaserror+:"*: list<int>  # Treat specific warning numbers as errors
    "--warnaserror-:"*: list<int>  # Do not treat specific warning numbers as errors
    "--warn:": int@[0 1 2 3 4 5]  # Set warning level (0 to 5)
    "--nowarn:"*: list<int>  # Disable specific warning numbers
    "--warnon:"*: list<int>  # Enable specific warnings that are off by default
    (
        --checknulls  # Enable nullable reference type checking (F# 9+)
        | "--checknulls<sign>": string@$DOTNET_FS_SIGN  # Toggle nullable reference checking (+ or -)
    )*
    (
        --consolecolors  # Colorize warning and error messages
        | "--consolecolors<sign>": string@$DOTNET_FS_SIGN  # Toggle colored diagnostics (+ or -)
    )*
    "--maxerrors:": int  # Maximum number of errors to report
    (
        --flaterrors  # Output single-line flattened error messages
        | --vserrors  # Format diagnostic locations for Visual Studio
        | --gccerrors  # Format diagnostic locations in GCC style
        | --richerrors  # Output rich multi-line diagnostics with source context
    )?
    "--langversion:": string@$DOTNET_FS_LANG_VERSIONS  # Specify F# language version
    "--disableLanguageFeature:"*: string  # Disable a specific named F# language feature
    (
        --checked  # Generate arithmetic overflow checks
        | "--checked<sign>": string@$DOTNET_FS_SIGN  # Toggle overflow checks (+ or -)
    )*
    "--define:"*: string  # Define a conditional compilation symbol
    -d*: string  # Short form of --define:
    --mlcompatibility  # Ignore ML compatibility warnings
    (
        --always-inline  # Inline functions marked inline even when optimizations are off
        | "--always-inline<sign>": string@$DOTNET_FS_SIGN  # Toggle forced inlining (+ or -)
    )*
    --nologo  # Suppress copyright banner
    "--codepage:": int  # Codepage used to read source files
    --utf8output  # Print diagnostics in UTF-8 encoding
    "--preferreduilang:": string  # Preferred culture for diagnostic messages
    "--LCID:": int  # LCID for diagnostic messages
    --fullpaths  # Print fully qualified file paths in diagnostics
    "--lib:"*: list<directory>  # Additional assembly/script search directories
    -I*: list<directory>  # Short form of --lib:
    --simpleresolution  # Resolve references with directory rules instead of MSBuild
    "--targetprofile:": string@[mscorlib netcore netstandard]  # Primary framework profile
    --noframework  # Do not reference default CLI assemblies
    --clearResultsCache  # Clear internal resolution and typecheck caches
    --exec(--noninteractive)  # Exit after loading files or running the script
    (
        --gui  # Execute interactions on a Windows Forms event loop
        | "--gui<sign>": string@$DOTNET_FS_SIGN  # Toggle Windows Forms event loop (+ or -)
    )*
    --quiet  # Suppress F# Interactive writing to stdout
    (
        --readline  # Enable TAB completion in the interactive console
        | "--readline<sign>": string@$DOTNET_FS_SIGN  # Toggle console readline (+ or -)
    )*
    (
        --quotations-debug  # Emit debug information inside F# quotations
        | "--quotations-debug<sign>": string@$DOTNET_FS_SIGN  # Toggle quotation debug info (+ or -)
    )*
    (
        --shadowcopyreferences  # Avoid locking referenced assemblies on disk
        | "--shadowcopyreferences<sign>": string@$DOTNET_FS_SIGN  # Toggle shadow copy (+ or -)
    )*
    (
        --multiemit  # Emit multiple dynamic assemblies for GC collection
        | "--multiemit<sign>": string@$DOTNET_FS_SIGN  # Toggle multi-assembly emit (+ or -)
    )*
    --
    ...args: string  # Arguments passed to the script via fsi.CommandLineArgs
]

# Run MSBuild directly.
export extern "dotnet msbuild" [
    project?: string@dotnet-projects.path  # The project or solution file (default: the one in the working directory)
    --target(-t)*: string@$DOTNET_MSBUILD_TARGETS  # Build these targets
    "-t:"*: list<string@$DOTNET_MSBUILD_TARGETS>  # Build these targets (-t:Clean,Build)
    "--target:"*: list<string@$DOTNET_MSBUILD_TARGETS>  # Build these targets (--target:Build)
    "-p:"*: dotnet-property  # Set or override a project property (-p:Name=Value)
    "--property:"*: dotnet-property  # Set or override a project property (--property:Name=Value)
    "-rp:"*: dotnet-property  # Set a restore-only project property (-rp:Name=Value)
    "--restoreProperty:"*: dotnet-property  # Set a restore-only project property
    "-v:": string@$DOTNET_VERBOSITY  # Display this amount of information in the build log
    "--verbosity:": string@$DOTNET_VERBOSITY  # Display this amount of information in the build log
    -m  # Build in parallel on every processor
    "-m:": int  # Maximum number of concurrent processes to build with
    --maxCpuCount  # Build in parallel on every processor
    "--maxCpuCount:": int  # Maximum number of concurrent processes to build with
    -bl  # Write a binary log to msbuild.binlog
    "-bl:": path  # Write a binary log to this file
    --binaryLogger  # Write a binary log to msbuild.binlog
    "--binaryLogger:": path  # Write a binary log to this file
    -fl  # Log build output to `msbuild.log` in the current directory
    --fileLogger  # Log build output to `msbuild.log` in the current directory
    "-flp:"*: string  # Parameters for the file logger (LogFile=out.log;Verbosity=diag)
    "--fileLoggerParameters:"*: string  # Parameters for the file logger
    "-clp:"*: list<string@$DOTNET_CLP_PARAMS>  # Parameters for the console logger
    "--consoleLoggerParameters:"*: list<string@$DOTNET_CLP_PARAMS>  # Parameters for the console logger
    -noconlog  # Disable the default console logger
    --noConsoleLogger  # Disable the default console logger
    -tl  # Enable the terminal logger
    "-tl:": string@$DOTNET_TERMINAL_LOGGER  # Set terminal logger mode (auto, on, off)
    --terminalLogger  # Enable the terminal logger
    "--terminalLogger:": string@$DOTNET_TERMINAL_LOGGER  # Set terminal logger mode (auto, on, off)
    "-l:"*: string  # Custom MSBuild logger assembly specification
    "--logger:"*: string  # Custom MSBuild logger assembly specification
    -r  # Run the Restore target prior to building actual targets
    --restore  # Run the Restore target prior to building actual targets
    "-r:": bool  # Enable or disable running Restore prior to building
    "--restore:": bool  # Enable or disable running Restore prior to building
    "-nr:": bool  # Enable or disable persistent MSBuild node reuse
    "--nodeReuse:": bool  # Enable or disable persistent MSBuild node reuse
    -warnaserror  # Treat all warning codes as errors
    "-warnaserror:"*: list<string>  # Specific warning codes to treat as errors
    --warnAsError  # Treat all warning codes as errors
    "--warnAsError:"*: list<string>  # Specific warning codes to treat as errors
    -warnnotaserror  # Do not treat warnings as errors
    "-warnnotaserror:"*: list<string>  # Specific warning codes not to treat as errors
    "-warnasmessage:"*: list<string>  # Specific warning codes to downgrade to messages
    "-nowarn:"*: list<string>  # Specific warning codes to suppress
    -pp  # Print the aggregated project file with all imports inlined
    "-pp:": path  # Write the preprocessed project XML to a file
    -ts  # Print a list of available targets without executing the build
    "-ts:": path  # Write the list of available targets to a file
    -graph  # Construct and build a project graph
    --graphBuild  # Construct and build a project graph
    -isolate  # Build projects in isolation without ad-hoc cross-project evaluation
    --isolateProjects  # Build projects in isolation
    -check  # Enable BuildCheck rules and diagnostics during build execution
    --check  # Enable BuildCheck rules and diagnostics during build execution
    -question  # Fail if any target or task is not up to date
    --question  # Fail if any target or task is not up to date
    -ds  # Show detailed build summary statistics at the end
    --detailedSummary  # Show detailed build summary statistics at the end
    -low  # Cause MSBuild to run at low process priority
    --lowPriority  # Cause MSBuild to run at low process priority
    -noautorsp  # Do not auto-include any MSBuild.rsp files
    --noAutoResponse  # Do not auto-include any MSBuild.rsp files
    "--getProperty:"*: string@$DOTNET_MSBUILD_PROPERTIES  # Print evaluated property values
    "--getItem:"*: string  # Print evaluated item lists
    "--getTargetResult:"*: string@$DOTNET_MSBUILD_TARGETS  # Print target execution results
    "--getResultOutputFile:": path  # Redirect --get* JSON output to a file
    --disable-build-servers  # Do not use persistent build servers
    -nologo  # Do not display startup banner and copyright message
    --nologo  # Do not display startup banner and copyright message
    -ver  # Display MSBuild version only and exit
    --version  # Display MSBuild version only and exit
    --help(-h)  # Display MSBuild help
    -?  # Display MSBuild help
]

# Create a NuGet package.
export extern "dotnet pack" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration (default Release)
    --output(-o): directory  # Directory for the packages
    --artifacts-path: directory  # Put every build output under this directory
    --version: string  # Version of the package (sets $(PackageVersion))
    --version-suffix: string  # Value of $(VersionSuffix)
    --include-symbols  # Also create symbols packages
    --include-source  # Include the source files in the symbols package
    --serviceable(-s)  # Mark the package serviceable
    --no-default-excludes  # Do not automatically exclude files and folders starting with a dot
    --no-build  # Pack without building first (implies --no-restore)
    --no-restore  # Do not restore before building
    --no-dependencies  # Ignore project-to-project references
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime to restore packages for
    (
        --use-current-runtime  # Target the SDK's own runtime
        | --ucr  # Target the SDK's own runtime
    )?
    --source*: string@dotnet-nuget-sources.source  # NuGet source to use during restore
    --packages: directory  # Directory for restored NuGet packages
    --configfile: path  # NuGet.Config file to use
    --no-cache  # Do not cache packages and HTTP requests
    --no-http-cache  # Do not cache HTTP requests
    --ignore-failed-sources  # Treat failing package sources as warnings
    --disable-parallel  # Restore one project at a time
    --force(-f)  # Force all dependencies to be re-resolved
    --verbosity(-v): string@$DOTNET_VERBOSITY  # MSBuild verbosity
    (
        --nologo  # Do not print the startup banner
        | --no-logo  # Do not print the startup banner
    )?
    ...dotnet-msbuild-flags
]

# Manage single-file C# project conversions (.NET 10+).
export extern "dotnet project" [
    --help(-h)  # Show command help
]

# Convert a file-based C# program (`app.cs`) into a full `.csproj`-backed project directory (.NET 10+).
export extern "dotnet project convert" [
    file: path  # The file-based C# application (`.cs`) to convert
    --output(-o): directory  # Destination directory for the generated project
    --force  # Overwrite existing files in the output directory
    --dry-run  # Preview the conversion without writing files to disk
    --delete-source  # Delete the original file-based `.cs` file after conversion
    ...dotnet-interactive-flags
]

# Publish an app and its dependencies for deployment.
@at-most-one [--runtime --arch]
@at-most-one [--runtime --os]
@example "Compile a .NET project in release mode" "dotnet publish -c Release <path_to_project_file>"
@example "Publish the .NET Core runtime with your application for the specified runtime" "dotnet publish -sc true -r <runtime_identifier> <path_to_project_file>"
@example "Package the application into a platform-specific single-file executable" "dotnet publish -r <runtime_identifier> -p:PublishSingleFile=true <path_to_project_file>"
@example "Trim unused libraries to reduce the deployment size of an application" "dotnet publish -sc true -r <runtime_identifier> -p:PublishTrimmed=true <path_to_project_file>"
@example "Compile a .NET project without restoring dependencies" "dotnet publish --no-restore <path_to_project_file>"
@example "Specify the output directory" "dotnet publish -o <path_to_directory> <path_to_project_file>"
export extern "dotnet publish" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration (default Release)
    ...dotnet-target-flags
    ...dotnet-msbuild-flags
    --manifest*: path  # Exclude the packages listed in this target manifest
    --no-build  # Publish without building first (implies --no-restore)
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use during restore
    --packages: directory  # Directory for restored NuGet packages
    --configfile: path  # NuGet.Config file to use
    --no-cache  # Do not cache packages and HTTP requests
    --no-http-cache  # Do not cache HTTP requests
    --ignore-failed-sources  # Treat failing package sources as warnings
    --disable-parallel  # Restore one project at a time
    --force  # Force all dependencies to be re-resolved
]

# Restore the dependencies and tools of a project.
@at-most-one [--locked-mode --force-evaluate]
@example "Restore dependencies for a .NET project or solution in a specific location" "dotnet restore <path_to_project_or_solution>"
@example "Restore dependencies without caching the HTTP requests" "dotnet restore --no-http-cache"
@example "Force all dependencies to be resolved even if the last restore was successful" "dotnet restore --force"
@example "Restore dependencies using package source failures as warnings" "dotnet restore --ignore-failed-sources"
@example "Restore dependencies with a specific verbosity level" "dotnet restore -v <quiet_minimal_normal_detailed_diagnostic>"
export extern "dotnet restore" [
    project?: string@dotnet-projects.path  # Project or solution (default: the one in the working directory)
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to restore from
    --packages: directory  # Directory for the restored packages
    ...dotnet-nuget-http-flags
    --runtime(-r)*: string@$DOTNET_RUNTIMES  # Runtime to restore packages for
    (
        --use-current-runtime  # Restore for the SDK's own runtime
        | --ucr  # Restore for the SDK's own runtime
    )?
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --os: string@$DOTNET_OSES  # Target operating system
    --force(-f)  # Re-resolve every dependency, even when the last restore succeeded
    --no-dependencies  # Do not restore project-to-project references
    --use-lock-file  # Write and use packages.lock.json
    --locked-mode  # Fail if packages.lock.json would change
    --lock-file-path: path  # Where to write the lock file
    --force-evaluate  # Re-evaluate every dependency even with a lock file
    --artifacts-path: directory  # Put every build output under this directory
    (
        --nologo  # Do not print the startup banner
        | --no-logo  # Do not print the startup banner
    )?
    ...dotnet-msbuild-flags
]

# Build and run a project.
@at-most-one [--launch-profile --no-launch-profile]
@at-most-one [--project --file]
@at-most-one [--runtime --arch]
@at-most-one [--runtime --os]
@example "Run a specific project" "dotnet run --project <path_to_file_csproj>"
@example "Run the project with specific arguments" "dotnet run -- <arg1_foo> <arg2_bar>"
@example "Run the project using a target framework moniker" "dotnet run -f <net7_0>"
@example "Specify architecture and OS, available since .NET 6 (Don't use `--runtime` with these options)" "dotnet run -a <x86_x64_arm_arm64> --os <win_win7_osx_linux_ios_android>"
export extern "dotnet run" [
    app?: path  # A file-based C# app (app.cs) to run
    --project: string@dotnet-projects.path(kind: project)  # The project to run (default: the one in the working directory)
    --file: path  # A file-based C# app to run
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration
    --framework(-f): string@dotnet-frameworks.framework  # Target framework (one the project targets)
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime to run for
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --os: string@$DOTNET_OSES  # Target operating system
    (
        --[no-]self-contained  # Include the .NET runtime with the app
        | --sc  # Include the .NET runtime with the app
    )?
    (
        --launch-profile: string@dotnet-launch-profiles.profile  # Launch profile from launchSettings.json
        | -lp: string@dotnet-launch-profiles.profile  # Launch profile name from launchSettings.json
    )?
    --no-launch-profile  # Ignore launchSettings.json
    --no-launch-profile-arguments  # Ignore commandLineArgs defined in the selected launch profile
    --environment(-e)*: dotnet-env  # Set an environment variable for the app (NAME=VALUE)
    --device: string  # Target device or simulator identifier to deploy and run on
    --list-devices  # List available target devices or simulators and exit
    --artifacts-path: directory  # Root artifacts directory for build outputs
    --no-build  # Run without building first
    --no-restore  # Do not restore before building
    --no-dependencies  # Do not build project-to-project references
    --no-cache  # Skip up-to-date build cache for file-based apps
    --verbosity(-v): string@$DOTNET_VERBOSITY  # MSBuild verbosity
    ...dotnet-msbuild-flags
    --
    ...args: string  # Arguments for the app
]

# Store the specified assemblies into the runtime package store.
export extern "dotnet store" [
    ...manifests: path  # Additional XML package manifest files
    --manifest(-m)*: path  # XML package store manifest file containing packages to store
    --framework(-f): string@$DOTNET_FRAMEWORKS  # Target framework to store packages for
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime to store packages for
    --framework-version: string@dotnet-runtimes.runtime  # Specific .NET runtime version for the store
    --output(-o): directory  # Output directory for the runtime package store
    --working-dir(-w): directory  # Intermediate working directory used by the command
    --skip-optimization  # Skip CrossGen ahead-of-time optimization phase
    --skip-symbols  # Skip creating profiling symbol files
    (
        --use-current-runtime  # Target the SDK's own runtime
        | --ucr  # Target the SDK's own runtime
    )?
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set the MSBuild verbosity level
    --disable-build-servers  # Do not use persistent build servers
    (
        --nologo  # Do not display the startup banner
        | --no-logo  # Do not print the startup banner
    )?
    --help(-h)  # Show command help
]

# Run the tests of a project or solution.
@at-most-one [--runtime --arch]
@at-most-one [--runtime --os]
@example "Execute tests for a .NET project/solution in a specific location" "dotnet test <path_to_project_or_solution>"
@example "Execute tests matching the given filter expression" "dotnet test --filter <Name_TestMethod1>"
export extern "dotnet test" [
    project?: string@dotnet-projects.path  # Project, solution, directory or test .dll (default: the working directory)
    # VSTest options
    --filter: string  # Only run the tests matching this expression (FullyQualifiedName~Foo)
    --list-tests(-t)  # List the tests instead of running them
    --settings(-s): path  # The .runsettings file
    --logger(-l)*: dotnet-logger  # A logger for the results (trx;LogFileName=out.trx)
    --results-directory: directory  # Directory for the test results
    --collect*: string@$DOTNET_TEST_COLLECTORS  # Enable a data collector
    --blame  # Find the test that crashes the test host
    --blame-crash  # Collect a crash dump when the test host crashes
    --blame-crash-collect-always  # Collect a crash dump on every test host exit
    --blame-crash-dump-type: string@$DOTNET_DUMP_TYPES  # Kind of crash dump
    --blame-hang  # Collect a hang dump when a test exceeds --blame-hang-timeout
    --blame-hang-dump-type: string@$DOTNET_DUMP_TYPES  # Kind of hang dump
    --blame-hang-timeout: string  # Per-test timeout for hang dumps (90s, 5min)
    --diag(-d): path  # Write diagnostic logs to this file
    --test-adapter-path*: directory  # Directory of extra test adapters
    # Microsoft.Testing.Platform (MTP) options (.NET 9 and 10)
    --project: string@dotnet-projects.path(kind: project)  # Specific test project path (MTP mode)
    --solution: string@dotnet-projects.path(kind: solution)  # Specific solution path (MTP mode)
    --test-modules: string  # Glob pattern matching prebuilt test module assemblies (MTP mode)
    --root-directory: directory  # Root directory for `--test-modules` globbing (MTP mode)
    --results-directory-layout: string  # Subdirectory layout under `--results-directory` (MTP mode)
    --config-file: path  # Path to a `testconfig.json` configuration file (MTP mode)
    --diagnostic-output-directory: directory  # Directory for MTP diagnostic trace files
    --max-parallel-test-modules: int  # Maximum number of test modules to execute in parallel (MTP mode)
    --minimum-expected-tests: int  # Fail the test run if fewer than this many tests execute (MTP mode)
    --maximum-failed-tests: int  # Stop test execution once this many tests fail (MTP mode)
    --timeout: string  # Overall test execution timeout (e.g. `10m`, `30s`, MTP mode)
    --no-ansi  # Disable ANSI escape codes in test runner console output (MTP mode)
    --no-progress  # Disable live progress reporting in the terminal (MTP mode)
    --no-artifact-post-processing  # Skip post-run artifact aggregation (MTP mode)
    --no-launch-profile  # Ignore launchSettings.json when launching MTP test apps
    --no-launch-profile-arguments  # Ignore commandLineArgs from launchSettings.json (MTP mode)
    --device: string  # Target device or simulator identifier for mobile/device test runs
    --list-devices  # List available target test devices and exit
    --collect-test-map  # Collect test-to-code mapping data (MTP mode)
    --affected-tests  # Run only tests affected by recent changes (MTP mode)
    # Shared environment and build options
    --environment(-e)*: dotnet-env  # Set an environment variable for the test host (NAME=VALUE)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Build configuration
    --framework(-f): string@dotnet-frameworks.framework  # Target framework (one the project targets)
    --runtime(-r): string@$DOTNET_RUNTIMES  # Target runtime to test for
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --os: string@$DOTNET_OSES  # Target operating system
    (
        --use-current-runtime  # Target the SDK's own runtime
        | --ucr  # Target the SDK's own runtime
    )?
    --output(-o): path  # Directory of the binaries to run
    --artifacts-path: directory  # Put every build output under this directory
    --no-build  # Test without building first (implies --no-restore)
    --no-restore  # Do not restore before building
    --no-dependencies  # Do not build project-to-project references
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    (
        --nologo  # Do not print the startup banner
        | --no-logo  # Do not print the startup banner
        | --no-banner  # Do not display the test platform banner (MTP)
    )?
    ...dotnet-msbuild-flags
    --
    ...args: string  # RunSettings overrides (`Foo=Bar`) or MTP test app flags
]

# Execute tests from prebuilt test assemblies directly through `vstest.console.dll`.
export extern "dotnet vstest" [
    ...assemblies: path  # Prebuilt test assembly paths (`.dll` or `.exe`)
    "--Tests:": list<string>  # Run tests with names matching the comma-separated values
    "/Tests:": list<string>  # Run tests with names matching the comma-separated values
    "--TestCaseFilter:": string  # Run tests matching the given filter expression
    "/TestCaseFilter:": string  # Run tests matching the given filter expression
    "--Framework:": string@$DOTNET_FRAMEWORKS  # Target .NET Framework/Core version used for test execution
    --Framework: string@$DOTNET_FRAMEWORKS  # Target .NET Framework/Core version used for test execution
    "--Platform:": string@[x86 x64 ARM ARM64]  # Target platform architecture for test execution
    --Platform: string@[x86 x64 ARM ARM64]  # Target platform architecture for test execution
    "--Settings:": path  # RunSettings file to use when running tests
    "/Settings:": path  # RunSettings file to use when running tests
    "--Logger:"*: dotnet-logger  # Specify a test result logger (`trx;LogFileName=out.trx`)
    --logger*: dotnet-logger  # Specify a test result logger
    "--ResultsDirectory:": directory  # Test results directory (default `./TestResults`)
    "--TestAdapterPath:"*: directory  # Custom directory to probe for test adapters
    "--Collect:"*: string@$DOTNET_TEST_COLLECTORS  # Data collector name
    --Parallel  # Execute tests across assemblies in parallel
    /Parallel  # Execute tests across assemblies in parallel
    --InIsolation  # Run tests within an isolated `vstest.console` subprocess
    /InIsolation  # Run tests within an isolated `vstest.console` subprocess
    --EnableCodeCoverage  # Enable default data collector `Code Coverage`
    --Blame  # Run tests in blame mode to detect crashing or hanging tests
    "--Blame:": string  # Blame mode with dump parameters (`CollectDump;DumpType=full`)
    "--Diag:": path  # Write verbose VSTest trace logs to the specified file
    (
        --ListTests  # List discovered tests from the given test containers
        | -lt  # List discovered tests from the given test containers
        | /ListTests  # List discovered tests from the given test containers
    )?
    --ListFullyQualifiedTests  # List fully qualified names of discovered tests
    "--ListTestsTargetPath:": path  # Output path used with `--ListFullyQualifiedTests`
    --ListDiscoverers  # List installed VSTest test discoverers
    --ListExecutors  # List installed VSTest test executors
    --ListLoggers  # List installed VSTest test loggers
    --ListSettingsProviders  # List installed VSTest settings providers
    "--Environment:"*: dotnet-env  # Set an environment variable in the test host
    "--ParentProcessId:": int@processes  # Process ID of parent responsible for lifetime of vstest.console
    "--Port:": int  # Port for socket connection with an IDE or test runner host
    --help(-h)  # Display VSTest usage help
    -?  # Display VSTest usage help
    --
    ...runsettings: string  # Inline RunSettings key=value overrides
]

# Run a command whenever the source files change.
@at-most-one [--quiet --verbose]
@at-most-one [--launch-profile --no-launch-profile]
@at-most-one [--project --file]
export extern "dotnet watch" [
    command?: string@$DOTNET_WATCH_COMMANDS  # The dotnet command to run (default run)
    ...args: string  # Arguments for the command
    (
        --project: string@dotnet-projects.path(kind: project)  # The project to watch
        | -p: string@dotnet-projects.path(kind: project)  # The project file to watch
    )?
    --file: path  # File-based C# app (`app.cs`) to watch (.NET 10+)
    --framework(-f): string@dotnet-frameworks.framework  # Target framework to run for
    --device: string  # Target device or simulator to watch on
    (
        --launch-profile: string@dotnet-launch-profiles.profile  # Launch profile from launchSettings.json
        | -lp: string@dotnet-launch-profiles.profile  # Launch profile from launchSettings.json
    )?
    --no-launch-profile  # Do not attempt to load launchSettings.json
    --list  # List the watched files and exit
    --no-hot-reload  # Restart instead of applying changes with hot reload
    --non-interactive  # Never prompt; restart on rude edits
    --quiet(-q)  # Only print errors
    --verbose  # Print more output
    --trace  # Show trace-level diagnostic logs from dotnet-watch
    --property*: dotnet-property  # Forward MSBuild properties (`NAME=VALUE`)
    --help(-h)  # Show help
    --
    ...forwarded: string  # Arguments for the app the command runs
]

# --- dotnet new -----------------------------------------------------------------------------------

# Create a project, file or solution from a template.
@example "Initialize a new .NET project" "dotnet new <template_short_name>"
export extern "dotnet new" [
    template?: string@dotnet-templates.template  # The template's short name
    --output(-o): directory  # Where to create the output (default: the working directory)
    --name(-n): string  # Name of the output (default: the directory name)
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
    --test-runner: string@[VSTest Microsoft.Testing.Platform]  # Configure the `dotnet test` runner in global.json (.NET 10+)
    --output(-o): directory  # Where to create global.json (default: the working directory)
    --force  # Overwrite an existing global.json
    --dry-run  # Show what would be created, without creating it
    --help(-h)  # Show help
]

# Show details of a template package.
export extern "dotnet new details" [
    package: string  # The template package id
    --add-source(--nuget-source)*: string@dotnet-nuget-sources.source  # Another NuGet source to search
    ...dotnet-interactive-flags
]

# Install a template package.
export extern "dotnet new install" [
    ...packages: string  # NuGet package ids (id@version), .nupkg files or directories
    --force  # Install even if the package conflicts with another
    --add-source(--nuget-source)*: string@dotnet-nuget-sources.source  # Another NuGet source to install from
    ...dotnet-interactive-flags
]

# List the installed templates.
export extern "dotnet new list" [
    template?: string@dotnet-templates.template  # Only list templates whose name contains this text
    --author: string  # Only templates by this author
    (
        --language: string@$DOTNET_LANGUAGES  # Only templates in this language
        | -lang: string@$DOTNET_LANGUAGES  # Only templates in this language
    )?
    --type: string@$DOTNET_TEMPLATE_TYPES  # Only templates of this type
    --tag: string  # Only templates with this tag
    --columns: list<string@$DOTNET_NEW_COLUMNS>  # Columns to show
    --columns-all  # Show every column
    --ignore-constraints  # Also list templates whose constraints are not met
    --output(-o): directory  # List the templates that can be created in this directory
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --diagnostics(-d)  # Enable diagnostic output
    --help(-h)  # Show help
]

# Search NuGet.org for templates.
export extern "dotnet new search" [
    template?: string  # Text to search for
    --author: string  # Only templates by this author
    (
        --language: string@$DOTNET_LANGUAGES  # Only templates in this language
        | -lang: string@$DOTNET_LANGUAGES  # Only templates in this language
    )?
    --type: string@$DOTNET_TEMPLATE_TYPES  # Only templates of this type
    --tag: string  # Only templates with this tag
    --package: string  # Only templates in this package
    --columns: list<string@$DOTNET_NEW_COLUMNS>  # Columns to show
    --columns-all  # Show every column
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --diagnostics(-d)  # Enable diagnostic output
    --help(-h)  # Show help
]

# Uninstall a template package (without one, list the installed packages).
export extern "dotnet new uninstall" [
    ...packages: string  # Template package IDs or folder paths to uninstall
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --diagnostics(-d)  # Enable diagnostic output
    --help(-h)  # Show help
]

# Update the installed template packages.
export extern "dotnet new update" [
    --check-only(--dry-run)                    # Only check for updates
    --add-source(--nuget-source)*: string@dotnet-nuget-sources.source  # Another NuGet source to search
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --diagnostics(-d)  # Enable diagnostic output
    ...dotnet-interactive-flags
]

# --- dotnet package and reference -----------------------------------------------------------------

# Add a package or project reference to a project.
@example "Add a package to a specific project" "dotnet add <path_to_file_csproj> package <package>"
@example "Add a reference to the specific project" "dotnet add <path_to_project_csproj> reference <path_to_reference_csproj>"
@example "Add multiple references to the specific project" "dotnet add <path_to_project_csproj> reference <path_to_reference1_csproj> <path_to_reference2_csproj>"
@example "Display help" "dotnet add --help"
export extern "dotnet add" [
    project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    command?: string@$DOTNET_REFERENCE_COMMANDS  # What to add
    ...references: string@dotnet-reference-targets.reference  # The projects to reference (with `reference`)
    --help(-h)  # Show help
]

# Add a NuGet package reference to the project.
@at-most-one [--version --prerelease]
@example "Add a package to the project in the current directory" "dotnet add package <package>"
@example "Add a specific version of a package to the project" "dotnet add package <package> -v <1_0_0>"
@example "Add a package using a specific NuGet source" "dotnet add package <package> -s <https_api_nuget_org_v3_index_json>"
@example "Add a package only when targeting a specific framework" "dotnet add package <package> -f <net7_0>"
@example "Add and specify the directory where to restore packages (`~/.nuget/packages` by default)" "dotnet add package <package> --package-directory <path_to_directory>"
export extern "dotnet add package" [
    package: string  # The package id
    --version(-v): string  # The package version
    --prerelease  # Allow prerelease versions
    --framework(-f): string@dotnet-frameworks.framework  # Only add it for this target framework
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    --package-directory: directory  # Directory to restore the package to
    --no-restore(-n)  # Add the reference without restoring
    ...dotnet-interactive-flags
]

# Add project-to-project references to the project.
@example "Add a reference to the project in the current directory" "dotnet add reference <path_to_reference_csproj>"
@example "Add multiple references to the project in the current directory" "dotnet add reference <path_to_reference1_csproj> <path_to_reference2_csproj>"
export extern "dotnet add reference" [
    ...references: string@dotnet-projects.path(kind: project)  # The projects to reference
    --framework(-f): string@dotnet-frameworks.framework  # Only add them for this target framework
    ...dotnet-interactive-flags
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
    (
        --config: path  # The NuGet.Config to use
        | --configfile: path  # Path to NuGet.Config to use
    )?
    --no-restore  # Do not run an implicit restore before generating the report
    --format: string@[console json]  # Output format
    --output-version: int  # Version of the JSON output
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    ...dotnet-interactive-flags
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
    ...packages: string@dotnet-references.reference(command: package)  # NuGet package ID(s) to remove
    ...dotnet-interactive-flags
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
@at-most-one [--project --file]
@example "Add a package to the project in the current directory" "dotnet package add <package>"
@example "Add a package to a specific project" "dotnet package add <package> --project <path_to_project_csproj>"
@example "Display help" "dotnet package add --help"
export extern "dotnet package add" [
    package: string  # The package id (id@version also works)
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --file: path  # Target file-based C# app (`app.cs`, .NET 10+)
    --version(-v): string  # The package version
    --prerelease  # Allow prerelease versions
    --framework(-f): string@dotnet-frameworks.framework  # Only add it for this target framework
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    --package-directory: directory  # Directory to restore the package to
    --no-restore(-n)  # Add the reference without restoring
    ...dotnet-interactive-flags
]

# Download one or more NuGet packages to a directory without modifying a project (.NET 10+).
export extern "dotnet package download" [
    ...packages: string  # Package IDs (`id` or `id@version`) to download
    --output(-o): directory  # Directory where downloaded packages will be placed
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet package sources to download from
    --configfile: path  # NuGet.Config file to use
    --prerelease  # Allow downloading prerelease versions
    --allow-insecure-connections  # Allow downloading from plain HTTP feeds
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    ...dotnet-interactive-flags
]

# List the package references of a project or solution.
@at-most-one [--outdated --deprecated --vulnerable]
@at-most-one [--project --file]
export extern "dotnet package list" [
    --project: string@dotnet-projects.path  # The project or solution (default: the one in the working directory)
    --file: path  # Target file-based C# app (`app.cs`, .NET 10+)
    --outdated  # Only packages with newer versions
    --deprecated  # Only deprecated packages
    --vulnerable  # Only packages with known vulnerabilities
    --include-transitive  # Include transitive packages
    --include-prerelease  # Consider prerelease versions (with --outdated)
    --highest-patch  # Consider only newer patch versions
    --highest-minor  # Consider only newer minor versions
    --framework(-f)*: string@dotnet-frameworks.framework  # Only this target framework
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet sources to query
    (
        --config: path  # Path to NuGet.Config to use
        | --configfile: path  # Path to NuGet.Config to use
    )?
    --no-restore  # Skip implicit restore before listing
    --format: string@[console json]  # Output format
    --output-version: int  # JSON schema version
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    ...dotnet-interactive-flags
]

# Remove a NuGet package reference from a project.
@at-most-one [--project --file]
export extern "dotnet package remove" [
    ...packages: string@dotnet-references.reference(command: package)  # Package ID(s) to remove
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --file: path  # Target file-based C# app (`app.cs`, .NET 10+)
    ...dotnet-interactive-flags
]

# Search the NuGet sources for packages.
export extern "dotnet package search" [
    term?: string  # Text to search for
    --source*: string@dotnet-nuget-sources.source  # NuGet source to search
    --configfile: path  # NuGet.Config file to use
    --exact-match  # Only the package with exactly this id
    --prerelease  # Include prerelease versions
    --take: int  # Number of results (default 20)
    --skip: int  # Number of results to skip
    --format: string@[table json]  # Output format
    --verbosity: string@[minimal normal detailed]  # Detail of the JSON output
    ...dotnet-interactive-flags
]

# Upgrade referenced NuGet packages in a project or solution to newer versions (.NET 10+).
export extern "dotnet package update" [
    ...packages: string@dotnet-references.reference(command: package)  # Package IDs (`id` or `id@version`) to update (default: all)
    (
        --project: string@dotnet-projects.path  # Project or solution to update
        | --file: path  # Project, solution, or file-based app path
    )?
    --vulnerable  # Only upgrade packages with known vulnerabilities
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    ...dotnet-interactive-flags
]

# Manage the project-to-project references of a project.
export extern "dotnet reference" [
    --project: string@dotnet-projects.path(kind: project)  # Target project file
    --help(-h)  # Show help
]

# Add project-to-project references to a project.
@at-most-one [--project --file]
@example "Add a reference to the project in the current directory" "dotnet reference add <path_to_reference_csproj>"
@example "Add a reference to a specific project" "dotnet reference add <path_to_reference_csproj> --project <path_to_project_csproj>"
@example "Display help" "dotnet reference add --help"
export extern "dotnet reference add" [
    ...references: string@dotnet-projects.path(kind: project)  # The projects to reference
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --file: path  # Target file-based C# app (`app.cs`, .NET 10+)
    --framework(-f): string@dotnet-frameworks.framework  # Only add them for this target framework
    ...dotnet-interactive-flags
]

# List the project-to-project references of a project.
@at-most-one [--project --file]
export extern "dotnet reference list" [
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --file: path  # Target file-based C# app (`app.cs`, .NET 10+)
    --help(-h)  # Show help
]

# Remove project-to-project references from a project.
@at-most-one [--project --file]
export extern "dotnet reference remove" [
    ...references: string@dotnet-references.reference(command: reference)  # The referenced projects
    --project: string@dotnet-projects.path(kind: project)  # The project file (default: the one in the working directory)
    --file: path  # Target file-based C# app (`app.cs`, .NET 10+)
    --framework(-f): string@dotnet-frameworks.framework  # Only remove them for this target framework
    --help(-h)  # Show help
]

# --- dotnet sln / solution ------------------------------------------------------------------------

# Manage the projects of a solution file.
export extern "dotnet sln(solution)" [
    solution?: string@dotnet-projects.path(kind: solution)  # The solution file (default: the one in the working directory)
    command?: string@$DOTNET_SLN_COMMANDS  # What to do
    ...projects: string@dotnet-sln-projects.path  # The projects to add or remove
    --help(-h)  # Show help
]

# Add projects to the solution.
@at-most-one [--in-root --solution-folder]
export extern "dotnet sln add" [
    ...projects: string@dotnet-sln-projects.path(command: add)  # The projects to add
    --in-root  # Put the projects at the root of the solution
    --solution-folder(-s): string  # The solution folder to put them in
    --include-references  # Also add the projects they reference
    --help(-h)  # Show help
]

# List the projects in the solution.
export extern "dotnet sln list" [
    --solution-folders  # List the solution folders instead
    --format: string@[table json]  # Output format (table or json)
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
@example "Display help" "dotnet tool -h"
export extern "dotnet tool" [
    --help(-h)  # Show help
]

# Download and execute a .NET tool without permanently installing it (.NET 10+).
export extern "dotnet tool execute(exec)" [
    package: string  # Tool NuGet package ID (`id` or `id@version`)
    ...args: string  # Arguments passed to the tool
    --version: string  # Version or version range of the tool package to run
    --yes(-y)  # Automatically accept confirmation prompts
    --allow-roll-forward  # Allow running the tool on a newer major .NET runtime
    --prerelease  # Allow prerelease tool versions
    --source*: string@dotnet-nuget-sources.source  # Replace NuGet package sources to use
    --add-source*: string@dotnet-nuget-sources.source  # Add an extra NuGet package source
    ...dotnet-nuget-http-flags
]

# Install a tool.
@at-most-one [--version --prerelease]
@example "Install a global tool (don't use `--global` for local tools)" "dotnet tool install -g <dotnetsay>"
export extern "dotnet tool install" [
    package: string  # The tool's package id (id@version also works)
    (
        --global(-g)  # Install for the current user, on PATH
        | --local  # Install in the local tool manifest (default)
        | --tool-path: directory  # Install in this directory
    )?
    --version: string  # The version to install
    --prerelease  # Allow prerelease versions
    --framework: string@$DOTNET_FRAMEWORKS  # Target framework to install the tool for
    --arch(-a): string@$DOTNET_ARCHS  # Target architecture
    --tool-manifest: path  # The local tool manifest
    --create-manifest-if-needed  # Create a local manifest if there is none
    --allow-downgrade  # Allow installing an older version
    --allow-roll-forward  # Let the tool run on a newer runtime
    --source*: string@dotnet-nuget-sources.source  # Replace NuGet package sources
    --add-source*: string@dotnet-nuget-sources.source  # Another NuGet source
    ...dotnet-nuget-http-flags
]

# List the installed tools.
@example "List installed global tools (don't use `--global` for local tools)" "dotnet tool list -g"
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
    ...dotnet-nuget-http-flags
]

# Run a local tool.
export extern "dotnet tool run" [
    command: string@dotnet-tool-commands.command  # The tool's command
    ...args: string  # Arguments for the tool
    --allow-roll-forward  # Let the tool run on a newer runtime
    --help(-h)  # Show help
]

# Search NuGet.org for tools.
@example "Search tools in NuGet" "dotnet tool search <search_term>"
export extern "dotnet tool search" [
    term: string  # Text to search for
    --detail  # Show details of each result
    --prerelease  # Include prerelease versions
    --take: int  # Number of results
    --skip: int  # Number of results to skip
    --configfile: path  # NuGet.Config file to use
    --source*: string@dotnet-nuget-sources.source  # Replace NuGet sources to search
    --add-source*: string@dotnet-nuget-sources.source  # Add an extra NuGet source to search
    ...dotnet-interactive-flags
]

# Uninstall a tool.
@example "Uninstall a global tool (don't use `--global` for local tools)" "dotnet tool uninstall -g <tool_name>"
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
@example "Update a specific global tool (don't use `--global` for local tools)" "dotnet tool update -g <tool_name>"
export extern "dotnet tool update" [
    package?: string@dotnet-tools.package  # The tool's package id
    --all  # Update every tool
    (
        --global(-g)  # A tool of the current user
        | --local  # A tool of the local manifest (default)
        | --tool-path: directory  # A tool in this directory
    )?
    --version: string  # The version to update to
    --prerelease  # Allow prerelease versions
    --allow-downgrade  # Allow an older version
    --framework: string@$DOTNET_FRAMEWORKS  # Target framework to install the tool for
    --tool-manifest: path  # The local tool manifest
    --source*: string@dotnet-nuget-sources.source  # Replace NuGet package sources
    --add-source*: string@dotnet-nuget-sources.source  # Another NuGet source
    ...dotnet-nuget-http-flags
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
    --version*: string  # The workload set version to install
    --include-previews  # Allow prerelease workload manifests
    --skip-manifest-update  # Do not update the workload manifests
    --from-rollback-file: path  # Install exact manifest versions specified in a rollback JSON file
    --from-cache: directory  # Complete installation from an offline package cache directory
    --download-to-cache: directory  # Download the packages to this directory without installing
    --print-download-link-only  # Print JSON list of package URLs needed without installing
    --temp-dir: directory  # Temporary directory for downloads
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    ...dotnet-nuget-http-flags
]

# List the installed workloads.
export extern "dotnet workload list" [
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Reinstall the installed workloads.
export extern "dotnet workload repair" [
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    ...dotnet-nuget-http-flags
]

# Install the workloads a project needs.
export extern "dotnet workload restore" [
    ...projects: string@dotnet-projects.path  # Projects or solutions to inspect (default: current directory)
    --version*: string  # Workload set version to restore
    --include-previews  # Allow prerelease workload manifests
    --skip-manifest-update  # Do not update the workload manifests
    --from-rollback-file: path  # Pin manifest versions from a rollback JSON file
    --from-cache: directory  # Restore from an offline package cache directory
    --download-to-cache: directory  # Download the packages to this directory without installing
    --temp-dir: directory  # Temporary directory for downloads
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    ...dotnet-nuget-http-flags
]

# Search for workloads.
export extern "dotnet workload search" [
    term?: string  # Text to search for
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Verbosity
    --help(-h)  # Show help
]

# Search for available workload set versions or inspect a workload set's contents.
export extern "dotnet workload search version" [
    ...versions: string  # Workload set version(s) or `workloadId@version` specifiers
    --format: string@[table json]  # Output format
    --take: int  # Number of workload set versions to return
    --include-previews  # Include preview workload set versions
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet package source to query
    ...dotnet-nuget-http-flags
]

# Uninstall workloads.
export extern "dotnet workload uninstall" [
    ...workloads: string@dotnet-installed-workloads.workload  # The workloads to uninstall
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show help
]

# Update the installed workloads.
export extern "dotnet workload update" [
    --version*: string  # The workload set version to update to
    --include-previews  # Allow prerelease workload manifests
    --from-previous-sdk  # Also update the workloads of the previous SDK
    --advertising-manifests-only  # Download advertising manifests without updating installed packs
    --from-rollback-file: path  # Update workloads to match a rollback JSON definition
    --from-history: int  # Go to this record of `dotnet workload history`
    --manifests-only  # With --from-history, only update the manifests
    --from-cache: directory  # Update from a pre-downloaded offline directory
    --download-to-cache: directory  # Download the packages to this directory without installing
    --print-download-link-only  # Print URLs of packages required for the update
    --temp-dir: directory  # Temporary directory for downloads
    --source(-s)*: string@dotnet-nuget-sources.source  # NuGet source to use
    ...dotnet-nuget-http-flags
]

# --- dotnet nuget ---------------------------------------------------------------------------------

# Manage NuGet sources, caches and packages.
export extern "dotnet nuget" [
    --version  # Print NuGet client version
    --verbosity(-v): string@[Debug Verbose Information Minimal Warning Error]  # NuGet verbosity
    --help(-h)  # Show help
]

# Add a configuration.
export extern "dotnet nuget add" [
    --help(-h)  # Show help
]

# Add a NuGet source.
export extern "dotnet nuget add source" [
    source: string  # The source's URL or directory
    --name(-n): string  # Name of the source
    --username(-u): string@users  # User name for an authenticated source
    --password(-p): string  # Password for an authenticated source
    --store-password-in-clear-text  # Store the password unencrypted
    --valid-authentication-types: list<string@[basic negotiate kerberos ntlm digest]>  # Authentication types to try
    --protocol-version: string@["2" "3"]  # NuGet protocol version
    --allow-insecure-connections  # Allow an HTTP source
    --configfile: path  # The NuGet.Config to change
    --help(-h)  # Show help
]

# Inspect or modify `NuGet.Config` settings (`get`, `set`, `unset`, `paths`).
export extern "dotnet nuget config" [
    --help(-h)  # Show command help
]

# Read a merged NuGet configuration setting (or `all` sections).
export extern "dotnet nuget config get" [
    key: string@[all repositoryPath globalPackagesFolder http_proxy defaultPushSource signatureValidationMode]  # Config key or `all`
    --working-directory: directory  # Directory from which to resolve the `NuGet.Config` hierarchy
    --show-path  # Include the `NuGet.Config` file path defining the setting
    --help(-h)  # Show command help
]

# List all `NuGet.Config` files active in the configuration hierarchy.
export extern "dotnet nuget config paths" [
    --working-directory: directory  # Directory from which to walk up searching for `NuGet.Config` files
    --help(-h)  # Show command help
]

# Set the value of a `NuGet.Config` setting in `<config>`.
export extern "dotnet nuget config set" [
    key: string@[repositoryPath globalPackagesFolder http_proxy http_proxy.user defaultPushSource signatureValidationMode]  # Setting key to write
    value: string  # Value to assign to the configuration key
    --configfile: path  # Specific `NuGet.Config` file to update
    --help(-h)  # Show command help
]

# Remove a key-value setting from `<config>` in `NuGet.Config`.
export extern "dotnet nuget config unset" [
    key: string@[repositoryPath globalPackagesFolder http_proxy http_proxy.user defaultPushSource signatureValidationMode]  # Setting key to delete
    --configfile: path  # Specific `NuGet.Config` file to update
    --help(-h)  # Show command help
]

# Delete or unlist a package on a server.
export extern "dotnet nuget delete" [
    package: string  # The package id
    version: string  # The package version
    --source(-s): string@dotnet-nuget-sources.source  # The server
    --api-key(-k): string  # API key for the server
    --non-interactive  # Do not ask for confirmation
    --no-service-endpoint  # Do not append api/v2/package to the source URL
    --force-english-output  # Force invariant English console output
    ...dotnet-interactive-flags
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

# How `dotnet nuget list source` prints, in any case.
const DOTNET_NUGET_LIST_FORMATS = {options: {case_sensitive: false}, completions: {
    Detailed: "Every source with its details (default)"
    Short: "One line per source"
}}

# List the NuGet sources.
export extern "dotnet nuget list source" [
    --format: string@$DOTNET_NUGET_LIST_FORMATS  # Output format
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
    ...packages: path  # Paths or globs of `.nupkg` files to push
    --source(-s): string@dotnet-nuget-sources.source  # The server
    --api-key(-k): string  # API key for the server
    (
        --symbol-source: string  # The symbol server
        | -ss: string  # Symbol server URL
    )?
    (
        --symbol-api-key: string  # API key for the symbol server
        | -sk: string  # API key for the symbol server
    )?
    --configfile: path  # Specific `NuGet.Config` file to use
    --skip-duplicate  # Treat a package that already exists as a warning
    --no-symbols(-n)  # Do not push symbols
    --no-service-endpoint  # Do not append api/v2/package to the source URL
    --timeout(-t): int  # Timeout in seconds (default 300)
    --disable-buffering(-d)  # Do not buffer the upload
    --force-english-output  # Force invariant English console output
    ...dotnet-interactive-flags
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

# Cryptographically sign `.nupkg` packages matching `package-paths` with an X.509 certificate.
export extern "dotnet nuget sign" [
    ...packages: path  # Paths or globs to `.nupkg` files to sign
    --output(-o): directory  # Directory where signed package(s) should be saved
    --certificate-path: path  # File path to the PKCS#12 (`.pfx`) signing certificate
    --certificate-store-name: string@[My Root TrustedPeople TrustedPublisher AddressBook AuthRoot CertificateAuthority Disallowed]  # X.509 certificate store name (default `My`)
    --certificate-store-location: string@[CurrentUser LocalMachine]  # X.509 certificate store scope (default `CurrentUser`)
    --certificate-subject-name: string  # Subject name substring used to locate the certificate in a store
    --certificate-fingerprint: string  # SHA-256, SHA-384, or SHA-512 certificate fingerprint
    --certificate-password: string  # Password for opening `--certificate-path`
    --hash-algorithm: string@[SHA256 SHA384 SHA512]  # Signature hash algorithm (default `SHA256`)
    --timestamper: string  # URL of an RFC 3161 timestamp server
    --timestamp-hash-algorithm: string@[SHA256 SHA384 SHA512]  # Timestamp server hash algorithm (default `SHA256`)
    --overwrite  # Overwrite an existing signature on the package
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# Manage trusted package signers in `NuGet.Config`.
export extern "dotnet nuget trust" [
    --configfile: path  # Specific `NuGet.Config` file to inspect or update
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# Add a trusted signer entry matching the author signature of a `.nupkg` file.
export extern "dotnet nuget trust author" [
    name: string  # Friendly name of the trusted signer entry to create
    package: path  # Signed `.nupkg` whose author signature should be trusted
    --allow-untrusted-root  # Allow trusting certificates chaining to an untrusted root CA
    --configfile: path  # Specific `NuGet.Config` file to update
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# Add a trusted certificate entry with a given fingerprint and hash algorithm.
export extern "dotnet nuget trust certificate" [
    name: string  # Friendly name of the trusted signer entry
    fingerprint: string  # Hexadecimal certificate fingerprint
    --algorithm: string@[SHA256 SHA384 SHA512]  # Fingerprint hash algorithm (default `SHA256`)
    --allow-untrusted-root  # Allow certificates whose root CA is not in the OS trust store
    --configfile: path  # Specific `NuGet.Config` file to update
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# List all trusted signers and certificates configured in `NuGet.Config`.
export extern "dotnet nuget trust list" [
    --configfile: path  # Specific `NuGet.Config` file to read
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# Remove a trusted signer entry by name from `NuGet.Config`.
export extern "dotnet nuget trust remove" [
    name: string  # Name of the trusted signer to remove
    --configfile: path  # Specific `NuGet.Config` file to update
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# Add a trusted repository entry matching the repository signature or countersignature of a `.nupkg`.
export extern "dotnet nuget trust repository" [
    name: string  # Friendly name of the trusted repository entry
    package: path  # Signed `.nupkg` whose repository signature should be trusted
    --owners: string  # Trust only these owners (separated by ;)
    --allow-untrusted-root  # Allow certificates whose root CA is not in the OS trust store
    --configfile: path  # Specific `NuGet.Config` file to update
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# Add a trusted repository entry fetched from a v3 NuGet feed's `repository-signatures` resource.
export extern "dotnet nuget trust source" [
    name: string@dotnet-nuget-sources.source  # Friendly name of the source (or new entry name with `--source-url`)
    --source-url: string  # Service index URL (when NAME is not a configured source)
    --owners: string  # Trust only these owners (separated by ;)
    --configfile: path  # Specific `NuGet.Config` file to update
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# Re-synchronize the certificate list of an existing trusted repository with its NuGet feed.
export extern "dotnet nuget trust sync" [
    name: string  # Name of the existing trusted repository entry to refresh
    --configfile: path  # Specific `NuGet.Config` file to update
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# Update a configuration.
export extern "dotnet nuget update" [
    --help(-h)  # Show help
]

# Update a NuGet source.
export extern "dotnet nuget update source" [
    name: string@dotnet-nuget-sources.source  # Name of the source
    --source(-s): string  # The new URL or directory
    --username(-u): string@users  # User name for an authenticated source
    --password(-p): string  # Password for an authenticated source
    --store-password-in-clear-text  # Store the password unencrypted
    --valid-authentication-types: list<string@[basic negotiate kerberos ntlm digest]>  # Authentication types to try
    --protocol-version: string@["2" "3"]  # NuGet protocol version
    --allow-insecure-connections  # Allow an HTTP source
    --configfile: path  # The NuGet.Config to change
    --help(-h)  # Show help
]

# Verify cryptographic signatures of signed `.nupkg` packages.
export extern "dotnet nuget verify" [
    ...packages: path  # Paths or globs of `.nupkg` files to verify
    --all  # Run every verification
    --certificate-fingerprint*: string  # Require a signer certificate with this fingerprint
    --configfile: path  # Specific `NuGet.Config` file to use for trusted signers
    --verbosity(-v): string@$DOTNET_VERBOSITY  # Set verbosity level
    --help(-h)  # Show command help
]

# Show why a package is in a project's dependency graph.
export extern "dotnet nuget why" [
    project: string@dotnet-projects.path  # The project or solution
    package: string  # The package id
    --framework(-f)*: string@dotnet-frameworks.framework  # Only this target framework
    --help(-h)  # Show help
]

# --- dotnet sdk, dev-certs, user-secrets, and user-jwts -------------------------------------------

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
@at-most-one [--verbose --quiet]
export extern "dotnet dev-certs https" [
    --check(-c)  # Check for a valid certificate
    --clean  # Remove every development certificate
    --import(-i): path  # Import this certificate (with --clean)
    --trust(-t)  # Trust the certificate
    (
        --export-path: path  # Export the certificate to this file
        | -ep: path  # Export the certificate to the given file path
    )?
    --format: string@[Pfx Pem]  # Format of the exported certificate
    --password(-p): string  # Password of the exported certificate
    (
        --no-password  # Export a PEM key without a password
        | -np  # Export a plain-text PEM private key without a password
    )?
    --check-trust-machine-readable  # Print the trust check as JSON
    --verbose(-v)  # Print more output
    --quiet(-q)  # Print only errors
    --help(-h)  # Show help
]

# Manage development user secrets (`secrets.json`) for an ASP.NET Core or .NET project.
@global [--project --file --configuration --id --verbose]
@at-most-one [--project --file]
export extern "dotnet user-secrets" [
    --project(-p): string@dotnet-projects.path(kind: project)  # Target project file (default: current directory)
    --file(-f): path  # Target file-based C# app (`app.cs`, .NET 10+)
    --configuration(-c): string@$DOTNET_CONFIGURATIONS  # Project configuration to evaluate `<UserSecretsId>` under
    --id: string  # Explicit `<UserSecretsId>` overriding the project's property
    --verbose(-v)  # Print verbose output including resolved file paths
    --help(-h)  # Show command help
]

# Set a random `<UserSecretsId>` in the project file (or `#!:property UserSecretsId=...` in a file-based app).
export extern "dotnet user-secrets init" [
    --help(-h)  # Show command help
]

# Save a secret key-value pair (or pipe flattened JSON via stdin when `value` is omitted).
export extern "dotnet user-secrets set" [
    name?: string  # Name of the secret (e.g. `ConnectionStrings:Default`)
    value?: string  # Value of the secret
    --help(-h)  # Show command help
]

# Remove a specific user secret by key.
export extern "dotnet user-secrets remove" [
    name: string  # Name of the secret to remove
    --help(-h)  # Show command help
]

# List all saved user secrets for the project.
export extern "dotnet user-secrets list" [
    --json  # Print the secrets as JSON
    --help(-h)  # Show command help
]

# Delete all saved user secrets for the project.
export extern "dotnet user-secrets clear" [
    --help(-h)  # Show command help
]

# Manage local JSON Web Tokens (JWTs) for testing ASP.NET Core authentication during development.
@global [--project --file --output]
@at-most-one [--project --file]
export extern "dotnet user-jwts" [
    --project(-p): string@dotnet-projects.path(kind: project)  # Target project file (default: current directory)
    --file: path  # Target file-based C# app (`app.cs`, .NET 10+)
    --output(-o): string@[default token json]  # Output display format
    --help(-h)  # Show command help
]

# Issue a new development JWT with customizable claims, roles, scopes, and validity window.
export extern "dotnet user-jwts create" [
    --name(-n): string@users  # Username (`sub`/`unique_name` claim) for the token
    --scheme: string  # Authentication scheme name in appsettings (default `Bearer`)
    --audience*: string  # Audience (`aud` claim) URL or identifier for the token
    --issuer: string  # Issuer (`iss` claim) of the token (default `dotnet-user-jwts`)
    --scope*: string  # Space/multi-valued `scope` claim entry to include
    --role*: string  # Role claim entry to assign to the token subject
    --claim*: dotnet-jwt-claim  # Custom `TYPE=VALUE` claim to embed in the token
    --not-before: string  # UTC `nbf` start date/time (`yyyy-MM-dd [HH:mm[:ss]]`)
    --expires-on: string  # UTC `exp` expiration date/time (`yyyy-MM-dd [HH:mm[:ss]]`)
    --valid-for: string  # Token lifetime duration (e.g. `2h`, `14d`, `30m`)
    --appsettings-file: path  # Specific `appsettings.*.json` file to write scheme metadata to
    --help(-h)  # Show command help
]

# Delete all development JWTs issued for the project.
export extern "dotnet user-jwts clear" [
    --force  # Skip confirmation prompt when clearing tokens
    --appsettings-file: path  # Specific `appsettings.*.json` file to clean up
    --help(-h)  # Show command help
]

# Display or reset the signing key used to sign development JWTs for the project.
export extern "dotnet user-jwts key" [
    --scheme: string  # Authentication scheme whose signing key to inspect or reset
    --issuer: string  # Issuer whose signing key to inspect or reset
    --reset  # Make a new signing key (invalidates the issued tokens)
    --force  # Skip confirmation prompt when resetting the signing key
    --appsettings-file: path  # Specific `appsettings.*.json` file to update
    --help(-h)  # Show command help
]

# List the development JWTs issued for the project.
export extern "dotnet user-jwts list" [
    --show-tokens  # Include the encoded raw JWT strings in the table output
    --help(-h)  # Show command help
]

# Print the details and claims of a specific development JWT by ID.
export extern "dotnet user-jwts print" [
    id: string  # ID of the issued JWT to inspect
    --show-all  # Show full JWT header, payload, and scheme metadata
    --help(-h)  # Show command help
]

# Remove a specific development JWT by ID.
export extern "dotnet user-jwts remove" [
    id: string  # ID of the issued JWT to delete
    --appsettings-file: path  # Specific `appsettings.*.json` file to update
    --help(-h)  # Show command help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
