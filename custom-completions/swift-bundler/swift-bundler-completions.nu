# Completions for swift-bundler, a tool for creating apps from Swift packages, in the completion language.
# Load with `use swift-bundler-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const SBUN_DEFAULT_OPTIONS = [[option value description];
    [bundler darwinApp "macOS, iOS, tvOS, or visionOS .app bundle"]
    [bundler linuxGeneric "Generic Linux directory bundle"]
    [bundler linuxAppImage "Standalone Linux AppImage"]
    [bundler linuxRPM "Linux RPM package"]
    [bundler windowsGeneric "Generic Windows directory bundle"]
    [bundler windowsMSI "Windows MSI installer"]
    [bundler androidAPK "Android APK package"]
    [configuration debug "Debug build configuration"]
    [configuration release "Release build configuration"]
    [arch arm64 "64-bit ARM (Apple Silicon / aarch64)"]
    [arch x86_64 "64-bit x86"]
    [arch x86 "32-bit x86 (Android)"]
    [arch armv7 "32-bit ARMv7 (Android)"]
    [platform macOS "Apple macOS"]
    [platform macCatalyst "Apple Mac Catalyst"]
    [platform iOS "Apple iOS physical device"]
    [platform iOSSimulator "Apple iOS Simulator"]
    [platform tvOS "Apple tvOS physical device"]
    [platform tvOSSimulator "Apple tvOS Simulator"]
    [platform visionOS "Apple visionOS physical device"]
    [platform visionOSSimulator "Apple visionOS Simulator"]
    [platform linux "Linux desktop"]
    [platform windows "Windows desktop"]
    [platform android "Android device or emulator"]
]

const SBUN_OSES = {
    macOS: "Apple macOS"
    iOS: "Apple iOS"
    visionOS: "Apple visionOS"
    tvOS: "Apple tvOS"
    linux: "Linux"
    windows: "Windows"
    android: "Android"
}

const SBUN_SIMULATOR_OSES = {
    iOS: "Apple iOS Simulator"
    visionOS: "Apple visionOS Simulator"
    tvOS: "Apple tvOS Simulator"
    android: "Android Virtual Device"
}

# The values of `--bundler`, `--configuration`, `--arch` and `--platform`: swift-bundler's dumped help,
# or the values of swift-bundler 3 when it is not installed.
@refresh once
def sbun-options []: nothing -> table<option: string, value: string, description: string> {
    let help = try { ^swift-bundler bundle --experimental-dump-help | complete } catch { return $SBUN_DEFAULT_OPTIONS }
    if $help.exit_code != 0 { return $SBUN_DEFAULT_OPTIONS }
    let dumped = try {
        $help.stdout | from json | get command.arguments
        | where valueName? != null
        | each {|arg|
            $arg.abstract | parse '{_} ({values}){_}' | get --optional 0.values | default ''
            | split row '|' | where $it != ''
            | each {|v| {option: $arg.valueName, value: ($v | str trim), description: ''} }
        }
        | flatten
    } catch { [] }
    $SBUN_DEFAULT_OPTIONS | append $dumped | uniq-by option value
}

# The apps of Bundler.toml (the one `--config-file` or `--directory` names), or of
# `swift-bundler config app ls` when it can't be read.
@refresh 5sec --watch [Bundler.toml]
export def sbun-apps [
    --directory(-d): string
    --config-file: string
]: nothing -> table<value: string, description: string> {
    let toml_path = if ($config_file | is-not-empty) {
        $config_file
    } else if ('Bundler.toml' | path exists) {
        'Bundler.toml'
    } else {
        ($directory | default '.') | path join 'Bundler.toml'
    }
    if ($toml_path | path exists) {
        let parsed = try {
            open $toml_path | get -o apps | default {} | transpose value cfg
            | each {|a|
                let product = $a.cfg | get -o product | default ''
                let ident = $a.cfg | get -o identifier | default ''
                let desc = [$product $ident] | where $it != '' | str join ', '
                {value: $a.value, description: (if $desc == '' { null } else { $desc })}
            }
        } catch { [] }
        if ($parsed | is-not-empty) { return $parsed }
    }
    let dir = $directory | default './'
    let out = try { ^swift-bundler config app ls --json --directory $dir | complete } catch { return [] }
    if $out.exit_code == 0 {
        return (try { $out.stdout | from json | each {|a| {value: $a.name, description: $a.product?} } } catch { [] })
    }
    try {
        let legacy = ^swift-bundler config apps list --json --directory $dir | complete
        if $legacy.exit_code == 0 {
            $legacy.stdout | from json | each {|a| {value: $a.name} }
        } else { [] }
    } catch { [] }
}

