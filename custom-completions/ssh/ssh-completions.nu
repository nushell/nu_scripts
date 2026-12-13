# Completions for OpenSSH's `ssh`, written in the completion language.
#
# The destination is typed `[user@]host`, or `ssh://[user@]host[:port]`: users and hosts come from
# the ssh configuration, `known_hosts` and `/etc/hosts`, and the port narrows to the host before
# it. `-J` takes a list of
# such targets, `-o` reads `Keyword=value` with each keyword's own values (`ProxyJump=` completes
# targets, `IdentityFile=` keys, `Ciphers=` this ssh's ciphers), forwardings are typed, and the
# remote command completes on the remote host, over ssh. `-F file` reaches every provider. Load
# with `use ssh-completions.nu *`.

use ssh-hosts.nu *

# The hosts ssh knows, one row each: `name` and the `address` (`[user@]hostname[:port]`) its
# configuration gives it, or where it is known from. Reads only the ssh configuration,
# `known_hosts` and `/etc/hosts`.
@example "Look up a host's address from ssh config" { ssh-hosts | where name == myserver | get address.0 }
export def ssh-hosts []: nothing -> table<name: string, address: string> {
    ssh-known-hosts | rename name address
}

# The options of a line that decide how ssh connects, which a listing on the host repeats.
const SSH_CONNECTION = [p i J o F l]

# Run `script` on `host` over ssh without ever prompting (BatchMode, a 3 s timeout); its lines, or
# nothing on any failure.
def remote-lines [host: string, options: list<string>, script: string]: nothing -> list<string> {
    try {
        let out = ^ssh -n -o BatchMode=yes -o ConnectTimeout=3 ...$options $host -- $script | complete
        if $out.exit_code != 0 { [] } else { $out.stdout | lines | where $it != '' | uniq }
    } catch { [] }
}

# A directory as the remote shell reads it: quoted, a leading `~` left bare so it expands there.
def remote-dir [dir: string]: nothing -> string {
    let quote = {|text| "'" + ($text | str replace --all "'" "'\\''") + "'" }
    if $dir == '~' { '~' } else if ($dir | str starts-with '~/') { '~/' + (do $quote ($dir | str substring 2..)) } else { do $quote $dir }
}

# The remote command when no completion world is admitted for the host: once the destination is
# typed, the rest of the line completes as a command line of its own, with the host's commands
# (`compgen -c`, or its PATH) and files, listed over ssh with the line's connection options. As
# `ssh` of `std/completions` does.
def ssh-remote [place: record] {
    let given = $place.arguments? | default {}
    if $place.kind != positional or $given.destination? == null { return null }
    let host = $given.destination
    let options = $given
    | transpose option value
    | where option in $SSH_CONNECTION
    | each {|it| [$it.value] | flatten | each {|value| [$"-($it.option)" $value] } | flatten }
    | flatten
    {delegate: {
        from: command
        paths: {|dir| remote-lines $host $options $"ls -1Ap -- (remote-dir $dir) 2>/dev/null" }
        commands: {|| remote-lines $host $options "bash -c 'compgen -c' 2>/dev/null || sh -c 'IFS=:; for d in $PATH; do ls -1 \"$d\"; done' 2>/dev/null" }
    }}
}

const ssh_control_commands = {
    check: "Check that the master process is running"
    conninfo: "Show information about the master connection"
    channels: "Show the open channels of the master"
    forward: "Request forwardings without a command"
    cancel: "Cancel forwardings"
    proxy: "Connect to a running master in proxy mode"
    exit: "Ask the master to exit"
    stop: "Ask the master to stop accepting connections"
}

