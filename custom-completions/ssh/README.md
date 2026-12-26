# SSH completions

Externs for `ssh`, `scp`, `sftp` and `rsync`, written in Nushell's completion language.

```nu
use path/to/ssh/ssh-completions.nu *
use path/to/scp/scp-completions.nu *      # scp and sftp
use path/to/rsync/rsync-completions.nu *
```

`ssh-hosts.nu` holds what they share (the providers and the `ssh-destination`, `ssh-target`,
`ssh-remote-path` and `ssh-option` types); it is loaded by them and is not meant to be used on its own. `ssh-hosts` (from
`ssh-completions.nu`) lists the hosts ssh knows with their address.

## Hosts, users, ports and keys

Hosts come from `~/.ssh/config` and `/etc/ssh/ssh_config` (with `Include` followed: globs, `~`,
paths relative to `~/.ssh` or `/etc/ssh`; patterns and `Match` blocks name no one), the
`known_hosts` files ssh reads (the defaults and `UserKnownHostsFile`/`GlobalKnownHostsFile`; hashed
entries are skipped), and `/etc/hosts`. Each is described by the `user@hostname:port` its
configuration gives it, or where it is known from. Login names are the configuration's `User`s and
the current user; ports are the configuration's `Port` or the one `known_hosts` noted; keys are the
configuration's `IdentityFile`s and the private keys of `~/.ssh`, a key others can read described as
one ssh refuses. `-F file` reads that configuration instead.

The files are read with `open` and `glob`, which completion traces, and the providers also watch
`~/.ssh/config`, `~/.ssh/known_hosts`, `/etc/ssh/ssh_config` and `/etc/hosts`: they are read again
only when one of them changes. `ssh -Q` is asked once per session.

## Typed values

- A destination is `[user@]host`, or `ssh://[user@]host[:port]` (`ssh-destination`): users and
  hosts complete in place, and after the colon of the URI the port of that host. `-J` takes a
  comma-separated list of `[user@]host[:port]` hops (`ssh-target`), each narrowing on its own.
- `-o` reads `Keyword=value` (`ssh-option`): every `ssh_config` keyword, with its own values: yes/no
  choices, `ProxyJump=` targets, `IdentityFile=` keys, `User=` logins, `Ciphers=`, `MACs=`,
  `KexAlgorithms=` and the key algorithms as comma lists of what this ssh supports.
- `-L` reads `[bind_address:]port:host:hostport`, `-R` the same or `[bind_address:]port` alone,
  `-D` `[bind_address:]port`, `-W` `host:port`, and `-w` `local_tun[:remote_tun]`.
- `-c` and `-m` are comma lists of this ssh's ciphers and MACs; `-O` and `-Q` offer their commands.
- scp, sftp and rsync read `[user@]host:[path]` (`ssh-remote-path`), and list the path on the host
  over ssh; scp and sftp also read their `scp://` and `sftp://` URIs, and rsync a daemon's
  `host::module` and `rsync://` URIs. A word without a colon completes local files and hosts.

## The remote command

`ssh HOST cmd args` completes over ssh: the first word from the host's commands (`compgen -c`, or
its `PATH`), the arguments from its files.

Every remote listing runs `ssh -n -o BatchMode=yes -o ConnectTimeout=3` with the connection options
of the line (`-p`, `-i`, `-F`, `-J`, `-l`, `-o`; scp's `-P`), so ssh never asks anything, and a host
that does not answer offers nothing. Remote paths are kept for half a minute.
