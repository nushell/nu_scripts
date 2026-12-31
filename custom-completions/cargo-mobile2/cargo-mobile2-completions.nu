# Completions for cargo-mobile2 (`cargo mobile`, `cargo apple`, `cargo android`), which creates and
# builds iOS and Android apps in Rust, in the completion language.
# Load with `use cargo-mobile2-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_MOBILE_APPLE_TARGETS = {
    aarch64: "iOS physical device (arm64 / aarch64-apple-ios)"
    "aarch64-sim": "iOS Simulator on Apple Silicon (aarch64-apple-ios-sim)"
    x86_64: "iOS Simulator on Intel (x86_64-apple-ios)"
}

const CARGO_MOBILE_ANDROID_TARGETS = {
    aarch64: "Android 64-bit ARMv8-A (arm64-v8a / aarch64-linux-android)"
    armv7: "Android 32-bit ARMv7-A (armeabi-v7a / armv7-linux-androideabi)"
    x86_64: "Android 64-bit x86_64 (x86_64 / x86_64-linux-android)"
    i686: "Android 32-bit x86 (x86 / i686-linux-android)"
}

const CARGO_MOBILE_ALL_TARGETS = {
    aarch64: "64-bit ARM device (iOS aarch64-apple-ios / Android arm64-v8a)"
    "aarch64-sim": "iOS Simulator on Apple Silicon (aarch64-apple-ios-sim)"
    armv7: "Android 32-bit ARMv7-A (armeabi-v7a)"
    x86_64: "64-bit x86_64 simulator or emulator"
    i686: "Android 32-bit x86 emulator"
}

const CARGO_MOBILE_FILTERS = {
    error: "Show error log messages only (E)"
    warn: "Show warning and error log messages (W)"
    info: "Show info, warning, and error log messages (I)"
    debug: "Show debug and higher log messages (D)"
    verbose: "Show all log messages (V)"
}

const CARGO_MOBILE_XCODE_CONFIGS = {
    debug: "Unoptimized Debug build configuration"
    release: "Optimized Release build configuration"
}

# Options of every command
export type cargo-mobile-global-flags = (
    --verbose(-v)*  # Increase logging verbosity (-vv for debug details)
    --non-interactive(-y)  # Never prompt interactively for user input
    --help(-h)  # Print help
)

# Project scaffolding options shared by `init` and `new`
type cargo-mobile-init-flags = (
    --skip-dev-tools  # Skip installing optional developer helper tools
    --skip-targets-install  # Skip installing Android/iOS Rust targets via rustup
    --reinstall-deps  # Force reinstalling third-party mobile dependencies
    --open  # Open the generated project in the default code editor
    --submodule-commit: string  # Template pack Git commit SHA to check out
)

# --- cargo mobile ---------------------------------------------------------------------------------

# Create and manage a mobile app project.
@global [--verbose --non-interactive --help]
export extern "cargo mobile" [
    ...cargo-mobile-global-flags
    --version(-V)  # Print version
]

# Initialize a mobile project in the current working directory.
export extern "cargo mobile init" [
    ...cargo-mobile-init-flags
]

# Create a new mobile project inside a newly created directory.
export extern "cargo mobile new" [
    directory: directory  # New directory to create the mobile project in
    ...cargo-mobile-init-flags
]

# Open the mobile project in the default code editor.
export extern "cargo mobile open" []

# Update `cargo-mobile2` and optionally regenerate project templates.
export extern "cargo mobile update" [
    --init  # Re-run `cargo mobile init` after updating
]

# Check installation, SDKs, NDK, Xcode, and environment health.
export extern "cargo mobile doctor" []

# --- cargo mobile apple ---------------------------------------------------------------------------

# iOS and Apple platform commands.
export extern "cargo mobile apple" []

# Open the iOS project in Xcode.
export extern "cargo mobile apple open" []

# Check whether Rust code compiles for iOS target(s).
export extern "cargo mobile apple check" [
    ...targets: string@$CARGO_MOBILE_APPLE_TARGETS  # Apple targets to check (default: aarch64)
]

# Build static libraries and Xcode project for iOS target(s).
export extern "cargo mobile apple build" [
    ...targets: string@$CARGO_MOBILE_APPLE_TARGETS  # Apple targets to build (default: aarch64)
    --release  # Build with release optimizations
]

# Build and archive an `.xcarchive` bundle for iOS target(s).
export extern "cargo mobile apple archive" [
    ...targets: string@$CARGO_MOBILE_APPLE_TARGETS  # Apple targets to archive (default: aarch64)
    --build-number: int  # Append build number to the bundle version
    --release  # Archive with release optimizations
]

# Deploy and launch the IPA on a connected iOS device or simulator.
export extern "cargo mobile apple run" [
    --release  # Build and run with release optimizations
]

# List connected iOS devices and simulators.
export extern "cargo mobile apple list" []

# Run CocoaPods `pod` inside the generated iOS Xcode project directory.
export extern "cargo mobile apple pod" [
    ...arguments: string  # Arguments forwarded to `pod`
]

# Internal Xcode build-phase helper that compiles the Rust static library.
export extern "cargo mobile apple xcode-script" [
    ...archs: string  # Xcode `ARCHS` architectures
    --platform: string  # Value of `PLATFORM_DISPLAY_NAME`
    --sdk-root: directory  # Value of `SDKROOT`
    --framework-search-paths: string  # Value of `FRAMEWORK_SEARCH_PATHS`
    --gcc-preprocessor-definitions: string  # Value of `GCC_PREPROCESSOR_DEFINITIONS`
    --header-search-paths: string  # Value of `HEADER_SEARCH_PATHS`
    --configuration: string@$CARGO_MOBILE_XCODE_CONFIGS  # Value of `CONFIGURATION`
    --force-color  # Force colored compiler diagnostics
]

