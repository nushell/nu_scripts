# Completions for dx, the Dioxus CLI, written in the completion language.
#
# Packages, binaries, examples, features and profiles come from the project's Cargo.toml and
# Dioxus.toml. `dx build @client …` and `dx build @server …` take the options of one side of a
# fullstack build. (Deno's `dx`, an alias of `deno x`, is another program.)

const DX_PLATFORMS = {
    web: "In the browser"
    desktop: "A desktop app for this system"
    macos: "A macOS app"
    windows: "A Windows app"
    linux: "A Linux app"
    ios: "An iOS app"
    android: "An Android app"
    server: "A fullstack server"
    liveview: "A LiveView server"
}

const DX_RENDERERS = {
    webview: "A WebView"
    native: "Blitz, the native renderer"
    server: "Server-side rendering"
    liveview: "LiveView over a WebSocket"
    web: "The browser's DOM"
}

const DX_BUNDLES = {
    web: "A web directory"
    macos: "A macOS app"
    windows: "A Windows app"
    linux: "A Linux app"
    server: "A server with its web assets"
    ios: "An iOS app"
    android: "An Android app"
}

const DX_PACKAGE_TYPES = {
    macos: "A macOS .app"
    dmg: "A macOS disk image"
    ios: "An iOS .app"
    ipa: "An iOS archive"
    msi: "A Windows Installer package"
    nsis: "An NSIS installer"
    deb: "A Debian package"
    rpm: "An RPM package"
    appimage: "An AppImage"
    apk: "An Android APK"
    aab: "An Android App Bundle"
    updater: "An updater bundle"
}

const DX_TARGETS = {
    wasm32-unknown-unknown: "WebAssembly"
    x86_64-unknown-linux-gnu: "Linux, x86-64"
    aarch64-unknown-linux-gnu: "Linux, ARM64"
    x86_64-apple-darwin: "macOS, Intel"
    aarch64-apple-darwin: "macOS, Apple silicon"
    x86_64-pc-windows-msvc: "Windows, x86-64"
    aarch64-apple-ios: "iOS device"
    aarch64-apple-ios-sim: "iOS simulator, Apple silicon"
    x86_64-apple-ios: "iOS simulator, Intel"
    aarch64-linux-android: "Android, ARM64"
    armv7-linux-androideabi: "Android, ARMv7"
    x86_64-linux-android: "Android emulator, x86-64"
}

const DX_PRINT_STYLES = {
    args: "The arguments, one per line"
    env: "The environment variables, one per line"
    unix: "One env … cargo rustc command"
    cmd: "One Windows command"
    json: "JSON"
    pretty-json: "Indented JSON"
}

const DX_SHELLS = [bash elvish fish powershell zsh]

# A target triple: a usual one, or another.
type dx-target = string@$DX_TARGETS | string

# The project's Dioxus.toml.
def dx-config []: nothing -> record {
    if ('Dioxus.toml' | path exists) { try { open --raw Dioxus.toml | from toml } catch { {} } } else { {} }
}

# The project's Cargo.toml.
def dx-cargo []: nothing -> record {
    if ('Cargo.toml' | path exists) { try { open --raw Cargo.toml | from toml } catch { {} } } else { {} }
}

# The packages of the workspace.
def dx-packages []: nothing -> table<value: string, description: string> {
    let cargo = dx-cargo
    let root = $cargo | get -o package.name | if ($in | is-empty) { [] } else { [{value: $in, description: 'Package'}] }
    let members = $cargo | get -o workspace.members | default [] | each {|member|
        let file = $member | path join Cargo.toml
        let name = if ($file | path exists) { try { open --raw $file | from toml | get -o package.name } catch { null } } else { null }
        {value: ($name | default ($member | path basename)), description: $"Member ($member)"}
    }
    $root ++ $members | uniq-by value
}

# The binaries of the package.
def dx-bins []: nothing -> table<value: string, description: string> {
    let cargo = dx-cargo
    let declared = $cargo | get -o bin | default [] | where { get -o name | is-not-empty } | each {|b| {value: $b.name, description: 'Binary'} }
    let default = $cargo | get -o package.name | if ($in | is-empty) { [] } else { [{value: $in, description: 'The package binary'}] }
    $declared ++ $default | uniq-by value
}

# The examples of the package.
def dx-examples []: nothing -> table<value: string, description: string> {
    let declared = dx-cargo | get -o example | default [] | where { get -o name | is-not-empty } | each {|e| {value: $e.name, description: 'Example'} }
    let files = if ('examples' | path exists) { %ls examples | where type == file and ($it.name | str ends-with .rs) | each {|f| {value: ($f.name | path parse | get stem), description: 'Example'} } } else { [] }
    $declared ++ $files | uniq-by value
}