# The templates of `swift-bundler create`.
@refresh 1min
export def sbun-templates [--template-repository: string]: nothing -> table<value: string, description: string> {
    let args = if ($template_repository | is-not-empty) {
        [template ls --template-repository $template_repository]
    } else {
        [template ls]
    }
    let out = try { ^swift-bundler ...$args | complete } catch { return [] }
    if $out.exit_code == 0 {
        return ($out.stdout | lines | parse '* {value}: {description}')
    }
    try { ^swift-bundler templates list | lines | parse '* {value}: {description}' } catch { [] }
}

# Devices and simulators keep swift-bundler's order. Each is offered by id (described by its name)
# and then by name, which swift-bundler also accepts, so typing part of a name finds it.
def sbun-id-or-name [uuid: any, name: string] {
    if ($uuid | is-empty) { {value: $name} } else { {value: $uuid, description: $name} }
}

# Devices to run on, by id and by name, the host first.
@refresh 30sec
export def sbun-devices []: nothing -> any {
    let host_row = [{value: host, description: 'The host machine'}]
    let out = try { ^swift-bundler device ls | complete } catch { return $host_row }
    let text = if $out.exit_code == 0 {
        $out.stdout
    } else {
        let legacy = try { ^swift-bundler devices list | complete } catch { return $host_row }
        if $legacy.exit_code == 0 { $legacy.stdout } else { return $host_row }
    }
    let found = $text | lines | parse --regex '\* (?:(?<uuid>[a-zA-Z0-9-]+): )?(?<device>.*) \(.*\)$'
    let ids = $found | each {|d| sbun-id-or-name $d.uuid $d.device }
    let names = $found | where {|d| $d.uuid | is-not-empty } | each {|d| {value: $d.device, description: $d.uuid} }
    {options: {sort: false}, completions: ($host_row ++ $ids ++ $names)}
}

# Simulators and Android virtual devices to run on, by id and by name.
@refresh 30sec
export def sbun-simulators []: nothing -> any {
    let out = try { ^swift-bundler simulator ls | complete } catch { return [] }
    let text = if $out.exit_code == 0 {
        $out.stdout
    } else {
        let legacy = try { ^swift-bundler simulators list | complete } catch { return [] }
        if $legacy.exit_code == 0 { $legacy.stdout } else { return [] }
    }
    let found = $text | lines | parse --regex '\* (?:(?<uuid>[a-zA-Z0-9-]+): )?(?<simulator>.*) \(.*\)$'
    let ids = $found | each {|s| sbun-id-or-name $s.uuid $s.simulator }
    let names = $found | where {|s| $s.uuid | is-not-empty } | each {|s| {value: $s.simulator, description: $s.uuid} }
    {options: {sort: false}, completions: ($ids ++ $names)}
}

# Codesigning identities, by id, described by their names.
@refresh 30sec
export def sbun-identities []: nothing -> table<value: string, description: string> {
    let out = try { ^swift-bundler identity ls | complete } catch { return [] }
    let text = if $out.exit_code == 0 {
        $out.stdout
    } else {
        let legacy = try { ^swift-bundler list-identities | complete } catch { return [] }
        if $legacy.exit_code == 0 { $legacy.stdout } else { return [] }
    }
    $text | lines | parse --regex "^\\* (?<value>[^:]+): '(?<description>.*)'$"
}

# Indentation style for `swift-bundler create --indentation`: `tabs` or `spaces=<count>`.
type sbun-indentation = ["tabs"] | ["spaces=" count: int]

# General options
type sbun-common-flags = (
    --verbose(-v)  # Print verbose error messages
    --help(-h)  # Show help information
)

