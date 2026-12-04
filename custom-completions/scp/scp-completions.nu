# Completions for OpenSSH's `scp` and `sftp`, written in the completion language.
#
# An operand is a local path or `[user@]host:path`: before the colon users and hosts complete from
# the ssh configuration, `known_hosts` and `/etc/hosts` (see `../ssh/ssh-hosts.nu`), after it the
# path is listed on that host over ssh (never prompting, with the line's `-P`, `-i` and `-F`).
# `-J` takes a list of `[user@]host[:port]` targets and `-o` the typed `Keyword=value` options of ssh.
# Load with `use scp-completions.nu *`.

use ../ssh/ssh-hosts.nu *

# A file to copy: a local path, or `[user@]host:path` on a remote host.
type scp-operand = ssh-remote-path | path

# Where sftp connects: `[user@]host[:path]`.
type sftp-destination = ssh-remote-path | ssh-target

# Copy files between hosts over ssh.
export extern scp [
    (
        -3                           # Copy between two remote hosts through this machine
        | -R                         # Copy between two remote hosts directly
    )?
    (
        -4                           # Use IPv4 addresses only
        | -6                         # Use IPv6 addresses only
    )?
    -A                               # Forward the authentication agent
    -B                               # Batch mode: never ask for a password or passphrase
    -C                               # Compress the data
    -c: list<string@ssh-ciphers>     # Ciphers to encrypt the transfer with
    -D: path                         # Path of the sftp server to run (sftp mode)
    -F: path                         # ssh configuration file to use
    -i: string@ssh-identities.file   # Identity file to authenticate with
    -J: list<ssh-target>             # Jump hosts to connect through: [user@]host[:port],…
    -l: int                          # Bandwidth limit in Kbit/s
    (
        -O                           # Use the legacy SCP protocol
        | -s                         # Use the SFTP protocol (the default)
    )?
    -o*: ssh-option                  # ssh option, as Keyword=value
    -P: int                          # Port to connect to
    -p                               # Preserve modification times, access times and modes
    (
        -q                           # Quiet mode: no progress meter
        | -v*                        # Verbose mode, repeat for more
    )?
    -r                               # Copy directories recursively
    -S: path                         # Program to use for the connection
    -T                               # Do not check the file names the server sends
    -X: string@[nrequests= buffer=]  # SFTP protocol option: nrequests=N or buffer=N
    ...paths: [scp-operand]          # Sources, then the target: a path, or [user@]host:path
]

# Transfer files over an ssh connection, interactively.
export extern sftp [
    (
        -4                           # Use IPv4 addresses only
        | -6                         # Use IPv6 addresses only
    )?
    -A                               # Forward the authentication agent
    -a                               # Continue interrupted transfers
    -B: int                          # Size of the buffer for transfers, in bytes
    -b: path                         # File of commands to run, or - for stdin
    -C                               # Compress the data
    -c: list<string@ssh-ciphers>     # Ciphers to encrypt the transfer with
    -D: string                       # Server command to run directly
    -F: path                         # ssh configuration file to use
    -f                               # Flush files to disk after transfer
    -i: string@ssh-identities.file   # Identity file to authenticate with
    -J: list<ssh-target>             # Jump hosts to connect through: [user@]host[:port],…
    -l: int                          # Bandwidth limit in Kbit/s
    -N                               # Show the progress meter and warnings
    -o*: ssh-option                  # ssh option, as Keyword=value
    -P: int                          # Port to connect to
    -p                               # Preserve modification times, access times and modes
    (
        -q                           # Quiet mode
        | -v*                        # Verbose mode, repeat for more
    )?
    -R: int                          # Requests allowed in flight
    -r                               # Copy directories recursively
    -S: path                         # Program to use for the connection
    -s: string                       # Subsystem, or sftp server program
    -X: string@[nrequests= buffer=]  # SFTP protocol option: nrequests=N or buffer=N
    destination: sftp-destination    # [user@]host[:path]
]
