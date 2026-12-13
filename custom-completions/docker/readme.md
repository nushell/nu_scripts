# Docker completions

Completions for the [Docker](https://www.docker.com/) CLI, including `docker compose`,
`docker buildx` and swarm, written in Nushell's completion language.

## How to use

```nu
use path/to/docker-completions.nu *
```

## What completes

- Containers (running ones for `exec`/`stop`, stopped ones for `start`, paused ones for
  `unpause`), images as `repository:tag` with the tags of the repository you typed, networks,
  volumes, contexts, plugins, buildx builders, checkpoints, swarm nodes, services, stacks,
  secrets and configs, and compose services and profiles, read from
  `docker ... --format '{{json .}}'` against the line's `--context`/`--host`. Nothing is shown,
  and nothing is printed, when the daemon is not running.
- Structured values: `-p [ip:]host:container[/protocol]`, `-v volume:/path[:ro]`,
  `--mount type=bind,source=…,target=…`, `-e NAME=value` (from your environment),
  `--restart on-failure[:N]`, `--cap-add`, `--add-host host:ip`, `--link name:alias`,
  `--ulimit nofile=1024:2048`, `--user user:group`, `--platform os/arch`, sizes such as `512m`,
  durations such as `30s`, the fields of `--format '{{.Names}}'`, the keys of `--filter`, and
  `docker cp container:/path` beside local paths.
- Each command is declared once, under its management command; the shorthands (`docker run`,
  `docker ps`, `docker rmi`, …) and the aliases of your `~/.docker/config.json` complete like the
  command they stand for.

## Commands

`docker-containers`, `docker-images`, `docker-volumes` and `docker-networks` return the daemon's
state as tables:

```nu
docker-containers | where state == running | get name
docker-images | where size > 1gb
```
