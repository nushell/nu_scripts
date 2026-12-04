# Completions for flutter (flags from `flutter --help`, Flutter 3), in the completion language.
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

const FLUTTER_CHANNELS = [[value description];
    [stable "The latest stable release (recommended)"]
    [beta "The latest beta release"]
    [main "The tip of development"]
    [master "Former name of main"]
]

const FLUTTER_TEMPLATES = [[value description];
    [app "A Flutter application (default)"]
    [module "A module to add Flutter to an existing Android or iOS app"]
    [package "A package of shared Dart code"]
    [package_ffi "A package of Dart code calling native code through FFI"]
    [plugin "A plugin with platform-specific code over method channels"]
    [plugin_ffi "A plugin with platform-specific code called through FFI"]
    [skeleton "An app following community best practices (list/detail)"]
]

const FLUTTER_PLATFORMS = [[value description];
    [android "Android"] [ios "iOS"] [linux "Linux"] [macos "macOS"] [web "Web"] [windows "Windows"]
]

const FLUTTER_ANDROID_TARGETS = [[value description];
    [android-arm "32-bit ARM"]
    [android-arm64 "64-bit ARM"]
    [android-x64 "64-bit x86 (emulators)"]
]

const FLUTTER_LINUX_TARGETS = [[value description];
    [linux-x64 "64-bit x86"]
    [linux-arm64 "64-bit ARM"]
]

const FLUTTER_EXPORT_METHODS = [[value description];
    [app-store "Distribute through the App Store (default)"]
    [ad-hoc "Install on registered devices"]
    [development "Install on development devices"]
    [enterprise "Distribute in-house (Enterprise program)"]
]

const FLUTTER_DEVICE_CONNECTIONS = [[value description];
    [both "Attached and wireless devices (default)"]
    [attached "Devices attached by cable"]
    [wireless "Devices on the network"]
]

const FLUTTER_SCREENSHOTS = [[value description];
    [device "A PNG of the device's screen (default)"]
    [rasterizer "A PNG rendered by the Flutter rasterizer"]
    [skia "A Skia picture (.skp) of the current frame"]
]

const FLUTTER_TEST_PLATFORMS = [[value description];
    [tester "The Flutter test environment (default)"]
    [chrome "Google Chrome, for web tests"]
]

const FLUTTER_TEST_REPORTERS = [[value description];
    [compact "A single line, updated continuously"]
    [expanded "A separate line for each update (default)"]
    [failures-only "A line for each failing test, nothing for passing ones"]
    [github "Annotations for GitHub Actions (the default there)"]
    [json "Machine-readable JSON events"]
    [silent "No output; only the exit code"]
]

const FLUTTER_WEB_OPTIMIZATIONS = [[value description];
    ["0" "No optimizations"]
    ["1" "Safe optimizations"]
    ["2" "O1, minified, without implicit type checks"]
    ["3" "O2, trusting type annotations; omits more checks"]
    ["4" "O3, with more aggressive, possibly unsound optimizations (default)"]
]

const FLUTTER_PUB_SECTIONS = [[value description];
    [dev "Add to dev_dependencies"]
    [override "Add to dependency_overrides"]
]

const FLUTTER_PUB_SOURCES = [[value description];
    [hosted "A package from pub.dev or another package server (default)"]
    [git "A package in a Git repository"]
    [path "A package on the local file system"]
]

const FLUTTER_DEPS_STYLES = [[value description];
    [tree "A dependency tree (default)"]
    [list "A flat list of each package's dependencies"]
    [compact "A one-line list of packages and versions"]
]

