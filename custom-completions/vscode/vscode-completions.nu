# Completions for Visual Studio Code (`code`, and `code-insiders`), written in the completion
# language.
#
# `code` has three readings: opening files and folders (with window, diff and merge options),
# managing extensions (`--list-extensions`, `--install-extension` …), and the options that stand
# alone (`--help`, `--version`, `--status`, `--telemetry`); its CLI adds `chat`, `tunnel`,
# `serve-web`, `ext`, `agent`, `version` and `update`. Installed extensions come from the
# extensions manifest (much faster than `code --list-extensions`), profiles from the editor's
# storage; both follow --extensions-dir and --user-data-dir when they are given.

# The extensions directory: --extensions-dir, VSCODE_EXTENSIONS, or ~/.vscode/extensions.
def code-extensions-dir [extensions_dir?: path]: nothing -> path {
    $extensions_dir | default $env.VSCODE_EXTENSIONS? | default ("~/.vscode/extensions" | path expand)
}

# The installed extensions, by id, with their versions.
@refresh --watch [~/.vscode/extensions/extensions.json]
def code-extensions [--extensions-dir: path]: nothing -> table<value: string, description: string> {
    let manifest = code-extensions-dir $extensions_dir | path join extensions.json
    try {
        open $manifest
        | each {|e| {value: $e.identifier.id, description: $"Version ($e.version? | default '?')"} }
    } catch {
        let out = try { ^code --list-extensions | complete } catch { return [] }
        if $out.exit_code != 0 { return [] }
        $out.stdout | lines | where $it != "" | each {|id| {value: $id, description: "Installed extension"} }
    }
}

# The user data directory: --user-data-dir, or the platform's default.
def code-user-data-dir [user_data_dir?: path]: nothing -> path {
    if $user_data_dir != null { return ($user_data_dir | path expand) }
    match $nu.os-info.name {
        "macos" => ("~/Library/Application Support/Code" | path expand)
        "windows" => ($env.APPDATA? | default "~" | path expand | path join Code)
        _ => ("~/.config/Code" | path expand)
    }
}

# The profiles created in the editor.
@refresh 1min
def code-profiles [--user-data-dir: path]: nothing -> table<value: string, description: string> {
    try {
        open (code-user-data-dir $user_data_dir | path join User globalStorage storage.json)
        | get userDataProfiles
        | each {|p| {value: $p.name, description: "Profile"} }
    } catch { [] }
}

const code_locales = {
    en: "English"
    de: "German"
    es: "Spanish"
    fr: "French"
    it: "Italian"
    ja: "Japanese"
    ko: "Korean"
    ru: "Russian"
    zh-cn: "Simplified Chinese"
    zh-tw: "Traditional Chinese"
    pt-br: "Brazilian Portuguese"
}

const code_log_levels = [critical error warn info debug trace off]

const code_categories = [
    azure "data science" debuggers "extension packs" education formatters keymaps "language packs"
    linters "machine learning" notebooks "programming languages" "scm providers" snippets testing
    themes visualization other
]

# A file and a position in it: `file[:line[:character]]`.
type code-goto = [file: path (":" line: int (":" character: int)?)?]

# A log level, for everything or one extension: `[publisher.name:]level`.
type code-log = [(extension: string@code-extensions ":")? level: string@$code_log_levels]

# An extension to install: `publisher.name[@version]`, or a .vsix file.
type code-extension-spec = [extension: string@code-extensions ("@" version: string)?] | path

# A quality (stable, insiders), a version, or the directory of an installation.
type code-version-spec = string@[stable insiders] | directory

# Options of `code` and every command of its CLI
type code-global-flags = (
    --cli-data-dir: directory  # Directory where CLI metadata is stored
    --verbose                  # Print verbose output (implies --wait)
    --log*: code-log           # Log level, or extension:level
)

# Instance options
type code-instance-flags = (
    --user-data-dir: directory       # Directory for user data (a separate instance)
    --profile: string@code-profiles  # Open with this editor profile
    --extensions-dir: directory      # Root directory of the extensions
)

