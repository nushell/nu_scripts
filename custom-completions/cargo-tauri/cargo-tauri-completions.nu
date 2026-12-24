# Completions for cargo-tauri (`cargo tauri`), the CLI of Tauri 2 desktop and mobile apps, written
# in the completion language.
#
# Features, windows, capabilities, permissions and plugins come from the project's Cargo.toml,
# tauri.conf.json (or Tauri.toml) and its capabilities/ and permissions/ directories.

const CARGO_TAURI_BUNDLES = {
    deb: "Debian package (.deb)"
    rpm: "RPM package (.rpm)"
    appimage: "Linux AppImage (.AppImage)"
    msi: "Windows Installer (.msi)"
    nsis: "NSIS Windows installer (.exe)"
    app: "macOS application bundle (.app)"
    dmg: "macOS disk image (.dmg)"
}

const CARGO_TAURI_SHELLS = {
    bash: "Bash"
    elvish: "Elvish"
    fish: "Fish"
    powershell: "PowerShell"
    zsh: "Zsh"
}

const CARGO_TAURI_ACL_FORMATS = {
    json: "JSON (default)"
    toml: "TOML"
}

const CARGO_TAURI_ICON_FIT = {
    cover: "Fill the square, cropping the longer side"
    contain: "Fit in the square, padding the shorter side"
}

const CARGO_TAURI_IOS_FRAMEWORKS = {
    spm: "A Swift package (default)"
    xcode: "An Xcode project"
}

const CARGO_TAURI_ANDROID_TARGETS = {
    aarch64: "ARM64 Android (aarch64-linux-android)"
    armv7: "ARMv7 Android (armv7-linux-androideabi)"
    i686: "x86 Android (i686-linux-android)"
    x86_64: "x86_64 Android (x86_64-linux-android)"
}

const CARGO_TAURI_IOS_TARGETS = {
    aarch64: "ARM64 iOS device (aarch64-apple-ios)"
    "aarch64-sim": "ARM64 iOS Simulator (aarch64-apple-ios-sim)"
    x86_64: "x86_64 iOS Simulator (x86_64-apple-ios)"
}

const CARGO_TAURI_EXPORT_METHODS = {
    "app-store-connect": "For the App Store"
    "release-testing": "For testing a release (ad hoc)"
    debugging: "For development"
}

const CARGO_TAURI_KNOWN_PLUGINS = {
    authenticator: "Hardware security key / WebAuthn authenticator (desktop)"
    autostart: "Launch application automatically at system login (desktop)"
    "barcode-scanner": "Scan QR codes and barcodes using device camera (mobile)"
    biometric: "Touch ID / Face ID / Android biometric authentication (mobile)"
    cli: "Command-line argument parsing configured in tauri.conf.json (desktop)"
    "clipboard-manager": "Read and write system clipboard contents"
    "deep-link": "Register and handle custom URL schemes and universal links"
    dialog: "Native file open/save and message dialogs"
    fs: "Scoped filesystem access"
    geolocation: "Device GPS and location tracking"
    "global-shortcut": "System-wide keyboard shortcuts (desktop)"
    haptics: "Device vibration and haptic feedback (mobile)"
    http: "HTTP client requests from frontend and Rust"
    localhost: "Localhost asset server plugin (Rust-only)"
    log: "Configurable logging across Rust and frontend"
    nfc: "Near-field communication tag reading and writing (mobile)"
    notification: "System desktop and mobile notifications"
    opener: "Open files and URLs in default system applications"
    os: "Operating system metadata, architecture, and locale"
    "persisted-scope": "Persist dynamic filesystem scopes across restarts (Rust-only)"
    positioner: "Position windows relative to screen corners or tray (desktop)"
    process: "Exit, restart, and inspect current application process"
    shell: "Spawn child processes and sidecars"
    "single-instance": "Ensure only one application instance runs (desktop, Rust-only)"
    sql: "SQLite, MySQL, and PostgreSQL database interface"
    store: "Persistent key-value settings store"
    stronghold: "Encrypted secrets vault powered by IOTA Stronghold"
    updater: "In-app signed automatic updates (desktop)"
    upload: "Chunked HTTP file upload and download with progress"
    websocket: "WebSocket client connections"
    "window-state": "Save and restore window positions and sizes (desktop)"
}