# The devices flutter can run on (`flutter devices --machine`), plus `all`.
@refresh 10sec
def flutter-devices []: nothing -> table<id: string, description: string> {
    let json = flutter-tool [devices --machine]
    if $json == null { return [] }
    let start = $json | str index-of '['
    if $start < 0 { return [] }
    let devices = try { $json | str substring $start.. | from json } catch { return [] }
    $devices | each {|d|
        let kind = if ($d.emulator? | default false) { ', emulator' } else { '' }
        let unsupported = if ($d.isSupported? | default true) { '' } else { ', unsupported' }
        {id: $d.id, description: $"($d.name) \(($d.targetPlatform? | default '?'), ($d.sdk? | default '?')($kind)($unsupported))"}
    }
    | append {id: all, description: 'Every connected device'}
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
                ls $dir | get name | where ($it | str ends-with '.xcscheme') | path parse | get stem | where $it != Runner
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
def flutter-pub-tokens []: nothing -> table<url: string, description: string> {
    let out = try { ^dart pub token list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it =~ '^https?://' | each {|url| {url: ($url | str trim), description: 'Package repository'} }
}

# `--dart-define`: a compile-time variable, NAME=VALUE.
type flutter-define = [name: string@none "=" (value: string@none)?]

# A package for `flutter pub add`: `[dev:|override:]package[:descriptor]`.
type flutter-pub-add-package = [(section: string@$FLUTTER_PUB_SECTIONS ":")? package: string@none (":" descriptor: string@none)?]

# An executable of a dependency for `flutter pub run`: `package[:executable]`.
type flutter-pub-executable = [package: string@flutter-dependencies.package (":" executable: string@none)?]

# A package and one of its executables for `flutter pub global run`: `package[:executable]`.
type flutter-global-executable = [package: string@flutter-global-packages.package (":" executable: string@none)?]

# A test file reporter for `--file-reporter`: `reporter:path`.
type flutter-file-reporter = [reporter: string@$FLUTTER_TEST_REPORTERS ":" file: path]

# --- flutter --------------------------------------------------------------------------------------

# Help or version instead of a command.
export extern flutter [
    (
        --help(-h)  # Print usage information
        | --version  # Print the Flutter version
    )
]

# The Flutter command-line tool.
export extern flutter [
    --verbose(-v)  # Noisy logging, including every shell command run
    --device-id(-d): string@flutter-devices.id  # Target device id or name (prefixes allowed)
    (
        --enable-analytics  # Enable telemetry reporting for flutter and dart
        | --disable-analytics  # Disable telemetry reporting until it is enabled again
    )?
    --suppress-analytics  # Disallow analytics for this run without changing the setting
    --no-version-check  # Do not check for a newer Flutter version
]

# Analyze the project's Dart code.
export extern "flutter analyze" [
    ...paths: path  # Directories or files to analyze (default: the current package)
    --[no-]fatal-infos  # Treat info-level issues as fatal (default)
    --[no-]fatal-warnings  # Treat warning-level issues as fatal (default)
    --watch  # Analyze again whenever a file changes
    --write: path  # Also write the issues to this file
    --[no-]current-package  # Analyze the current package (default)
    --dart-sdk: directory  # The Dart SDK to analyze with
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# Assemble and build Flutter resources.
export extern "flutter assemble" [
    --help(-h)  # Print usage information
]

# Attach to a running app.
export extern "flutter attach" [
    --device-id(-d): string@flutter-devices.id  # Target device id or name
    --debug-url: string@none  # VM service URL of the app to attach to
    --app-id: string@none  # Bundle id (iOS) or package name (Android) of the app
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --pid-file: path  # Write the tool's process id to this file
    --[no-]dds  # Use the Dart Developer Service (default)
    --dds-port: int@none  # Port to serve the Dart Developer Service on
    --machine  # Talk JSON-RPC on stdin and stdout, for IDEs
    --device-timeout: int@none  # Seconds to wait for devices to appear
    --device-connection: string@$FLUTTER_DEVICE_CONNECTIONS  # Which device connections to discover
    --help(-h)  # Print usage information
]

# Print the shell completion setup script.
export extern "flutter bash-completion" [
    file?: path  # Write the script to this file instead of stdout
    --[no-]overwrite  # Overwrite an existing file
    --help(-h)  # Print usage information
]

# List or switch Flutter channels.
export extern "flutter channel" [
    channel?: string@$FLUTTER_CHANNELS  # The channel to switch to (default: list them)
    --all(-a)  # Include every branch of the Flutter repository
    --help(-h)  # Print usage information
]

# Delete the build/ and .dart_tool/ directories.
export extern "flutter clean" [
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
    --android-sdk: directory  # The Android SDK directory
    --android-studio-dir: directory  # The Android Studio installation
    --jdk-dir: directory  # The JDK to build Android apps with
    --build-dir: directory  # Build output directory, relative to the project
]

# Create a new Flutter project.
export extern "flutter create" [
    directory: directory  # Directory to create the project in
    --template(-t): string@$FLUTTER_TEMPLATES  # The kind of project to create
    --platforms: list<string@$FLUTTER_PLATFORMS>  # Platforms the project supports
    --org: string@none  # Reverse-domain organization name (default com.example)
    --project-name: string@none  # The package name (default: the directory name)
    --description: string@none  # Description in pubspec.yaml
    --android-language(-a): string@[kotlin java]  # Language of the Android code
    --empty(-e)  # An app with a minimal main.dart and no comments
    --sample(-s): string@none  # Create the app from a sample (an API documentation id)
    --list-samples: path  # Write the available samples to this JSON file
    --[no-]pub  # Run `flutter pub get` once the project is created (default)
    --[no-]offline  # Run `flutter pub get` offline
    --[no-]overwrite  # Overwrite existing files
    --help(-h)  # Print usage information
]

# List, reset, add and delete custom devices.
export extern "flutter custom-devices" [
    --help(-h)  # Print usage information
]

# Run a JSON-RPC server that talks to devices, for IDEs.
export extern "flutter daemon" [
    --help(-h)  # Print usage information
]

# Run a Debug Adapter Protocol server, for editors.
export extern "flutter debug-adapter" [
    --help(-h)  # Print usage information
]

# List the connected devices.
export extern "flutter devices" [
    --machine  # Print the devices as JSON
    --device-timeout: int@none  # Seconds to wait for devices to appear
    --device-connection: string@$FLUTTER_DEVICE_CONNECTIONS  # Which device connections to discover
    --help(-h)  # Print usage information
]

# Show information about the installed tooling.
export extern "flutter doctor" [
    --verbose(-v)  # Show the full diagnosis
    --android-licenses  # Accept the Android SDK licenses
    --help(-h)  # Print usage information
]

# Downgrade Flutter to the last active version of the current channel.
export extern "flutter downgrade" [
    --[no-]prompt  # Ask for confirmation (default)
    --help(-h)  # Print usage information
]

# Build and install the app, then run a Dart program that drives it (integration tests).
@at-most-one [--debug --profile --release]
export extern "flutter drive" [
    --driver: path  # The test driver (default: the target's name with _test)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --device-id(-d): string@flutter-devices.id  # Target device id or name
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling (default)
    --release  # Build a release version
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --[no-]keep-app-running  # Keep the app running when the driver finishes
    --use-existing-app: string@none  # VM service URL of an already running app to drive
    --use-application-binary: path  # Install and drive this prebuilt binary
    --browser-name: string@[chrome edge firefox safari ios-safari android-chrome]  # Browser for web tests
    --headless  # Run the browser without a window
    --screenshot: directory  # Save a screenshot here if the driver fails
    --[no-]pub  # Run `flutter pub get` first (default)
    --device-timeout: int@none  # Seconds to wait for devices to appear
    --device-connection: string@$FLUTTER_DEVICE_CONNECTIONS  # Which device connections to discover
    --help(-h)  # Print usage information
]

# List, launch and create emulators.
@at-most-one [--launch --create]
export extern "flutter emulators" [
    --launch: string@flutter-emulators.id  # The emulator to launch
    --cold  # Cold-boot the emulator (with --launch, Android only)
    --create  # Create a new Android emulator
    --name: string@none  # Name of the emulator to create
    --help(-h)  # Print usage information
]

# Generate localizations for the current project.
export extern "flutter gen-l10n" [
    --arb-dir: directory  # Directory of the template and translated .arb files (default lib/l10n)
    --output-dir: directory  # Directory for the generated localization classes
    --template-arb-file: path  # The template .arb file (default app_en.arb)
    --output-localization-file: string@none  # File name of the generated localizations (default app_localizations.dart)
    --output-class: string@none  # Name of the localizations class (default AppLocalizations)
    --preferred-supported-locales: list<string@none>  # Locales to list first in supportedLocales
    --header: string@none  # Header to prepend to the generated files
    --header-file: path  # File whose content is the header
    --[no-]use-deferred-loading  # Load the locales lazily (web)
    --untranslated-messages-file: path  # Write the untranslated messages to this JSON file
    --[no-]nullable-getter  # Make the localizations getter nullable (default)
    --[no-]format  # Format the generated files (default)
    --[no-]use-escaping  # Allow escaping with single quotes in messages
    --[no-]suppress-warnings  # Suppress every warning
    --project-dir: directory  # The project root (default: the working directory)
    --help(-h)  # Print usage information
]

# Install a Flutter app on an attached device.
@at-most-one [--debug --profile --release]
export extern "flutter install" [
    --device-id(-d): string@flutter-devices.id  # Target device id or name
    --debug  # Install a debug build
    --profile  # Install a profile build
    --release  # Install a release build (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --use-application-binary: path  # Install this prebuilt binary
    --uninstall-only  # Only uninstall the app
    --device-user: string@none  # Android user id to install for
    --device-timeout: int@none  # Seconds to wait for devices to appear
    --device-connection: string@$FLUTTER_DEVICE_CONNECTIONS  # Which device connections to discover
    --help(-h)  # Print usage information
]

# Show the log output of running Flutter apps.
export extern "flutter logs" [
    --device-id(-d): string@flutter-devices.id  # Target device id or name
    --clear(-c)  # Clear the log history before reading
    --device-timeout: int@none  # Seconds to wait for devices to appear
    --device-connection: string@$FLUTTER_DEVICE_CONNECTIONS  # Which device connections to discover
    --help(-h)  # Print usage information
]

# Populate the Flutter tool's cache of binary artifacts.
export extern "flutter precache" [
    --all-platforms(-a)  # Artifacts for every host platform
    --force(-f)  # Download the artifacts again even if they are cached
    --[no-]android  # Android artifacts
    --[no-]ios  # iOS artifacts
    --[no-]web  # Web artifacts
    --[no-]linux  # Linux desktop artifacts
    --[no-]macos  # macOS desktop artifacts
    --[no-]windows  # Windows desktop artifacts
    --[no-]fuchsia  # Fuchsia artifacts
    --[no-]universal  # Artifacts every platform needs (default)
    --help(-h)  # Print usage information
]

# Run your Flutter app on an attached device.
@at-most-one [--debug --profile --release --jit-release]
export extern "flutter run" [
    --device-id(-d): string@flutter-devices.id  # Target device id or name (prefixes allowed)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --debug  # Build a debug version (default)
    --profile  # Build a version for performance profiling
    --release  # Build a release version
    --jit-release  # Build a JIT release version (where supported)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --route: string@none  # The route to load first
    --dart-entrypoint-args(-a)*: string@none  # An argument for the app's main() (desktop and web)
    --[no-]hot  # Enable hot reload (default, debug mode)
    --[no-]start-paused  # Start paused, waiting for a debugger
    --[no-]enable-impeller  # Render with Impeller
    --trace-startup  # Trace startup and exit into build/start_up_info.json
    --verbose-system-logs  # Include verbose logs from the Flutter engine
    --endless-trace-buffer  # Keep timeline events in an endless buffer
    --trace-skia  # Trace Skia calls
    --trace-systrace  # Trace into the systrace or perfetto buffer
    --[no-]enable-software-rendering  # Render with Skia's software backend
    --purge-persistent-cache  # Remove the persistent shader cache before starting
    --use-application-binary: path  # Install and run this prebuilt binary
    --uninstall-first  # Uninstall the app before installing it
    --pid-file: path  # Write the tool's process id to this file
    --[no-]track-widget-creation  # Track where widgets are created (default, debug mode)
    --[no-]dds  # Use the Dart Developer Service (default)
    --dds-port: int@none  # Port to serve the Dart Developer Service on
    --host-vmservice-port: int@none  # Host port to forward the VM service to
    --device-vmservice-port: int@none  # Device port of the VM service
    --web-port: int@none  # Port of the web server (web)
    --web-hostname: string@none  # Hostname of the web server (default localhost)
    --web-launch-url: string@none  # URL to open in the browser (web)
    --web-browser-flag*: string@none  # Extra flag for the browser (web)
    --wasm  # Compile to WebAssembly (web)
    --machine  # Talk JSON-RPC on stdin and stdout, for IDEs
    --device-user: string@none  # Android user id to run as
    --device-timeout: int@none  # Seconds to wait for devices to appear
    --device-connection: string@$FLUTTER_DEVICE_CONNECTIONS  # Which device connections to discover
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# List the running applications.
export extern "flutter running-apps" [
    --help(-h)  # Print usage information
]

# Take a screenshot from a connected device.
export extern "flutter screenshot" [
    --device-id(-d): string@flutter-devices.id  # Target device id or name
    --out(-o): path  # The file to write (default flutter_NN.png)
    --type: string@$FLUTTER_SCREENSHOTS  # The kind of screenshot
    --vm-service-url: string@none  # VM service URL of the app (for rasterizer and skia)
    --help(-h)  # Print usage information
]

# Symbolize a stack trace from an AOT-compiled Flutter app.
export extern "flutter symbolize" [
    --debug-info(-d): path  # The symbols file written by --split-debug-info
    --input(-i): path  # The stack trace to symbolize (default: stdin)
    --output(-o): path  # Write the result to this file (default: stdout)
    --help(-h)  # Print usage information
]

# Run Flutter unit tests for the current project.
export extern "flutter test" [
    ...paths: path  # Test files or directories (default test/)
    --name*: string@none  # Run only tests whose name matches this regular expression
    --plain-name*: string@none  # Run only tests whose name contains this text
    --tags(-t)*: string@none  # Run only tests with these tags (a boolean selector)
    --exclude-tags(-x)*: string@none  # Skip tests with these tags (a boolean selector)
    --[no-]run-skipped  # Run skipped tests instead of skipping them
    --platform: string@$FLUTTER_TEST_PLATFORMS  # Where to run the tests
    --device-id(-d): string@flutter-devices.id  # Device for integration tests
    --flavor: string@flutter-flavors.flavor  # The app flavor (integration tests)
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --concurrency(-j): int@none  # Number of test suites to run at once
    --total-shards: int@none  # Total number of test runner invocations (shards)
    --shard-index: int@none  # Index of this shard, from 0
    --timeout: string@none  # Default test timeout (30s, 2x, none)
    --ignore-timeouts  # Ignore all timeouts (for debugging)
    --start-paused  # Start paused, waiting for a debugger
    --coverage  # Collect coverage into coverage/lcov.info
    --coverage-path: path  # Where to write the coverage (default coverage/lcov.info)
    --merge-coverage  # Merge coverage with coverage/lcov.base.info (needs lcov)
    --branch-coverage  # Collect branch coverage too
    --coverage-package*: string@none  # Collect coverage for packages matching this regular expression
    --update-goldens  # Update the golden files instead of comparing against them
    --test-randomize-ordering-seed: string@none  # Shuffle tests with this seed (a 32-bit integer, or random)
    --fail-fast  # Stop after the first failure
    --reporter(-r): string@$FLUTTER_TEST_REPORTERS  # How to print the results
    --file-reporter: flutter-file-reporter  # Also write results to a file (reporter:path)
    --[no-]test-assets  # Build the asset bundle for the tests (default)
    --[no-]track-widget-creation  # Track where widgets are created (default)
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# Upgrade your copy of Flutter.
export extern "flutter upgrade" [
    --force(-f)  # Upgrade even if the Flutter checkout has local changes
    --verify-only  # Only check whether an upgrade is available
    --help(-h)  # Print usage information
]

# Manage the widget preview environment.
export extern "flutter widget-preview" [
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
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --build-number: string@none  # Version of the library (default 1.0)
    --output-dir: directory  # Where to write the repository (default build/host/outputs/repo)
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# Build an Android APK.
@at-most-one [--debug --profile --release]
export extern "flutter build apk" [
    --target-platform*: list<string@$FLUTTER_ANDROID_TARGETS>  # Android architectures to build for
    --split-per-abi  # Build one APK per architecture
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling
    --release  # Build a release version (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --build-name: string@none  # Version name (x.y.z), the Android versionName
    --build-number: int@none  # Build number, the Android versionCode
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --analyze-size  # Report the size of the build's parts
    --config-only  # Only generate the Gradle project configuration
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# Build an Android App Bundle.
@at-most-one [--debug --profile --release]
export extern "flutter build appbundle" [
    --target-platform*: list<string@$FLUTTER_ANDROID_TARGETS>  # Android architectures to build for
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling
    --release  # Build a release version (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --build-name: string@none  # Version name (x.y.z), the Android versionName
    --build-number: int@none  # Build number, the Android versionCode
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --[no-]deferred-components  # Build deferred components (default)
    --analyze-size  # Report the size of the build's parts
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# Build an iOS application bundle (macOS hosts only).
@at-most-one [--debug --profile --release]
export extern "flutter build ios" [
    --[no-]codesign  # Codesign the application bundle (default)
    --simulator  # Build for the iOS simulator instead of a device
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling
    --release  # Build a release version (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor (an Xcode scheme)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --build-name: string@none  # Version name (x.y.z), CFBundleShortVersionString
    --build-number: string@none  # Build number, CFBundleVersion
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --analyze-size  # Report the size of the build's parts
    --config-only  # Only update the Xcode project configuration
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# Build an iOS archive and IPA for distribution (macOS hosts only).
@at-most-one [--debug --profile --release]
@at-most-one [--export-method --export-options-plist]
export extern "flutter build ipa" [
    --export-method: string@$FLUTTER_EXPORT_METHODS  # How the IPA will be distributed
    --export-options-plist: path  # ExportOptions.plist to export the IPA with
    --[no-]codesign  # Codesign the archive (default)
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling
    --release  # Build a release version (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor (an Xcode scheme)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --build-name: string@none  # Version name (x.y.z), CFBundleShortVersionString
    --build-number: string@none  # Build number, CFBundleVersion
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --analyze-size  # Report the size of the build's parts
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# Build a Linux desktop application.
@at-most-one [--debug --profile --release]
export extern "flutter build linux" [
    --target-platform: string@$FLUTTER_LINUX_TARGETS  # Architecture to build for
    --target-sysroot: directory  # Root filesystem to build against
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling
    --release  # Build a release version (default)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --build-name: string@none  # Version name (x.y.z)
    --build-number: string@none  # Build number
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --analyze-size  # Report the size of the build's parts
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# Build a macOS desktop application.
@at-most-one [--debug --profile --release]
export extern "flutter build macos" [
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling
    --release  # Build a release version (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor (an Xcode scheme)
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --build-name: string@none  # Version name (x.y.z), CFBundleShortVersionString
    --build-number: string@none  # Build number, CFBundleVersion
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --analyze-size  # Report the size of the build's parts
    --config-only  # Only update the Xcode project configuration
    --[no-]pub  # Run `flutter pub get` first (default)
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
    --base-href: string@none  # Base path of the app, starting and ending with /
    --wasm  # Compile to WebAssembly as well as JavaScript
    "-O<level>": string@$FLUTTER_WEB_OPTIMIZATIONS  # dart2js optimization level (-O0 to -O4)
    --[no-]source-maps  # Write source maps
    --csp  # Avoid eval and new Function for Content Security Policy
    --[no-]web-resources-cdn  # Load CanvasKit and fonts from a CDN (default)
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --build-name: string@none  # Version name (x.y.z)
    --build-number: string@none  # Build number
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# Build a Windows desktop application.
@at-most-one [--debug --profile --release]
export extern "flutter build windows" [
    --debug  # Build a debug version
    --profile  # Build a version for performance profiling
    --release  # Build a release version (default)
    --flavor: string@flutter-flavors.flavor  # The app flavor
    --target(-t): path  # The app's main entry point (default lib/main.dart)
    --dart-define*: flutter-define  # Define a compile-time variable (NAME=VALUE)
    --dart-define-from-file*: path  # Read compile-time variables from a JSON or .env file
    --build-name: string@none  # Version name (x.y.z)
    --build-number: string@none  # Build number
    --obfuscate  # Obfuscate Dart identifiers (needs --split-debug-info)
    --split-debug-info: directory  # Save the Dart debug symbols in this directory
    --[no-]tree-shake-icons  # Drop unused icon font glyphs (default)
    --analyze-size  # Report the size of the build's parts
    --[no-]pub  # Run `flutter pub get` first (default)
    --help(-h)  # Print usage information
]

# --- flutter pub ----------------------------------------------------------------------------------

# Manage the project's packages.
export extern "flutter pub" [
    --help(-h)  # Print usage information
]

# Add dependencies to pubspec.yaml.
export extern "flutter pub add" [
    ...packages: [flutter-pub-add-package]  # [dev:|override:]package[:descriptor]
    --dev(-d)  # Add as dev dependencies (deprecated: use the dev: prefix)
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Print package dependencies.
@at-most-one [--json --style]
export extern "flutter pub deps" [
    --style(-s): string@$FLUTTER_DEPS_STYLES  # How to print the dependencies
    --[no-]dev  # Include dev dependencies (default)
    --executables  # List the available executables
    --json  # Print the dependencies as JSON
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Downgrade dependencies to their lowest allowed versions.
export extern "flutter pub downgrade" [
    ...packages: string@flutter-dependencies.package  # Dependencies to downgrade (default: all)
    --tighten  # Raise lower bounds in pubspec.yaml to the resolved versions
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Get the current package's dependencies.
export extern "flutter pub get" [
    --enforce-lockfile  # Fail if pubspec.lock does not satisfy pubspec.yaml
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Log in to pub.dev.
export extern "flutter pub login" [
    --help(-h)  # Print usage information
]

# Log out of pub.dev.
export extern "flutter pub logout" [
    --help(-h)  # Print usage information
]

# Find dependencies that can be upgraded.
export extern "flutter pub outdated" [
    --[no-]dependency-overrides  # Show resolutions with dependency_overrides (default)
    --[no-]dev-dependencies  # Take dev dependencies into account (default)
    --[no-]prereleases  # Include prereleases in the latest versions
    --[no-]transitive  # Show transitive dependencies
    --[no-]up-to-date  # Include dependencies that are already at the latest version
    --show-all  # Include dependencies that are already up to date
    --json  # Print the results as JSON
    --[no-]color  # Color the output (default: when the output is a terminal)
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Pass the remaining arguments to Dart's pub tool.
export extern "flutter pub pub" [
    ...pub_arguments: string@none  # Arguments for `dart pub`
]

# Publish the current package to pub.dev.
@at-most-one [--dry-run --force]
export extern "flutter pub publish" [
    --dry-run(-n)  # Validate the package without publishing it
    --force(-f)  # Publish without asking for confirmation when there are no errors
    --skip-validation  # Publish without validating the package
    --to-archive: path  # Write a .tar.gz archive instead of publishing
    --from-archive: path  # Publish this .tar.gz archive instead of the package
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Remove dependencies from pubspec.yaml.
export extern "flutter pub remove" [
    ...packages: string@flutter-dependencies.package  # Dependencies to remove
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Run an executable of a dependency.
export extern "flutter pub run" [
    executable: flutter-pub-executable  # package[:executable]
    ...executable_arguments: string@none  # Arguments for the executable
    --[no-]enable-asserts  # Enable assert statements
    --help(-h)  # Print usage information
]

# Run the `test` package's runner.
export extern "flutter pub test" [
    ...test_arguments: string@none  # Arguments for the test runner
]

# Manage tokens for hosted pub repositories.
export extern "flutter pub token" [
    --help(-h)  # Print usage information
]

# Add a token for a pub repository.
export extern "flutter pub token add" [
    url: string@none  # URL of the package repository
    --env-var: string@env  # Read the token from this environment variable when it is used
    --help(-h)  # Print usage information
]

# List the pub repositories that have a token.
export extern "flutter pub token list" [
    --help(-h)  # Print usage information
]

# Remove the token of a pub repository.
export extern "flutter pub token remove" [
    url?: string@flutter-pub-tokens.url  # URL of the package repository
    --all  # Remove every token
    --help(-h)  # Print usage information
]

# Upgrade the current package's dependencies to their latest versions.
export extern "flutter pub upgrade" [
    ...packages: string@flutter-dependencies.package  # Dependencies to upgrade (default: all)
    --major-versions  # Upgrade to the latest resolvable versions, updating pubspec.yaml
    --tighten  # Raise lower bounds in pubspec.yaml to the resolved versions
    --unlock-transitive  # Also upgrade the transitive dependencies of the named packages
    --[no-]precompile  # Precompile executables of direct dependencies
    --offline  # Use cached packages only
    --dry-run(-n)  # Report what would change without changing it
    --[no-]example  # Also run in example/ (default)
    --directory(-C): directory@cwd  # Run in this directory
    --help(-h)  # Print usage information
]

# Print the pub version.
export extern "flutter pub version" [
    --help(-h)  # Print usage information
]

# Work with the system cache.
export extern "flutter pub cache" [
    --help(-h)  # Print usage information
]

# Install a package in the system cache.
export extern "flutter pub cache add" [
    package: string@none  # The package to install
    --version: string@none  # Version constraint
    --all  # Install every matching version
    --help(-h)  # Print usage information
]

# Remove everything from the system cache.
export extern "flutter pub cache clean" [
    --force(-f)  # Do not ask for confirmation
    --help(-h)  # Print usage information
]

# Reinstall the cached packages.
export extern "flutter pub cache repair" [
    --help(-h)  # Print usage information
]

# Work with global packages.
export extern "flutter pub global" [
    --help(-h)  # Print usage information
]

# Make a package's executables globally available.
export extern "flutter pub global activate" [
    package: string@none  # The package name, Git URL or path (see --source)
    constraint?: string@none  # Version constraint
    --source(-s): string@$FLUTTER_PUB_SOURCES  # Where to find the package
    --git-path: string@none  # Path of the package in the Git repository
    --git-ref: string@none  # Git branch or commit to check out
    --hosted-url(-u): string@none  # The package server for a hosted package
    --executable(-x)*: string@none  # Executables to put on PATH (default: all)
    --no-executables  # Put no executables on PATH
    --overwrite  # Overwrite executables of other packages with the same name
    --help(-h)  # Print usage information
]

# Remove a globally activated package.
export extern "flutter pub global deactivate" [
    package: string@flutter-global-packages.package  # The package to deactivate
    --help(-h)  # Print usage information
]

# List the globally activated packages.
export extern "flutter pub global list" [
    --help(-h)  # Print usage information
]

# Run an executable of a globally activated package.
export extern "flutter pub global run" [
    executable: flutter-global-executable  # package[:executable]
    ...executable_arguments: string@none  # Arguments for the executable
    --[no-]enable-asserts  # Enable assert statements
    --enable-experiment*: list<string@none>  # Experimental language features to enable
    --help(-h)  # Print usage information
]