# --- cargo mobile android -------------------------------------------------------------------------

# Android platform commands.
export extern "cargo mobile android" []

# Open the Android project in Android Studio.
export extern "cargo mobile android open" []

# Check whether Rust code compiles for Android target(s).
export extern "cargo mobile android check" [
    ...targets: string@$CARGO_MOBILE_ANDROID_TARGETS  # Android targets to check (default: aarch64)
]

# Build dynamic JNI libraries for Android target(s).
export extern "cargo mobile android build" [
    ...targets: string@$CARGO_MOBILE_ANDROID_TARGETS  # Android targets to build (default: aarch64)
    --release  # Build with release optimizations
]

# Deploy and run the APK on a connected Android device or emulator.
export extern "cargo mobile android run" [
    --release  # Build and deploy with release optimizations
    --filter(-f): string@$CARGO_MOBILE_FILTERS  # Filter `adb logcat` output by level
    --reinstall-deps  # Reinstall dependencies before running
    --activity(-a): string  # Android Activity class name to launch
    --application-id-suffix: string  # Optional application ID suffix (e.g. `.debug`)
]

# Display a symbolicated native stacktrace from a connected Android device.
export extern "cargo mobile android st" []

# List connected Android devices via ADB.
export extern "cargo mobile android list" []

# Manage and build Android APKs.
export extern "cargo mobile android apk" []

# Build Android APK package(s).
export extern "cargo mobile android apk build" [
    ...targets: string@$CARGO_MOBILE_ANDROID_TARGETS  # Android targets to include (all by default)
    --release  # Build release APK
    --split-per-abi  # Emit separate APKs per ABI
]

# Manage and build Android App Bundles (AABs).
export extern "cargo mobile android aab" []

# Build Android App Bundle (`.aab`) package(s).
export extern "cargo mobile android aab build" [
    ...targets: string@$CARGO_MOBILE_ANDROID_TARGETS  # Android targets to include (all by default)
    --release  # Build release AAB
    --split-per-abi  # Split AAB artifacts per ABI
]

# --- cargo apple (shorthand binary) ---------------------------------------------------------------

# iOS commands.
@global [--verbose --non-interactive --help]
export extern "cargo apple" [
    ...cargo-mobile-global-flags
    --version(-V)  # Print version
]

# Open the iOS project in Xcode.
export extern "cargo apple open" []

# Check whether Rust code compiles for iOS target(s).
export extern "cargo apple check" [
    ...targets: string@$CARGO_MOBILE_APPLE_TARGETS  # Apple targets to check (default: aarch64)
]

# Build static libraries and Xcode project for iOS target(s).
export extern "cargo apple build" [
    ...targets: string@$CARGO_MOBILE_APPLE_TARGETS  # Apple targets to build (default: aarch64)
    --release  # Build with release optimizations
]

# Build and archive an `.xcarchive` bundle for iOS target(s).
export extern "cargo apple archive" [
    ...targets: string@$CARGO_MOBILE_APPLE_TARGETS  # Apple targets to archive (default: aarch64)
    --build-number: int  # Append build number to the bundle version
    --release  # Archive with release optimizations
]

# Deploy and launch the IPA on a connected iOS device or simulator.
export extern "cargo apple run" [
    --release  # Build and run with release optimizations
]

# List connected iOS devices and simulators.
export extern "cargo apple list" []

# Run CocoaPods `pod` inside the generated iOS Xcode project directory.
export extern "cargo apple pod" [
    ...arguments: string  # Arguments forwarded to `pod`
]

# --- cargo android (shorthand binary) -------------------------------------------------------------

# Android commands.
@global [--verbose --non-interactive --help]
export extern "cargo android" [
    ...cargo-mobile-global-flags
    --version(-V)  # Print version
]

# Open the Android project in Android Studio.
export extern "cargo android open" []

# Check whether Rust code compiles for Android target(s).
export extern "cargo android check" [
    ...targets: string@$CARGO_MOBILE_ANDROID_TARGETS  # Android targets to check (default: aarch64)
]

# Build dynamic JNI libraries for Android target(s).
export extern "cargo android build" [
    ...targets: string@$CARGO_MOBILE_ANDROID_TARGETS  # Android targets to build (default: aarch64)
    --release  # Build with release optimizations
]

# Deploy and run the APK on a connected Android device or emulator.
export extern "cargo android run" [
    --release  # Build and deploy with release optimizations
    --filter(-f): string@$CARGO_MOBILE_FILTERS  # Filter `adb logcat` output by level
    --reinstall-deps  # Reinstall dependencies before running
    --activity(-a): string  # Android Activity class name to launch
    --application-id-suffix: string  # Optional application ID suffix (e.g. `.debug`)
]

# Display a symbolicated native stacktrace from a connected Android device.
export extern "cargo android st" []

# List connected Android devices via ADB.
export extern "cargo android list" []

# Manage and build Android APKs.
export extern "cargo android apk" []

# Build Android APK package(s).
export extern "cargo android apk build" [
    ...targets: string@$CARGO_MOBILE_ANDROID_TARGETS  # Android targets to include (all by default)
    --release  # Build release APK
    --split-per-abi  # Emit separate APKs per ABI
]

# Manage and build Android App Bundles (AABs).
export extern "cargo android aab" []

# Build Android App Bundle (`.aab`) package(s).
export extern "cargo android aab build" [
    ...targets: string@$CARGO_MOBILE_ANDROID_TARGETS  # Android targets to include (all by default)
    --release  # Build release AAB
    --split-per-abi  # Split AAB artifacts per ABI
]
