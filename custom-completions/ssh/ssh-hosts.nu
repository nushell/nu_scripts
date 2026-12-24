# What the `ssh`, `scp`, `sftp` and `rsync` completions know about hosts: the providers and types
# they share. Loaded by those completions; there is nothing here to `use` by itself.
#
# Hosts, users, ports and keys come from `~/.ssh/config` and `/etc/ssh/ssh_config` (with their
# `Include`s), the `known_hosts` files ssh reads, and `/etc/hosts`. Every file is read with `open`
# or `glob`, which completion traces, so the rows are kept until one of those files changes. A
# provider bound to `-F` reads that configuration instead.

# Settings kept per block of `ssh_config`, where the first one read wins, as it does for ssh.
const SINGLE = [hostname user port proxyjump userknownhostsfile globalknownhostsfile hostkeyalias forwardagent proxycommand]
# Settings kept per block that may be given more than once.
const MULTIPLE = [identityfile localforward remoteforward dynamicforward]

# The words of a line of `ssh_config`: split at spaces, a quoted word kept whole.
def words []: string -> list<string> {
    let line = $in
    if '"' not-in $line { return ($line | split row --regex '\s+' | where $it != '') }
    $line | parse --regex '"(?<quoted>[^"]*)"|(?<bare>\S+)' | each {|word| if ($word.bare | is-empty) { $word.quoted } else { $word.bare } }
}

# The files an `Include` names: `~` is the home directory, a relative path is relative to `base`,
# and the globs expand.
def include-files [spec: string, base: string]: nothing -> list<string> {
    let full = if ($spec | str starts-with '~') { $spec | path expand --no-symlink } else if ($spec | str starts-with '/') { $spec } else { $base | path join $spec }
    if $full =~ '[*?\[]' {
        try { glob --no-dir $full | sort } catch { [] }
    } else if ($full | path exists) { [$full] } else { [] }
}

# The `Host` blocks of an `ssh_config` file, `{patterns, set}`, with its `Include`s read where they
# stand. The settings before the first `Host` belong to the block `within`, which an include inside
# a block inherits. A `Match` block applies to nothing: whether it matches depends on the
# connection, which is not made.
def read-config [file: string, base: string, within: list<string>, depth: int]: nothing -> list<record> {
    if $depth > 8 or not ($file | path exists) { return [] }
    let rows = try {
        open --raw $file | into string | parse --regex '(?m)^[ \t]*(?<key>[A-Za-z0-9]+)(?:[ \t]*=[ \t]*|[ \t]+)(?<value>.*?)[ \t\r]*(?:[ \t]#.*)?$'
    } catch { return [] }
    mut blocks = []
    mut patterns = $within
    mut set = {}
    mut included = []
    for row in $rows {
        let key = $row.key | str lowercase
        let value = $row.value
        if $key == 'host' or $key == 'match' {
            $blocks = $blocks ++ [{patterns: $patterns, set: $set}] ++ $included
            $patterns = if $key == 'host' { $value | words } else { [] }
            $set = {}
            $included = []
        } else if $key == 'include' {
            for spec in ($value | words) {
                for path in (include-files $spec $base) {
                    $included = $included ++ (read-config $path $base $patterns ($depth + 1))
                }
            }
        } else if $key in $SINGLE {
            if $key not-in ($set | columns) { $set = $set | insert $key $value }
        } else if $key in $MULTIPLE {
            $set = $set | upsert $key (($set | get --optional $key | default []) ++ [$value])
        }
    }
    $blocks ++ [{patterns: $patterns, set: $set}] ++ $included
}

# The blocks of the user's and the system's configuration in the order ssh reads them, or of the
# file given with `ssh -F`, which stands in for both.
def read-configs [config?: any]: nothing -> list<record> {
    let user = '~/.ssh' | path expand --no-symlink
    if $config != null {
        read-config ($config | path expand) $user ['*'] 0
    } else {
        (read-config ($user | path join config) $user ['*'] 0) ++ (read-config /etc/ssh/ssh_config /etc/ssh ['*'] 0)
    }
}