# Print the version, or the algorithms of a kind.
@example "Connect to a remote server" "ssh <username>@<remote_host>"
@example "Connect to a remote server with a specific identity (private key)" "ssh <username>@<remote_host> -i <path_to_key_file>"
@example "Connect to a remote server with IP `10.0.0.1` and using a specific port (Note: `10.0.0.1` can be shortened to `10.1`)" "ssh <username>@10.0.0.1 -p <2222>"
@example "Run a command on a remote server with a tty allocation allowing interaction with the remote command" "ssh <username>@<remote_host> -t <command> <command_arguments>"
@example "SSH tunneling: Use Dynamic port forwarding (SOCKS proxy on `localhost:1080`)" "ssh <username>@<remote_host> -D 1080"
@example "SSH tunneling: Forward a specific port (`localhost:9999` to `example.org:80`) along with disabling pseudo-Tty allocation and executioN of remote commands" "ssh <username>@<remote_host> -L 9999:example.org:80 -N -T"
@example "SSH Jumping: Connect through a jumphost to a remote server (Multiple jump hops may be specified separated by comma characters)" "ssh <username>@<remote_host> -J <username>@<jump_host>"
@example "SSH in via PEM file, which normally needs 0600 permissions" "ssh -i /path/to/file.pem user@example.com"
@example "Connect through a non-standard port" "ssh -p 2222 user@example.com"
@example "Connect and forward the authentication agent" "ssh -A user@example.com"
@example "Execute a command on a remote server" "ssh -t user@example.com 'the-remote-command'"
@example "Tunnel an X session over SSH, via X11 Forwarding" "ssh -X user@example.com"
@example "Redirect traffic with a tunnel between local host (port 8080) and a remote host (remote.example.com:5000) through a proxy (personal.server.com)" "ssh -f -L 8080:remote.example.com:5000 user@personal.server.com -N"
@example "Launch a specific X application over SSH" "ssh -X -t user@example.com 'chromium-browser'"
@example "Create a SOCKS proxy on localhost and port 9999" "ssh -D 9999 user@example.com"
@example "Connect to server, but allow for X11 forwarding, while also using Gzip compression (can be much faster; YMMV), and using the `blowfish` encryption" "ssh -XCc blowfish user@example.com"
@example "Copy files and directories, via SSH, from remote host to the current working directory, with Gzip compression" "ssh user@example.com 'tar -C /var/www/Shared/ zcf - asset1 asset2' | tar zxf -"
@example "Explicitly specify a key for connection" "ssh -i some_id_rsa -o IdentitiesOnly=yes them@there:/path/"
@example "Temporarily disable `pubkey` authentication for this instance" "ssh -o PubkeyAuthentication=no username@hostname.com"
@example "Ssh via pem file (which normally needs 0600 permissions)" "ssh -i <pemfile> <user>@<host>"
@example "Connect on a non-standard port" "ssh -p <port> <user>@<host>"
@example "Connect and forward the authentication agent" "ssh -A <user>@<host>"
@example "Execute a command on a remote server" "ssh -t <user>@<host> 'the-remote-command'"
@example "Connect to a host with a specific key exchange algorithm: Full list of available algorithms : man ssh_config" "ssh -oKeXAlgorithms=+diffie-hellman-group-exchange-sha1 <user>@<server>"
@example "Tunnel an x session over SSH" "ssh -X <user>@<host>"
@example "Launch a specific x application over SSH" "ssh -X -t <user>@<host> 'chromium-browser'"
@example "Create a SOCKS proxy on localhost and <port>" "ssh -qND <port> <user>@<host>"
@example "Tunnel an ssh session over the SOCKS proxy on localhost and port 9999" 'ssh -o "ProxyCommand nc -x 127.0.0.1:9999 -X 4 %h %p" <user>@<host>'
@example '-X use an xsession, -C compress data, "-c blowfish" use the encryption blowfish' "ssh <user>@<host> -C -c blowfish -X"
@example "Copy files and folders through ssh from remote host to pwd with tar.gz compression when there is no rsync command available" 'ssh <user>@<host> "cd /var/www/Shared/; tar zcf - asset1 asset2" | tar zxf -'
@example "Access via ssh" "ssh <username_remote>"
export extern ssh [
    (
        -V                        # Show the version and exit
        | -Q: string@ssh-queries  # List the supported algorithms of a kind and exit
    )
]

# Log in to a remote machine, or run a command on it. The remote command completes in the
# completion world admitted for the host, or else over ssh (`ssh-remote`).
@complete ssh-remote
export extern ssh [
    (
        -4                                   # Use IPv4 addresses only
        | -6                                 # Use IPv6 addresses only
    )?
    (
        -A                                   # Forward the authentication agent connection
        | -a                                 # Do not forward the authentication agent
    )?
    -B: string                               # Bind to the address of this interface
    -b: string                               # Local address to connect from
    -C                                       # Compress all data
    -c: list<string@ssh-ciphers>             # Ciphers to encrypt the session with, in order of preference
    -D*: ssh-dynamic-forward                 # Dynamic forwarding as a SOCKS proxy: [bind_address:]port
    -E: path                                 # Append debug logs to this file
    -e: string@[none "~"]                    # Escape character, or none
    -F: path                                 # Configuration file to use
    -f                                       # Go to the background before running the command
    -G                                       # Print the configuration for the host and exit
    -g                                       # Let remote hosts use local forwarded ports
    -I: path                                 # PKCS#11 provider library
    -i*: ssh-identity                        # Identity file to authenticate with
    -J: list<ssh-target>                     # Jump hosts to connect through: [user@]host[:port],…
    (
        -K                                   # Authenticate with GSSAPI and forward credentials
        | -k                                 # Do not forward GSSAPI credentials
    )?
    -L*: ssh-forward                         # Forward a local port: [bind_address:]port:host:hostport
    -l: string@ssh-logins.user               # User to log in as
    -M*                                      # Be the master of a shared connection (-MM: ask first)
    -m: list<string@ssh-macs>                # Message authentication codes, in order of preference
    -N                                       # Do not run a command
    -n                                       # Read no input from stdin
    -O: string@$ssh_control_commands         # Control a running master process
    -o*: ssh-option                          # Set an option as in ssh_config: Keyword=value
    -P: string                               # Tag to select configuration with (Match tag)
    -p: int                                  # Port to connect to
    (
        -q                                   # Quiet mode
        | -v*                                # Verbose mode, repeat for more
    )?
    -R*: ssh-remote-forward                  # Forward a remote port: [bind_address:]port[:host:hostport]
    -S: path                                 # Socket of a shared connection, or none
    -s                                       # Request a subsystem on the remote machine
    (
        -T                                   # Do not allocate a pseudo-terminal
        | -t*                                # Force a pseudo-terminal (-tt: even without a local tty)
    )?
    -W: ssh-stdio-forward                    # Forward stdin and stdout to host:port
    -w: ssh-tun                              # Forward a tun device: local_tun[:remote_tun]
    (
        -X                                   # Forward X11 connections
        | -x                                 # Do not forward X11 connections
        | -Y                                 # Forward X11 connections as trusted
    )?
    -y                                       # Send logs to syslog
    -Z                                       # List the keys that would be tried, in order, and exit
    destination: ssh-destination             # [user@]host, or ssh://[user@]host[:port]
    ...command: string@(remote destination)  # Command to run on the remote machine
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
