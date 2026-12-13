# Completions for lf, a Go terminal file manager.
# Load with `use lf-completions.nu *`.

# Terminal file manager (Go standard library flag syntax: -flag and --flag, options before path).
@options-first
export extern lf [
    (
        -command: string  # Execute command on client initialization
        | --command: string  # Execute command on client initialization
    )*
    (
        -config: path  # Custom configuration file path
        | --config: path  # Custom configuration file path
    )?
    (
        -cpuprofile: path  # Write CPU pprof profile to file
        | --cpuprofile: path  # Write CPU pprof profile to file
    )?
    (
        -doc[=]: bool  # Print embedded documentation and exit
        | --doc[=]: bool  # Print embedded documentation and exit
    )?
    (
        -help[=]: bool  # Print help information
        | --help(-h)[=]: bool  # Print help information
    )?
    (
        -last-dir-path: path  # Write final working directory on exit to file
        | --last-dir-path: path  # Write final working directory on exit to file
    )?
    (
        -log: path  # Write log messages to file
        | --log: path  # Write log messages to file
    )?
    (
        -memprofile: path  # Write memory heap profile to file
        | --memprofile: path  # Write memory heap profile to file
    )?
    (
        -print-last-dir[=]: bool  # Print final working directory to stdout on exit
        | --print-last-dir[=]: bool  # Print final working directory to stdout on exit
    )?
    (
        -print-selection[=]: bool  # Print selected files to stdout on open
        | --print-selection[=]: bool  # Print selected files to stdout on open
    )?
    (
        -remote: string  # Send remote command string to lf server
        | --remote: string  # Send remote command string to lf server
    )?
    (
        -selection-path: path  # Write selected files on open to file
        | --selection-path: path  # Write selected files on open to file
    )?
    (
        -server[=]: bool  # Start background server process
        | --server[=]: bool  # Start background server process
    )?
    (
        -single[=]: bool  # Start a standalone client without a server
        | --single[=]: bool  # Start a standalone client without a server
    )?
    (
        -version[=]: bool  # Print build version information
        | --version[=]: bool  # Print build version information
    )?
    target?: path  # Initial directory to open or file to select
]