# The directory of the Tauri app: the one, or its src-tauri, with tauri.conf.json or Tauri.toml.
def cargo-tauri-dir []: nothing -> any {
    mut at = $env.PWD
    loop {
        for sub in ["." "src-tauri"] {
            let dir = $at | path join $sub
            for cfg in ["tauri.conf.json" "tauri.conf.json5" "Tauri.toml"] {
                if ($dir | path join $cfg | path exists) { return $dir }
            }
        }
        let up = $at | path dirname
        if $up == $at { return null }
        $at = $up
    }
}

# The app's tauri.conf.json or Tauri.toml.
def cargo-tauri-config []: nothing -> record {
    let dir = cargo-tauri-dir
    if $dir == null { return {} }
    let json_cfg = $dir | path join "tauri.conf.json"
    if ($json_cfg | path exists) {
        return (try { open $json_cfg | default {} } catch { {} })
    }
    let toml_cfg = $dir | path join "Tauri.toml"
    if ($toml_cfg | path exists) {
        return (try { open $toml_cfg | default {} } catch { {} })
    }
    {}
}

# The labels of the app's windows.
@refresh --watch [tauri.conf.json src-tauri/tauri.conf.json Tauri.toml src-tauri/Tauri.toml]
def cargo-tauri-windows []: nothing -> table<value: string, description: string> {
    let cfg = cargo-tauri-config
    let v2_wins = $cfg | get -o app.windows | default []
    let v1_wins = $cfg | get -o tauri.windows | default []
    let wins = $v2_wins ++ $v1_wins
    if ($wins | is-empty) {
        return [{value: main, description: "The default window"}]
    }
    $wins | each {|w|
        let label = $w.label? | default "main"
        let title = $w.title? | default "Window"
        {value: $label, description: $title}
    } | uniq-by value
}

# The features of the app's Cargo.toml.
@refresh --watch [Cargo.toml src-tauri/Cargo.toml]
def cargo-tauri-features []: nothing -> table<value: string, description: string> {
    let dir = cargo-tauri-dir | default $env.PWD
    let manifest = $dir | path join Cargo.toml
    if not ($manifest | path exists) { return [] }
    try {
        open $manifest | get -o features | default {} | transpose value enables | each {|f|
            let deps = $f.enables | default []
            {value: $f.value, description: (if ($deps | is-empty) { "Feature" } else { $"enables ($deps | str join ', ')" })}
        }
    } catch { [] }
}

# The target triples rustc knows, and `universal-apple-darwin`.
@refresh once
def cargo-tauri-targets []: nothing -> table<value: string, description: string> {
    let universal = [{value: "universal-apple-darwin", description: "A universal macOS binary (aarch64 and x86_64)"}]
    let triples = try {
        let out = ^rustc --print target-list | complete
        if $out.exit_code == 0 {
            $out.stdout | lines | where $it != "" | each {|t| {value: $t, description: "Target"} }
        } else { [] }
    } catch { [] }
    $universal ++ $triples
}

# The app's capabilities, from capabilities/.
@refresh --watch [capabilities src-tauri/capabilities tauri.conf.json src-tauri/tauri.conf.json]
def cargo-tauri-capabilities []: nothing -> table<value: string, description: string> {
    let dir = cargo-tauri-dir
    if $dir == null { return [] }
    let cap_dir = $dir | path join capabilities
    if not ($cap_dir | path exists) { return [] }
    try {
        %ls $cap_dir | where type == file | each {|f|
            if ($f.name | str ends-with ".json") or ($f.name | str ends-with ".toml") {
                let parsed = try { open $f.name } catch { {} }
                let id = $parsed.identifier? | default ($f.name | path parse | get stem)
                let desc = $parsed.description? | default ($f.name | path basename)
                {value: $id, description: $desc}
            } else { null }
        } | compact | uniq-by value
    } catch { [] }
}

