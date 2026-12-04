# Completions for croc, a tool to send files between computers, in the completion language.
# Load with `use croc-completions.nu *`.

# A relay or sender address: host, then an optional port.
type croc-addr = [host: string@hosts (":" port: int@[9009])?]

# Help or version instead of a transfer.
export extern croc [
  (
      --help(-h)  # Show help
    | --version(-v)  # Print the version
  )
]

# Global options come before the subcommand; a bare code receives a transfer.
export extern croc [
    code?: string@none  # Code to receive with, in place of a subcommand
    --internal-dns  # Use a built-in DNS stub resolver
    --remember  # Save these settings for next time
    --debug  # Toggle debug mode
    --yes  # Agree to all prompts automatically
    --stdout  # Redirect the received file to stdout
    --no-compress  # Disable compression
    --ask  # Prompt both sender and recipient
    --local  # Use only local connections
    --ignore-stdin  # Ignore piped stdin
    --overwrite  # Overwrite without prompting
    --testing  # Flag for testing purposes
    --quiet  # Disable all output
    --classic  # Toggle the classic (insecure) mode
    --multicast: string@none  # Multicast address for local discovery
    --curve: string@[p521 p256 p384 siec]  # Encryption curve (default p256)
    --ip: croc-addr  # Sender IP if known, e.g. 10.0.0.1:9009
    --relay: croc-addr  # Relay address (env CROC_RELAY)
    --relay6: croc-addr  # IPv6 relay address (env CROC_RELAY6)
    --out: directory  # Folder to receive files into (default .)
    --pass: string@none  # Relay password (env CROC_PASS)
    --socks5: string@none  # SOCKS5 proxy (env SOCKS5_PROXY)
    --connect: string@none  # HTTP proxy (env HTTP_PROXY)
    --throttleUpload: string@none  # Throttle the upload speed, e.g. 500k
]

# Send files, folders or text.
@at-most-one [--text --zip]
export extern "croc send" [
    ...files: path  # Files or folders to send
    --zip  # Zip a folder before sending
    --code(-c): string@none  # Code phrase used to connect to the relay
    --hash: string@[xxhash imohash md5]  # Hash algorithm (default xxhash)
    --text(-t): string@none  # Send some text instead of files
    --no-local  # Disable the local relay
    --no-multi  # Disable multiplexing
    --git  # Respect .gitignore and skip ignored files
    --exclude: list<string@none>  # Comma-separated names to exclude
    (
        --qrcode  # Show the receive code as a QR code
        | --qr  # Alias of --qrcode
    )?
    --port: int@none  # Base port for the relay (default 9009)
    --transfers: int@none  # Number of transfer ports (default 4)
    --help(-h)  # Show help
]

# Start your own relay.
export extern "croc relay" [
    --host: string@hosts  # Host of the relay
    --ports: list<int@none>  # Relay ports (default 9009,9010,9011,9012,9013)
    --help(-h)  # Show help
]

# Show the commands, or the help of one command.
@alias [h]
export extern "croc help" [
    command?: string@[send relay help]  # Command to describe
]
