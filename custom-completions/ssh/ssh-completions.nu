# Completions for OpenSSH's `ssh`, written in the completion language.
#
# The destination is typed `[user@]host[:port]`: users and hosts come from the ssh configuration,
# `known_hosts` and `/etc/hosts`, and the port narrows to the host before it. `-J` takes a list of
# such targets, `-o` reads `Keyword=value` with each keyword's own values (`ProxyJump=` completes
# targets, `IdentityFile=` keys, `Ciphers=` this ssh's ciphers), forwardings are typed, and the
# remote command completes on the remote host once a completion world is admitted for it
# (`completion admit`). `-F file` reaches every provider. Load with `use ssh-completions.nu *`.

use ssh-hosts.nu *

# The hosts ssh knows, one row each: `name` and the `address` (`[user@]hostname[:port]`) its
# configuration gives it, or where it is known from. Reads only the ssh configuration,
# `known_hosts` and `/etc/hosts`.
@example "Look up a host's address from ssh config" { ssh-hosts | where name == myserver | get address.0 }
export def ssh-hosts []: nothing -> table<name: string, address: string> {
    ssh-known-hosts | rename name address
}

# ssh's options that take a value, and those of them that decide how a connection is made.
const SSH_VALUED = 'BbcDEeFIiJLlmOoPpQRSWw'
const SSH_CONNECTION = 'piJoFl'

# The words of the last command of `buffer`, each with the byte offset it starts at, plus an empty
# one where the cursor is in a slot not typed yet.
def command-words [buffer: string]: nothing -> list<record<text: string, start: int>> {
    let end = $buffer | str length
    mut words = []
    mut position = 0
    loop {
        let found = $buffer
        | str substring $position..
        | parse --regex '^(?<gap>\s*)(?<text>(?:[^\s\x27"|;]|\x27[^\x27]*\x27?|"(?:[^"\\]|\\.)*"?)+|[|;])'
        if ($found | is-empty) { break }
        let gap = $found.0.gap | str length
        let text = $found.0.text
        $words = if $text in ['|' ';'] { [] } else { $words ++ [{text: $text, start: ($position + $gap)}] }
        $position = $position + $gap + ($text | str length)
    }
    if $position < $end or ($words | is-empty) { $words ++ [{text: '', start: $end}] } else { $words }
}

# Where the remote command starts among the words after `ssh` (the last being the one the cursor
# is in), the host, and the connection options; null unless the cursor is in the remote command.
def remote-command-at [words: list<record<text: string, start: int>>]: nothing -> any {
    mut host: any = null
    mut options = []
    mut pending = ''
    mut literal = false
    let last = ($words | length) - 1
    for index in 0..<($words | length) {
        let text = $words | get $index | get text
        if $pending != '' {
            if ($SSH_CONNECTION | str contains $pending) { $options = $options ++ [$"-($pending)" $text] }
            $pending = ''
        } else if not $literal and $text == '--' {
            $literal = true
        } else if not $literal and ($text | str starts-with '-') and ($text | str length) > 1 {
            let flags = $text | split chars | skip 1
            for position in 0..<($flags | length) {
                let flag = $flags | get $position
                if ($SSH_VALUED | str contains $flag) {
                    let value = $flags | skip ($position + 1) | str join
                    if $value == '' { $pending = $flag } else if ($SSH_CONNECTION | str contains $flag) { $options = $options ++ [$"-($flag)" $value] }
                    break
                }
            }
        } else if $host == null {
            $host = $text
        } else {
            return {command: $index, host: $host, options: $options}
        }
        if $index == $last { return null }
    }
    null
}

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

# The remote command when no completion world is admitted for the host: the rest of the line
# completes as a command line of its own, with the host's commands (`compgen -c`, or its PATH) and
# files, listed over ssh.
def ssh-remote [buffer: string] {
    let words = command-words $buffer
    if ($words | is-empty) or (($words | first).text | str replace --regex '^\^' '') != 'ssh' { return null }
    let at = remote-command-at ($words | skip 1)
    if $at == null { return null }
    let host = $at.host
    let options = $at.options
    {delegate: {
        from: ($words | get ($at.command + 1) | get start)
        paths: {|dir| remote-lines $host $options $"ls -1Ap -- (remote-dir $dir) 2>/dev/null" }
        commands: {|| remote-lines $host $options "bash -c 'compgen -c' 2>/dev/null || sh -c 'IFS=:; for d in $PATH; do ls -1 \"$d\"; done' 2>/dev/null" }
    }}
}

const ssh_control_commands = [
    [value description];
    [check "Check that the master process is running"]
    [forward "Request forwardings without a command"]
    [cancel "Cancel forwardings"]
    [proxy "Connect to a running master in proxy mode"]
    [exit "Ask the master to exit"]
    [stop "Ask the master to stop accepting connections"]
]

# A forwarding: `[bind_address:]port:host:hostport`.
type ssh-forward = [(bind: string ":")? port: int ":" host: string@ssh-known-hosts.host ":" hostport: int]

# A dynamic (SOCKS) forwarding: `[bind_address:]port`.
type ssh-dynamic-forward = [(bind: string ":")? port: int]

# Where `-W` forwards stdin and stdout: `host:port`.
type ssh-stdio-forward = [host: string@ssh-known-hosts.host ":" port: int]

# A private key: one ssh knows of, or any file.
type ssh-identity = string@ssh-identities.file | path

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
    -R*: ssh-forward                         # Forward a remote port: [bind_address:]port:host:hostport
    -S: path                                 # Socket of a shared connection, or none
    -s                                       # Request a subsystem on the remote machine
    (
        -T                                   # Do not allocate a pseudo-terminal
        | -t*                                # Force a pseudo-terminal (-tt: even without a local tty)
    )?
    -W: ssh-stdio-forward                    # Forward stdin and stdout to host:port
    -w: string                               # Forward a tun device: local_tun[:remote_tun]
    (
        -X                                   # Forward X11 connections
        | -x                                 # Do not forward X11 connections
        | -Y                                 # Forward X11 connections as trusted
    )?
    -y                                       # Send logs to syslog
    destination: ssh-target                  # [user@]host[:port]
    ...command: string@(remote destination)  # Command to run on the remote machine
]

# Print the version, or the algorithms of a kind.
export extern ssh [
    (
        -V                        # Show the version and exit
        | -Q: string@ssh-queries  # List the supported algorithms of a kind and exit
    )
]