# The app's permissions, from permissions/ and the capabilities.
@refresh --watch [permissions src-tauri/permissions capabilities src-tauri/capabilities]
def cargo-tauri-permissions []: nothing -> table<value: string, description: string> {
    let dir = cargo-tauri-dir
    if $dir == null { return [] }
    let local_perms = try {
        let pdir = $dir | path join permissions
        if ($pdir | path exists) {
            %ls $pdir | where type == file | each {|f|
                if ($f.name | str ends-with ".json") or ($f.name | str ends-with ".toml") {
                    let parsed = try { open $f.name } catch { {} }
                    let items = $parsed.permission? | default []
                    if ($items | is-empty) {
                        [{value: ($f.name | path parse | get stem), description: ($f.name | path basename)}]
                    } else {
                        $items | each {|p| {value: ($p.identifier? | default ""), description: ($p.description? | default "Permission")} } | where value != ""
                    }
                } else { [] }
            } | flatten
        } else { [] }
    } catch { [] }
    let cap_perms = try {
        let cdir = $dir | path join capabilities
        if ($cdir | path exists) {
            %ls $cdir | where type == file | each {|f|
                let parsed = try { open $f.name } catch { {} }
                ($parsed.permissions? | default []) | each {|p|
                    if (($p | describe) == "string") {
                        {value: $p, description: $"In ($f.name | path basename)"}
                    } else if (($p.identifier? | default "") != "") {
                        {value: $p.identifier, description: $"Scoped, in ($f.name | path basename)"}
                    } else { null }
                } | compact
            } | flatten
        } else { [] }
    } catch { [] }
    ($local_perms ++ $cap_perms ++ [{value: "core:default", description: "The default core permissions"}]) | uniq-by value
}

# The app's plugins, from tauri.conf.json and the tauri-plugin-* dependencies of Cargo.toml.
@refresh --watch [tauri.conf.json src-tauri/tauri.conf.json Cargo.toml src-tauri/Cargo.toml]
def cargo-tauri-installed-plugins []: nothing -> table<value: string, description: string> {
    let cfg_plugins = cargo-tauri-config | get -o plugins | default {} | columns | each {|p|
        {value: $p, description: "In tauri.conf.json"}
    }
    let dir = cargo-tauri-dir | default $env.PWD
    let manifest = $dir | path join Cargo.toml
    let cargo_plugins = if ($manifest | path exists) {
        try {
            let d = open $manifest
            let deps = ($d | get -o dependencies | default {} | columns)
            $deps | where ($it | str starts-with "tauri-plugin-") | each {|c|
                {value: ($c | str replace "tauri-plugin-" ""), description: $c}
            }
        } catch { [] }
    } else { [] }
    ($cfg_plugins ++ $cargo_plugins) | uniq-by value
}

# Options of building the app
type cargo-tauri-build-flags = (
    --features(-f)*: list<string@cargo-tauri-features>  # Enable these features
    --config(-c)*: path                     # Merge this config file, or JSON, into the app's config
)

# Options of watching the app's files
type cargo-tauri-watch-flags = (
    --no-watch                              # Don't rebuild on changes
    --additional-watch-folders*: directory  # Also watch this directory
)

# Options of running in development
type cargo-tauri-dev-flags = (
    --exit-on-panic(-e)                     # Exit when the app panics
    --release                               # Run in release mode
    --no-dev-server-wait                    # Don't wait for the frontend's dev server
    --no-dev-server                         # Don't serve the static files
    --port: int                             # The port of the static file server (default: 1430)
    ...cargo-tauri-watch-flags
)

# Options of running on a device
type cargo-tauri-mobile-dev-flags = (
    --open(-o)                              # Open the IDE instead of running on a device
    --force-ip-prompt                       # Ask for the address of the dev server
    --host?: string                         # Serve on the public address, or this one
    --root-certificate-path: path           # Serve HTTPS with this root certificate
)

# --- cargo tauri ----------------------------------------------------------------------------------

# Build Tauri apps for desktop and mobile.
@global [--verbose]
export extern "cargo tauri" [
    --verbose(-v)*  # Log more (-vv: trace)
]

# Print help or the version.
export extern "cargo tauri" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Show information about the environment and the project.
export extern "cargo tauri info" [
    --interactive  # Offer to fix the problems found
    --help(-h)  # Print help
]