# The features of the package.
def dx-features []: nothing -> table<value: string, description: string> {
    dx-cargo | get -o features | default {} | columns | each {|f| {value: $f, description: 'Feature'} }
}

# Cargo profiles: those of Cargo.toml, dev, release and the ones dx adds.
def dx-profiles []: nothing -> table<value: string, description: string> {
    let custom = dx-cargo | get -o profile | default {} | columns | each {|p| {value: $p, description: 'Profile of Cargo.toml'} }
    $custom ++ [
        [value description];
        [dev 'Development profile'] [release 'Release profile']
        [wasm-dev 'Development profile of web builds'] [server-dev 'Development profile of server builds']
        [desktop-dev 'Development profile of desktop builds'] [android-dev 'Development profile of Android builds']
        [ios-dev 'Development profile of iOS builds']
    ] | uniq-by value
}

# The base path of Dioxus.toml, and `/`.
def dx-base-paths []: nothing -> table<value: string, description: string> {
    let configured = dx-config | get -o web.app.base_path | if ($in | is-empty) { [] } else { [{value: ($in | into string), description: 'Set in Dioxus.toml'}] }
    $configured ++ [{value: '/', description: 'The root'}] | uniq-by value
}

# The components installed in the project.
def dx-installed-components []: nothing -> table<value: string, description: string> {
    let dir = dx-config | get -o components.components_dir | default src/components
    if not ($dir | path exists) { return [] }
    %ls $dir | where type == dir | each {|d| {value: ($d.name | path basename), description: $"In ($dir)"} }
}

# The platform to build for
type dx-platform-flags = (
    (
        --web                                  # Build for the web
        | --desktop                            # Build a desktop app for this system
        | --macos                              # Build a macOS app
        | --windows                            # Build a Windows app
        | --linux                              # Build a Linux app
        | --ios                                # Build an iOS app
        | --android                            # Build an Android app
        | --server                             # Build a fullstack server
        | --liveview                           # Build a LiveView server
        | --platform: string@$DX_PLATFORMS     # Build for this platform
    )?
)

# The crate to build and how
type dx-cargo-flags = (
    --release(-r)                              # Build in release mode
    --package(-p): string@dx-packages.value    # Build this package
    --bin: string@dx-bins.value                # Build this binary
    --example: string@dx-examples.value        # Build this example
    --profile: string@dx-profiles.value        # Build with this profile
    --features*: string@dx-features.value      # Enable this feature
    --no-default-features                      # Disable the default features
    --all-features                             # Enable all features
    --target: dx-target                        # Build for this target triple
    --cargo-args: string                       # Pass these arguments to cargo
    --rustc-args: string                       # Pass these arguments to rustc
)

# Options of one side of a build
type dx-target-flags = (
    ...dx-platform-flags
    --renderer: string@$DX_RENDERERS           # Render with this
    --bundle: string@$DX_BUNDLES               # Lay the output out as this bundle
    ...dx-cargo-flags
    --skip-assets                              # Don't collect the assets
    --inject-loading-scripts?: bool            # Add the loader scripts to index.html
    --wasm-split                               # Split the Wasm by #[wasm_split] (experimental)
    --debug-symbols?: bool                     # Keep the debug symbols in the Wasm
    --keep-names                               # Keep the Wasm name section
    --device?: string                          # Run on a device or simulator, or this one
    --base-path: string@dx-base-paths.value    # Serve the app under this path
    --codesign?: bool                          # Sign the Apple app
    --apple-entitlements: path                 # Sign with these entitlements
    --apple-team-id: string                    # Sign as this team
    --session-cache-dir: directory             # Keep the hot-patching caches here
    --client-target: string                    # The client's target directory name
    --wasm-js-cfg?: bool                       # Enable js_cfg in Wasm builds
    --windows-subsystem: string@[WINDOWS CONSOLE]  # The Windows subsystem to link for
    --raw-json-diagnostics                     # Print cargo's JSON diagnostics as they are
)

# Options of a build
type dx-build-flags = (
    --fullstack?: bool                         # Build the client and the server
    --ssg                                      # Pre-render the static routes
    --fat-binary                               # Build a binary that can be hot-patched
    --force-sequential?: bool                  # Build the server, then the client
    ...dx-target-flags
)

# Options of running the app
type dx-run-flags = (
    --port: int                                # The port of the dev server
    --addr: string                             # The address of the dev server
    --open?: bool                              # Open the app in the browser
    --always-on-top?: bool                     # Keep the desktop window on top
    --cross-origin-policy                      # Send same-origin cross-origin policies
    --args: string                             # Pass these arguments to the app
)

# Options of one side of a fullstack build
type dx-side-flags = (
    ...dx-platform-flags
    --renderer: string@$DX_RENDERERS           # Render with this
    --bundle: string@$DX_BUNDLES               # Lay the output out as this bundle
    ...dx-cargo-flags
    --help(-h)                                 # Print help
)

