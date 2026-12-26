# Completions for PowerShell (`pwsh`), in the completion language.

# Execution policies accepted by `-ExecutionPolicy` / `-ep` / `-ex`.
const pwsh_execution_policies = {
    AllSigned: "Require all scripts and configuration files to be signed by a trusted publisher"
    Bypass: "Nothing is blocked and there are no warnings or prompts"
    Default: "Set the default execution policy (Restricted on Windows, Unrestricted on Unix)"
    RemoteSigned: "Require scripts downloaded from the internet to have a trusted digital signature"
    Restricted: "Load configuration files only; do not run any scripts"
    Undefined: "No execution policy set in the current scope"
    Unrestricted: "Load all configuration files and run all scripts (warns on downloaded scripts)"
}

# Serialization formats accepted by `-InputFormat` and `-OutputFormat`.
const pwsh_data_formats = {
    Text: "Human-readable text strings (default)"
    XML: "Serialized CLIXML structured objects"
}

# Console window styles accepted by `-WindowStyle` / `-w` (Windows).
const pwsh_window_styles = {
    Normal: "Standard visible console window"
    Minimized: "Start window minimized to taskbar"
    Maximized: "Start window maximized to full screen"
    Hidden: "Hide console window completely"
}

# Common PowerShell CLI options shared across command, implicit-script, and `-File` invocations.
type pwsh-common-flags = (
    (
        -ConfigurationFile: path                            # Path to a session configuration (.pssc) file
        | --ConfigurationFile: path                         # Path to a session configuration (.pssc) file
    )?
    (
        -ConfigurationName: string                          # Registered PSSessionConfiguration endpoint name
        | -config: string                                   # Registered PSSessionConfiguration endpoint name
        | --ConfigurationName: string                       # Registered PSSessionConfiguration endpoint name
    )?
    (
        -CustomPipeName: string                             # Custom named-pipe name for IPC attachment
        | --CustomPipeName: string                          # Custom named-pipe name for IPC attachment
    )?
    (
        -EncodedArguments: string                           # Base64-encoded UTF-16LE CLIXML array of arguments
        | -EncodedArgument: string                          # Base64-encoded UTF-16LE CLIXML array of arguments
        | -ea: string                                       # Base64-encoded UTF-16LE CLIXML array of arguments
    )?
    (
        -ExecutionPolicy: string@$pwsh_execution_policies   # Set execution policy for the current session
        | -ep: string@$pwsh_execution_policies              # Set execution policy for the current session
        | -ex: string@$pwsh_execution_policies              # Set execution policy for the current session
        | --ExecutionPolicy: string@$pwsh_execution_policies # Set execution policy for the current session
    )?
    (
        -Help                                               # Display PowerShell CLI help and exit
        | -?                                                # Display PowerShell CLI help and exit
        | -h                                                # Display PowerShell CLI help and exit
        | /?                                                # Display PowerShell CLI help and exit
        | --help                                            # Display PowerShell CLI help and exit
    )?
    (
        -InputFormat: string@$pwsh_data_formats             # Format of data piped into pwsh (Text or XML)
        | -inp: string@$pwsh_data_formats                   # Format of data piped into pwsh (Text or XML)
        | -if: string@$pwsh_data_formats                    # Format of data piped into pwsh (Text or XML)
    )?
    (
        -Interactive                                        # Present an interactive prompt to the user
        | -i                                                # Present an interactive prompt to the user
        | -NonInteractive                                   # Do not present an interactive prompt; throw on Read-Host
        | -noni                                             # Do not present an interactive prompt; throw on Read-Host
    )?
    (
        -Login                                              # Start PowerShell as a login shell on Unix
        | -l                                                # Start PowerShell as a login shell on Unix
        | --login                                           # Start PowerShell as a login shell on Unix
    )?
    (
        -STA                                                # Start PowerShell using a single-threaded apartment (Windows)
        | -MTA                                              # Start PowerShell using a multi-threaded apartment (Windows)
    )?
    (
        -NoExit                                             # Do not exit after running startup commands or script
        | -noe                                              # Do not exit after running startup commands or script
    )?
    (
        -NoLogo                                             # Hide copyright banner at startup
        | -nol                                              # Hide copyright banner at startup
    )?
    (
        -NoProfile                                          # Do not load the PowerShell user/system profiles
        | -nop                                              # Do not load the PowerShell user/system profiles
    )?
    (
        -NoProfileLoadTime                                  # Hide profile load-time warning when exceeding 500 ms
        | --NoProfileLoadTime                               # Hide profile load-time warning when exceeding 500 ms
    )?
    (
        -OutputFormat: string@$pwsh_data_formats            # Format of output sent from pwsh (Text or XML)
        | -o: string@$pwsh_data_formats                     # Format of output sent from pwsh (Text or XML)
        | -of: string@$pwsh_data_formats                    # Format of output sent from pwsh (Text or XML)
    )?
    (
        -SettingsFile: path                                 # Override system-wide powershell.config.json settings file
        | -settings: path                                   # Override system-wide powershell.config.json settings file
    )?
    (
        -SSHServerMode                                      # Run as an SSH subsystem endpoint for PowerShell remoting
        | -sshs                                             # Run as an SSH subsystem endpoint for PowerShell remoting
        | -SocketServerMode                                 # Run in socket server remoting mode
        | -sockets                                          # Run in socket server remoting mode
        | -ServerMode                                       # Run in stdio server remoting mode
        | -server                                           # Run in stdio server remoting mode
        | -NamedPipeServerMode                              # Run in named-pipe server remoting mode
        | -namedpipes                                       # Run in named-pipe server remoting mode
        | -V2SocketServerMode                               # Run in V2 hypervisor socket server mode (Windows)
        | -v2so                                             # Run in V2 hypervisor socket server mode (Windows)
    )?
    -RemoveWorkingDirectoryTrailingCharacter                # Strip trailing character from -WorkingDirectory (Windows)
    -Token: string                                          # Authentication token for V2SocketServerMode (Windows)
    -UTCTimestamp: string                                   # ISO-8601 UTC timestamp for V2SocketServerMode (Windows)
    (
        -Version                                            # Display the version of PowerShell and exit
        | -v                                                # Display the version of PowerShell and exit
        | --version                                         # Display the version of PowerShell and exit
    )?
    (
        -WindowStyle: string@$pwsh_window_styles            # Set console window style for the session (Windows)
        | -w: string@$pwsh_window_styles                    # Set console window style for the session (Windows)
    )?
    (
        -WorkingDirectory: directory@cwd                    # Set initial working directory at startup
        | -wd: directory@cwd                                # Set initial working directory at startup
        | -wo: directory@cwd                                # Set initial working directory at startup
    )?
)