# Options to open files and folders
type code-open-flags = (
    (
        --diff(-d): (left: path, right: path)         # Compare two files side by side
        | --merge(-m): (path1: path, path2: path, base: path, result: path)  # Perform a three-way merge
    )?
    --add(-a)*: directory                             # Add folder to the last active window
    --remove*: directory                              # Remove folder from the last active window
    --goto(-g)*: code-goto                            # Open file at file[:line[:character]]
    (
        --new-window(-n)                              # Force opening a new window
        | --reuse-window(-r)                          # Open in an already opened window
    )?
    --agents                                          # Open the agents window
    --wait(-w)                                        # Wait for the files to be closed before returning
    --locale: string@$code_locales                    # Display language (e.g. en, zh-tw)
    ...code-instance-flags
    --use-version: code-version-spec                  # Editor version or install path for this command
    (
        --disable-extension*: string@code-extensions  # Disable an extension for the opened window
        | --disable-extensions                        # Disable all installed extensions
    )?
    --enable-proposed-api*: string@code-extensions    # Enable proposed API features for an extension
    --add-mcp*: string                           # Add an MCP server JSON definition to the profile
    --folder-uri*: string                        # Open workspace folder URI
    --file-uri*: string                          # Open file URI
    --sync: string@[on off]                           # Turn settings sync on or off
    --prof-startup                                    # Run CPU profiler during startup
    --inspect-extensions: int                         # Port for debugging and profiling extensions
    --inspect-brk-extensions: int                     # The same, with the extension host paused after start
    --locate-shell-integration-path: string@[bash pwsh zsh fish]  # Print shell integration script path
    --transient                                       # Run with temporary data and extension directories
    --disable-gpu                                     # Disable GPU hardware acceleration
    --disable-chromium-sandbox                        # Disable the Chromium OS sandbox
    --disable-lcd-text                                # Disable LCD subpixel text rendering
    --disable-workspace-trust                         # Disable Workspace Trust checks
    --disable-telemetry                               # Disable telemetry for this session
    ...code-global-flags
)

# Options to manage extensions
type code-ext-flags = (
    (
        --list-extensions                                 # List installed extensions
        --show-versions                                   # Show extension versions with --list-extensions
        --category: string@$code_categories               # Filter listed extensions by category
        | --install-extension*: code-extension-spec       # Install or update extension (id[@version] or .vsix)
        --pre-release                                     # Install pre-release version
        --do-not-include-pack-dependencies                # Skip installing extension pack dependencies
        --force                                           # Force update without prompting
        | --uninstall-extension*: string@code-extensions  # Uninstall an extension by id
        | --update-extensions                             # Update all installed extensions
    )
    ...code-instance-flags
    ...code-global-flags
)

# Options that stand alone
type code-info-flags = (
    (
        --help(-h)       # Print usage
        | --version(-v)  # Print version, commit, and architecture
        | --status(-s)   # Print process usage and diagnostics
        | --telemetry    # Print all collected telemetry event schemas
    )
)

# --- code & code-insiders -------------------------------------------------------------------------

# Print help, the version, diagnostics or the telemetry events.
@example "Open specific files/directories" "code <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Compare two specific files" "code -d <path_to_file1> <path_to_file2>"
@example "Open specific files/directories in a new window" "code -n <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Install/uninstall a specific extension" "code --<install_uninstall>-extension <publisher_extension>"
@example "Display diagnostic and process information about the running code window" "code -s"
@example "Print installed extensions with their versions" "code --list-extensions --show-versions"
export extern code [...code-info-flags]

# Manage extensions.
export extern code [...code-ext-flags]

# Open files and folders.
@global [--verbose --log --cli-data-dir]
export extern code [
    ...paths: path  # Files or folders to open (- reads standard input)
    ...code-open-flags
]

# Print help, the version, diagnostics or the telemetry events (Insiders).
export extern code-insiders [...code-info-flags]

# Manage extensions (Insiders).
export extern code-insiders [...code-ext-flags]

# Open files and folders in VS Code Insiders.
@global [--verbose --log --cli-data-dir]
export extern code-insiders [
    ...paths: path  # Files or folders to open (- reads stdin)
    ...code-open-flags
]

# --- code chat ------------------------------------------------------------------------------------

# Run a prompt in a VS Code chat session in the current working directory.
export extern "code chat" [
    ...prompt: string                 # Prompt to send to chat (- reads stdin)
    --mode(-m): string@[agent ask edit]    # Chat mode (agent, ask, edit, or custom mode id)
    --add-file(-a)*: path                  # Add files as context to the chat session
    --maximize                             # Maximize the chat view
    (
        --new-window(-n)                   # Open a new empty window for chat
        | --reuse-window(-r)               # Reuse the last active window for chat
    )?
    --profile: string@code-profiles        # Open chat with this profile
    --help(-h)                             # Print help
]

