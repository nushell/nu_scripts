# Completions for croc, a tool to send files between computers, in the completion language.
# Load with `use croc-completions.nu *`.

# A relay or sender address: host, then an optional port.
type croc-addr = [host: string@hosts (":" port: int@[9009])?]

# The units of an upload speed, in either case.
const CROC_RATE_UNITS = {options: {case_sensitive: false}, completions: {
    k: "Kilobytes per second"
    m: "Megabytes per second"
    g: "Gigabytes per second"
}}

# An upload speed, as `500k` or `2M`.
type croc-rate = [rate: int (unit: string@$CROC_RATE_UNITS)?]

# Help or version instead of a transfer.
@example "Receive a file or directory on receiving machine" "croc <passphrase>"
@example "Send and connect over a custom relay" "croc --relay <ip_to_relay> send <path_to_file_or_directory>"
@example "Receive and connect over a custom relay" "croc --relay <ip_to_relay> <passphrase>"
@example "Display parameters and options for a croc command" "croc <send_relay> --help"
export extern croc [
  (
      --help(-h)  # Show help
    | --version(-v)  # Print the version
  )
]

# Global options come before the subcommand; a bare code receives a transfer.
export extern croc [
    code?: string  # Code to receive with, in place of a subcommand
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
    --multicast: string  # Multicast address for local discovery
    --curve: string@[p521 p256 p384 siec]  # Encryption curve (default p256)
    --ip: croc-addr  # Sender IP if known, e.g. 10.0.0.1:9009
    --relay: croc-addr  # Relay address (env CROC_RELAY)
    --relay6: croc-addr  # IPv6 relay address (env CROC_RELAY6)
    --out: directory  # Folder to receive files into (default .)
    --pass: string  # Relay password (env CROC_PASS)
    --socks5: string  # SOCKS5 proxy (env SOCKS5_PROXY)
    --connect: string  # HTTP proxy (env HTTP_PROXY)
    --throttleUpload: croc-rate  # Throttle the upload speed, e.g. 500k
]

# Send files, folders or text.
@at-most-one [--text --zip]
@example "Send a file or directory" "croc send <path_to_file_or_directory>"
@example "Send a file or directory with a specific passphrase" "croc send -c <passphrase> <path_to_file_or_directory>"
export extern "croc send" [
    ...files: path  # Files or folders to send
    --zip  # Zip a folder before sending
    --code(-c): string  # Code phrase used to connect to the relay
    --hash: string@[xxhash imohash md5]  # Hash algorithm (default xxhash)
    --text(-t): string  # Send some text instead of files
    --no-local  # Disable the local relay
    --no-multi  # Disable multiplexing
    --git  # Respect .gitignore and skip ignored files
    --exclude: list<string>  # Comma-separated names to exclude
    --qrcode(--qr)  # Show the receive code as a QR code
    --port: int  # Base port for the relay (default 9009)
    --transfers: int  # Number of transfer ports (default 4)
    --help(-h)  # Show help
]

# Start your own relay.
export extern "croc relay" [
    --host: string@hosts  # Host of the relay
    --ports: list<int>  # Relay ports (default 9009,9010,9011,9012,9013)
    --help(-h)  # Show help
]

# Show the commands, or the help of one command.
export extern "croc help(h)" [
    command?: string@[send relay help]  # Command to describe
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