# Cross-platform PowerShell command-line shell and scripting language
@options-first
@example "Start an interactive shell session without loading startup configs" "pwsh -NoProfile"
@example "Execute specific commands" 'pwsh -Command "<echo_powershell_is_executed>"'
@example "Execute a specific script" "pwsh -File <path_to_script_ps1>"
@example "Start a session with a specific version of PowerShell" "pwsh -Version <version>"
@example "Prevent a shell from exit after running startup commands" "pwsh -NoExit"
@example "Describe the format of data sent to PowerShell" "pwsh -InputFormat <Text_XML>"
@example "Determine how an output from PowerShell is formatted" "pwsh -OutputFormat <Text_XML>"
export extern pwsh [
    ...pwsh-common-flags
    (
        -Command: (--, ...command: string)                  # Execute the remaining words as command text, or '-' for stdin
        | -c: (--, ...command: string)                      # Execute the remaining words as command text, or '-' for stdin
        | -CommandWithArgs: (command: string, --, ...args: string)  # Execute command string with the remaining words as $args
        | -cwa: (command: string, --, ...args: string)      # Execute command string with the remaining words as $args
        | -EncodedCommand: string                           # Execute Base64-encoded UTF-16LE command string
        | -ec: string                                       # Execute Base64-encoded UTF-16LE command string
        | -e: string                                        # Execute Base64-encoded UTF-16LE command string
        | -File: (file: path, --, ...args: string)          # Execute specified script file (or '-' for interactive stdin), passing it the remaining words
        | -f: (file: path, --, ...args: string)             # Execute specified script file (or '-' for interactive stdin), passing it the remaining words
    )?
    file?: path                                             # PowerShell script (.ps1) to execute
    ...args: string                                         # Arguments forwarded to script or -CommandWithArgs
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
