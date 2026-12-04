# Completions for swift-bundler, written in the completion language.
#
# Swift Bundler creates apps from Swift packages. Bundlers, configurations, architectures and
# platforms come from `swift-bundler bundle --experimental-dump-help`, apps from the package (the
# one `--directory` names), devices, simulators and templates from swift-bundler's own lists.

# The values of the options of `swift-bundler bundle`, read from its dumped help: `option` and `value`.
@refresh once
def sbun-options []: nothing -> table<option: string, value: string> {
    let help = try { ^swift-bundler bundle --experimental-dump-help | complete } catch { return [] }
    if $help.exit_code != 0 { return [] }
    try {
        $help.stdout | from json | get command.arguments
        | where valueName? != null
        | each {|arg|
            $arg.abstract | parse '{_} ({values}){_}' | get --optional 0.values | default ''
            | split row '|' | where $it != '' | each {|v| {option: $arg.valueName, value: ($v | str trim)} }
        }
        | flatten
    } catch { [] }
}

# The apps of the package in --directory, or in the working directory.
@refresh 5sec --watch [Bundler.toml]
export def sbun-apps [--directory(-d): string]: nothing -> list<string> {
    try {
        ^swift-bundler config apps list --json --directory ($directory | default "./") | from json | get name
    } catch { [] }
}

# The templates of `swift-bundler create`.
@refresh 1min
export def sbun-templates []: nothing -> table<value: string, description: string> {
    try { ^swift-bundler templates list | lines | parse "* {value}: {description}" } catch { [] }
}

# Devices and simulators keep swift-bundler's order. Each is offered by id (described by its name)
# and then by name, which swift-bundler also accepts, so typing part of a name finds it.
def id-or-name [uuid: any, name: string] {
    if ($uuid | is-empty) { {value: $name} } else { {value: $uuid, description: $name} }
}

# Devices to run on, by id and by name, the host first.
@refresh 30sec
export def sbun-devices []: nothing -> table<value: string, description: string> {
    try {
        let found = ^swift-bundler devices list
            | lines
            | parse --regex '\* (?:(?<uuid>[a-zA-Z0-9-]+): )?(?<device>.*) \(.*\)$'
        let ids = $found | each {|d| id-or-name $d.uuid $d.device }
        let names = $found | where {|d| $d.uuid | is-not-empty } | each {|d| {value: $d.device, description: $d.uuid} }
        [{value: host, description: "The host machine"}] ++ $ids ++ $names
    } catch { [] }
}

# Simulators to run on, by id and by name.
@refresh 30sec
export def sbun-simulators []: nothing -> table<value: string, description: string> {
    try {
        let found = ^swift-bundler simulators list
            | lines
            | parse --regex '\* (?:(?<uuid>[a-zA-Z0-9-]+): )?(?<simulator>.*) \(.*\)$'
        let ids = $found | each {|s| id-or-name $s.uuid $s.simulator }
        let names = $found | where {|s| $s.uuid | is-not-empty } | each {|s| {value: $s.simulator, description: $s.uuid} }
        $ids ++ $names
    } catch { [] }
}

# A tool for creating apps from Swift packages.
export extern swift-bundler [
    --version   # Show the version
    --help(-h)  # Show help information
]

# Create an app bundle from a package.
export extern "swift-bundler bundle" [
    app_name?: string@sbun-apps                          # The name of the app to build
    --bundler: string@sbun-options.value(option: bundler)  # The bundler to use
    --toolchain: string@none                             # An alternative Swift toolchain to use
    --directory(-d): directory                           # The directory containing the package to build
    --config-file: path                                  # Overrides the default configuration file location
    --products-directory: directory                      # The directory containing the built products. (requires --skip-build)
    --configuration(-c): string@sbun-options.value(option: configuration)  # The build configuration to use
    --arch(-a): string@sbun-options.value(option: arch)  # The architectures to build for (default the host architecture)
    --scratch-path: directory                            # A custom scratch directory path (default `.build` in the current directory)
    --Xswiftpm: string@none                              # Additional arguments to pass to the SwiftPM builder when building
    --Xxcodebuild: string@none                           # Additional arguments to pass to the xcodebuild builder when building
    --platform(-p): string@sbun-options.value(option: platform)  # The platform to build for (default the host platform)
    (
        --device: string@sbun-devices                    # Target device name, id or search term (`host` for this machine)
        | --simulator: string@sbun-simulators            # Target simulator name, id or search term
    )?
    --strip                                              # Strip the main executable
    --identity: string@none                              # The identity to use for codesigning
    --provisioning-profile: path                         # The provisioning profile to embed in the app (only applicable when targeting non-macOS physical Apple devices)
    --[no-]codesign                                      # Codesign the application. Default on non-macOS Apple devices
    --entitlements: path                                 # Provide an entitlements file to use when codesigning
    --universal(-u)                                      # Build a universal application. Equivalent to `--arch` `arm64` `--arch` `x86_64`
    --experimental-stand-alone                           # Build an application which doesn't rely on any system-wide third-party libraries being installed (such as gtk). This features is experimental and potentially incompatible with `--universal`, use with care
    --xcodebuild                                         # Build with xcodebuild instead of SwiftPM. This is the default when building for non-macOS Apple platforms from a Mac, since SwiftPM has issues doing so
    --no-xcodebuild                                      # Force swiftpm to be used when targeting non-macOS Apple platforms. Use with care because many features, such as conditional dependencies in package manifests, may break
    --skip-build                                         # Skip the build step
    --show-bundle-path                                   # Print the path of the output bundle and exits. The bundle may not exist yet if you haven't already performed a build
    --built-with-xcode                                   # Treats the products in the products directory as if they were built by Xcode (which is the same as universal builds by SwiftPM). (requires --skip-build)
    --verbose(-v)                                        # Print verbose error messages
    --version                                            # Show the version
    --help(-h)                                           # Show help information
]