# Whether an `ssh_config` pattern holds a wildcard or a negation, so it names no one host.
def is-pattern [pattern: string]: nothing -> bool {
    $pattern =~ '[*?!]'
}

# Whether `name` matches a pattern with `*` and `?`, ignoring case.
def glob-match [pattern: string, name: string]: nothing -> bool {
    if $pattern == '*' { return true }
    if not ($pattern | str contains '*') and not ($pattern | str contains '?') { return (($pattern | str lowercase) == ($name | str lowercase)) }
    let regex = '(?i)^' + ($pattern | str replace --all --regex '[.+^$(){}|\[\]\\]' '\$0' | str replace --all '*' '.*' | str replace --all '?' '.') + '$'
    $name =~ $regex
}

# Whether a block with these patterns applies to `name`: one pattern matches and no negated one does.
def applies [patterns: list<string>, name: string]: nothing -> bool {
    mut matched = false
    for pattern in $patterns {
        if ($pattern | str starts-with '!') {
            if (glob-match ($pattern | str substring 1..) $name) { return false }
        } else if not $matched and (glob-match $pattern $name) {
            $matched = true
        }
    }
    $matched
}

# Every setting the blocks that apply to `name` give it, the first value read winning.
def host-settings [blocks: list<record>, name: string]: nothing -> record {
    $blocks
    | where {|block| applies $block.patterns $name }
    | each {|block| $block.set }
    | reduce --fold {} {|set, merged| $set | merge $merged }
}

# `[user@]hostname[:port]`: what a host's configuration says that its name does not.
def describe-host [name: string, settings: record]: nothing -> string {
    let user = $settings.user? | default '' | if $in == '' { '' } else { $in + '@' }
    let hostname = $settings.hostname? | default $name | str replace --all '%h' $name
    let port = $settings.port? | default '' | if $in in ['' '22'] { '' } else { ':' + $in }
    if $user == '' and $port == '' and $hostname == $name { 'ssh config' } else { $user + $hostname + $port }
}

# The hosts named by the configuration: every name on a `Host` line that is not a pattern, with
# the user, host name and port every block that applies gives it.
def configured-hosts [blocks: list<record>]: nothing -> list<record> {
    $blocks
    | each {|block| $block.patterns | where {|pattern| not (is-pattern $pattern) } }
    | flatten
    | each {|name| {name: $name, key: ($name | str lowercase)} }
    | uniq-by key
    | get --optional name
    | default []
    | each {|name|
        let settings = host-settings $blocks $name
        {host: $name, description: (describe-host $name $settings), port: ($settings.port? | default '')}
    }
}

# The `known_hosts` files ssh reads: the defaults and those the configuration names.
def known-hosts-files [blocks: list<record>]: nothing -> list<string> {
    let named = $blocks | each {|block| [($block.set.userknownhostsfile? | default ''), ($block.set.globalknownhostsfile? | default '')] } | flatten | each { words } | flatten | where $it != 'none'
    ['~/.ssh/known_hosts' '~/.ssh/known_hosts2' '/etc/ssh/ssh_known_hosts' '/etc/ssh/ssh_known_hosts2'] ++ $named
    | each {|file| $file | path expand --no-symlink }
    | uniq
}

# The names `known_hosts` files hold, with the port of a `[host]:port` entry. Hashed entries
# (`|1|...`), wildcards and negations name nothing to complete.
def known-hosts [files: list<string>]: nothing -> list<record> {
    $files
    | each {|file|
        if not ($file | path exists) { return [] }
        try { open --raw $file | into string | parse --regex '(?m)^(?:@(?:cert-authority|revoked)[ \t]+)?(?<hosts>[^\s|#@!*?][^\s]*)[ \t]' } catch { [] }
    }
    | flatten
    | get --optional hosts
    | default []
    | each { split row ',' }
    | flatten
    | where {|host| not ($host | str starts-with '!') and not (is-pattern $host) }
    | each {|host|
        let bracketed = $host | parse --regex '^\[(?<name>[^\]]+)\]:(?<port>\d+)$'
        if ($bracketed | is-empty) {
            {host: $host, description: 'known_hosts', port: ''}
        } else {
            {host: $bracketed.0.name, description: $"known_hosts, port ($bracketed.0.port)", port: $bracketed.0.port}
        }
    }
}