# --- code tunnel ----------------------------------------------------------------------------------

# Make this machine reachable from vscode.dev or other machines through a secure tunnel.
export extern "code tunnel" [
    (
        --name: string                       # Name of the tunnel
        | --random-name                           # Pick a random tunnel name
    )?
    --accept-server-license-terms                 # Accept the server license terms
    --install-extension*: code-extension-spec     # Preload extensions on connecting servers
    --server-data-dir: directory                  # Directory to keep the server data in
    --extensions-dir: directory                   # Root directory for server extensions
    --reconnection-grace-time: int           # Reconnection grace time in seconds
    --no-sleep                                    # Keep the machine awake while the tunnel runs
    --help(-h)                                    # Print help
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
    name: string  # The new name
    --help(-h)         # Print help
]

# Remove the tunnel from the service.
export extern "code tunnel unregister" [
    --help(-h)  # Print help
]

# Sign in to or out of the tunnel service.
export extern "code tunnel user" [
    --help(-h)  # Print help
]

# Log in to the port forwarding service.
@requires [--access-token] [--provider]
@requires [--refresh-token] [--access-token]
export extern "code tunnel user login" [
    --provider: string@[microsoft github]  # Authentication provider
    --access-token: string            # Access token to store for authentication
    --refresh-token: string           # OAuth refresh token
    --help(-h)                             # Print help
]

# Log out of the port forwarding service.
export extern "code tunnel user logout" [
    --help(-h)  # Print help
]

# Show the account logged in to the port forwarding service.
export extern "code tunnel user show" [
    --help(-h)  # Print help
]

# Install the tunnel as a service, or remove it.
export extern "code tunnel service" [
    --help(-h)  # Print help
]

# Install or reinstall the tunnel system service.
export extern "code tunnel service install" [
    --name: string            # Machine name for port forwarding service
    --accept-server-license-terms  # Accept server license terms without prompting
    --help(-h)                     # Print help
]

# Uninstall and stop the tunnel system service.
export extern "code tunnel service uninstall" [
    --help(-h)  # Print help
]

# Show logs for the running tunnel system service.
export extern "code tunnel service log" [
    --help(-h)  # Print help
]

# --- code serve-web -------------------------------------------------------------------------------

# Run a server that shows the editor in browsers.
export extern "code serve-web" [
    --host: string@hosts                 # Host to listen on
    (
        --port: int                 # Port to listen on
        | --socket-path: path            # Unix socket to listen on instead of a port
    )?
    (
        --connection-token: string  # Secret every request must include
        | --connection-token-file: path  # File containing the connection token
        | --without-connection-token     # Don't require a connection token
    )?
    --accept-server-license-terms        # Accept the server license terms
    --server-base-path: string      # Path under which the server is served
    --server-data-dir: directory         # Directory to keep the server data in
    --default-folder: directory          # Default folder opened when URL specifies none
    --default-workspace: path            # Default workspace opened when URL specifies none
    --commit-id: string             # Specific client commit SHA to serve
    --disable-telemetry                  # Disable telemetry
    --help(-h)                           # Print help
]

# --- code ext -------------------------------------------------------------------------------------

# Manage editor extensions via the CLI subcommand interface.
export extern "code ext" [
    ...code-instance-flags
    --help(-h)  # Print help
]

# List installed extensions.
export extern "code ext list" [
    --category: string@$code_categories  # Filter listed extensions by category
    --show-versions                      # Show installed extension versions
    ...code-instance-flags
    --help(-h)                           # Print help
]

# Install or update one or more extensions.
export extern "code ext install" [
    ...extensions: code-extension-spec        # Extension IDs (publisher.name[@version]) or .vsix files
    --pre-release                             # Install pre-release version
    --donot-include-pack-and-dependencies     # Skip extension pack and dependency installation
    --force                                   # Update to latest version if already installed
    ...code-instance-flags
    --help(-h)                                # Print help
]

# Uninstall one or more extensions.
export extern "code ext uninstall" [
    ...extensions: string@code-extensions  # Extension IDs to uninstall
    ...code-instance-flags
    --help(-h)                             # Print help
]

# Update all installed extensions.
export extern "code ext update" [
    ...code-instance-flags
    --help(-h)  # Print help
]

# --- code agent -----------------------------------------------------------------------------------