# Run a package as an app.
export extern "swift-bundler run" [
    app_name?: string@sbun-apps                          # The name of the app to build
    ...passThroughArguments: string                      # Command line arguments to pass through to the app
    --bundler: string@sbun-options.value(option: bundler)  # The bundler to use
    --toolchain: string@none                             # An alternative Swift toolchain to use
    --directory(-d): directory                           # The directory containing the package to build
    --config-file: path                                  # Overrides the default configuration file location
    --products-directory: directory                      # The directory containing the built products. (requires --skip-build)
    --configuration(-c): string@sbun-options.value(option: configuration)  # The build configuration to use
    --arch(-a): string@sbun-options.value(option: arch)  # The architectures to build for (default the host architecture)
    --scratch-path: directory                            # A custom scratch directory path (default `.build` in the current directory)
    --Xswiftpm: string@none                              # Additional arguments to pass to the SwiftPM builder when building
    --Xxcodebuild: string@none                           # Additional arguments to pass to the xcodebuild builder when building
    --platform(-p): string@sbun-options.value(option: platform)  # The platform to build for (default the host platform)
    (
        --device: string@sbun-devices                    # Target device name, id or search term (`host` for this machine)
        | --simulator: string@sbun-simulators            # Target simulator name, id or search term
    )?
    --strip                                              # Strip the main executable
    --identity: string@none                              # The identity to use for codesigning
    --provisioning-profile: path                         # The provisioning profile to embed in the app (only applicable when targeting non-macOS physical Apple devices)
    --[no-]codesign                                      # Codesign the application. Default on non-macOS Apple devices
    --entitlements: path                                 # Provide an entitlements file to use when codesigning
    --universal(-u)                                      # Build a universal application. Equivalent to `--arch arm64 --arch x86_64`
    --experimental-stand-alone                           # Build an application which doesn't rely on any system-wide third-party libraries being installed (such as gtk). This features is experimental and potentially incompatible with `--universal`, use with care
    --xcodebuild                                         # Build with xcodebuild instead of SwiftPM. This is the default when building for non-macOS Apple platforms from a Mac, since SwiftPM has issues doing so
    --no-xcodebuild                                      # Force swiftpm to be used when targeting non-macOS Apple platforms. Use with care because many features, such as conditional dependencies in package manifests, may break
    --env: path                                          # A file containing environment variables to pass to the app
    --skip-build                                         # Skips the building and bundling steps
    --hot                                                # Enables hot reloading
    --verbose(-v)                                        # Print verbose error messages
    --version                                            # Show the version
    --help(-h)                                           # Show help information
]

# Clean a project's scratch directory.
export extern "swift-bundler clean" [
    --directory(-d): directory  # The directory containing the package to build
    --scratch-path: directory   # A custom scratch directory path (default `.build` in the current directory)
    --toolchain: string@none    # An alternative Swift toolchain to use
    --verbose(-v)               # Print verbose error messages
    --version                   # Show the version
    --help(-h)                  # Show help information
]

# Create a new app package.
export extern "swift-bundler create" [
    app_name: string@none                  # The app's name. Must only contain characters from the English alphabet
    --identifier(-i): string@none          # The app's identifier (e.g. `"com.example.ExampleApp"`)
    --version: string@none                 # The app's initial version
    --category: string@none                # The app's category
    --icon: path                           # The app's icon file (1024x1024 png or icns file)
    --info-plist: path                     # An Info.plist file containing entries to add to the app's configuration
    --directory(-d): directory             # Directory to create the app in. Default: create a new directory at `./[app-name]`
    --template(-t): string@sbun-templates  # Template to create the app from
    --template-repository: directory       # A directory to search for the template in
    --toolchain: string@none               # An alternative Swift toolchain to use
    --indentation: string@none             # Custom indentation style: either `"tabs"` or `"spaces=[count]"` (default `"spaces=4"`)
    --force(-f)                            # Force creation even if the template does not support the current OS and installed Swift version
    --vscode                               # Add vscode configuration files necessary to enable ergonomic debugging
    --verbose(-v)                          # Print verbose error messages
    --help(-h)                             # Show help information
]