# Add Tauri to an existing project.
export extern "cargo tauri init" [
    --ci  # Don't ask for anything
    --force(-f)  # Overwrite the src-tauri directory
    --log(-l)  # Log what is done
    --directory(-d): directory  # The project's directory
    --tauri-path(-t): directory  # Use the Tauri repository at this path
    --app-name(-A): string  # The app's name
    --window-title(-W): string  # The window's title
    --frontend-dist(-D): string  # The web assets, relative to src-tauri
    --dev-url(-P): string  # The URL of the dev server
    --before-dev-command: string  # Run this shell command before dev
    --before-build-command: string  # Run this shell command before build
    --help(-h)  # Print help
]

# Run the app in development, reloading it on changes.
export extern "cargo tauri dev" [
    --runner(-r): string  # Run the app with this program (default: cargo)
    --target(-t): string@cargo-tauri-targets  # Build for this target
    ...cargo-tauri-build-flags
    ...cargo-tauri-dev-flags
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the runner, and after another --, for the app
]

# Build the app for release, with its bundles and installers.
export extern "cargo tauri build" [
    --runner(-r): string  # Build the app with this program (default: cargo)
    --debug(-d)  # Build with the debug profile
    --target(-t): string@cargo-tauri-targets  # Build for this target
    ...cargo-tauri-build-flags
    --bundles(-b)*: list<string@$CARGO_TAURI_BUNDLES>  # Make these bundles
    --no-bundle  # Don't make bundles
    --ci  # Don't ask for anything
    --skip-stapling  # Don't staple the notarization ticket (macOS)
    --ignore-version-mismatches  # Don't fail on mismatched Tauri versions
    --no-sign  # Don't sign the bundles
    --no-binary-patching  # Don't patch the executable with the bundle type
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the runner
]

# Make the bundles and installers of an app already built.
export extern "cargo tauri bundle" [
    --debug(-d)  # Bundle the debug build
    --bundles(-b)*: list<string@$CARGO_TAURI_BUNDLES>  # Make these bundles
    ...cargo-tauri-build-flags
    --target(-t): string@cargo-tauri-targets  # The build's target
    --ci  # Don't ask for anything
    --skip-stapling  # Don't staple the notarization ticket (macOS)
    --no-sign  # Don't sign the bundles
    --no-binary-patching  # Don't patch the executable with the bundle type
    --help(-h)  # Print help
]

# Migrate a Tauri 1 project to Tauri 2.
export extern "cargo tauri migrate" [
    --help(-h)  # Print help
]

# Add a plugin to the app.
@at-most-one [--tag --rev --branch]
export extern "cargo tauri add" [
    plugin: string@$CARGO_TAURI_KNOWN_PLUGINS | string  # The plugin, as NAME or NAME@VERSION
    --tag(-t): string  # Use this git tag of the plugin
    --rev(-r): string  # Use this git revision of the plugin
    --branch(-b): string  # Use this git branch of the plugin
    --no-fmt  # Don't format the changed Rust code
    --help(-h)  # Print help
]

# Remove a plugin from the app.
export extern "cargo tauri remove" [
    plugin: string@cargo-tauri-installed-plugins  # The plugin
    --help(-h)  # Print help
]

# Generate the app's icons from one image.
export extern "cargo tauri icon" [
    input?: path  # The image (default: ./app-icon.png)
    --output(-o): directory  # Where to write the icons (default: icons/ beside tauri.conf.json)
    --png(-p)*: list<int>  # Also write PNGs of these sizes
    --ios-color: string  # The background of the iOS icons (default: #fff)
    --fit: string@$CARGO_TAURI_ICON_FIT  # How to fit an image that isn't square
    --help(-h)  # Print help
]

# Print the completion script of a shell.
export extern "cargo tauri completions" [
    --shell(-s): string@$CARGO_TAURI_SHELLS  # The shell
    --output(-o): path  # Write it to this file
    --help(-h)  # Print help
]

# --- cargo tauri inspect --------------------------------------------------------------------------

# Show values derived from the app's config.
export extern "cargo tauri inspect" [
    --help(-h)  # Print help
]

# Print the default WiX upgrade code of the app.
export extern "cargo tauri inspect wix-upgrade-code" [
    --help(-h)  # Print help
]

# --- cargo tauri signer ---------------------------------------------------------------------------