# The names `/etc/hosts` gives, described by their address.
def etc-hosts []: nothing -> list<record> {
    if not ('/etc/hosts' | path exists) { return [] }
    open --raw /etc/hosts | into string | parse --regex '(?m)^[ \t]*(?<address>[0-9a-fA-F:.]+)[ \t]+(?<names>[^#\r\n]+)'
    | each {|row| $row.names | split row --regex '\s+' | where $it != '' | each {|name| {host: $name, description: $"/etc/hosts ($row.address)", port: ''} } }
    | flatten
    | where {|host| not ($host.host | str starts-with 'ip6-') and $host.host != broadcasthost }
}

# Every host with where it comes from and its port (if not 22): the configuration's first, then
# `known_hosts`, then `/etc/hosts`.
def host-rows [config?: any]: nothing -> list<record> {
    let blocks = read-configs $config
    configured-hosts $blocks
    | append (known-hosts (known-hosts-files $blocks))
    | append (etc-hosts)
}

# Hosts ssh can connect to, described by the `[user@]hostname[:port]` the configuration gives them
# or where they are known from.
@refresh --watch [~/.ssh/config ~/.ssh/known_hosts /etc/ssh/ssh_config /etc/hosts]
export def ssh-known-hosts [
    --config(-F): path  # The configuration of `ssh -F`
]: nothing -> table<host: string, description: string> {
    host-rows $config | insert key {|row| $row.host | str lowercase } | uniq-by key | select host description
}

# The port ssh uses for each host where it is not 22: its `Port`, or the one known_hosts noted.
@refresh --watch [~/.ssh/config ~/.ssh/known_hosts /etc/ssh/ssh_config /etc/hosts]
export def ssh-ports [
    --config(-F): path  # The configuration of `ssh -F`
]: nothing -> table<host: string, port: int, description: string> {
    host-rows $config
    | where port != '' and port != '22'
    | uniq-by host port
    | each {|row| {host: $row.host, port: ($row.port | into int), description: $"port of ($row.host)"} }
}

# Login names: those the configuration names, and the current user.
@refresh --watch [~/.ssh/config ~/.ssh/known_hosts /etc/ssh/ssh_config /etc/hosts]
export def ssh-logins [
    --config(-F): path  # The configuration of `ssh -F`
]: nothing -> table<user: string, description: string> {
    let current = $env.USER? | default $env.USERNAME? | default ''
    let configured = read-configs $config
    | where {|block| $block.patterns != [] and ($block.set.user? | default '') != '' }
    | each {|block| {user: $block.set.user, description: $"User of ($block.patterns | str join ' ')"} }
    [{user: $current, description: 'Current user'}] ++ $configured | where user != '' | uniq-by user
}

# Private keys: the configuration's `IdentityFile`s and the keys in `~/.ssh` (`id_*`, or any file
# with a `.pub` beside it). A key group or others may read is described as one ssh refuses.
@refresh --watch [~/.ssh/config]
export def ssh-identities [
    --config(-F): path  # The configuration of `ssh -F`
]: nothing -> table<file: string, description: string> {
    let dir = '~/.ssh' | path expand --no-symlink
    let configured = read-configs $config
    | each {|block| $block.set.identityfile? | default [] }
    | flatten
    | where $it != 'none'
    | each {|file| $file | str replace --all '%d' '~' | path expand --no-symlink }
    let names = try { glob --no-dir ($dir | path join '*') | path basename } catch { [] }
    let keys = $names
    | where {|name| not ($name | str ends-with '.pub') and (($name | str starts-with 'id_') or $"($name).pub" in $names) }
    | each {|name| $dir | path join $name }
    $configured ++ $keys
    | uniq
    | where {|file| $file | path exists }
    | each {|file|
        let mode = try { %ls -l $file | get 0.mode } catch { '' }
        let open_to_others = ($mode | str substring 3..) =~ '[rwx]'
        let kind = try { open --raw $"($file).pub" | split row ' ' | first } catch { 'private key' }
        {
            file: ($file | str replace $dir '~/.ssh')
            description: (if $open_to_others { $"($kind), readable by others: ssh refuses it \(chmod 600\)" } else { $kind })
        }
    }
}