# Converts an xcodeproj to a Swift Bundler project.
export extern "swift-bundler convert" [
    xcode_file: path      # Xcodeproj to convert
    --out(-o): directory  # The output directory
    --dont-warn           # Disables the experimental feature warning
    --verbose(-v)         # Print verbose error messages
    --version             # Show the version
    --help(-h)            # Show help information
]

# List apps in the current Swift Bundler project.
export extern "swift-bundler config apps" [
    --directory(-d): directory  # The directory containing the package to inspect
    --json                      # Format command output as JSON
    --verbose(-v)               # Print verbose error messages
    --version                   # Show the version
    --help(-h)                  # Show help information
]

# List apps in the current Swift Bundler project.
export extern "swift-bundler config apps list" [
    --directory(-d): directory  # The directory containing the package to inspect
    --json                      # Format command output as JSON
    --verbose(-v)               # Print verbose error messages
    --version                   # Show the version
    --help(-h)                  # Show help information
]

# Migrate a project's config file to the latest format.
export extern "swift-bundler config migrate" [
    --directory(-d): directory  # The directory containing the package to migrate
    --verbose(-v)               # Print verbose error messages
    --version                   # Show the version
    --help(-h)                  # Show help information
]

# List available iOS, tvOS, visionOS, and Android devices.
export extern "swift-bundler devices" [
    --verbose(-v)  # Print verbose error messages
    --version      # Show the version
    --help(-h)     # Show help information
]

# List available iOS, tvOS, visionOS, and Android devices.
export extern "swift-bundler devices list" [
    --verbose(-v)  # Print verbose error messages
    --version      # Show the version
    --help(-h)     # Show help information
]

# List available iOS, tvOS visionOS, and Android simulators.
export extern "swift-bundler simulators" [
    filter?: string@none  # A search term to filter simulators with
    --verbose(-v)         # Print verbose error messages
    --version             # Show the version
    --help(-h)            # Show help information
]

# List available iOS, tvOS visionOS, and Android simulators.
export extern "swift-bundler simulators list" [
    filter?: string@none  # A search term to filter simulators with
    --verbose(-v)         # Print verbose error messages
    --version             # Show the version
    --help(-h)            # Show help information
]

# Boot an iOS, tvOS, visionOS, or Android simulator.
export extern "swift-bundler simulators boot" [
    id_or_name: string@sbun-simulators  # The id or name of the simulator to start. Substring matching is used when filtering simulator names
    --verbose(-v)                       # Print verbose error messages
    --version                           # Show the version
    --help(-h)                          # Show help information
]

# Boot an iOS, tvOS, or visionOS simulator.
export extern "swift-bundler simulators simctl boot" [
    id_or_name: string@sbun-simulators               # The id or name of the simulator to start. Substring matching is used when filtering simulator names
    simctl_arguments?: string@none                   # Additional arguments to pass through to simctl
    --arch: string@sbun-options.value(option: arch)  # Architecture for the simulator
    --verbose(-v)                                    # Print verbose error messages
    --version                                        # Show the version
    --help(-h)                                       # Show help information
]

# Boot an Android virtual device.
export extern "swift-bundler simulators avd boot" [
    name: string@sbun-simulators                     # The name of the emulator to start. Supports partial substring matching
    emulator_arguments?: string@none                 # Additional arguments for the 'emulator' CLI
    --arch: string@sbun-options.value(option: arch)  # Architecture to boot the emulator with
    --verbose(-v)                                    # Print verbose error messages
    --attach                                         # Attach to 'emulator' CLI after booting the emulator
    --version                                        # Show the version
    --help(-h)                                       # Show help information
]

# List available templates.
export extern "swift-bundler templates" [
    --template-repository: directory  # An alternate directory to search for templates in
    --verbose(-v)                     # Print verbose error messages
    --version                         # Show the version
    --help(-h)                        # Show help information
]

# List available templates.
export extern "swift-bundler templates list" [
    --template-repository: directory  # An alternate directory to search for templates in
    --verbose(-v)                     # Print verbose error messages
    --version                         # Show the version
    --help(-h)                        # Show help information
]

# Get info about a template.
export extern "swift-bundler templates info" [
    template: string@sbun-templates   # The template to get info about
    --template-repository: directory  # An alternate directory to search for the template in
    --verbose(-v)                     # Print verbose error messages
    --version                         # Show the version
    --help(-h)                        # Show help information
]

# Update the default templates to the latest version.
export extern "swift-bundler templates update" [
    --verbose(-v)  # Print verbose error messages
    --version      # Show the version
    --help(-h)     # Show help information
]

# Generate the files required for Xcode to work nicely with a package.
#
# This requires Swift Bundler to be installed at `/opt/swift-bundler/swift-bundler`.
export extern "swift-bundler generate-xcode-support" [
    --directory(-d): directory  # The root directory of the package to generate Xcode support files for
    --config-file: path         # Overrides the default configuration file location
    --verbose(-v)               # Print verbose error messages
    --version                   # Show the version
    --help(-h)                  # Show help information
]

# List available codesigning identities.
export extern "swift-bundler list-identities" [
    --verbose(-v)  # Print verbose error messages
    --version      # Show the version
    --help(-h)     # Show help information
]