# Sign updates, or generate the keys to sign them.
export extern "cargo tauri signer" [
    --help(-h)  # Print help
]

# Sign an update.
@at-most-one [--private-key --private-key-path]
export extern "cargo tauri signer sign" [
    file: path  # The file to sign
    --private-key(-k): string  # The private key
    --private-key-path(-f): path  # Read the private key from this file
    --password(-p): string  # The private key's password
    --app-version: string  # Bind the signature to this version of the app
    --help(-h)  # Print help
]

# Generate a key pair to sign updates.
export extern "cargo tauri signer generate" [
    --password(-p): string  # The private key's password
    --write-keys(-w): path  # Write the keys to this path
    --force(-f)  # Overwrite an existing key
    --ci  # Don't ask for anything
    --help(-h)  # Print help
]

# --- cargo tauri plugin ---------------------------------------------------------------------------

# Develop Tauri plugins.
export extern "cargo tauri plugin" [
    --help(-h)  # Print help
]

# Options of creating a plugin
type cargo-tauri-plugin-flags = (
    --no-api  # Without the TypeScript API package
    --no-example  # Without an example app
    --author(-a): string  # The author
    --android  # With an Android project
    --ios  # With an iOS project
    --mobile  # With Android and iOS projects
    --ios-framework: string@$CARGO_TAURI_IOS_FRAMEWORKS  # The kind of iOS project
    --github-workflows  # With GitHub workflows
    --tauri-path(-t): directory  # Use the Tauri repository at this path
    --help(-h)  # Print help
)

# Create a plugin in a new directory.
export extern "cargo tauri plugin new" [
    name: string  # The plugin's name
    --directory(-d): directory  # Create it in this directory
    ...cargo-tauri-plugin-flags
]

# Create a plugin in an existing directory.
export extern "cargo tauri plugin init" [
    name?: string  # The plugin's name (default: the directory's)
    --directory(-d): directory  # The directory (default: .)
    ...cargo-tauri-plugin-flags
]

# Work on a plugin's Android project.
export extern "cargo tauri plugin android" [
    --help(-h)  # Print help
]

# Add an Android project to a plugin.
export extern "cargo tauri plugin android init" [
    name?: string  # The plugin's name
    --out-dir(-o): directory  # Where to write it (default: .)
    --help(-h)  # Print help
]

# Work on a plugin's iOS project.
export extern "cargo tauri plugin ios" [
    --help(-h)  # Print help
]

# Add an iOS project to a plugin.
export extern "cargo tauri plugin ios init" [
    name?: string  # The plugin's name
    --out-dir(-o): directory  # Where to write it (default: .)
    --ios-framework: string@$CARGO_TAURI_IOS_FRAMEWORKS  # The kind of iOS project
    --help(-h)  # Print help
]

# --- cargo tauri permission & capability ----------------------------------------------------------

# Manage the app's permissions.
export extern "cargo tauri permission" [
    --help(-h)  # Print help
]

# Create a permission file in permissions/.
export extern "cargo tauri permission new(create)" [
    identifier?: string  # The permission's identifier
    --description: string  # Its description
    --allow(-a)*: list<string>  # Allow these commands
    --deny(-d)*: list<string>  # Deny these commands
    --format: string@$CARGO_TAURI_ACL_FORMATS  # The file's format
    --out(-o): path  # Write it to this file
    --help(-h)  # Print help
]

# Add a permission to a capability.
export extern "cargo tauri permission add" [
    identifier: string@cargo-tauri-permissions  # The permission, as fs:allow-read
    capability?: string@cargo-tauri-capabilities  # The capability
    --help(-h)  # Print help
]

# Remove a permission file and its uses.
export extern "cargo tauri permission rm(remove)" [
    identifier: string@cargo-tauri-permissions  # The permission, or PLUGIN:*
    --help(-h)  # Print help
]

# List the permissions the app can use.
export extern "cargo tauri permission ls(list)" [
    plugin?: string@cargo-tauri-installed-plugins  # Only this plugin's
    --filter(-f): string  # Only those containing this
    --help(-h)  # Print help
]

# Manage the app's capabilities.
export extern "cargo tauri capability" [
    --help(-h)  # Print help
]

