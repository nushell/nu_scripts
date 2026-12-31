# Podman completions

Completions for [Podman](https://podman.io/), a daemonless container engine, written in Nushell's
completion language.

## How to use

```nu
use path/to/podman-completions.nu *
```

## What completes

- Containers (running ones for `exec`/`stop`, stopped ones for `start`, paused ones for
  `unpause`), images as `repository:tag` with the tags of the repository you typed, pods,
  networks, volumes, secrets, artifacts, quadlets, machines, farms, connections and compose
  services, read from `podman ... --format json` against the line's `--connection`/`--url`.
  Nothing is shown, and nothing is printed, when podman or its service is not there.
- Structured values: `-p [ip:]host:container[/protocol]`, `-v volume:/path[:options]`,
  `--mount type=bind,source=…,target=…`, `-e NAME=value` (from your environment),
  `--network` names and modes (`pasta`, `host`, `container:name`, `ns:path`), `--userns`,
  `--restart on-failure[:N]`, `--ulimit`, `--secret`, sizes, durations, the fields of
  `--format '{{.Names}}'`, the keys of `--filter`, and `podman cp container:/path` beside local
  paths.
- Each command is declared once, under its management command; the shorthands (`podman run`,
  `podman ps`, `podman rmi`, …) complete like the command they stand for.

## Commands

`podman-containers`, `podman-images`, `podman-pods`, `podman-volumes`, `podman-networks` and
`podman-connections` return podman's state as tables:

```nu
podman-containers | where state == running | get name
podman-images | where size > 1gb
```