# Build and codesigning options
type sbun-bundle-flags = (
    --bundler: string@sbun-options.value(option: bundler)  # Bundler backend to package with
    --toolchain: directory  # Alternative Swift toolchain directory
    --directory(-d): directory@cwd  # Package directory to build
    --config-file: path  # Custom Bundler.toml configuration file
    --output-directory(-o): directory  # Output directory for generated artifacts
    --products-directory: directory  # Directory of products already built (with --skip-build)
    --configuration(-c): string@sbun-options.value(option: configuration)  # Build configuration (debug or release)
    --arch(-a)*: string@sbun-options.value(option: arch)  # Target CPU architecture
    --scratch-path: directory  # Custom build scratch directory (default .build)
    --Xswiftpm*: string  # Extra argument forwarded to SwiftPM
    --Xxcodebuild*: string  # Extra argument forwarded to xcodebuild
    --platform(-p): string@sbun-options.value(option: platform)  # Target platform to build for
    (
        --device: string@sbun-devices  # Target device UUID, name, or `host`
        | --simulator: string@sbun-simulators  # Target simulator UUID or name
    )?
    --strip  # Strip the main executable
    --identity: string@sbun-identities  # Codesigning identity
    --azure-artifact-signing-metadata: path  # Azure Artifact Signing metadata JSON file
    --provisioning-profile: path  # Provisioning profile to embed for Apple devices
    --[no-]codesign  # Enable or disable application codesigning
    --entitlements: path  # Entitlements plist for codesigning
    --universal(-u)  # Build a universal binary (arm64 + x86_64)
    --experimental-stand-alone  # Don't rely on system-wide libraries such as gtk (experimental)
    --[no-]xcodebuild  # Use xcodebuild instead of SwiftPM for Apple builds
    --skip-dependencies  # Skip building Swift Bundler builder dependencies
)

# --- swift-bundler --------------------------------------------------------------------------------

# Create, build, and run apps from Swift packages.
export extern swift-bundler [
    --version  # Show the version
    --help(-h)  # Show help information
]

# Create an app bundle from a package.
@requires [--products-directory --built-with-xcode] [--skip-build]
export extern "swift-bundler bundle" [
    app?: string@sbun-apps  # App name from Bundler.toml
    ...sbun-bundle-flags
    --skip-build  # Skip the build step and bundle existing products
    --show-bundle-path  # Print the output bundle path and exit
    --built-with-xcode  # Treat the products directory as built by Xcode
    ...sbun-common-flags
]

# Build and run a package as an app.
@requires [--products-directory] [--skip-build]
export extern "swift-bundler run" [
    app?: string@sbun-apps  # App name from Bundler.toml
    --
    ...args: string  # Arguments passed through to the app
    ...sbun-bundle-flags
    --env: path  # Environment file loaded before running the app
    --skip-build  # Skip building and bundling before running
    --hot  # Enable hot reloading while running
    ...sbun-common-flags
]

# Clean a project's scratch directory.
export extern "swift-bundler clean" [
    --directory(-d): directory@cwd  # Package directory to clean
    --scratch-path: directory  # Custom scratch directory (default .build)
    --toolchain: directory  # Alternative Swift toolchain directory
    ...sbun-common-flags
]

# Create a new app package from a template.
export extern "swift-bundler create" [
    app: string  # New app name (ASCII letters)
    --identifier(-i): string  # Reverse-DNS bundle identifier (e.g. com.example.App)
    --version: string  # Initial app version
    --category: string  # App Store / desktop category identifier
    --icon: path  # App icon file (1024x1024 PNG or ICNS)
    --info-plist: path  # Extra Info.plist entries to merge
    --directory(-d): directory  # Output directory for the created package
    --template(-t): string@sbun-templates  # Project template name
    --template-repository: directory  # Custom directory containing templates
    --toolchain: directory  # Alternative Swift toolchain directory
    --indentation: sbun-indentation  # Indentation style (`tabs` or `spaces=<count>`)
    --force(-f)  # Create even if template OS or Swift version check fails
    --vscode  # Generate VS Code debugging configuration
    --no-auto-update  # Do not auto-update the default template repository
    ...sbun-common-flags
]

# Convert an Xcode project or workspace into a Swift Bundler package.
export extern "swift-bundler convert" [
    project: path  # The .xcodeproj or .xcworkspace to convert
    --out(-o): directory  # Output directory for the converted package
    --dont-warn  # Suppress the experimental feature prompt
    ...sbun-common-flags
]

# --- swift-bundler config -------------------------------------------------------------------------

# Inspect and migrate project configuration.
export extern "swift-bundler config" [
    ...sbun-common-flags
]

# Inspect apps declared in Bundler.toml.
export extern "swift-bundler config app(apps)" [
    ...sbun-common-flags
]

# List apps in a Swift Bundler project.
export extern "swift-bundler config app ls(list)" [
    --directory(-d): directory@cwd  # Package directory to inspect
    --json  # Format output as JSON
    ...sbun-common-flags
]

