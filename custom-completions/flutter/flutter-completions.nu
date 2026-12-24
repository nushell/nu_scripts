# Completions for flutter (flags from `flutter --help --verbose`, Flutter 3), in the completion language.
# Load with `use flutter-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# Run the flutter tool quietly (no analytics, no version check); its stdout, or null on failure.
def flutter-tool [args: list<string>]: nothing -> any {
    let out = try { ^flutter --suppress-analytics --no-version-check ...$args | complete } catch { return null }
    if $out.exit_code != 0 { return null }
    $out.stdout
}

# The pubspec.yaml of the package in the working directory, or {} outside a package.
def flutter-pubspec []: nothing -> record {
    if not ('pubspec.yaml' | path exists) { return {} }
    try { open pubspec.yaml | default {} } catch { {} }
}

# A dependency's constraint as written in pubspec.yaml: `^1.2.0`, `sdk: flutter`, `path: ../x`.
def flutter-constraint []: any -> string {
    match ($in | describe -d | get type) {
        record => { $in | transpose key value | each {|kv| $"($kv.key): ($kv.value | to nuon | str trim -c '"')" } | str join ', ' }
        nothing => 'any'
        _ => ($in | into string)
    }
}

# The product flavors declared in a Gradle build file: the blocks directly inside
# `productFlavors { … }` (`free { … }` in Groovy, `create("free") { … }` in Kotlin).
def flutter-gradle-flavors [text: string]: nothing -> list<string> {
    mut depth = 0
    mut inside = -1
    mut flavors = []
    for line in ($text | lines) {
        let opens = $line | str replace -a -r '[^{]' '' | str length
        let closes = $line | str replace -a -r '[^}]' '' | str length
        if $inside < 0 and $line =~ '\bproductFlavors\s*\{' {
            $inside = $depth + 1
        } else if $inside >= 0 and $depth == $inside and $opens > 0 {
            let name = $line | parse --regex '^\s*(?:\w+\(\s*"(?<quoted>[^"]+)"\s*\)|(?<word>[A-Za-z_][\w-]*))\s*\{' | get -o 0
            if $name != null { $flavors = $flavors | append ([$name.quoted $name.word] | compact --empty | first) }
        }
        $depth = $depth + $opens - $closes
        if $inside >= 0 and $depth < $inside { $inside = -1 }
    }
    $flavors
}

const FLUTTER_SUBCOMMANDS = {
    analyze: "Analyze the project's Dart source code"
    assemble: "Assemble and build Flutter resources"
    attach: "Attach to a running Flutter app"
    bash-completion: "Output command-line shell completion setup scripts"
    build: "Build an executable app or install bundle"
    channel: "List or switch Flutter branches"
    clean: "Delete build/ and .dart_tool/ directories"
    config: "Configure Flutter settings and feature flags"
    create: "Create a new Flutter project"
    custom-devices: "List, reset, add, and delete custom devices"
    daemon: "Run a machine-readable JSON-RPC device server"
    debug-adapter: "Run a Debug Adapter Protocol server"
    devices: "List all connected devices"
    doctor: "Show information about the installed tooling"
    downgrade: "Downgrade Flutter to the last active version on this channel"
    drive: "Run integration tests for the project on a connected device"
    emulators: "List, launch, and create emulators"
    gen-l10n: "Generate localizations for the current project"
    help: "Display help information for flutter commands"
    install: "Install a Flutter app on an attached device"
    logs: "Show log output for running Flutter apps"
    precache: "Populate the Flutter tool's cache of binary artifacts"
    pub: "Commands for managing Flutter packages"
    run: "Run your Flutter app on an attached device"
    screenshot: "Take a screenshot from a connected device"
    symbolize: "Symbolize a stack trace from an AOT-compiled Flutter app"
    test: "Run Flutter unit and widget tests"
    upgrade: "Upgrade your copy of Flutter"
    widget-preview: "Manage the Flutter widget preview environment"
}

const FLUTTER_CHANNELS = {
    stable: "The latest stable release (recommended)"
    beta: "The latest beta release"
    main: "The tip of development"
    master: "Former name of main"
}

const FLUTTER_TEMPLATES = {
    app: "A Flutter application (default)"
    module: "A module to add Flutter to an existing Android or iOS app"
    package: "A package of shared Dart code"
    package_ffi: "A package of Dart code calling native code through FFI"
    plugin: "A plugin with platform-specific code over method channels"
    plugin_ffi: "A plugin with platform-specific code called through FFI"
    skeleton: "An app following community best practices (list/detail)"
}

const FLUTTER_PLATFORMS = {
    android: "Android"
    ios: "iOS"
    linux: "Linux"
    macos: "macOS"
    web: "Web"
    windows: "Windows"
}

const FLUTTER_ANDROID_TARGETS = {
    android-arm: "32-bit ARM"
    android-arm64: "64-bit ARM"
    android-x64: "64-bit x86 (emulators)"
}

const FLUTTER_LINUX_TARGETS = {
    linux-x64: "64-bit x86"
    linux-arm64: "64-bit ARM"
    linux-riscv64: "64-bit RISC-V"
}

const FLUTTER_BUNDLE_TARGETS = {
    android-arm: "Android 32-bit ARM"
    android-arm64: "Android 64-bit ARM"
    android-x64: "Android 64-bit x86"
    ios: "Apple iOS"
    darwin: "Apple macOS"
    linux-x64: "Linux 64-bit x86"
    linux-arm64: "Linux 64-bit ARM"
    linux-riscv64: "Linux 64-bit RISC-V"
    windows-x64: "Windows 64-bit x86"
    windows-arm64: "Windows 64-bit ARM"
}

const FLUTTER_ASSEMBLE_TARGETS = {
    copy_assets: "Copy bundled Flutter assets"
    kernel_snapshot: "Compile Dart source to kernel snapshot"
    aot_elf_profile: "Build profile AOT ELF library"
    aot_elf_release: "Build release AOT ELF library"
    aot_assembly_profile: "Build profile AOT assembly"
    aot_assembly_release: "Build release AOT assembly"
    debug_android_application: "Assemble debug Android app bundle"
    profile_android_application: "Assemble profile Android app bundle"
    release_android_application: "Assemble release Android app bundle"
    android_aot_bundle_profile_android-arm64: "Assemble profile arm64 Android AOT bundle"
    android_aot_bundle_release_android-arm64: "Assemble release arm64 Android AOT bundle"
    debug_ios_bundle_flutter_assets: "Assemble debug iOS app bundle"
    profile_ios_bundle_flutter_assets: "Assemble profile iOS app bundle"
    release_ios_bundle_flutter_assets: "Assemble release iOS app bundle"
    debug_macos_framework: "Build debug macOS Flutter framework"
    debug_macos_bundle_flutter_assets: "Assemble debug macOS assets"
    profile_macos_bundle_flutter_assets: "Assemble profile macOS assets"
    release_macos_bundle_flutter_assets: "Assemble release macOS assets"
    debug_bundle_linux-x64_assets: "Assemble debug Linux x64 assets"
    profile_bundle_linux-x64_assets: "Assemble profile Linux x64 assets"
    release_bundle_linux-x64_assets: "Assemble release Linux x64 assets"
    debug_bundle_linux-arm64_assets: "Assemble debug Linux arm64 assets"
    profile_bundle_linux-arm64_assets: "Assemble profile Linux arm64 assets"
    release_bundle_linux-arm64_assets: "Assemble release Linux arm64 assets"
    debug_bundle_windows-x64_assets: "Assemble debug Windows x64 assets"
    profile_bundle_windows-x64_assets: "Assemble profile Windows x64 assets"
    release_bundle_windows-x64_assets: "Assemble release Windows x64 assets"
    web_service_worker: "Assemble Flutter web bundle and service worker"
}

const FLUTTER_EXPORT_METHODS = {
    app-store: "Distribute through the App Store (default)"
    ad-hoc: "Install on registered devices"
    development: "Install on development devices"
    enterprise: "Distribute in-house (Enterprise program)"
    validation: "Validate archive without exporting an IPA"
}

const FLUTTER_DEVICE_CONNECTIONS = {
    both: "Attached and wireless devices (default)"
    attached: "Devices attached by cable"
    wireless: "Devices on the network"
}

const FLUTTER_SCREENSHOTS = {
    device: "A PNG of the device's screen (default)"
    rasterizer: "A PNG rendered by the Flutter rasterizer"
    skia: "A Skia picture (.skp) of the current frame"
}

const FLUTTER_TEST_PLATFORMS = {
    tester: "The Flutter test environment (default)"
    chrome: "Google Chrome, for web tests"
}

const FLUTTER_TEST_REPORTERS = {
    compact: "A single line, updated continuously"
    expanded: "A separate line for each update (default)"
    failures-only: "A line for each failing test, nothing for passing ones"
    github: "Annotations for GitHub Actions (the default there)"
    json: "Machine-readable JSON events"
    silent: "No output; only the exit code"
}

const FLUTTER_WEB_OPTIMIZATIONS = {
    "0": "No optimizations"
    "1": "Safe optimizations"
    "2": "O1, minified, without implicit type checks"
    "3": "O2, trusting type annotations; omits more checks"
    "4": "O3, with more aggressive, possibly unsound optimizations (default)"
}

const FLUTTER_PUB_SECTIONS = {
    dev: "Add to dev_dependencies"
    override: "Add to dependency_overrides"
}

const FLUTTER_PUB_SOURCES = {
    hosted: "A package from pub.dev or another package server (default)"
    git: "A package in a Git repository"
    path: "A package on the local file system"
}

const FLUTTER_DEPS_STYLES = {
    tree: "A dependency tree (default)"
    list: "A flat list of each package's dependencies"
    compact: "A one-line list of packages and versions"
}

const FLUTTER_BUMP_PARTS = {
    breaking: "Bump to the next breaking version"
    major: "Bump the major version"
    minor: "Bump the minor version"
    patch: "Bump the patch version"
}

const FLUTTER_OUTDATED_MODES = {
    outdated: "Identify packages with newer resolvable versions (default)"
    null-safety: "Check null-safety migration status"
}

# The custom devices configured in ~/.config/flutter/custom_devices.json.
def flutter-configured-custom-devices []: nothing -> list<record<id: string, description: string>> {
    let cfg_root = $env.XDG_CONFIG_HOME? | default ($nu.home-dir? | default '~' | path expand | path join '.config')
    let cfg = $cfg_root | path join 'flutter' 'custom_devices.json'
    if not ($cfg | path exists) { return [] }
    try {
        open $cfg | get -o 'custom-devices' | default []
        | where {|d| ($d.id? | default '') != '' }
        | each {|d| {id: $d.id, description: $"($d.label? | default $d.id) (custom device)"} }
    } catch { [] }
}

# The connected devices (`flutter devices --machine`) and custom devices, then `all`.
@refresh 10sec
def flutter-devices []: nothing -> table<id: string, description: string> {
    let custom = flutter-configured-custom-devices
    let json = flutter-tool [devices --machine]
    let live = if $json == null {
        []
    } else {
        let start = $json | str index-of '['
        if $start < 0 {
            []
        } else {
            let devices = try { $json | str substring $start.. | from json } catch { [] }
            $devices | each {|d|
                let kind = if ($d.emulator? | default false) { ', emulator' } else { '' }
                let unsupported = if ($d.isSupported? | default true) { '' } else { ', unsupported' }
                {id: $d.id, description: $"($d.name) \(($d.targetPlatform? | default '?'), ($d.sdk? | default '?')($kind)($unsupported))"}
            }
        }
    }
    $live | append $custom | append {id: all, description: 'Every connected device'} | uniq-by id
}

# The emulators and simulators flutter can launch (`flutter emulators`).
@refresh 1min
def flutter-emulators []: nothing -> table<id: string, description: string> {
    let text = flutter-tool [emulators]
    if $text == null { return [] }
    $text | lines | where $it =~ '•' | split column '•' id label manufacturer platform
    | update cells { str trim } | where id != Id
    | each {|e| {id: $e.id, description: $"($e.label) \(($e.manufacturer), ($e.platform))"} }
}

# The app flavors: Android product flavors from android/app/build.gradle(.kts) and the Xcode
# schemes other than Runner (iOS and macOS flavors).
@refresh --watch [android/app/build.gradle android/app/build.gradle.kts ios/Runner.xcodeproj/xcshareddata/xcschemes macos/Runner.xcodeproj/xcshareddata/xcschemes]
def flutter-flavors []: nothing -> table<flavor: string, description: string> {
    let gradle = [android/app/build.gradle.kts android/app/build.gradle] | where { path exists }
        | each {|f| try { flutter-gradle-flavors (open --raw $f) } catch { [] } | each {|n| {flavor: $n, description: 'Android product flavor'} } }
        | flatten
    let schemes = [ios macos] | each {|platform|
        let dir = $'($platform)/Runner.xcodeproj/xcshareddata/xcschemes'
        if ($dir | path exists) {
            %ls $dir | get name | where ($it | str ends-with '.xcscheme') | path parse | get stem | where $it != Runner
            | each {|n| {flavor: $n, description: $'Xcode scheme ($platform)'} }
        } else { [] }
    }
    | flatten
    $gradle | append $schemes | uniq-by flavor
}

# The direct dependencies in pubspec.yaml, with their constraint and the version pubspec.lock
# resolved them to.
@refresh --watch [pubspec.yaml pubspec.lock]
def flutter-dependencies []: nothing -> table<package: string, description: string> {
    let spec = flutter-pubspec
    let locked = if ('pubspec.lock' | path exists) {
        try { open --raw pubspec.lock | from yaml | get -o packages | default {} } catch { {} }
    } else { {} }
    [[field section]; [dependencies dependency] [dev_dependencies 'dev dependency'] [dependency_overrides override]]
    | each {|s|
        $spec | get -o $s.field | default {} | transpose package constraint
        | each {|d|
            let version = $locked | get -o $d.package | get -o version
            let resolved = if $version == null { '' } else { $", resolved ($version)" }
            {package: $d.package, description: $"($s.section) ($d.constraint | flutter-constraint)($resolved)"}
        }
    }
    | flatten
}

# The globally activated packages (`dart pub global list`), with their version and source.
@refresh 1min --watch [~/.pub-cache/global_packages]
def flutter-global-packages []: nothing -> table<package: string, description: string> {
    let out = try { ^dart pub global list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | parse --regex '^(?<package>\S+) (?<description>.+)$'
}

# The package repositories pub holds a token for (`dart pub token list`).
@refresh 1min
def flutter-pub-tokens []: nothing -> table<url: string> {
    let out = try { ^dart pub token list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it =~ '^https?://' | each {|url| {url: ($url | str trim)} }
}

# `--dart-define`, `--web-define`: a variable, NAME=VALUE.
type flutter-define = [name: string "=" (value: string)?]

# A timeout for `flutter test --timeout`: none, a duration (30s, 1m30s), or a factor (2x).
type flutter-timeout = ["none"] | [(amount: int unit: string@[u ms s m h d x])+]

# A package for `flutter pub add`: `[dev:|override:]package[:descriptor]`.
type flutter-pub-add-package = [(section: string@$FLUTTER_PUB_SECTIONS ":")? package: string (":" descriptor: string)?]

# An executable of a dependency for `flutter pub run`: `package[:executable]`.
type flutter-pub-executable = [package: string@flutter-dependencies.package (":" executable: string)?]

# A package and one of its executables for `flutter pub global run`: `package[:executable]`.
type flutter-global-executable = [package: string@flutter-global-packages.package (":" executable: string)?]

# A test file reporter for `--file-reporter`: `reporter:path`.
type flutter-file-reporter = [reporter: string@$FLUTTER_TEST_REPORTERS ":" file: path]

# Dart compiler options
type flutter-compile-flags = (
    --dart-define(-D)*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --enable-experiment*: list<string>  # Experimental language features to enable
)

# Build mode and artifact options
type flutter-build-flags = (
    --debug  # Build a debug version
    --profile  # Build a version specialized for performance profiling
    --release  # Build a release version (default)
    --jit-release  # Build a JIT release version where supported
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    ...flutter-compile-flags
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --analyze-size  # Emit code size analysis JSON (conflicts with --split-debug-info)
    --code-size-directory: directory  # Directory for code size analysis files
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --[no-]track-widget-creation  # Track where widgets are created (default, debug mode)
    --performance-measurement-file: path  # Write build target timings to JSON file
    --extra-front-end-options*: list<string>  # Extra flags forwarded to Dart frontend compiler
    --extra-gen-snapshot-options*: list<string>  # Extra flags forwarded to gen_snapshot
    --[no-]pub  # Run `flutter pub get` first (default)
    --[no-]fatal-warnings  # Fail the command if warnings are emitted
    --help(-h)  # Print usage information
)

# Android Gradle options
type flutter-android-gradle-flags = (
    --[no-]android-gradle-daemon  # Use the Gradle daemon during Android builds (default)
    --android-skip-build-dependency-validation  # Skip Gradle dependency version validation
    --android-project-arg(-P)*: flutter-define  # Pass `-Pkey=value` property to Gradle
    --android-project-cache-dir: directory  # Custom Gradle project cache directory
)

# Device discovery options
type flutter-device-discovery-flags = (
    --device-timeout: int  # Seconds to wait for devices to appear
    --device-connection: string@$FLUTTER_DEVICE_CONNECTIONS  # Which device connections to discover
)

# DDS and DevTools debugging options
type flutter-dds-flags = (
    --[no-]dds  # Use the Dart Developer Service (default)
    --dds-port: int  # Port to serve the Dart Developer Service on
    --[no-]devtools  # Launch a local DevTools server (default)
    --devtools-server-address: string  # Existing DevTools server URI to reuse
)

# Pub options
type flutter-pub-common-flags = (
    --directory(-C): directory@cwd  # Run in this directory
    --[no-]color  # Use ANSI colors in output
    --[no-]trace  # Print stack traces on errors
    --verbose(-v)  # Print detailed pub log messages
    --help(-h)  # Print usage information
)

# --- flutter --------------------------------------------------------------------------------------

# Help or version instead of a command.
export extern flutter [
    (
        --help(-h)  # Print usage information
        | --version  # Print the Flutter version
    )
]

# The Flutter command-line tool. Its options may also follow a command.
@global [
    --verbose --prefixed-errors --quiet --wrap --wrap-column --device-id --machine --color
    --version-check --enable-analytics --disable-analytics --suppress-analytics --packages
    --print-dtd --extensions --local-engine-src-path --local-engine --local-engine-host
    --local-web-sdk --show-test-device --show-web-server-device --ci --debug-logs-dir
]
export extern flutter [
    --verbose(-v)  # Noisy logging, including every shell command run
    --prefixed-errors  # Prefix error lines with `ERROR:`
    --quiet  # Reduce console output to errors only
    --[no-]wrap  # Wrap output lines to terminal width
    --wrap-column: int  # Column width used when wrapping output
    --device-id(-d): string@flutter-devices.id  # Target device id or name (prefixes allowed)
    --machine  # Emit machine-readable JSON output
    --[no-]color  # Use ANSI terminal colors
    --[no-]version-check  # Check for a newer Flutter version
    (
        --enable-analytics  # Enable telemetry reporting for flutter and dart
        | --disable-analytics  # Disable telemetry reporting until it is enabled again
    )?
    --suppress-analytics  # Disallow analytics for this run without changing the setting
    --packages: path  # Path to package_config.json
    --print-dtd  # Print the hosted Dart Tooling Daemon URI
    --[no-]extensions  # Discover tool extensions from dependencies
    --local-engine-src-path: directory  # Path to local Flutter engine source checkout
    --local-engine: string  # Local target engine build name under out/
    --local-engine-host: string  # Local host engine build name under out/
    --local-web-sdk: string  # Local Web SDK build name under out/
    --show-test-device  # Expose the internal headless flutter-tester device
    --show-web-server-device  # Always expose the generic web-server device
    --ci  # Enable CI-friendly logging and debug defaults
    --debug-logs-dir: directory  # Directory to write verbose diagnostic logs
]

# Display help information for a Flutter command.
@example "Display help about a specific command" "flutter help <command>"
export extern "flutter help" [
    command?: string@$FLUTTER_SUBCOMMANDS  # Command to describe
    --verbose(-v)  # Show verbose help including hidden options
    --help(-h)  # Print usage information
]

# Analyze the project's Dart code.
export extern "flutter analyze" [
    ...paths: path  # Directories or files to analyze (default: the current package)
    --[no-]current-package  # Analyze the current package (default)
    --watch  # Analyze again whenever a file changes
    --write: path  # Also write the issues to this file
    --dart-sdk: directory  # The Dart SDK to analyze with
    --[no-]pub  # Run `flutter pub get` first (default)
    --[no-]congratulate  # Print summary message when zero issues are found (default)
    --[no-]preamble  # Display count of analyzed files (default)
    --[no-]fatal-infos  # Treat info-level issues as fatal (default)
    --[no-]fatal-warnings  # Treat warning-level issues as fatal (default)
    --suggestions  # Show pubspec and project health suggestions
    --help(-h)  # Print usage information
]

# Assemble and build Flutter resources.
export extern "flutter assemble" [
    ...targets: string@$FLUTTER_ASSEMBLE_TARGETS  # Build targets to assemble
    --output(-o): directory  # Directory where assembled outputs are written
    --define(-d)*: flutter-define  # Target configuration key=value definition
    --input(-i)*: flutter-define  # Pass additional key=value input to build rules
    --depfile: path  # File path for writing Ninja dependencies
    --build-inputs: path  # File path to record all consumed input files
    --build-outputs: path  # File path to record all produced output files
    --resource-pool-size: int  # Maximum concurrent tasks in the build pool
    --performance-measurement-file: path  # Write target execution timings to JSON
    --extra-front-end-options*: list<string>  # Extra flags forwarded to Dart frontend compiler
    --extra-gen-snapshot-options*: list<string>  # Extra flags forwarded to Dart AOT compiler
    ...flutter-compile-flags
    --help(-h)  # Print usage information
]

# Attach to a running app.
@at-most-one [--debug --profile]
export extern "flutter attach" [
    --debug  # Attach in debug mode (default)
    --profile  # Attach in profile mode
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --debug-url(--debug-uri): string  # VM service URL of the app to attach to
    --app-id: string  # Bundle id (iOS) or package name (Android) of the app
    --pid-file: path  # Write the tool's process id to this file
    --[no-]track-widget-creation  # Track where widgets are created (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --module(-m): string  # Fuchsia module name
    --target-model: string@[flutter flutter_runner]  # Dart target model
    --host-vmservice-port: int  # Host port forwarded to the device VM service
    --device-vmservice-port: int  # Device port hosting the VM service
    --ipv6  # Bind forwarded ports over IPv6 localhost
    --device-user: string  # Android user id to run as
    --[no-]null-assertions  # Enable extra null-safety boundary assertions
    ...flutter-compile-flags
    ...flutter-dds-flags
    ...flutter-device-discovery-flags
    --help(-h)  # Print usage information
]

# Print the shell completion setup script.
export extern "flutter bash-completion(zsh-completion)" [
    file?: path  # Write the script to this file instead of stdout
    --[no-]overwrite  # Overwrite an existing file
    --help(-h)  # Print usage information
]

# List or switch Flutter channels.
@example "List or change Flutter channel" "flutter channel <stable_beta_dev_master>"
export extern "flutter channel" [
    channel?: string@$FLUTTER_CHANNELS  # The channel to switch to (default: list them)
    --all(-a)  # Include every branch of the Flutter repository
    --[no-]cache-artifacts  # Precache binaries after switching channels (default)
    --force(-f)  # Discard local git changes in the Flutter SDK checkout
    --help(-h)  # Print usage information
]

# Delete the build/ and .dart_tool/ directories.
export extern "flutter clean" [
    --scheme: string@flutter-flavors.flavor  # Clean only a specific Xcode scheme
    --include-example  # Also clean the example/ subproject
    --include-xcode-workspace  # Also clean Xcode DerivedData workspace caches
    --stop-gradle  # Stop running Gradle daemons while cleaning
    --help(-h)  # Print usage information
]

# Help or the settings instead of changing them.
export extern "flutter config" [
    (
        --help(-h)  # Print usage information
        | --list  # List every setting and its value
    )
]

# Configure Flutter settings.
export extern "flutter config" [
    --[no-]analytics  # Report anonymous usage statistics
    --[no-]cli-animations  # Animate the command-line output
    --clear-features  # Reset every feature flag to its default
    --[no-]enable-android  # Enable Android
    --[no-]enable-ios  # Enable iOS
    --[no-]enable-web  # Enable web
    --[no-]enable-linux-desktop  # Enable Linux desktop
    --[no-]enable-macos-desktop  # Enable macOS desktop
    --[no-]enable-windows-desktop  # Enable Windows desktop
    --[no-]enable-fuchsia  # Enable Fuchsia
    --[no-]enable-custom-devices  # Enable custom devices
    --[no-]enable-swift-package-manager  # Use Swift Package Manager for iOS and macOS plugins
    --[no-]explicit-package-dependencies  # Require explicit package dependencies
    --android-sdk: directory  # The Android SDK directory
    --android-studio-dir: directory  # The Android Studio installation
    --jdk-dir: directory  # The JDK to build Android apps with
    --build-dir: directory  # Build output directory, relative to the project
    --clear-ios-signing-settings  # Clear the saved iOS signing certificate
    --select-ios-signing-settings  # Choose the iOS signing certificate
]

# Create a new Flutter project.
@example "Initialize a new Flutter project in a directory of the same name" "flutter create <project_name>"
export extern "flutter create" [
    directory: directory  # Directory to create the project in
    --template(-t): string@$FLUTTER_TEMPLATES  # The kind of project to create
    --platforms: list<string@$FLUTTER_PLATFORMS>  # Platforms the project supports
    --org: string  # Reverse-domain organization name (default com.example)
    --project-name: string  # The package name (default: the directory name)
    --description: string  # Description in pubspec.yaml
    --ios-language(-i): string@[swift objc]  # iOS host language (default swift)
    --android-language(-a): string@[kotlin java]  # Language of the Android code
    --empty(-e)  # An app with a minimal main.dart and no comments
    --sample(-s): string  # Create the app from a sample (an API documentation id)
    --list-samples: path  # Write the available samples to this JSON file
    --[no-]pub  # Run `flutter pub get` once the project is created (default)
    --[no-]offline  # Run `flutter pub get` offline
    --[no-]overwrite  # Overwrite existing files
    --help(-h)  # Print usage information
]

# --- flutter custom-devices -----------------------------------------------------------------------

# List, reset, add and delete custom devices.
export extern "flutter custom-devices" [
    --help(-h)  # Print usage information
]

# List configured custom devices and their reachability.
export extern "flutter custom-devices list" [
    --help(-h)  # Print usage information
]

# Reset the custom-devices configuration file to defaults.
export extern "flutter custom-devices reset" [
    --help(-h)  # Print usage information
]

# Add a new custom device interactively or from JSON.
export extern "flutter custom-devices add" [
    --[no-]check  # Verify device commands work before saving
    --json: string  # Non-interactively add device from JSON string
    --ssh  # Configure a standard SSH/SCP remote device (default)
    --help(-h)  # Print usage information
]

# Delete a custom device (specify target via `-d` / `--device-id`).
export extern "flutter custom-devices delete" [
    --help(-h)  # Print usage information
]

# --- flutter daemon, debug-adapter, devices, doctor, downgrade, drive, emulators ------------------

# Run a JSON-RPC server that talks to devices, for IDEs.
export extern "flutter daemon" [
    --listen-on-tcp-port: int  # Accept JSON-RPC connections on TCP port instead of stdio
    --help(-h)  # Print usage information
]

# Run a Debug Adapter Protocol server, for editors.
export extern "flutter debug-adapter(debug_adapter)" [
    --ipv6  # Bind VM service and DAP ports over IPv6
    --[no-]dds  # Enable Dart Development Service for debugged apps (default)
    --dds-port: int  # Port to bind the Dart Development Service on
    --[no-]disable-dds  # Legacy flag to disable DDS
    --[no-]test  # Use the `flutter test` debug adapter
    --help(-h)  # Print usage information
]

# List the connected devices.
export extern "flutter devices" [
    --machine  # Print the devices as JSON
    ...flutter-device-discovery-flags
    --help(-h)  # Print usage information
]

# Show information about the installed tooling.
export extern "flutter doctor" [
    --verbose(-v)  # Show the full diagnosis
    --android-licenses  # Accept the Android SDK licenses
    --[no-]check-for-remote-artifacts  # Verify availability of engine artifacts
    --help(-h)  # Print usage information
]

# Downgrade Flutter to the last active version of the current channel.
export extern "flutter downgrade" [
    version?: string  # Optional git commit or tag to downgrade to
    --[no-]prompt  # Ask for confirmation (default)
    --help(-h)  # Print usage information
]

# Build and install the app, then run a Dart program that drives it (integration tests).
@at-most-one [--debug --profile --release --jit-release]
export extern "flutter drive" [
    --driver: path  # The test driver (default: the target's name with _test)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling (default)
    --release  # Build a release version
    --jit-release  # Build a JIT release version
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --[no-]keep-app-running  # Keep the app running when the driver finishes
    --use-existing-app: string  # VM service URL of an already running app to drive
    --use-application-binary: path  # Install and drive this prebuilt binary
    --driver-port: int  # Port for WebDriver server (default 4444)
    --[no-]headless  # Run the browser without a window
    --browser-name: string@[android-chrome chrome edge firefox ios-safari safari]  # Browser for web tests
    --browser-dimension: string  # Browser window dimension (`width,height[@x,y]`)
    --[no-]android-emulator  # Perform Flutter Driver tests on an Android Emulator
    --chrome-binary: path  # Custom Chrome executable path
    --write-sksl-on-exit: path  # Save captured SkSL shaders to JSON file on exit
    --test-arguments*: string  # Additional arguments passed to the Dart driver script
    --screenshot: directory  # Save a screenshot here if the driver fails
    --device-user: string  # Android user id to run as
    --[no-]pub  # Run `flutter pub get` first (default)
    --[no-]track-widget-creation  # Track where widgets are created
    ...flutter-compile-flags
    ...flutter-dds-flags
    ...flutter-device-discovery-flags
    --help(-h)  # Print usage information
]

# List, launch and create emulators.
@at-most-one [--launch --create]
export extern "flutter emulators" [
    --launch: string@flutter-emulators.id  # The emulator to launch
    --cold  # Cold-boot the emulator (with --launch, Android only)
    --create  # Create a new Android emulator
    --name: string  # Name of the emulator to create
    --platform: string  # Filter listed emulators by platform
    --help(-h)  # Print usage information
]

# Generate localizations for the current project.
export extern "flutter gen-l10n" [
    --arb-dir: directory  # Directory of the template and translated .arb files (default lib/l10n)
    --output-dir: directory  # Directory for the generated localization classes
    --template-arb-file: path  # The template .arb file (default app_en.arb)
    --output-localization-file: string  # File name of the generated localizations (default app_localizations.dart)
    --output-class: string  # Name of the localizations class (default AppLocalizations)
    --preferred-supported-locales: list<string>  # Locales to list first in supportedLocales
    --header: string  # Header to prepend to the generated files
    --header-file: path  # File whose content is the header
    --[no-]use-deferred-loading  # Load the locales lazily (web)
    --gen-inputs-and-outputs-list: directory  # Write JSON manifest of l10n inputs and outputs
    --[no-]synthetic-package  # Generate into a synthetic `.dart_tool/flutter_gen` package
    --project-dir: directory  # The project root (default: the working directory)
    --[no-]required-resource-attributes  # Require `@key` metadata attributes in template ARB
    --untranslated-messages-file: path  # Write the untranslated messages to this JSON file
    --[no-]nullable-getter  # Make the localizations getter nullable (default)
    --[no-]format  # Format the generated files (default)
    --[no-]use-escaping  # Allow escaping with single quotes in messages
    --[no-]suppress-warnings  # Suppress every warning
    --[no-]relax-syntax  # Relax ICU message parser strictness
    --[no-]use-named-parameters  # Generate named parameters for placeholders
    --[no-]use-explicit-plural-values  # Generate explicit `=0`/`=1`/`=2` plural cases
    --help(-h)  # Print usage information
]

# Install a Flutter app on an attached device.
@at-most-one [--debug --profile --release]
export extern "flutter install" [
    --debug  # Install a debug build
    --profile  # Install a profile build
    --release  # Install a release build (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --use-application-binary: path  # Install this prebuilt binary
    --[no-]uninstall-only  # Only uninstall the app
    --device-user: string  # Android user id to install for
    ...flutter-device-discovery-flags
    --help(-h)  # Print usage information
]

# Show the log output of running Flutter apps.
export extern "flutter logs" [
    --clear(-c)  # Clear the log history before reading
    --[no-]adb-log-filtering  # Filter adb logcat to lines from the Flutter app (default)
    ...flutter-device-discovery-flags
    --help(-h)  # Print usage information
]

# Populate the Flutter tool's cache of binary artifacts.
export extern "flutter precache" [
    --all-platforms(-a)  # Artifacts for every host platform
    --force(-f)  # Download the artifacts again even if they are cached
    --[no-]android  # Android artifacts
    --[no-]android_gen_snapshot  # Android AOT compiler snapshots
    --[no-]android_maven  # Android Maven local engine dependencies
    --[no-]android_internal_build  # Internal Android build artifacts
    --[no-]ios  # iOS artifacts
    --[no-]web  # Web artifacts
    --[no-]linux  # Linux desktop artifacts
    --[no-]windows  # Windows desktop artifacts
    --[no-]macos  # macOS desktop artifacts
    --[no-]fuchsia  # Fuchsia artifacts
    --[no-]universal  # Artifacts every platform needs (default)
    --[no-]flutter_runner  # Fuchsia flutter_runner debug symbols
    --use-unsigned-macos-binaries  # Download unsigned macOS artifacts when available
    --help(-h)  # Print usage information
]

# Run your Flutter app on an attached device.
@at-most-one [--debug --profile --release --jit-release]
@example "Run Flutter on all started emulators and connected devices" "flutter run -d all"
export extern "flutter run" [
    target?: path  # The main entry point, instead of --target
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --debug  # Build a debug version (default)
    --profile  # Build a version for performance profiling
    --release  # Build a release version
    --jit-release  # Build a JIT release version (where supported)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --route: string  # The route to load first
    --dart-entrypoint-args(-a)*: string  # An argument for the app's main() (desktop and web)
    --web-define*: flutter-define  # Web template substitution variable (KEY=VALUE)
    --web-define-from-file*: path  # JSON or .env file of web template variables
    --[no-]hot  # Enable hot reload (default, debug mode)
    --[no-]start-paused  # Start paused, waiting for a debugger
    --[no-]enable-impeller  # Render with Impeller
    --[no-]enable-flutter-gpu  # Enable the experimental Flutter GPU API
    --[no-]enable-vulkan-validation  # Enable Vulkan validation layers on Impeller
    --[no-]enable-hcpp  # Enable HCPP platform view rendering on Impeller
    --trace-startup  # Trace startup and exit into build/start_up_info.json
    --cache-startup-profile  # Retain CPU samples recorded before the first frame
    --trace-to-file: path  # Write Perfetto protobuf timeline trace to file
    --verbose-system-logs  # Include verbose logs from the Flutter engine
    --endless-trace-buffer  # Keep timeline events in an endless buffer
    --trace-skia  # Trace Skia calls
    --trace-systrace  # Trace into the systrace or perfetto buffer
    --profile-microtasks  # Record microtask queue execution on the timeline
    --[no-]enable-dart-profiling  # Enable Dart VM CPU sampling profiler (default)
    --[no-]enable-software-rendering  # Render with Skia's software backend
    --skia-deterministic-rendering  # Force deterministic Skia software rendering
    --purge-persistent-cache  # Remove the persistent shader cache before starting
    --use-application-binary: path  # Install and run this prebuilt binary
    --[no-]build  # Build the app if needed before launching (default)
    --uninstall-first  # Uninstall the app before installing it
    --use-test-fonts  # Register the deterministic Ahem test font in debug mode
    --pid-file: path  # Write the tool's process id to this file
    --vmservice-out-file: path  # Write the active VM service URI to this file
    --[no-]track-widget-creation  # Track where widgets are created (default, debug mode)
    --[no-]null-assertions  # Enable extra null-safety checks on sound mode boundaries
    --host-vmservice-port: int  # Host port to forward the VM service to
    --device-vmservice-port: int  # Device port of the VM service
    --ipv6  # Bind forwarded ports over IPv6 localhost
    --[no-]publish-port  # Advertise VM service over mDNS on iOS (default)
    --web-port: int  # Port of the web server (web)
    --web-hostname: string@hosts  # Hostname of the web server (default localhost)
    --web-launch-url: string  # URL to open in the browser (web)
    --web-browser-flag*: string  # Extra flag for the browser (web)
    --web-header*: flutter-define  # Custom HTTP header added by web dev server (`Key=Value`)
    --web-tls-cert-path: path  # TLS certificate PEM file for HTTPS web serving
    --web-tls-cert-key-path: path  # TLS private key PEM file for HTTPS web serving
    --wasm  # Compile to WebAssembly (web)
    --device-user: string  # Android user id to run as
    --[no-]pub  # Run `flutter pub get` first (default)
    ...flutter-compile-flags
    ...flutter-dds-flags
    ...flutter-device-discovery-flags
    --help(-h)  # Print usage information
]

# Take a screenshot from a connected device.
export extern "flutter screenshot" [
    --out(-o): path  # The file to write (default flutter_NN.png)
    --type: string@$FLUTTER_SCREENSHOTS  # The kind of screenshot
    --vm-service-url: string  # VM service URL of the app (for rasterizer and skia)
    --observatory-uri: string  # Legacy alias for --vm-service-url
    --help(-h)  # Print usage information
]

# Symbolize a stack trace from an AOT-compiled Flutter app.
export extern "flutter symbolize" [
    --debug-info(-d): path  # The symbols file written by --split-debug-info
    --unit-id-debug-info(-u)*: string  # Deferred loading unit symbols (`unit_id:path`)
    --input(-i): path  # The stack trace to symbolize (default: stdin)
    --output(-o): path  # Write the result to this file (default: stdout)
    --help(-h)  # Print usage information
]

# Run Flutter unit tests for the current project.
@example "Run tests in a terminal from the root of the project" "flutter test <test_example_test_dart>"
export extern "flutter test" [
    ...paths: path  # Test files or directories (default test/)
    --name(-n)*: string  # Run only tests whose name matches this regular expression
    --plain-name(-N)*: string  # Run only tests whose name contains this text
    --tags(-t)*: string  # Run only tests with these tags (a boolean selector)
    --exclude-tags(-x)*: string  # Skip tests with these tags (a boolean selector)
    --[no-]run-skipped  # Run skipped tests instead of skipping them
    --platform: string@$FLUTTER_TEST_PLATFORMS  # Where to run the tests
    --preset(-P)*: list<string>  # Configuration presets from dart_test.yaml
    --flavor: string@flutter-flavors.flavor  # The app flavor (integration tests)
    --wasm  # Compile web tests to WebAssembly (with `--platform chrome`)
    --concurrency(-j): int  # Number of test suites to run at once
    --total-shards: int  # Total number of test runner invocations (shards)
    --shard-index: int  # Index of this shard, from 0
    --timeout: flutter-timeout  # Default test timeout (30s, 2x, none)
    --ignore-timeouts  # Ignore all timeouts (for debugging)
    --start-paused  # Start paused, waiting for a debugger
    --coverage  # Collect coverage into coverage/lcov.info
    --coverage-path: path  # Where to write the coverage (default coverage/lcov.info)
    --merge-coverage  # Merge coverage with coverage/lcov.base.info (needs lcov)
    --branch-coverage  # Collect branch coverage too
    --coverage-package*: string  # Collect coverage for packages matching this regular expression
    --update-goldens  # Update the golden files instead of comparing against them
    --test-randomize-ordering-seed: string  # Shuffle tests with this seed (a 32-bit integer, or random)
    --[no-]fail-fast  # Stop after the first failure
    --reporter(-r): string@$FLUTTER_TEST_REPORTERS  # How to print the results
    --file-reporter: flutter-file-reporter  # Also write results to a file (reporter:path)
    --[no-]test-assets  # Build the asset bundle for the tests (default)
    --[no-]track-widget-creation  # Track where widgets are created (default)
    --[no-]null-assertions  # Enable extra null-safety checks
    --[no-]enable-impeller  # Run widget tests using the Impeller renderer
    --[no-]uninstall  # Uninstall integration test app after completion (default)
    --device-user: string  # Android user id to run as
    --[no-]pub  # Run `flutter pub get` first (default)
    ...flutter-compile-flags
    ...flutter-dds-flags
    --help(-h)  # Print usage information
]

# Upgrade your copy of Flutter.
export extern "flutter upgrade" [
    --force(-f)  # Upgrade even if the Flutter checkout has local changes
    --verify-only  # Only check whether an upgrade is available
    --help(-h)  # Print usage information
]

# --- flutter widget-preview -----------------------------------------------------------------------

# Manage the widget preview environment.
export extern "flutter widget-preview" [
    --help(-h)  # Print usage information
]

# Start the live widget preview server for a project.
export extern "flutter widget-preview start" [
    directory?: directory  # Project directory to preview (default: working directory)
    --[no-]web-server  # Serve via generic web-server device instead of launching Chrome
    --[no-]launch-previewer  # Automatically open the widget preview UI (default)
    --[no-]headless  # Launch Chrome in headless mode
    --dtd-url: string  # Connect to an existing Dart Tooling Daemon URI
    --scaffold-output-dir: directory  # Custom directory for generated preview scaffold project
    --[no-]disable-dtd-service-uuid  # Omit UUID suffix on widget preview DTD service names
    --[no-]devtools  # Serve a local DevTools instance (default)
    --devtools-server-address: string  # Existing DevTools server URI to reuse
    --machine  # Emit structured JSON lifecycle events
    --[no-]pub  # Run `flutter pub get` before starting (default)
    --[no-]offline  # Resolve dependencies offline during `flutter pub get`
    --help(-h)  # Print usage information
]

# Delete cached widget preview scaffolding files.
export extern "flutter widget-preview clean" [
    directory?: directory  # Project directory whose preview scaffold to clean
    --help(-h)  # Print usage information
]

# --- flutter build --------------------------------------------------------------------------------

# Build an executable app or install bundle.
export extern "flutter build" [
    --help(-h)  # Print usage information
]

# Build an Android library (AAR) for add-to-app.
export extern "flutter build aar" [
    --target-platform*: list<string@$FLUTTER_ANDROID_TARGETS>  # Android architectures to build for
    --[no-]debug  # Build a debug version (default)
    --[no-]profile  # Build a version for performance profiling (default)
    --[no-]release  # Build a release version (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --build-number: string  # Version of the library (default 1.0)
    --output(-o): directory  # Output Maven repository directory
    --output-dir: directory  # Where to write the repository (default build/host/outputs/repo)
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --[no-]track-widget-creation  # Track where widgets are created (default, debug mode)
    --[no-]pub  # Run `flutter pub get` first (default)
    ...flutter-compile-flags
    ...flutter-android-gradle-flags
    --help(-h)  # Print usage information
]

# Build an Android APK.
@at-most-one [--debug --profile --release --jit-release]
@at-most-one [--analyze-size --split-debug-info]
@example "Build a release APK targeting most modern smartphones" "flutter build apk --target-platform <android-arm>,<android-arm64>"
export extern "flutter build apk" [
    --target-platform*: list<string@$FLUTTER_ANDROID_TARGETS>  # Android architectures to build for
    --split-per-abi  # Build one APK per architecture
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --build-name: string  # Version name (x.y.z), the Android versionName
    --build-number: int  # Build number, the Android versionCode
    --config-only  # Only generate the Gradle project configuration
    --ignore-deprecation  # Continue building with deprecated Android APIs
    --[no-]enable-hcpp  # Write EnableHcpp metadata into AndroidManifest.xml
    ...flutter-android-gradle-flags
    ...flutter-build-flags
]

# Build an Android App Bundle.
@at-most-one [--debug --profile --release]
@at-most-one [--analyze-size --split-debug-info]
export extern "flutter build appbundle(aab)" [
    --target-platform*: list<string@$FLUTTER_ANDROID_TARGETS>  # Android architectures to build for
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --build-name: string  # Version name (x.y.z), the Android versionName
    --build-number: int  # Build number, the Android versionCode
    --[no-]deferred-components  # Build deferred components (default)
    --[no-]validate-deferred-components  # Validate deferred components setup before building (default)
    --ignore-deprecation  # Continue building with deprecated Android APIs
    --[no-]enable-hcpp  # Write EnableHcpp metadata into AndroidManifest.xml
    ...flutter-android-gradle-flags
    ...flutter-build-flags
]

# Build the Flutter assets directory bundle (`build/flutter_assets`).
@at-most-one [--debug --profile --release --jit-release]
export extern "flutter build bundle" [
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --debug  # Build debug assets (default)
    --profile  # Build profile assets
    --release  # Build release assets
    --jit-release  # Build JIT release assets
    --target-platform: string@$FLUTTER_BUNDLE_TARGETS  # Target runtime platform
    --asset-dir: directory  # Output assets directory (default build/flutter_assets)
    --depfile: path  # Ninja dependency file path (default build/snapshot_blob.bin.d)
    --build-number: string  # Internal build identifier
    --output-dill: path  # Path for generated frontend kernel `.dill`
    --filesystem-root*: directory  # Virtual filesystem root during compilation
    --filesystem-scheme: string  # URI scheme for virtual filesystem roots
    --extra-front-end-options*: list<string>  # Extra flags forwarded to Dart frontend compiler
    --extra-gen-snapshot-options*: list<string>  # Extra flags forwarded to Dart AOT compiler
    --[no-]track-widget-creation  # Track where widgets are created (default, debug mode)
    --[no-]pub  # Run `flutter pub get` first (default)
    --[no-]fatal-warnings  # Fail the command if warnings are emitted
    ...flutter-compile-flags
    --help(-h)  # Print usage information
]

# Build an iOS application bundle (macOS hosts only).
@at-most-one [--debug --profile --release]
@at-most-one [--analyze-size --split-debug-info]
export extern "flutter build ios" [
    --[no-]codesign  # Codesign the application bundle (default)
    --simulator  # Build for the iOS simulator instead of a device
    --flavor: string@flutter-flavors.flavor  # The app flavor (an Xcode scheme)
    --build-name: string  # Version name (x.y.z), CFBundleShortVersionString
    --build-number: string  # Build number, CFBundleVersion
    --config-only  # Only update the Xcode project configuration
    ...flutter-build-flags
]

# Build iOS `.xcframework` / `.framework` bundles for Xcode add-to-app.
export extern "flutter build ios-framework" [
    --output(-o): directory  # Output directory for generated frameworks
    --[no-]debug  # Produce debug frameworks (default)
    --[no-]profile  # Produce profile frameworks (default)
    --[no-]release  # Produce release frameworks (default)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --flavor: string@flutter-flavors.flavor  # The app flavor (an Xcode scheme)
    --[no-]cocoapods  # Emit a CocoaPods podspec instead of Flutter.xcframework
    --[no-]plugins  # Build frameworks for Flutter plugins (default)
    --[no-]static  # Compile plugin frameworks as static libraries
    --[no-]codesign  # Code-sign generated XCFrameworks (default)
    --codesign-identity: string  # Certificate identity used to sign XCFrameworks
    --[no-]universal  # Produce universal multi-arch frameworks
    --[no-]xcframework  # Produce XCFrameworks (default)
    --[no-]force(-f)  # Overwrite output directory even outside project root
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --extra-front-end-options*: list<string>  # Extra flags forwarded to Dart frontend compiler
    --extra-gen-snapshot-options*: list<string>  # Extra flags forwarded to Dart AOT compiler
    --[no-]pub  # Run `flutter pub get` first (default)
    --[no-]fatal-warnings  # Fail the command if warnings are emitted
    ...flutter-compile-flags
    --help(-h)  # Print usage information
]

# Build an iOS archive and IPA for distribution (macOS hosts only).
@at-most-one [--debug --profile --release]
@at-most-one [--export-method --export-options-plist]
@at-most-one [--analyze-size --split-debug-info]
export extern "flutter build ipa(xcarchive)" [
    --export-method: string@$FLUTTER_EXPORT_METHODS  # How the IPA will be distributed
    --export-options-plist: path  # ExportOptions.plist to export the IPA with
    --[no-]codesign  # Codesign the archive (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor (an Xcode scheme)
    --build-name: string  # Version name (x.y.z), CFBundleShortVersionString
    --build-number: string  # Build number, CFBundleVersion
    ...flutter-build-flags
]

# Build a Linux desktop application.
@at-most-one [--debug --profile --release]
@at-most-one [--analyze-size --split-debug-info]
export extern "flutter build linux" [
    --target-platform: string@$FLUTTER_LINUX_TARGETS  # Architecture to build for
    --target-sysroot: directory  # Root filesystem to build against
    --flavor: string@flutter-flavors.flavor  # App flavor
    --build-name: string  # Version name (x.y.z)
    --build-number: string  # Build number
    --config-only  # Generate CMake configuration without building
    ...flutter-build-flags
]

# Build a macOS desktop application.
@at-most-one [--debug --profile --release]
@at-most-one [--analyze-size --split-debug-info]
export extern "flutter build macos" [
    --flavor: string@flutter-flavors.flavor  # The app flavor (an Xcode scheme)
    --build-name: string  # Version name (x.y.z), CFBundleShortVersionString
    --build-number: string  # Build number, CFBundleVersion
    --config-only  # Only update the Xcode project configuration
    --[no-]codesign  # Code-sign the macOS app bundle
    ...flutter-build-flags
]

# Build macOS `.xcframework` bundles for Xcode add-to-app.
export extern "flutter build macos-framework" [
    --output(-o): directory  # Output directory for generated frameworks
    --[no-]debug  # Produce debug frameworks (default)
    --[no-]profile  # Produce profile frameworks (default)
    --[no-]release  # Produce release frameworks (default)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --[no-]cocoapods  # Emit a CocoaPods podspec instead of FlutterMacOS.xcframework
    --[no-]plugins  # Build frameworks for Flutter plugins (default)
    --[no-]static  # Compile plugin frameworks as static libraries
    --[no-]codesign  # Code-sign generated XCFrameworks (default)
    --codesign-identity: string  # Certificate identity used to sign XCFrameworks
    --[no-]force(-f)  # Overwrite output directory even outside project root
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --extra-front-end-options*: list<string>  # Extra flags forwarded to Dart frontend compiler
    --extra-gen-snapshot-options*: list<string>  # Extra flags forwarded to Dart AOT compiler
    --[no-]pub  # Run `flutter pub get` first (default)
    --[no-]fatal-warnings  # Fail the command if warnings are emitted
    ...flutter-compile-flags
    --help(-h)  # Print usage information
]

# Build a Swift Package wrapping Flutter and plugins for iOS or macOS add-to-app.
export extern "flutter build swift-package" [
    --output(-o): directory  # Output directory for the generated Swift package
    --platform: string@[ios macos]  # Apple platform to target
    --build-mode*: list<string@[debug profile release]>  # Build modes to include
    --flavor: string@flutter-flavors.flavor  # The app flavor (an Xcode scheme)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --[no-]static  # Compile plugin frameworks as static libraries
    --[no-]codesign  # Code-sign generated XCFrameworks (default)
    --codesign-identity: string  # Certificate identity used to sign XCFrameworks
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --extra-front-end-options*: list<string>  # Extra flags forwarded to Dart frontend compiler
    --extra-gen-snapshot-options*: list<string>  # Extra flags forwarded to Dart AOT compiler
    --[no-]pub  # Run `flutter pub get` first (default)
    --[no-]fatal-warnings  # Fail the command if warnings are emitted
    ...flutter-compile-flags
    --help(-h)  # Print usage information
]

# Build a web application bundle.
@at-most-one [--debug --profile --release]
export extern "flutter build web" [
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling
    --release  # Build a release version (default)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --output(-o): directory  # Output directory (default build/web)
    --base-href: string  # Base path of the app, starting and ending with /
    --static-assets-url: string  # CDN base URL for static web assets
    --pwa-strategy: string@[offline-first none]  # Service worker caching strategy
    --[no-]web-resources-cdn  # Load CanvasKit and fonts from a CDN (default)
    --[no-]web-content-hash  # Content-hash emitted JS/Wasm assets for cache busting
    --wasm  # Compile to WebAssembly as well as JavaScript
    --[no-]strip-wasm  # Strip Wasm name section in release builds (default)
    --[no-]wasm-dry-run  # Check Wasm compatibility during JS builds
    --[no-]minify-js  # Minify compiled JavaScript output
    --[no-]minify-wasm  # Minify compiled WebAssembly names
    --[no-]enable-wasm-deferred-loading  # Split deferred libraries into separate Wasm modules
    "-O<level>": string@$FLUTTER_WEB_OPTIMIZATIONS  # dart2js optimization level (-O0 to -O4)
    --optimization-level: string@$FLUTTER_WEB_OPTIMIZATIONS  # Compiler optimization level (0 to 4)
    --[no-]source-maps  # Write source maps
    --csp  # Avoid eval and new Function for Content Security Policy
    --dump-info  # Emit dart2js size analysis `.info.json`
    --[no-]native-null-assertions  # Check nullability across JS interop boundaries (default)
    --web-define*: flutter-define  # Web template substitution variable (KEY=VALUE)
    --web-define-from-file*: path  # JSON or .env file of web template variables
    --build-name: string  # Version name (x.y.z)
    --build-number: string  # Build number
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --extra-front-end-options*: list<string>  # Extra flags forwarded to Dart frontend compiler
    --[no-]pub  # Run `flutter pub get` first (default)
    ...flutter-compile-flags
    --help(-h)  # Print usage information
]

# Build a Windows desktop application.
@at-most-one [--debug --profile --release]
@at-most-one [--analyze-size --split-debug-info]
export extern "flutter build windows" [
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --build-name: string  # Version name (x.y.z)
    --build-number: string  # Build number
    --config-only  # Generate CMake configuration without building
    ...flutter-build-flags
]

# --- flutter pub ----------------------------------------------------------------------------------

# Work with packages.
export extern "flutter pub(packages)" [
    ...flutter-pub-common-flags
]

# Add dependencies to pubspec.yaml.
@example "Add a package dependency to an app" "flutter pub add <package1> <package2>"
export extern "flutter pub add" [
    ...packages: [flutter-pub-add-package]  # [dev:|override:]package[:descriptor]
    --dev(-d)  # Add as dev dependencies (deprecated: use the dev: prefix)
    --git-url: string  # Git repository URL for a Git dependency
    --git-ref: string  # Git branch, tag, or commit to depend on
    --git-path: string  # Path to the package inside the Git repository
    --git-tag-pattern: string  # Tag pattern containing `{{version}}` for Git tags
    --hosted-url: string  # URL of a custom hosted package server
    --path: directory  # Local filesystem path for a path dependency
    --sdk: string@[flutter]  # SDK source for an SDK-bundled package
    --[no-]example  # Also update example/ dependencies if present
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    ...flutter-pub-common-flags
]

# Increase the version number of the current package.
export extern "flutter pub bump" [
    part: string@$FLUTTER_BUMP_PARTS  # Which part of the version to increase
    --dry-run(-n)  # Report the new version without changing pubspec.yaml
    ...flutter-pub-common-flags
]

# Print package dependencies.
@at-most-one [--json --style]
export extern "flutter pub deps(dependencies tab)" [
    --style(-s): string@$FLUTTER_DEPS_STYLES  # How to print the dependencies
    --[no-]dev  # Include dev dependencies (default)
    --executables  # List the available executables
    --from-root  # Include workspace root dependencies only
    --json  # Print the dependencies as JSON
    ...flutter-pub-common-flags
]

# Downgrade dependencies to their lowest allowed versions.
export extern "flutter pub downgrade" [
    ...packages: string@flutter-dependencies.package  # Dependencies to downgrade (default: all)
    --tighten  # Raise lower bounds in pubspec.yaml to the resolved versions
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    ...flutter-pub-common-flags
]

# Get the current package's dependencies.
export extern "flutter pub get(install)" [
    --enforce-lockfile  # Fail if pubspec.lock does not satisfy pubspec.yaml
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    ...flutter-pub-common-flags
]

# Log in to pub.dev.
export extern "flutter pub login" [
    ...flutter-pub-common-flags
]

# Log out of pub.dev.
export extern "flutter pub logout" [
    ...flutter-pub-common-flags
]

# Find dependencies that can be upgraded.
export extern "flutter pub outdated" [
    --mode: string@$FLUTTER_OUTDATED_MODES  # Analysis mode (`outdated` or `null-safety`)
    --[no-]dependency-overrides  # Show resolutions with dependency_overrides (default)
    --[no-]dev-dependencies  # Take dev dependencies into account (default)
    --[no-]prereleases  # Include prereleases in the latest versions
    --[no-]transitive  # Show transitive dependencies
    --[no-]up-to-date  # Include dependencies that are already at the latest version
    --show-all  # Include dependencies that are already up to date
    --json  # Print the results as JSON
    ...flutter-pub-common-flags
]

# Pass the remaining arguments to Dart's pub tool.
export extern "flutter pub pub" [
    ...args: string@(argv-of "flutter pub")  # Arguments delegated to pub
]

# Publish the current package to pub.dev.
@at-most-one [--dry-run --force]
export extern "flutter pub publish(lish lush)" [
    --dry-run(-n)  # Validate the package without publishing it
    --force(-f)  # Publish without asking for confirmation when there are no errors
    --skip-validation  # Publish without validating the package
    --ignore-warnings  # Proceed even when validation emits warnings
    --server: string  # Override hosted server URL to publish to
    --to-archive: path  # Write a .tar.gz archive instead of publishing
    --from-archive: path  # Publish this .tar.gz archive instead of the package
    --with-attestation: path  # Attach a provenance attestation bundle
    ...flutter-pub-common-flags
]

# Remove dependencies from pubspec.yaml.
@example "Remove a package dependency from an app" "flutter pub remove <package1> <package2>"
export extern "flutter pub remove" [
    ...packages: string@flutter-dependencies.package  # Dependencies to remove
    --[no-]precompile  # Precompile executables of direct dependencies
    --[no-]example  # Also update example/ package if present
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    ...flutter-pub-common-flags
]

# Run an executable from the current package or an immediate dependency.
export extern "flutter pub run" [
    executable: flutter-pub-executable  # package[:executable]
    ...args: string  # Arguments passed to the executable
    --[no-]enable-asserts  # Enable assert statements
    --enable-experiment*: list<string>  # Experimental language features to enable
    ...flutter-pub-common-flags
]

# Run the `test` package's runner.
export extern "flutter pub test" [
    ...paths: path  # Test files or directories (default test/)
    --name(-n)*: string  # Run only tests whose name matches this regular expression
    --plain-name(-N)*: string  # Run only tests whose name contains this text
    --tags(-t)*: string  # Run only tests with these tags (a boolean selector)
    --exclude-tags(-x)*: string  # Skip tests with these tags (a boolean selector)
    --[no-]run-skipped  # Run skipped tests instead of skipping them
    --platform(-p)*: list<string@[vm chrome firefox safari edge node]>  # Platforms to run the tests on
    --compiler(-c)*: list<string@[kernel source exe dart2js dart2wasm]>  # Compilers to run the tests with
    --preset(-P)*: list<string>  # A configuration preset from dart_test.yaml
    --concurrency(-j): int  # Number of test suites to run at once
    --total-shards: int  # Total number of test runner invocations (shards)
    --shard-index: int  # Index of this shard, from 0
    --timeout: flutter-timeout  # Default test timeout (30s, 2x, none)
    --ignore-timeouts  # Ignore all timeouts (for debugging)
    --pause-after-load  # Pause before running tests, for debugging (browser tests)
    --debug  # Run VM and Chrome tests in debug mode
    --coverage: directory  # Collect coverage into this directory
    --[no-]chain-stack-traces  # Chain stack traces across asynchronous gaps
    --no-retry  # Do not rerun tests marked with retry
    --test-randomize-ordering-seed: string  # Shuffle tests with this seed (a 32-bit integer, or random)
    --[no-]fail-fast  # Stop after the first failure
    --reporter(-r): string@$FLUTTER_TEST_REPORTERS  # How to print the results
    --file-reporter: flutter-file-reporter  # Also write results to a file (reporter:path)
    --verbose-trace  # Include core library frames in stack traces
    --js-trace  # Print raw JavaScript stack traces for browser tests
    --[no-]color  # Use terminal colors (default: when the output is a terminal)
    --help(-h)  # Print usage information
]

# Manage tokens for hosted pub repositories.
export extern "flutter pub token" [
    ...flutter-pub-common-flags
]

# Add a token for a pub repository.
export extern "flutter pub token add" [
    url: string  # URL of the package repository
    --env-var: string@env  # Read the token from this environment variable when it is used
    ...flutter-pub-common-flags
]

# List the pub repositories that have a token.
export extern "flutter pub token list" [
    ...flutter-pub-common-flags
]

# Remove the token of a pub repository.
export extern "flutter pub token remove" [
    (
        url: string@flutter-pub-tokens.url  # URL of the package repository
        | --all  # Remove every token
    )
    ...flutter-pub-common-flags
]

# Download a package and unpack it in place.
export extern "flutter pub unpack" [
    package: string  # package[:descriptor], e.g. foo:^1.2.0
    --output(-o): directory  # Directory to unpack the package into
    --force(-f)  # Overwrite an existing directory
    --[no-]resolve  # Run `pub get` in the unpacked package (default)
    ...flutter-pub-common-flags
]

# Upgrade the current package's dependencies to their latest versions.
@example "Upgrade to the highest version of a package that is allowed by `pubspec.yaml`" "flutter pub upgrade <package>"
export extern "flutter pub upgrade(update)" [
    ...packages: string@flutter-dependencies.package  # Dependencies to upgrade (default: all)
    --major-versions  # Upgrade to the latest resolvable versions, updating pubspec.yaml
    --tighten  # Raise lower bounds in pubspec.yaml to the resolved versions
    --unlock-transitive  # Also upgrade the transitive dependencies of the named packages
    --[no-]null-safety  # Upgrade constraints to null-safe versions
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    ...flutter-pub-common-flags
]

# Manage package uploaders on pub.dev (legacy; prefer pub.dev admin UI).
export extern "flutter pub uploader" [
    operation: string@[add remove]  # Uploader action (`add` or `remove`)
    email: string  # Google account email of the uploader
    --package: string  # Package name (default: current pubspec name)
    --server: string  # Hosted package server URL
    ...flutter-pub-common-flags
]

# Print the pub version.
export extern "flutter pub version" [
    --help(-h)  # Print usage information
]

# Work with the pub workspace.
export extern "flutter pub workspace" [
    ...flutter-pub-common-flags
]

# List the packages of the workspace.
export extern "flutter pub workspace list" [
    --json  # Print the packages as JSON
    ...flutter-pub-common-flags
]

# --- flutter pub cache & global -------------------------------------------------------------------

# Work with the system cache.
export extern "flutter pub cache" [
    ...flutter-pub-common-flags
]

# Install a package in the system cache.
export extern "flutter pub cache add" [
    package: string  # The package to install
    --version(-v): string  # Version constraint
    --all  # Install every matching version
    ...flutter-pub-common-flags
]

# Remove everything from the system cache.
export extern "flutter pub cache clean" [
    --force(-f)  # Do not ask for confirmation
    ...flutter-pub-common-flags
]

# Prune unused packages from the system pub cache.
export extern "flutter pub cache gc" [
    --[no-]force(-f)  # Delete unused packages without confirmation
    --[no-]collect-recent  # Also collect recently fetched unused packages
    --[no-]dry-run  # List packages that would be removed without deleting
    ...flutter-pub-common-flags
]

# List cached packages as JSON.
export extern "flutter pub cache list" [
    ...flutter-pub-common-flags
]

# Preload `.tar.gz` package archives into the system pub cache.
export extern "flutter pub cache preload" [
    ...archives: path  # Package `.tar.gz` archives to preload
    ...flutter-pub-common-flags
]

# Reinstall the cached packages.
export extern "flutter pub cache repair" [
    --all  # Reinstall all cached packages
    ...flutter-pub-common-flags
]

# Work with global packages.
export extern "flutter pub global" [
    ...flutter-pub-common-flags
]

# Make a package's executables globally available.
export extern "flutter pub global activate" [
    package: string  # The package name, Git URL or path (see --source)
    constraint?: string  # Version constraint
    --source(-s): string@$FLUTTER_PUB_SOURCES  # Where to find the package
    --git-path: string  # Path of the package in the Git repository
    --git-ref: string  # Git branch or commit to check out
    --hosted-url(-u): string  # The package server for a hosted package
    --executable(-x)*: string  # Executables to put on PATH (default: all)
    --no-executables  # Put no executables on PATH
    --overwrite  # Overwrite executables of other packages with the same name
    ...flutter-pub-common-flags
]

# Remove a globally activated package.
export extern "flutter pub global deactivate" [
    package: string@flutter-global-packages.package  # The package to deactivate
    ...flutter-pub-common-flags
]

# List the globally activated packages.
export extern "flutter pub global list" [
    ...flutter-pub-common-flags
]

# Run an executable of a globally activated package.
export extern "flutter pub global run" [
    executable: flutter-global-executable  # package[:executable]
    ...args: string  # Arguments passed to the executable
    --[no-]enable-asserts  # Enable assert statements
    --enable-experiment*: list<string>  # Experimental language features to enable
    ...flutter-pub-common-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