# Create a capability file in capabilities/.
export extern "cargo tauri capability new(create)" [
    identifier?: string  # The capability's identifier
    --description: string  # Its description
    --windows*: list<string@cargo-tauri-windows>  # The windows it applies to
    --permission*: list<string@cargo-tauri-permissions>  # The permissions it grants
    --format: string@$CARGO_TAURI_ACL_FORMATS  # The file's format
    --out(-o): path  # Write it to this file
    --help(-h)  # Print help
]

# --- cargo tauri android --------------------------------------------------------------------------

# Build the app for Android.
export extern "cargo tauri android" [
    --help(-h)  # Print help
]

# Add Android to the project.
export extern "cargo tauri android init" [
    --ci  # Don't ask for anything
    --skip-targets-install  # Don't install the Rust Android targets
    --config(-c)*: path  # Merge this config file, or JSON, into the app's config
    --help(-h)  # Print help
]

# Run the app in development on an Android device.
export extern "cargo tauri android dev" [
    device?: string  # The device or emulator
    ...cargo-tauri-build-flags
    ...cargo-tauri-dev-flags
    ...cargo-tauri-mobile-dev-flags
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the runner
]

# Build the app for release on Android: APKs and AABs.
export extern "cargo tauri android build" [
    --debug(-d)  # Build with the debug profile
    --target(-t)*: string@$CARGO_TAURI_ANDROID_TARGETS  # Build for this ABI
    ...cargo-tauri-build-flags
    --split-per-abi  # Make an APK or AAB for each ABI
    --apk  # Make APKs
    --aab  # Make AABs
    --open(-o)  # Open Android Studio
    --ci  # Don't ask for anything
    --ignore-version-mismatches  # Don't fail on mismatched Tauri versions
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the runner
]

# Run the app for release on an Android device.
export extern "cargo tauri android run" [
    device?: string  # The device or emulator
    --release(-r)  # Run in release mode
    ...cargo-tauri-build-flags
    ...cargo-tauri-watch-flags
    --open(-o)  # Open Android Studio
    --ignore-version-mismatches  # Don't fail on mismatched Tauri versions
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the runner
]

# Open the Android project in Android Studio.
export extern "cargo tauri android open" [
    --help(-h)  # Print help
]

# --- cargo tauri ios ------------------------------------------------------------------------------

# Build the app for iOS.
export extern "cargo tauri ios" [
    --help(-h)  # Print help
]

# Add iOS to the project.
export extern "cargo tauri ios init" [
    --ci  # Don't ask for anything
    --reinstall-deps(-r)  # Reinstall the iOS dependencies
    --skip-targets-install  # Don't install the Rust iOS targets
    --config(-c)*: path  # Merge this config file, or JSON, into the app's config
    --help(-h)  # Print help
]

# Run the app in development on an iOS device or simulator.
export extern "cargo tauri ios dev" [
    device?: string  # The device or simulator
    ...cargo-tauri-build-flags
    ...cargo-tauri-dev-flags
    ...cargo-tauri-mobile-dev-flags
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the runner
]

# Build the app for release on iOS: IPAs.
export extern "cargo tauri ios build" [
    --debug(-d)  # Build with the debug profile
    --target(-t)*: string@$CARGO_TAURI_IOS_TARGETS  # Build for this target
    ...cargo-tauri-build-flags
    --build-number: int  # Append this build number to the version
    --open(-o)  # Open Xcode
    --ci  # Don't ask for anything
    --export-method: string@$CARGO_TAURI_EXPORT_METHODS  # How to export the archive
    --ignore-version-mismatches  # Don't fail on mismatched Tauri versions
    --no-sign  # Don't sign
    --archive-only  # Only archive, without making the IPA
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the runner
]

# Run the app for release on an iOS device or simulator.
export extern "cargo tauri ios run" [
    device?: string  # The device or simulator
    --release(-r)  # Run in release mode
    ...cargo-tauri-build-flags
    ...cargo-tauri-watch-flags
    --open(-o)  # Open Xcode
    --ignore-version-mismatches  # Don't fail on mismatched Tauri versions
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the runner
]

# Open the iOS project in Xcode.
export extern "cargo tauri ios open" [
    --help(-h)  # Print help
]