# Print help or the version.
export extern dx [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Build, serve and bundle Dioxus apps for the web, desktop and mobile.
@global [--verbose --trace --json-output --log-to-file --locked --offline --frozen]
export extern dx [
    --verbose                                  # Log more
    --trace                                    # Log everything
    --json-output                              # Log as JSON
    --log-to-file: path                        # Write the log to this file
    --locked                                   # Require Cargo.lock to be up to date
    --offline                                  # Don't access the network
    --frozen                                   # Same as --locked and --offline
]

# Build the app and its assets.
export extern "dx build" [
    ...dx-build-flags
    --help(-h)                                 # Print help
]

# Build the client of a fullstack app with these options.
export extern "dx build @client" [
    ...dx-side-flags
]

# Build the server of a fullstack app with these options.
export extern "dx build @server" [
    ...dx-side-flags
]

# Serve the app, rebuilding and hot-reloading it on changes.
export extern "dx serve" [
    ...dx-run-flags
    --hot-reload: bool                         # Hot-reload the RSX (not with --release)
    --wsl-file-poll-interval?: int             # Poll for changes this often under WSL, in seconds
    --interactive(-i)?: bool                   # Show the interactive dashboard
    --hot-patch(--hotpatch)                    # Hot-patch the Rust code (experimental)
    --watch?: bool                             # Rebuild on changes
    ...dx-build-flags
    --help(-h)                                 # Print help
]

# Serve the client of a fullstack app with these options.
export extern "dx serve @client" [
    --args: string                             # Pass these arguments to the client
    ...dx-side-flags
]

# Serve the server of a fullstack app with these options.
export extern "dx serve @server" [
    --args: string                             # Pass these arguments to the server
    ...dx-side-flags
]

# Build and run the app once, without the dashboard or reloading.
export extern "dx run" [
    ...dx-run-flags
    ...dx-build-flags
    --help(-h)                                 # Print help
]

# Bundle the app into packages to distribute.
export extern "dx bundle" [
    --package-types*: string@$DX_PACKAGE_TYPES # Make packages of this kind
    --out-dir: directory                       # Where to write the packages
    ...dx-build-flags
    --help(-h)                                 # Print help
]

# Options of creating a project from a template
type dx-template-flags = (
    --name(-n): string                         # The project's name (default: the directory's)
    --template(-t): string                     # The template: a git URL, gh:OWNER/REPO or a path
    (
        --branch: string                       # Use this branch of the template
        | --revision: string                   # Use this commit of the template
        | --tag: string                        # Use this tag of the template
    )?
    --subtemplate: string                      # Use this subdirectory of the template
    --option(-o)*: [key: string "=" value: text]  # Set a template variable
    --yes(-y)                                  # Take the template's defaults
    --vcs: string@[git none]                   # Initialize git, or not
    --help(-h)                                 # Print help
)

# Create a project in a new directory.
export extern "dx new" [
    path: directory                            # The directory to create
    ...dx-template-flags
]

# Create a project in a directory.
export extern "dx init" [
    path?: directory                           # The directory (default: .)
    ...dx-template-flags
]

# Delete the build artifacts.
export extern "dx clean" [
    --help(-h)                                 # Print help
]

# Translate HTML to RSX.
export extern "dx translate" [
    --component(-c)                            # Wrap the RSX in a component
    (
        --file(-f): path                       # Translate this HTML file
        | --raw(-r): string                    # Translate this HTML
    )?
    --output(-o): path                         # Write the RSX here (default: stdout)
    --help(-h)                                 # Print help
]

# Format the RSX of the project.
export extern "dx fmt" [
    --all-code                                 # Format the Rust code around the RSX too
    --check(-c)                                # Only check the formatting
    (
        --raw(-r): string                      # Format this RSX
        | --file(-f): path                     # Format this file, or - for stdin
    )?
    --split-line-attributes(-s)                # Put each attribute on its own line
    --package(-p): string@dx-packages.value    # Format this package
    --help(-h)                                 # Print help
]

# Check the RSX and hooks of the project.
export extern "dx check" [
    --file(-f): path                           # Check this file only
    --fullstack?: bool                         # Check the client and the server
    ...dx-platform-flags
    ...dx-cargo-flags
    --help(-h)                                 # Print help
]

# Manage Dioxus.toml and dx's settings.
export extern "dx config" [
    --help(-h)                                 # Print help
]

# Create a Dioxus.toml.
export extern "dx config init" [
    name: string                               # The app's name
    --force                                    # Overwrite an existing Dioxus.toml
    --help(-h)                                 # Print help
]

# Print the settings in effect.
export extern "dx config format-print" [
    --help(-h)                                 # Print help
]

# Write an index.html to customize.
export extern "dx config custom-html" [
    --help(-h)                                 # Print help
]

# Print the JSON schema of Dioxus.toml.
export extern "dx config schema" [
    --out(-o): path                            # Write it here (default: stdout)
    --help(-h)                                 # Print help
]

# Change a setting of dx.
export extern "dx config set" [
    --help(-h)                                 # Print help
]

# Hot-reload by default, or not.
export extern "dx config set always-hot-reload" [
    value: bool                                # Whether to
    --help(-h)                                 # Print help
]

# Open the browser on serve by default, or not.
export extern "dx config set always-open-browser" [
    value: bool                                # Whether to
    --help(-h)                                 # Print help
]

# Keep desktop windows on top by default, or not.
export extern "dx config set always-on-top" [
    value: bool                                # Whether to
    --help(-h)                                 # Print help
]

# Set how often to poll for changes under WSL.
export extern "dx config set wsl-file-poll-interval" [
    value: int                                 # In seconds
    --help(-h)                                 # Print help
]

# Turn dx's telemetry off, or on.
export extern "dx config set disable-telemetry" [
    value: bool                                # Whether to turn it off
    --help(-h)                                 # Print help
]

# Set the editor to open source locations in.
export extern "dx config set preferred-editor" [
    value: string@[vscode cursor]              # The editor
    --help(-h)                                 # Print help
]

# Check the toolchains and SDKs the builds need.
export extern "dx doctor" [
    --help(-h)                                 # Print help
]

# Print the cargo arguments and environment dx would use.
export extern "dx print" [
    --help(-h)                                 # Print help
]

# Print the client build's cargo arguments and environment.
export extern "dx print client-args" [
    --style: string@$DX_PRINT_STYLES           # How to print them
    --fullstack?: bool                         # For a fullstack build
    ...dx-platform-flags
    ...dx-cargo-flags
    --help(-h)                                 # Print help
]

# Print the server build's cargo arguments and environment.
export extern "dx print server-args" [
    --style: string@$DX_PRINT_STYLES           # How to print them
    --fullstack?: bool                         # For a fullstack build
    ...dx-cargo-flags
    --help(-h)                                 # Print help
]

# Update dx.
export extern "dx self-update" [
    --nightly                                  # To the latest nightly build
    --version: string                          # To this version
    --install?: bool                           # Install the downloaded binary
    --list                                     # List the releases
    --force                                    # Update even if up to date
    --help(-h)                                 # Print help
]

# Print the completion script of a shell.
export extern "dx completions" [
    shell: string@$DX_SHELLS                   # The shell
    --help(-h)                                 # Print help
]

# Low-level tools.
export extern "dx tools" [
    --help(-h)                                 # Print help
]

# Extract and optimize the assets of a built executable.
export extern "dx tools assets" [
    executable: path                           # The executable
    destination: directory                     # Where to write the assets
    --help(-h)                                 # Print help
]

# Hot-patch a binary built with --fat-binary.
export extern "dx tools hotpatch" [
    --patch-server?: bool                      # Patch the server instead of the client
    --aslr-reference: int                      # The running process's ASLR reference
    --package(-p): string@dx-packages.value    # The package
    --bin: string@dx-bins.value                # The binary
    --features*: string@dx-features.value      # Enable this feature
    --target: dx-target                        # The target triple
    --help(-h)                                 # Print help
]

# Add, remove and list the components of a registry.
export extern "dx components" [
    --help(-h)                                 # Print help
]

# The registry to use
type dx-registry-flags = (
    --git: string                              # The registry's git URL
    --rev: string                              # The registry's branch, tag or commit
    --path: directory                          # A registry in this directory
)

# Add components to the project.
export extern "dx components add" [
    ...components: string                      # The components
    --all                                      # Add all of them
    --module-path: directory                   # Where the components go (default: src/components)
    --global-assets-path: directory            # Where the shared assets go (default: assets)
    ...dx-registry-flags
    --force                                    # Overwrite existing components
    --help(-h)                                 # Print help
]

# Remove components from the project.
export extern "dx components remove" [
    ...components: string@dx-installed-components.value  # The components
    --all                                      # Remove all of them
    --module-path: directory                   # Where the components are (default: src/components)
    --global-assets-path: directory            # Where the shared assets are (default: assets)
    ...dx-registry-flags
    --help(-h)                                 # Print help
]

# Fetch a remote registry again.
export extern "dx components update" [
    --git: string                              # The registry's git URL
    --rev: string                              # The registry's branch, tag or commit
    --help(-h)                                 # Print help
]

# List the components of a registry.
export extern "dx components list" [
    ...dx-registry-flags
    --help(-h)                                 # Print help
]

# Delete the cached registries.
export extern "dx components clean" [
    --help(-h)                                 # Print help
]

# Print the JSON schema of component.json.
export extern "dx components schema" [
    --help(-h)                                 # Print help
]
