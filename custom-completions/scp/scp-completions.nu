# Completions for OpenSSH's `scp` and `sftp`, written in the completion language.
#
# An operand is a local path, `[user@]host:[path]` or `scp://[user@]host[:port][/path]`: users and
# hosts complete from
# the ssh configuration, `known_hosts` and `/etc/hosts` (see `../ssh/ssh-hosts.nu`), after it the
# path is listed on that host over ssh (never prompting, with the line's `-P`, `-i` and `-F`).
# `-J` takes a list of `[user@]host[:port]` targets and `-o` the typed `Keyword=value` options of ssh.
# Load with `use scp-completions.nu *`.

use ../ssh/ssh-hosts.nu *

# A file to copy: a local path, `[user@]host:[path]` on a remote host, or the same as a URI.
type scp-operand = ssh-remote-path
    | ["scp://" (user: string@ssh-logins.user "@")? host: string@ssh-known-hosts.host (":" port: int@ssh-ports.port)? ("/" (path: string@ssh-remote-paths.path)?)?]
    | path

# Where sftp connects: `[user@]host[:path]`, or the same as a URI.
type sftp-destination = ssh-remote-path
    | [(user: string@ssh-logins.user "@")? host: string@ssh-known-hosts.host]
    | ["sftp://" (user: string@ssh-logins.user "@")? host: string@ssh-known-hosts.host (":" port: int@ssh-ports.port)? ("/" (path: string@ssh-remote-paths.path)?)?]

# An option of the SFTP protocol: `nrequests=N` or `buffer=SIZE`.
type sftp-option = ["nrequests=" count: int] | ["buffer=" size: int (unit: string@[K M G])?]

# Scp shared options
type scp-flags-1 = (
    (
        -4  # Use IPv4 addresses only
        | -6  # Use IPv6 addresses only
    )?
    -A  # Forward the authentication agent
    -C  # Compress the data
    -c: list<string@ssh-ciphers>  # Ciphers to encrypt the transfer with
    -F: path  # ssh configuration file to use
    -i*: ssh-identity  # Identity file to authenticate with
    -J: list<ssh-target>  # Jump hosts to connect through: [user@]host[:port],…
    -l: int  # Bandwidth limit in Kbit/s
    -o*: ssh-option  # ssh option, as Keyword=value
    -P: int  # Port to connect to
    -p  # Preserve modification times, access times and modes
    -r  # Copy directories recursively
    -S: path  # Program to use for the connection
    -X*: sftp-option  # SFTP protocol option: nrequests=N or buffer=SIZE
)

# Copy files between hosts over ssh.
@example "Copy a local file to a remote host" "scp <path_to_local_file> <remote_host>:<path_to_remote_file>"
@example "Use a specific port when connecting to the remote host" "scp -P <port> <path_to_local_file> <remote_host>:<path_to_remote_file>"
@example "Copy a file from a remote host to a local directory" "scp <remote_host>:<path_to_remote_file> <path_to_local_directory>"
@example "Recursively copy the contents of a directory from a remote host to a local directory" "scp -r <remote_host>:<path_to_remote_directory> <path_to_local_directory>"
@example "Copy a file between two remote hosts transferring through the local host" "scp -3 <host1>:<path_to_remote_file> <host2>:<path_to_remote_directory>"
@example "Use a specific username when connecting to the remote host" "scp <path_to_local_file> <remote_username>@<remote_host>:<path_to_remote_directory>"
@example "Use a specific SSH private key for authentication with the remote host" "scp -i <ssh_private_key> <path_to_local_file> <remote_host>:<path_to_remote_file>"
@example "Use a specific proxy when connecting to the remote host" "scp -J <proxy_username>@<proxy_host> <path_to_local_file> <remote_host>:<path_to_remote_file>"
@example "Securely copies files from remote ADDR's PATH to the current-working-directory" "scp ADDR:PATH ./"
@example "Using aliases (not Bash aliases) work with scp(1) as well" "scp ALIAS1:PATH1 ALIAS2:PATH2"
@example "You can use the `-P` flag -- uppercase, unlike ssh(1) -- to determine the PORT, in-case it's non-standard (not 22) or not defined within an alias" "scp -P PORT ADDR:PATH ./"
@example "Copy a file from your local machine to a remote server" "scp <file> <user>@<host>:<dest>"
@example "Copy a file from a remote server to your local machine" "scp <user>@<host>:<src> <dest>"
@example "Scp a file over a SOCKS proxy on localhost and port 9999 (see ssh for tunnel setup)" 'scp -o "ProxyCommand nc -x 127.0.0.1:9999 -X 4 %h %p" <file> <user>@<host>:<dest>'
@example "Scp between two remote servers from the third machine" "scp -3 <user>@<host1>:<src> <user>@<host2>:<dest>"
@example "Copy file from server to local" "scp <username_remote>:<file-to-send-path> <path-to-recieve>"
@example "Copy file from local to server" "scp <file-to-send> <username_remote>:<where-to-put>"
export extern scp [
    (
        -3                           # Copy between two remote hosts through this machine
        | -R                         # Copy between two remote hosts directly
    )?
    ...scp-flags-1
    -B                               # Batch mode: never ask for a password or passphrase
    -D: path                         # Path of the sftp server to run (sftp mode)
    -O                               # Use the legacy SCP protocol instead of SFTP
    (
        -q                           # Quiet mode: no progress meter
        | -v*                        # Verbose mode, repeat for more
    )?
    -T                               # Do not check the file names the server sends
    ...paths: [scp-operand]          # Sources, then the target: a path, or [user@]host:[path]
]

# Transfer files over an ssh connection, interactively.
@example "Connect to a remote server and enter an interactive command mode" "sftp <remote_user>@<remote_host>"
@example "Connect using an alternate port" "sftp -P <remote_port> <remote_user>@<remote_host>"
@example "Connect using a predefined host (in `~/.ssh/config`)" "sftp <host>"
export extern sftp [
    ...scp-flags-1
    -a                               # Continue interrupted transfers
    -B: int                          # Size of the buffer for transfers, in bytes
    -b: path                         # File of commands to run, or - for stdin
    -D: string                       # Server command to run directly
    -f                               # Flush files to disk after transfer
    -N                               # Show the progress meter and warnings
    (
        -q                           # Quiet mode
        | -v*                        # Verbose mode, repeat for more
    )?
    -R: int                          # Requests allowed in flight
    -s: string                       # Subsystem, or sftp server program
    destination: sftp-destination    # [user@]host[:path], or sftp://[user@]host[:port][/path]
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
