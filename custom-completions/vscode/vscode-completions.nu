# Completions for Visual Studio Code (`code`), written in the completion language.
#
# `code` has three readings: opening files and folders (with window, diff and merge options),
# managing extensions (`--list-extensions`, `--install-extension` …), and the options that stand
# alone (`--help`, `--version`, `--status`, `--telemetry`). Installed extensions come from the
# extensions manifest (much faster than `code --list-extensions`), profiles from the editor's
# storage; both follow --extensions-dir and --user-data-dir when they are given.

# The extensions directory: --extensions-dir, VSCODE_EXTENSIONS, or ~/.vscode/extensions.
def code-extensions-dir [extensions_dir?: path]: nothing -> path {
    $extensions_dir | default $env.VSCODE_EXTENSIONS? | default ('~/.vscode/extensions' | path expand)
}

# The installed extensions, by id, with their versions.
@refresh --watch [~/.vscode/extensions/extensions.json]
def code-extensions [--extensions-dir: path]: nothing -> table<value: string, description: string> {
    let manifest = code-extensions-dir $extensions_dir | path join extensions.json
    try {
        open $manifest | each {|e| {value: $e.identifier.id, description: $'Version ($e.version? | default "?")'} }
    } catch {
        let out = try { ^code --list-extensions | complete } catch { return [] }
        if $out.exit_code != 0 { return [] }
        $out.stdout | lines | where $it != '' | each {|id| {value: $id, description: 'Installed extension'} }
    }
}

# The user data directory: --user-data-dir, or the platform's default.
def code-user-data-dir [user_data_dir?: path]: nothing -> path {
    if $user_data_dir != null { return ($user_data_dir | path expand) }
    match $nu.os-info.name {
        'macos' => ('~/Library/Application Support/Code' | path expand)
        'windows' => ($env.APPDATA | path join Code)
        _ => ('~/.config/Code' | path expand)
    }
}

# The profiles created in the editor.
@refresh 1min
def code-profiles [--user-data-dir: path]: nothing -> table<value: string, description: string> {
    try {
        open (code-user-data-dir $user_data_dir | path join User globalStorage storage.json)
        | get userDataProfiles
        | each {|p| {value: $p.name, description: 'Profile'} }
    } catch { [] }
}

const code_locales = [
    [value description];
    [en "English"] [de "German"] [es "Spanish"] [fr "French"] [it "Italian"] [ja "Japanese"]
    [ko "Korean"] [ru "Russian"] [zh-cn "Simplified Chinese"] [zh-tw "Traditional Chinese"]
    [pt-br "Brazilian Portuguese"]
]

const code_log_levels = [critical error warn info debug trace off]

const code_categories = [
    azure "data science" debuggers "extension packs" education formatters keymaps "language packs"
    linters "machine learning" notebooks "programming languages" "scm providers" snippets testing
    themes visualization other
]

# Open files and folders.
export extern code [
    (
        --diff(-d)                                    # Compare two files with each other
        | --merge(-m)                                 # Three-way merge: path1 path2 base result
    )?
    --add(-a)*: directory                             # Add a folder to the last active window
    --remove*: directory                              # Remove a folder from the last active window
    --goto(-g): path                                  # Open a file at file:line[:character]
    (
        --new-window(-n)                              # Open a new window
        | --reuse-window(-r)                          # Open in an already opened window
    )?
    --wait(-w)                                        # Wait for the files to be closed before returning
    --locale: string@$code_locales                    # Display language
    --user-data-dir: directory                        # Directory for user data (a separate instance)
    --profile: string@code-profiles                   # Open with this profile
    --extensions-dir: directory                       # Root directory of the extensions
    (
        --disable-extension*: string@code-extensions  # Disable an extension for the new window
        | --disable-extensions                        # Disable every installed extension for the new window
    )?
    --enable-proposed-api*: string@code-extensions    # Enable proposed API features for an extension
    --verbose                                         # Print verbose output (implies --wait)
    --log: string@$code_log_levels                    # Log level
    --sync: string@[on off]                           # Turn sync on or off
    --prof-startup                                    # Run the CPU profiler during startup
    --inspect-extensions: int                         # Port for debugging and profiling extensions
    --inspect-brk-extensions: int                     # The same, with the extension host paused after start
    --disable-gpu                                     # Disable GPU hardware acceleration
    --disable-chromium-sandbox                        # Disable the Chromium sandbox
    --disable-lcd-text                                # Disable LCD font rendering
    ...paths: path                                    # Files or folders to open (- reads standard input)
]