# What `ssh -Q KIND` lists, or nothing.
def ssh-query [kind: string]: nothing -> list<string> {
    try {
        let out = ^ssh -Q $kind | complete
        if $out.exit_code != 0 { [] } else { $out.stdout | lines | where $it != '' }
    } catch { [] }
}

# The ciphers this ssh supports.
@refresh once
export def ssh-ciphers []: nothing -> table<value: string, description: string> {
    ssh-query cipher | each {|c| {value: $c, description: 'cipher'} }
}

# The message authentication codes this ssh supports.
@refresh once
export def ssh-macs []: nothing -> table<value: string, description: string> {
    ssh-query mac | each {|c| {value: $c, description: 'MAC'} }
}

# The key exchange algorithms this ssh supports.
@refresh once
export def ssh-kex []: nothing -> table<value: string, description: string> {
    ssh-query kex | each {|c| {value: $c, description: 'key exchange'} }
}

# The key and signature algorithms this ssh supports.
@refresh once
export def ssh-key-types []: nothing -> table<value: string, description: string> {
    ssh-query key | each {|c| {value: $c, description: 'key type'} }
}

# The kinds `ssh -Q` lists.
@refresh once
export def ssh-queries []: nothing -> table<value: string, description: string> {
    let known = [cipher cipher-auth compression kex key key-ca-sign key-cert key-plain key-sig mac protocol-version sig]
    (ssh-query help) ++ $known | uniq | each {|k| {value: $k, description: $"List the supported ($k) algorithms"} }
}

# `text` as one word of a POSIX shell: in single quotes, a quote in it written `'\''`.
def posix-quote [text: string]: nothing -> string {
    "'" + ($text | str replace --all "'" "'\\''") + "'"
}

# The entries of the directory part of the path being typed on `host`, listed over ssh, with
# directories ending in `/`. ssh never asks anything (`BatchMode`) and gives up on a host that does
# not answer in three seconds; any failure is no rows.
@refresh 30sec
export def ssh-remote-paths [
    host: string          # The host whose files to list
    token: record         # The path typed so far
    user?: string         # The login name of the destination
    --port(-p): int       # The port of `ssh -p`
    -P: int               # The port of `scp -P` and `sftp -P`
    --config(-F): path    # The configuration of `-F`
    --identity(-i): path  # The identity file of `-i`
]: nothing -> table<path: string, description: string> {
    let typed = $token.text | str replace --regex '^[^:]*:' ''
    let dir = if ($typed | str contains '/') { $typed | str replace --regex '[^/]*$' '' } else { '' }
    let options = [
        ...(if $port != null { [-p ($port | into string)] } else if $P != null { [-p ($P | into string)] } else { [] })
        ...(if $config != null { [-F $config] } else { [] })
        ...(if $identity != null { [-i $identity] } else { [] })
    ]
    let destination = if $user != null and $user != '' { $"($user)@($host)" } else { $host }
    let enter = if $dir == '' { '' } else if ($dir | str starts-with '~/') { $"cd -- ~/(posix-quote ($dir | str substring 2..)) || exit 1; " } else { $"cd -- (posix-quote $dir) || exit 1; " }
    let script = $enter + 'for f in * .[!.]* ..?*; do if [ -d "$f" ]; then echo "$f/"; elif [ -e "$f" ] || [ -L "$f" ]; then echo "$f"; fi; done; true'
    try {
        let out = ^ssh -n -o BatchMode=yes -o ConnectTimeout=3 ...$options $destination -- $"sh -c (posix-quote $script)" | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout | lines | where $it != '' | each {|entry|
            {path: $"($dir)($entry)", description: (if ($entry | str ends-with '/') { $"directory on ($host)" } else { $"file on ($host)" })}
        }
        | where {|row| $row.path | str starts-with $typed }
    } catch { [] }
}