# Migrate Bundler.toml to the latest schema version.
export extern "swift-bundler config migrate" [
    --directory(-d): directory@cwd  # Package directory to migrate
    --config-file: path  # Custom Bundler.toml file to migrate
    ...sbun-common-flags
]

# Migrate Bundler.toml to the latest schema version (legacy alias).
export extern "swift-bundler migrate" [
    --directory(-d): directory@cwd  # Package directory to migrate
    --config-file: path  # Custom Bundler.toml file to migrate
    ...sbun-common-flags
]

# --- swift-bundler device & simulator -------------------------------------------------------------

# Manage connected physical target devices.
export extern "swift-bundler device(devices)" [
    ...sbun-common-flags
]

# List available connected devices.
@at-most-one [--apple --os]
export extern "swift-bundler device ls(list)" [
    --filter: string  # Substring filter for device names
    --os*: string@$SBUN_OSES  # Filter devices by operating system
    --apple  # List only Apple devices
    ...sbun-common-flags
]

# Manage target simulators and Android virtual devices.
export extern "swift-bundler simulator(simulators)" [
    ...sbun-common-flags
]

# List available simulators and virtual devices.
@at-most-one [--apple --os]
export extern "swift-bundler simulator ls(list)" [
    --filter: string  # Substring filter for simulator names
    --os*: string@$SBUN_SIMULATOR_OSES  # Filter simulators by operating system
    (
        --booted  # Show only booted simulators
        | --not-booted  # Show only shut-down simulators
    )?
    --apple  # List only Apple simulators
    ...sbun-common-flags
]

# Boot a simulator or Android virtual device.
export extern "swift-bundler simulator boot" [
    simulator: string@sbun-simulators  # Simulator UUID or name
    ...sbun-common-flags
]

# Manage Apple CoreSimulator devices via simctl.
export extern "swift-bundler simulator simctl" [
    ...sbun-common-flags
]

# Boot an iOS, tvOS, or visionOS simulator with simctl options.
export extern "swift-bundler simulator simctl boot" [
    simulator: string@sbun-simulators  # Simulator UUID or name
    --
    ...args: string  # Extra arguments forwarded to simctl
    --arch: string@sbun-options.value(option: arch)  # Simulator CPU architecture
    ...sbun-common-flags
]

# Manage Android Virtual Devices (AVDs).
export extern "swift-bundler simulator avd" [
    ...sbun-common-flags
]

# Boot an Android virtual device with emulator options.
export extern "swift-bundler simulator avd boot" [
    simulator: string@sbun-simulators  # AVD name or substring
    --
    ...args: string  # Extra arguments forwarded to the Android emulator CLI
    --arch: string@sbun-options.value(option: arch)  # Emulator CPU architecture
    --attach  # Attach to the emulator process after booting
    ...sbun-common-flags
]

# --- swift-bundler template, identity & self ------------------------------------------------------

# Manage project templates.
export extern "swift-bundler template(templates)" [
    ...sbun-common-flags
]

# List available project templates.
export extern "swift-bundler template ls(list)" [
    --template-repository: directory  # Alternate directory containing templates
    ...sbun-common-flags
]

# Show details and supported platforms for a template.
export extern "swift-bundler template info" [
    template: string@sbun-templates  # Template name to inspect
    --template-repository: directory  # Alternate directory containing templates
    ...sbun-common-flags
]

# Update the default template repository to the latest version.
export extern "swift-bundler template update" [
    ...sbun-common-flags
]

# Manage codesigning identities.
export extern "swift-bundler identity(identities)" [
    ...sbun-common-flags
]

# List available codesigning identities.
export extern "swift-bundler identity ls(list)" [
    ...sbun-common-flags
]

# List available codesigning identities (legacy alias).
export extern "swift-bundler list-identities" [
    ...sbun-common-flags
]

# Inspect the Swift Bundler installation.
export extern "swift-bundler self" [
    ...sbun-common-flags
]

# Show where swift-bundler is installed, and its environment.
export extern "swift-bundler self info" [
    --json  # Format output as JSON
    --help(-h)  # Show help information
]

# Generate Xcode support files for a Swift Bundler package.
export extern "swift-bundler generate-xcode-support" [
    --directory(-d): directory@cwd  # Package directory to generate Xcode support for
    --config-file: path  # Custom Bundler.toml configuration file
    ...sbun-common-flags
]