# Manage extensions.
export extern code [
    (
        --list-extensions                                 # List the installed extensions
        --show-versions                                   # Show the versions of the installed extensions
        --category: string@$code_categories               # Only list extensions of this category
        | --install-extension*: path                      # Install or update an extension (id or VSIX file)
        --pre-release                                     # Install the pre-release version
        --force                                           # Update to the latest version without prompting
        | --uninstall-extension*: string@code-extensions  # Uninstall an extension
        | --update-extensions                             # Update the installed extensions
    )
    --user-data-dir: directory                            # Directory for user data (a separate instance)
    --profile: string@code-profiles                       # Use this profile
    --extensions-dir: directory                           # Root directory of the extensions
]

# Print help, the version, diagnostics or the telemetry events.
export extern code [
    (
        --help(-h)       # Print usage
        | --version(-v)  # Print the version
        | --status(-s)   # Print process usage and diagnostics information
        | --telemetry    # Show every telemetry event VS Code collects
    )
]

# Make this machine reachable from vscode.dev or other machines through a secure tunnel.
export extern "code tunnel" [
    (
        --name: string@none         # Name of the tunnel
        | --random-name             # Pick a random tunnel name
    )?
    --accept-server-license-terms   # Accept the server license terms
    --server-data-dir: directory    # Directory to keep the server data in
    --cli-data-dir: directory       # Directory to keep the CLI data in
    --no-sleep                      # Keep the machine awake while the tunnel runs
    --verbose                       # Print verbose output
    --log: string@$code_log_levels  # Log level
    --help(-h)                      # Print help
]

# Delete the servers not in use.
export extern "code tunnel prune" [
    --help(-h)  # Print help
]

# Stop the running tunnel.
export extern "code tunnel kill" [
    --help(-h)  # Print help
]

# Restart the running tunnel.
export extern "code tunnel restart" [
    --help(-h)  # Print help
]

# Print the status of the tunnel.
export extern "code tunnel status" [
    --help(-h)  # Print help
]

# Rename the tunnel.
export extern "code tunnel rename" [
    --help(-h)         # Print help
    name: string@none  # The new name
]

# Remove the tunnel from the service.
export extern "code tunnel unregister" [
    --help(-h)  # Print help
]

# Sign in to or out of the tunnel service.
export extern "code tunnel user" [
    --help(-h)                           # Print help
    action?: string@[login logout show]  # Sign in, sign out, or show the account
]

# Install the tunnel as a service, or remove it.
export extern "code tunnel service" [
    --help(-h)                               # Print help
    action?: string@[install uninstall log]  # Install, uninstall, or show the service's log
]

# Run a server that shows the editor in browsers.
export extern "code serve-web" [
    --host: string@hosts                 # Host to listen on
    (
        --port: int                      # Port to listen on
        | --socket-path: path            # Unix socket to listen on instead of a port
    )?
    (
        --connection-token: string@none  # Secret every request must include
        | --connection-token-file: path  # File containing the connection token
        | --without-connection-token     # Don't require a connection token
    )?
    --accept-server-license-terms        # Accept the server license terms
    --server-base-path: string@none      # Path under which the server is served
    --server-data-dir: directory         # Directory to keep the server data in
    --help(-h)                           # Print help
]

# Update the VS Code CLI.
export extern "code update" [
    --check     # Only check for updates
    --help(-h)  # Print help
]

# Print process usage and diagnostics information.
export extern "code status" [
    --help(-h)  # Print help
]

# Show or switch the VS Code version the CLI uses.
export extern "code version" [
    --help(-h)  # Print help
]

# Switch the VS Code version the CLI uses.
export extern "code version use" [
    --install-dir: directory           # Directory of an existing installation
    --help(-h)                         # Print help
    version: string@[stable insiders]  # Quality or version to use (stable, insiders, x.y.z)
]

# Show the VS Code version the CLI uses.
export extern "code version show" [
    --help(-h)  # Print help
]