# Where ssh connects, as `-J` and `ProxyJump` write a hop: `[user@]host[:port]`, or the same as an
# `ssh://` URI. The port narrows to the host written before it.
export type ssh-target = [("ssh://")? (user: string@ssh-logins.user "@")? host: string@ssh-known-hosts.host (":" port: int@ssh-ports.port)?]

# The destination of ssh: `[user@]host`, or `ssh://[user@]host[:port]`; a port is written only in
# the URI (or with `-p`).
export type ssh-destination = [(user: string@ssh-logins.user "@")? host: string@ssh-known-hosts.host]
    | ["ssh://" (user: string@ssh-logins.user "@")? host: string@ssh-known-hosts.host (":" port: int@ssh-ports.port)?]

# A remote path of scp, sftp and rsync: `[user@]host:[path]`, the path listed on that host.
export type ssh-remote-path = [(user: string@ssh-logins.user "@")? host: string@ssh-known-hosts.host ":" (path: string@ssh-remote-paths.path)?]

# A private key: one ssh knows of, or any file.
export type ssh-identity = string@ssh-identities.file | path

# A forwarding of `-L`: `[bind_address:]port:host:hostport`.
export type ssh-forward = [(bind: string ":")? port: int ":" host: string@ssh-known-hosts.host ":" hostport: int]

# A forwarding of `-R`: `[bind_address:]port:host:hostport`, or `[bind_address:]port` alone to
# forward dynamically, as a SOCKS proxy on the remote side.
export type ssh-remote-forward = [(bind: string ":")? port: int (":" host: string@ssh-known-hosts.host ":" hostport: int)?]

# A dynamic (SOCKS) forwarding: `[bind_address:]port`.
export type ssh-dynamic-forward = [(bind: string ":")? port: int]

# Where `-W` forwards stdin and stdout: `host:port`.
export type ssh-stdio-forward = [host: string@ssh-known-hosts.host ":" port: int]

# A tun device: its number, or `any`.
type ssh-tun-id = int | string@[any]

# The tun devices of `-w` and `TunnelDevice`: `local_tun[:remote_tun]`.
export type ssh-tun = [local: ssh-tun-id (":" remote: ssh-tun-id)?]

# A file setting that `none` turns off.
type ssh-file-or-none = path | string@[none]

# A command run by the local shell, or `none`.
type ssh-command-or-none = string@[none] | string@(script sh)

# The socket of an authentication agent, `SSH_AUTH_SOCK` to read it from there, or `none`.
type ssh-agent-socket = path | string@[none SSH_AUTH_SOCK]

# A private key, or `none`.
type ssh-identity-or-none = string@ssh-identities.file | path | string@[none]

# Whether to obscure keystroke timing, or at what interval: `interval:80`.
type ssh-keystroke-timing = string@[yes no] | ["interval:" milliseconds: int]

# What remote forwardings may connect to: `host:port` pairs, `any` or `none`.
type ssh-permit-open = string@[any none] | string

# Jump hosts, or `none`.
type ssh-jumps = list<ssh-target> | string@[none]

# A security key provider library, or `internal`.
type ssh-key-provider = path | string@[internal]