# Shared agent host options (`code agent` and `code agent host`).
type code-agent-host-flags = (
    --host: string@hosts                      # Bind host (default localhost)
    --port: int                          # Bind port (0 picks an ephemeral port)
    (
        --connection-token: string       # Secret token required on requests
        | --connection-token-file: path       # File containing the connection token
        | --without-connection-token          # Run without requiring a connection token
    )?
    --server-data-dir: directory              # Directory to keep the server data in
    --user-data-dir: directory                # User data directory holding the agent host registry
    (
        --replace                             # Stop any running agent host and start a fresh one
        | --new-instance                      # Always start a dedicated supervisor alongside existing ones
    )?
    --foreground                              # Run supervisor in the foreground attached to terminal
    (
        --tunnel                              # Expose remote editor and agent host via dev tunnel
        | --github-environment                # Register this agent host as a GitHub environment
    )?
    --github-environment-root*: directory     # Restrict GitHub environment access to directory
    --name: string                       # Machine name for tunnel or GitHub environment
    --random-name                             # Pick a random tunnel machine name
    --accept-server-license-terms             # Accept the server license terms
    --idle-timeout: int                  # Terminate supervisor after N idle seconds
    --help(-h)                                # Print help
)

# Shared discovery flags for `code agent ps`, `stop`, and `logs`.
type code-agent-discovery-flags = (
    --user-data-dir: directory  # User data directory holding the agent host registry
    (
        --address: string  # Explicit WebSocket address (ws://127.0.0.1:PORT?tkn=...)
        | --tunnel: string # Named dev tunnel to connect through
    )?
)

# Start or manage VS Code AI agent host sessions.
export extern "code agent" [...code-agent-host-flags]

# Start an agent host server with optional remote access.
export extern "code agent host" [...code-agent-host-flags]

# List active sessions on a running agent host.
export extern "code agent ps" [
    --all(-a)   # Include idle and archived sessions
    --json      # Output results as JSON
    ...code-agent-discovery-flags
    --help(-h)  # Print help
]

# Cancel the active turn of an agent session.
export extern "code agent stop" [
    session: string  # Session URI (e.g. copilot:/<uuid>)
    ...code-agent-discovery-flags
    --help(-h)            # Print help
]

# Stream live events for an agent session.
export extern "code agent logs" [
    session: string  # Session URI (e.g. copilot:/<uuid>)
    ...code-agent-discovery-flags
    --help(-h)            # Print help
]

# Forcefully kill a running standalone agent host process tree.
export extern "code agent kill" [
    --instance-id: string  # Specific standalone instance ID to kill
    --user-data-dir: directory  # User data directory holding the agent host registry
    --help(-h)                  # Print help
]

# Print all live agent host endpoints as JSON.
export extern "code agent endpoints" [
    --user-data-dir: directory  # User data directory holding the agent host registry
    --help(-h)                  # Print help
]

# Manage sandbox certificate trust for agent hosts.
export extern "code agent sandbox" [
    --help(-h)  # Print help
]

# Manage the credential-proxy CA in COPILOT_HOME.
export extern "code agent sandbox ca" [
    --accept-server-license-terms  # Accept server license terms without prompting
    --help(-h)                     # Print help
]

# Create the credential-proxy CA if missing without changing OS trust.
export extern "code agent sandbox ca create" [
    --accept-server-license-terms  # Accept server license terms without prompting
    --help(-h)                     # Print help
]

# Trust this user's credential-proxy CA in the OS trust store.
export extern "code agent sandbox ca trust" [
    --yes                          # Confirm without interactive CLI prompt
    --accept-server-license-terms  # Accept server license terms without prompting
    --help(-h)                     # Print help
]

# Remove OS trust for this user's credential-proxy CA.
export extern "code agent sandbox ca remove" [
    --yes                          # Confirm without interactive CLI prompt
    --accept-server-license-terms  # Accept server license terms without prompting
    --help(-h)                     # Print help
]

# Check OS trust status for the credential-proxy CA.
export extern "code agent sandbox ca status" [
    --accept-server-license-terms  # Accept server license terms without prompting
    --help(-h)                     # Print help
]

# --- code status, version & update ----------------------------------------------------------------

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
    version: code-version-spec  # Quality or version to use (stable, insiders, x.y.z)
    --install-dir: directory    # Directory of an existing installation
    --help(-h)                  # Print help
]

# Show the VS Code version the CLI uses.
export extern "code version show" [
    --help(-h)  # Print help
]

# Update the VS Code CLI.
export extern "code update" [
    --check     # Only check for updates
    --help(-h)  # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