# An `ssh_config` keyword and its value, `Keyword=value` (`ssh -o`, `scp -o`, `sftp -o`). `Host`,
# `Match` and `Include` are not options of the command line.
export type ssh-option = [
      "AddKeysToAgent=" AddKeysToAgent: string@[yes no ask confirm]
    | "AddressFamily=" AddressFamily: string@[any inet inet6]
    | "BatchMode=" BatchMode: string@[yes no]
    | "BindAddress=" BindAddress: string
    | "BindInterface=" BindInterface: string
    | "CanonicalDomains=" CanonicalDomains: string
    | "CanonicalizeFallbackLocal=" CanonicalizeFallbackLocal: string@[yes no]
    | "CanonicalizeHostname=" CanonicalizeHostname: string@[yes no always]
    | "CanonicalizeMaxDots=" CanonicalizeMaxDots: int
    | "CanonicalizePermittedCNAMEs=" CanonicalizePermittedCNAMEs: string
    | "CASignatureAlgorithms=" CASignatureAlgorithms: list<string@ssh-key-types>
    | "CertificateFile=" CertificateFile: ssh-file-or-none
    | "ChannelTimeout=" ChannelTimeout: string
    | "CheckHostIP=" CheckHostIP: string@[yes no]
    | "Ciphers=" Ciphers: list<string@ssh-ciphers>
    | "ClearAllForwardings=" ClearAllForwardings: string@[yes no]
    | "Compression=" Compression: string@[yes no]
    | "ConnectionAttempts=" ConnectionAttempts: int
    | "ConnectTimeout=" ConnectTimeout: int
    | "ControlMaster=" ControlMaster: string@[yes no ask auto autoask]
    | "ControlPath=" ControlPath: ssh-file-or-none
    | "ControlPersist=" ControlPersist: string@[yes no 10m 1h]
    | "DynamicForward=" DynamicForward: ssh-dynamic-forward
    | "EnableEscapeCommandline=" EnableEscapeCommandline: string@[yes no]
    | "EnableSSHKeysign=" EnableSSHKeysign: string@[yes no]
    | "EscapeChar=" EscapeChar: string@[none "~"]
    | "ExitOnForwardFailure=" ExitOnForwardFailure: string@[yes no]
    | "FingerprintHash=" FingerprintHash: string@[md5 sha256]
    | "ForkAfterAuthentication=" ForkAfterAuthentication: string@[yes no]
    | "ForwardAgent=" ForwardAgent: string@[yes no]
    | "ForwardX11=" ForwardX11: string@[yes no]
    | "ForwardX11Timeout=" ForwardX11Timeout: string
    | "ForwardX11Trusted=" ForwardX11Trusted: string@[yes no]
    | "GatewayPorts=" GatewayPorts: string@[yes no]
    | "GlobalKnownHostsFile=" GlobalKnownHostsFile: ssh-file-or-none
    | "GSSAPIAuthentication=" GSSAPIAuthentication: string@[yes no]
    | "GSSAPIDelegateCredentials=" GSSAPIDelegateCredentials: string@[yes no]
    | "HashKnownHosts=" HashKnownHosts: string@[yes no]
    | "HostbasedAcceptedAlgorithms=" HostbasedAcceptedAlgorithms: list<string@ssh-key-types>
    | "HostbasedAuthentication=" HostbasedAuthentication: string@[yes no]
    | "HostKeyAlgorithms=" HostKeyAlgorithms: list<string@ssh-key-types>
    | "HostKeyAlias=" HostKeyAlias: string
    | "Hostname=" Hostname: string@ssh-known-hosts.host
    | "IdentitiesOnly=" IdentitiesOnly: string@[yes no]
    | "IdentityAgent=" IdentityAgent: ssh-agent-socket
    | "IdentityFile=" IdentityFile: ssh-identity-or-none
    | "IgnoreUnknown=" IgnoreUnknown: string
    | "IPQoS=" IPQoS: string@[af11 af12 af13 af21 af22 af23 af31 af32 af33 af41 af42 af43 cs0 cs1 cs2 cs3 cs4 cs5 cs6 cs7 ef le lowdelay throughput reliability none]
    | "KbdInteractiveAuthentication=" KbdInteractiveAuthentication: string@[yes no]
    | "KbdInteractiveDevices=" KbdInteractiveDevices: list<string@[bsdauth pam]>
    | "KexAlgorithms=" KexAlgorithms: list<string@ssh-kex>
    | "KnownHostsCommand=" KnownHostsCommand: ssh-command-or-none
    | "LocalCommand=" LocalCommand: string@(script sh)
    | "LocalForward=" LocalForward: string
    | "LogLevel=" LogLevel: string@[QUIET FATAL ERROR INFO VERBOSE DEBUG DEBUG1 DEBUG2 DEBUG3]
    | "LogVerbose=" LogVerbose: string
    | "MACs=" MACs: list<string@ssh-macs>
    | "NoHostAuthenticationForLocalhost=" NoHostAuthenticationForLocalhost: string@[yes no]
    | "NumberOfPasswordPrompts=" NumberOfPasswordPrompts: int
    | "ObscureKeystrokeTiming=" ObscureKeystrokeTiming: ssh-keystroke-timing
    | "PasswordAuthentication=" PasswordAuthentication: string@[yes no]
    | "PermitLocalCommand=" PermitLocalCommand: string@[yes no]
    | "PermitRemoteOpen=" PermitRemoteOpen: ssh-permit-open
    | "PKCS11Provider=" PKCS11Provider: ssh-file-or-none
    | "Port=" Port: int
    | "PreferredAuthentications=" PreferredAuthentications: list<string@[gssapi-with-mic hostbased publickey keyboard-interactive password]>
    | "ProxyCommand=" ProxyCommand: ssh-command-or-none
    | "ProxyJump=" ProxyJump: ssh-jumps
    | "ProxyUseFdpass=" ProxyUseFdpass: string@[yes no]
    | "PubkeyAcceptedAlgorithms=" PubkeyAcceptedAlgorithms: list<string@ssh-key-types>
    | "PubkeyAuthentication=" PubkeyAuthentication: string@[yes no unbound host-bound]
    | "RefuseConnection=" RefuseConnection: string
    | "RekeyLimit=" RekeyLimit: string
    | "RemoteCommand=" RemoteCommand: ssh-command-or-none
    | "RemoteForward=" RemoteForward: string
    | "RequestTTY=" RequestTTY: string@[no yes force auto]
    | "RequiredRSASize=" RequiredRSASize: int
    | "RevokedHostKeys=" RevokedHostKeys: ssh-file-or-none
    | "SecurityKeyProvider=" SecurityKeyProvider: ssh-key-provider
    | "SendEnv=" SendEnv: string@env
    | "ServerAliveCountMax=" ServerAliveCountMax: int
    | "ServerAliveInterval=" ServerAliveInterval: int
    | "SessionType=" SessionType: string@[none subsystem default]
    | "SetEnv=" SetEnv: [name: string@env "=" value: text]
    | "StdinNull=" StdinNull: string@[yes no]
    | "StreamLocalBindMask=" StreamLocalBindMask: string
    | "StreamLocalBindUnlink=" StreamLocalBindUnlink: string@[yes no]
    | "StrictHostKeyChecking=" StrictHostKeyChecking: string@[yes no ask accept-new off]
    | "SyslogFacility=" SyslogFacility: string@[DAEMON USER AUTH LOCAL0 LOCAL1 LOCAL2 LOCAL3 LOCAL4 LOCAL5 LOCAL6 LOCAL7]
    | "Tag=" Tag: string
    | "TCPKeepAlive=" TCPKeepAlive: string@[yes no transport all]
    | "Tunnel=" Tunnel: string@[yes no point-to-point ethernet]
    | "TunnelDevice=" TunnelDevice: ssh-tun
    | "UpdateHostKeys=" UpdateHostKeys: string@[yes no ask]
    | "User=" User: string@ssh-logins.user
    | "UserKnownHostsFile=" UserKnownHostsFile: ssh-file-or-none
    | "VerifyHostKeyDNS=" VerifyHostKeyDNS: string@[yes no ask]
    | "VersionAddendum=" VersionAddendum: string
    | "VisualHostKey=" VisualHostKey: string@[yes no]
    | "WarnWeakCrypto=" WarnWeakCrypto: string@[yes no no-pq-kex]
    | "XAuthLocation=" XAuthLocation: path
]
