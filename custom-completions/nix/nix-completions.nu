# Completions for nix, written in the completion language.
#
# Installables are typed `flake#attr`: flakes come from the registries (`nix registry list
# --offline`, never the network) and the usual reference forms, and the attribute part completes
# the outputs of the flake written before `#` — evaluated offline with `nix flake show` for a local
# flake (refreshed when flake.nix or flake.lock change), the conventional output names otherwise.
# `--option NAME VALUE` completes the settings of `nix config show` with their current values.

# The system nix builds for, such as `aarch64-darwin`.
def nix-system []: nothing -> string {
    let arch = match $nu.os-info.arch { aarch64 | arm64 => 'aarch64', _ => 'x86_64' }
    let os = match $nu.os-info.name { macos => 'darwin', _ => 'linux' }
    $"($arch)-($os)"
}

# Flake references: the registries' entries, the flake in this directory, and the usual forms.
@refresh 1min --watch [flake.nix ~/.config/nix/registry.json /etc/nix/registry.json]
export def nix-flakes []: nothing -> table<value: string, description: string> {
    let registered = try {
        let out = ^nix registry list --offline | complete
        if $out.exit_code != 0 { [] } else {
            $out.stdout | lines | parse --regex '^(?<scope>\S+) flake:(?<value>\S+) (?<url>\S+)$'
            | each {|e| {value: $e.value, description: $"($e.scope): ($e.url | str replace --regex '\?.*$' '')"} }
        }
    } catch { [] }
    let local = if ('flake.nix' | path exists) { [{value: '.', description: 'The flake in this directory'}] } else { [] }
    $local ++ $registered ++ [
        {value: 'github:', description: 'github:OWNER/REPO[/REF]'}
        {value: 'gitlab:', description: 'gitlab:OWNER/REPO[/REF]'}
        {value: 'path:', description: 'path:DIRECTORY'}
        {value: 'git+https://', description: 'A git repository'}
        {value: 'git+file:', description: 'A local git repository'}
    ] | uniq-by value
}

# The output attributes of a flake for this system. A local flake (`.`, a path, `path:`) is
# evaluated offline with `nix flake show`; any other gets the conventional output names.
@refresh --watch [flake.nix flake.lock]
export def nix-flake-attrs [--flake: string]: nothing -> table<value: string, description: string> {
    let system = nix-system
    let conventional = [
        {value: 'default', description: 'The default package or app'}
        {value: $"packages.($system).", description: 'Packages'}
        {value: $"devShells.($system).", description: 'Development shells'}
        {value: $"apps.($system).", description: 'Apps'}
        {value: $"checks.($system).", description: 'Checks'}
        {value: $"legacyPackages.($system).", description: 'Legacy packages (nixpkgs)'}
        {value: 'nixosConfigurations.', description: 'NixOS configurations'}
        {value: 'darwinConfigurations.', description: 'nix-darwin configurations'}
        {value: 'homeConfigurations.', description: 'home-manager configurations'}
    ]
    let flake = $flake | default '.'
    let local = $flake in ['.' '..'] or ($flake | str starts-with '/') or ($flake | str starts-with './') or ($flake | str starts-with 'path:') or ($flake | str starts-with '~')
    if not $local { return $conventional }
    let shown = try {
        let out = ^nix flake show --json --offline --no-write-lock-file $flake | complete
        if $out.exit_code == 0 { $out.stdout | from json } else { null }
    } catch { null }
    if $shown == null { return $conventional }
    let per_system = [packages apps devShells checks] | each {|kind|
        $shown | get --optional $kind | get --optional $system | default {} | items {|name, info|
            let what = if ($info | describe) =~ '^record' { $info.name? | default ($info.type? | default $kind) } else { $kind }
            let full = {value: $"($kind).($system).($name)", description: $what}
            # `nix build .#hello` finds packages and apps by their bare name.
            if $kind in [packages apps] { [{value: $name, description: $"($kind): ($what)"} $full] } else { [$full] }
        } | flatten
    } | flatten
    let other = [nixosConfigurations darwinConfigurations homeConfigurations overlays nixosModules templates] | each {|kind|
        $shown | get --optional $kind | default {} | columns | each {|name| {value: $"($kind).($name)", description: $kind} }
    } | flatten
    let formatter = if ($shown | get --optional formatter | get --optional $system) != null { [{value: $"formatter.($system)", description: 'Formatter'}] } else { [] }
    $per_system ++ $formatter ++ $other
}

# The settings of nix.conf, with their current value and what they do.
@refresh --watch [/etc/nix/nix.conf ~/.config/nix/nix.conf]
export def nix-settings []: nothing -> table<name: string, value: string, description: string> {
    let out = try { ^nix config show --json | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | from json | items {|name, setting|
        let current = $setting.value | to json --raw
        let about = $setting.description | lines | first | default ''
        let values = if ($setting.value | describe) == bool { ['true' 'false'] } else { [($setting.value | if ($in | describe) =~ '^list' { str join ' ' } else { into string })] }
        $values | each {|v| {name: $name, value: $v, description: $"($about) \(now ($current))"} }
    } | flatten
}

# The elements of the default profile, by name, with where they came from.
@refresh 10sec --watch [~/.nix-profile]
export def nix-profile-elements []: nothing -> table<value: string, description: string> {
    let out = try { ^nix profile list --json | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | from json | get --optional elements | default {} | items {|name, e|
        {value: $name, description: ($e.originalUrl? | default ($e.attrPath? | default ''))}
    }
}

# The entries of the user registry.
@refresh --watch [~/.config/nix/registry.json]
export def nix-registry-entries []: nothing -> list<string> {
    let file = $env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join .config) | path join nix registry.json
    try { open $file | get flakes.from.id } catch { [] }
}

# An installable: a flake reference, then optionally `#` and an output attribute.
type nix-installable = [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]

# Nix shared options
type nix-flags-1 = (
    --arg*: (name: string, expr: string)  # Pass a Nix expression as the argument NAME of Nix functions
    --argstr*: (name: string, value: string)  # Pass a string as the argument NAME of Nix functions
    --eval-store: string  # The Nix store to use for evaluations
    --impure  # Allow access to mutable paths and repositories
    --include(-I): path  # Add a directory to the Nix search path
    --override-flake*: (from: string@nix-flakes, to: string@nix-flakes)  # Redirect a registry entry to another flake
    (
        --commit-lock-file  # Commit changes to the flake's lock file
        | --no-write-lock-file  # Do not write the flake's newly generated lock file
    )?
    --no-registries  # Don't look flakes up in the registries (deprecated)
    (
        --no-update-lock-file  # Do not allow any updates to the flake's lock file
        | --recreate-lock-file  # Recreate the flake's lock file from scratch
    )?
    --override-input*: (input: string, flake: string@nix-flakes)  # Use another flake for an input (implies --no-write-lock-file)
    --update-input: string  # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation  # Operate on the store derivation rather than its outputs
    (
        --expr: string  # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path  # Read installables as attributes of the Nix expression in this file
    )?
)

# Nix shared options
type nix-flags-2 = (
    --arg*: (name: string, expr: string)  # Pass a Nix expression as the argument NAME of Nix functions
    --argstr*: (name: string, value: string)  # Pass a string as the argument NAME of Nix functions
    --eval-store: string  # The Nix store to use for evaluations
    --impure  # Allow access to mutable paths and repositories
    --include(-I): path  # Add a directory to the Nix search path
    --override-flake*: (from: string@nix-flakes, to: string@nix-flakes)  # Redirect a registry entry to another flake
    (
        --commit-lock-file  # Commit changes to the flake's lock file
        | --no-write-lock-file  # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries  # Don't look flakes up in the registries (deprecated)
    (
        --no-update-lock-file  # Do not allow any updates to the flake's lock file
        | --recreate-lock-file  # Recreate the flake's lock file from scratch
    )?
    --override-input*: (input: string, flake: string@nix-flakes)  # Use another flake for an input (implies --no-write-lock-file)
    --update-input: string  # Update a specific flake input (ignoring its previous entry in the lock file)
)

# Nix shared options
type nix-flags-3 = (
    --arg*: (name: string, expr: string)  # Pass a Nix expression as the argument NAME of Nix functions
    --argstr*: (name: string, value: string)  # Pass a string as the argument NAME of Nix functions
    --eval-store: string  # The Nix store to use for evaluations
    --impure  # Allow access to mutable paths and repositories
    --include(-I): path  # Add a directory to the Nix search path
    --override-flake*: (from: string@nix-flakes, to: string@nix-flakes)  # Redirect a registry entry to another flake
)

# Nix shared options
type nix-flags-4 = (
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --all  # Apply the operation to every store path
    --recursive(-r)  # Apply operation to closure of the specified paths
)

# Print help or the version.
export extern nix [
    (
        --help       # Show usage information
        | --version  # Show version information
    )
]

# Build, run and manage software with Nix.
@global
export extern nix [
    --help                                             # Show usage information
    --offline                                          # Disable substituters and consider all previously downloaded files up-to-date
    --option*: (name: string@nix-settings.name, value: string@nix-settings.value)  # Set a nix.conf setting: --option NAME VALUE
    --refresh                                          # Consider all previously downloaded files out-of-date
    --debug                                            # Set the logging verbosity level to 'debug'
    --log-format: string@[raw internal-json bar bar-with-logs]  # Format of the log output
    --print-build-logs(-L)                             # Print full build logs on standard error
    (
        --quiet                                        # Decrease the logging verbosity level
        | --verbose(-v)                                # Increase the logging verbosity level
    )*
    --[no-]accept-flake-config                         # Enable the accept-flake-config setting
    --access-tokens: string                       # Set the access-tokens setting
    --[no-]allow-dirty                                 # Enable the allow-dirty setting
    --[no-]allow-import-from-derivation                # Enable the allow-import-from-derivation setting
    --[no-]allow-new-privileges                        # Enable the allow-new-privileges setting
    --[no-]allow-symlinked-store                       # Enable the allow-symlinked-store setting
    --[no-]allow-unsafe-native-code-during-evaluation  # Enable the allow-unsafe-native-code-during-evaluation setting
    --allowed-impure-host-deps: string            # Set the allowed-impure-host-deps setting
    --allowed-uris: string                        # Set the allowed-uris setting
    --allowed-users: string                       # Set the allowed-users setting
    --[no-]auto-optimise-store                         # Enable the auto-optimise-store setting
    --bash-prompt: string                         # Set the bash-prompt setting
    --bash-prompt-suffix: string                  # Set the bash-prompt-suffix setting
    --build-hook: string                          # Set the build-hook setting
    --build-poll-interval: string                 # Set the build-poll-interval setting
    --build-users-group: string                   # Set the build-users-group setting
    --builders: string                            # Set the builders setting
    --[no-]builders-use-substitutes                    # Enable the builders-use-substitutes setting
    --commit-lockfile-summary: string             # Set the commit-lockfile-summary setting
    --[no-]compress-build-log                          # Enable the compress-build-log setting
    --connect-timeout: string                     # Set the connect-timeout setting
    --cores: string                               # Set the cores setting
    --diff-hook: string                           # Set the diff-hook setting
    --download-attempts: string                   # Set the download-attempts setting
    --[no-]enforce-determinism                         # Enable the enforce-determinism setting
    --[no-]eval-cache                                  # Enable the eval-cache setting
    --experimental-features: string               # Set the experimental-features setting
    --extra-access-tokens: string                 # Append to the access-tokens setting
    --extra-allowed-impure-host-deps: string      # Append to the allowed-impure-host-deps setting
    --extra-allowed-uris: string                  # Append to the allowed-uris setting
    --extra-allowed-users: string                 # Append to the allowed-users setting
    --extra-experimental-features: string         # Append to the experimental-features setting
    --extra-extra-platforms: string               # Append to the extra-platforms setting
    --extra-hashed-mirrors: string                # Append to the hashed-mirrors setting
    --extra-ignored-acls: string                  # Append to the ignored-acls setting
    --extra-nix-path: string                      # Append to the nix-path setting
    --extra-platforms: string                     # Set the extra-platforms setting
    --extra-plugin-files: string                  # Append to the plugin-files setting
    --extra-sandbox-paths: string                 # Append to the sandbox-paths setting
    --extra-secret-key-files: string              # Append to the secret-key-files setting
    --extra-substituters: string                  # Append to the substituters setting
    --extra-system-features: string               # Append to the system-features setting
    --extra-trusted-public-keys: string           # Append to the trusted-public-keys setting
    --extra-trusted-substituters: string          # Append to the trusted-substituters setting
    --extra-trusted-users: string                 # Append to the trusted-users setting
    --[no-]fallback                                    # Enable the fallback setting
    --[no-]filter-syscalls                             # Enable the filter-syscalls setting
    --flake-registry: string                      # Set the flake-registry setting
    --[no-]fsync-metadata                              # Enable the fsync-metadata setting
    --gc-reserved-space: string                   # Set the gc-reserved-space setting
    --hashed-mirrors: string                      # Set the hashed-mirrors setting
    --http-connections: string                    # Set the http-connections setting
    --[no-]http2                                       # Enable the http2 setting
    --ignored-acls: string                        # Set the ignored-acls setting
    --[no-]impersonate-linux-26                        # Enable the impersonate-linux-26 setting
    --[no-]keep-build-log                              # Enable the keep-build-log setting
    --[no-]keep-derivations                            # Enable the keep-derivations setting
    --[no-]keep-env-derivations                        # Enable the keep-env-derivations setting
    --[no-]keep-failed                                 # Enable the keep-failed setting
    --[no-]keep-going                                  # Enable the keep-going setting
    --[no-]keep-outputs                                # Enable the keep-outputs setting
    --log-lines: string                           # Set the log-lines setting
    --max-build-log-size: string                  # Set the max-build-log-size setting
    --max-free: string                            # Set the max-free setting
    --max-jobs: string                            # Set the max-jobs setting
    --max-silent-time: string                     # Set the max-silent-time setting
    --min-free: string                            # Set the min-free setting
    --min-free-check-interval: string             # Set the min-free-check-interval setting
    --nar-buffer-size: string                     # Set the nar-buffer-size setting
    --narinfo-cache-negative-ttl: string          # Set the narinfo-cache-negative-ttl setting
    --narinfo-cache-positive-ttl: string          # Set the narinfo-cache-positive-ttl setting
    --netrc-file: string                          # Set the netrc-file setting
    --nix-path: string                            # Set the nix-path setting
    --plugin-files: string                        # Set the plugin-files setting
    --post-build-hook: string                     # Set the post-build-hook setting
    --pre-build-hook: string                      # Set the pre-build-hook setting
    --[no-]preallocate-contents                        # Enable the preallocate-contents setting
    --[no-]print-missing                               # Enable the print-missing setting
    --[no-]pure-eval                                   # Enable the pure-eval setting
    --relaxed-sandbox                                  # Enable sandboxing, but allow builds to disable it
    --repeat: string                              # Set the repeat setting
    --[no-]require-sigs                                # Enable the require-sigs setting
    --[no-]restrict-eval                               # Enable the restrict-eval setting
    --[no-]run-diff-hook                               # Enable the run-diff-hook setting
    --[no-]sandbox                                     # Enable sandboxing
    --sandbox-build-dir: string                   # Set the sandbox-build-dir setting
    --sandbox-dev-shm-size: string                # Set the sandbox-dev-shm-size setting
    --[no-]sandbox-fallback                            # Enable the sandbox-fallback setting
    --sandbox-paths: string                       # Set the sandbox-paths setting
    --secret-key-files: string                    # Set the secret-key-files setting
    --[no-]show-trace                                  # Enable the show-trace setting
    --stalled-download-timeout: string            # Set the stalled-download-timeout setting
    --store: string                               # Set the store setting
    --[no-]substitute                                  # Enable the substitute setting
    --substituters: string                        # Set the substituters setting
    --[no-]sync-before-registering                     # Enable the sync-before-registering setting
    --system: string                              # Set the system setting
    --system-features: string                     # Set the system-features setting
    --tarball-ttl: string                         # Set the tarball-ttl setting
    --timeout: string                             # Set the timeout setting
    --[no-]trace-function-calls                        # Enable the trace-function-calls setting
    --trusted-public-keys: string                 # Set the trusted-public-keys setting
    --trusted-substituters: string                # Set the trusted-substituters setting
    --trusted-users: string                       # Set the trusted-users setting
    --[no-]use-case-hack                               # Enable the use-case-hack setting
    --[no-]use-registries                              # Enable the use-registries setting
    --[no-]use-sqlite-wal                              # Enable the use-sqlite-wal setting
    --user-agent-suffix: string                   # Set the user-agent-suffix setting
    --[no-]warn-dirty                                  # Enable the warn-dirty setting
]

# Build derivations and link their results.
@example "Build a package from nixpkgs, symlinking the result to `./result`" "nix build <nixpkgs_pkg>"
@example "Build a package from a flake in the current directory, showing the build logs in the process" "nix build -L <pkg>"
@example "Build the default package from a flake in some directory" "nix build <path_to_directory>"
@example "Build a package without making the `result` symlink, instead printing the store path to the `stdout`" "nix build --no-link --print-out-paths"
export extern "nix build" [
    (
        --dry-run                   # Show what this command would do without doing it
        | --rebuild                 # Rebuild an already built package and compare the result to the existing store paths
    )?
    --json                          # Produce output in JSON format, suitable for consumption by another program
    (
        --no-link                   # Do not create symlinks to the build results
        | --out-link(-o): path      # Name of the result symlink (default: result)
    )?
    --print-out-paths               # Print the resulting output paths
    --stdin                         # Read installables from standard input
    --profile: path                 # The profile to update
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Start a shell with the build environment of a derivation.
@example "Start a shell with all dependencies of a package from nixpkgs available" "nix develop <nixpkgs_pkg>"
export extern "nix develop" [
    (
        --build                          # Run the build phase
        | --check                        # Run the check phase
        | --command(-c): ...string@command  # Command to run in the environment, with its arguments
        | --configure                    # Run the configure phase
        | --install                      # Run the install phase
        | --installcheck                 # Run the installcheck phase
        | --phase: string@[unpack patch configure build check install installcheck fixup dist]  # The stdenv phase to run
        | --unpack                       # Run the unpack phase
    )?
    --ignore-environment(-i)             # Clear the entire environment (except those specified with --keep)
    --keep(-k): string@env          # Keep this environment variable
    --profile: path                      # The profile to update
    --redirect                           # Redirect a store path to a mutable location
    --unset(-u): string@env              # Unset this environment variable
    ...nix-flags-1
    --inputs-from: nix-installable       # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manage flakes.
@example "Display help" "nix flake --help"
export extern "nix flake" []

# Copy a flake and its inputs to a store.
export extern "nix flake archive" [
    --dry-run                       # Show what this command would do without doing it
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --to: string               # URI of the destination Nix store
    ...nix-flags-2
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Check that a flake evaluates and its checks pass.
export extern "nix flake check" [
    --no-build                      # Do not build checks
    ...nix-flags-2
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Clone a flake's repository.
@example "Clone a GitHub repository containing a flake" "nix flake clone <github_owner_repo_attributes>"
export extern "nix flake clone" [
    --dest(-f): path                # Directory to clone into
    ...nix-flags-2
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show a flake's metadata (deprecated alias of metadata).
@example "Show flake metadata from GitHub as a JSON on a single line" "nix flake info <github_owner_repo> --json --no-pretty"
@example "Show flake metadata from GitHub as a multi-line indented JSON" "nix flake info <github_owner_repo> --json --pretty"
export extern "nix flake info" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    ...nix-flags-2
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Create a flake in the working directory from a template.
@example "Create a new flake with a specified template (see `nix flake show` for information about templates)" "nix flake init -t templates#<your_template>"
export extern "nix flake init" [
    --template(-t): nix-installable  # The template to use
    ...nix-flags-3
]

# Create missing lock file entries.
@example "Create missing lock file entries for a flake in a specified directory" "nix flake lock <path_to_flake>"
export extern "nix flake lock" [
    ...nix-flags-3
    --commit-lock-file              # Commit changes to the flake's lock file
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't look flakes up in the registries (deprecated)
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input*: (input: string, flake: string@nix-flakes)  # Use another flake for an input (implies --no-write-lock-file)
    --update-input: string     # Update a specific flake input (ignoring its previous entry in the lock file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show a flake's metadata.
export extern "nix flake metadata" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    ...nix-flags-2
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Create a flake in a new directory from a template.
export extern "nix flake new" [
    --template(-t): nix-installable  # The template to use
    ...nix-flags-3
    dest_dir: path                   # The directory to create the flake in
]

# Download a flake's source into the store.
export extern "nix flake prefetch" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    ...nix-flags-2
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show a flake's outputs.
@example "Show all the outputs of a flake on GitHub and print the output as a JSON on a single line" "nix flake show <github_owner_repo> --json --no-pretty"
@example "Show all the `legacyPackages` outputs of a flake on GitHub and print the output as a multi-line indented JSON" "nix flake show <github_owner_repo> --json --pretty --legacy"
@example "List all available flake templates for `nix flake init`" "nix flake show templates"
export extern "nix flake show" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --legacy                        # Show the contents of the legacyPackages output
    --all-systems                   # Show flake outputs for all systems, not just this one
    ...nix-flags-2
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Update a flake's lock file.
@example "Update a specific input (dependency) of the flake in the current directory" "nix flake update <input>"
export extern "nix flake update" [
    ...nix-flags-3
    --commit-lock-file              # Commit changes to the flake's lock file
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't look flakes up in the registries (deprecated)
    --override-input*: (input: string, flake: string@nix-flakes)  # Use another flake for an input (implies --no-write-lock-file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manage the configuration.
export extern "nix config" []

# Show the configuration.
export extern "nix config show" [
    --json                # Produce output in JSON format, suitable for consumption by another program
    name?: string@nix-settings.name  # Only show the value of this setting
]

# Check the system for problems with the Nix configuration.
export extern "nix config check" []

# Show help about nix or a subcommand.
@example "Display help for a specific subcommand" "nix help <subcommand>"
export extern "nix help" [
    ...subcommand: string  # The command to show help for, like flake show
]

# Manage profiles.
@example "Install packages from nixpkgs into the default profile" "nix profile add <nixpkgs_pkg1> <nixpkgs_pkg2>"
@example "Install a package from a flake on GitHub into a custom profile" "nix profile add <github_owner_repo_pkg> --profile <path_to_directory>"
export extern "nix profile" []

# Show the closure differences between profile versions.
export extern "nix profile diff-closures" [
    --profile: path       # The profile to update
]

# Show all versions of a profile.
export extern "nix profile history" [
    --profile: path                # The profile to update
    ...nix-flags-3
]

# Install packages into a profile.
@example "Install some packages from nixpkgs permanently" "nix profile install <nixpkgs_pkg1> <nixpkgs_pkg2> <nixpkgs_pkg3>"
export extern "nix profile install" [
    --profile: path                 # The profile to update
    --priority: string         # The priority of the package in the profile
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# List the packages of a profile.
export extern "nix profile list" [
    --json                         # Print the list as JSON
    --profile: path                # The profile to update
    ...nix-flags-3
]

# Remove packages from a profile.
@example "Remove a package installed from nixpkgs from the default profile, by name" "nix profile remove <legacyPackages_x86_64-linux_pkg>"
export extern "nix profile remove" [
    --profile: path                       # The profile to update
    ...nix-flags-3
    ...elements: string@nix-profile-elements  # Packages to remove, by name or index
]

# Roll a profile back to its previous version.
export extern "nix profile rollback" [
    --dry-run             # Show what this command would do without doing it
    --profile: path       # The profile to update
    --to: string     # The profile version to roll back to
]

# Upgrade packages of a profile to their latest versions.
@example "Upgrade packages in the default profile to the latest available versions" "nix profile upgrade --all"
export extern "nix profile upgrade" [
    --profile: path                       # The profile to update
    ...nix-flags-1
    --inputs-from: string            # Use the inputs of the specified flake as registry entries
    ...elements: string@nix-profile-elements  # Packages to upgrade, by name or index
]

# Delete the old versions of a profile.
export extern "nix profile wipe-history" [
    --dry-run                  # Show what this command would do without doing it
    --older-than: string  # Delete versions older than this age, as 30d
    --profile: path            # The profile to update
]

# Start an interactive Nix expression evaluator.
export extern "nix repl" [
    ...nix-flags-3
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Run an app or package.
@example "Run a command whose name matches the package name from nixpkgs (if you want a different command from that package, see `tldr nix shell`)" "nix run nixpkgs#<pkg>"
@example "Run a command with provided arguments" "nix run nixpkgs#<vim> -- <path_to_file>"
@example "Run from a remote repository" "nix run <remote_name>:<owner>/<repository>"
@example "Run from a remote repository using a specific tag, revision, or branch" "nix run <remote_name>:<owner>/<repository>/<reference>"
@example "Run from a remote repository specifying a subdirectory and a program" 'nix run "<remote_name>:<owner>/<repository>?dir=<dir_name>#<app>"'
@example "Run the flake of a GitHub pull request" "nix run github:<owner>/<repository>/pull/<number>/head"
export extern "nix run" [
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    installable?: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # The app or package to run
    ...program_arguments: string  # Arguments for the program (put -- before options)
]

# Search for packages.
@example "Search `nixpkgs` for a package based on its name or description" "nix search <nixpkgs> <search_term>"
@example "Show description of a package from nixpkgs" "nix search <nixpkgs_pkg>"
@example "Show all packages available from a flake on github" "nix search <github_owner_repo>"
@example "Search for a package in nixpkgs via its name or description" "nix search nixpkgs <search_term>"
export extern "nix search" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Start a shell with some packages available.
@example "Start an interactive shell with some packages from `nixpkgs`" "nix shell <nixpkgs_pkg1> <nixpkgs_packageSet_pkg2>"
@example "Start a shell providing a package from an older version of `nixpkgs` (21.05)" "nix shell <nixpkgs_nixos-21_05_pkg>"
@example 'Start a shell with the "default package" from a flake in the current directory, printing build logs if any builds happen' "nix shell -L"
@example "Start a shell with a package from a flake on GitHub" "nix shell <github_owner_repo_pkg>"
@example "Run a command in a shell with a package" "nix shell <nixpkgs_pkg> -c <some-cmd_--someflag_Some_other_arguments>"
@example "Start a shell with the specified packages from nixpkgs available" "nix shell <nixpkgs_pkg1> <nixpkgs_pkg2> <nixpkgs_pkg3>"
export extern "nix shell" [
    --command(-c): ...string@command   # Command to run in the shell, with its arguments
    --ignore-environment(-i)        # Clear the entire environment (except those specified with --keep)
    --keep(-k): string@env     # Keep this environment variable
    --unset(-u): string@env         # Unset this environment variable
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Bundle an application into a self-contained file.
export extern "nix bundle" [
    --bundler: nix-installable     # The bundler to use (default: github:NixOS/bundlers)
    --out-link(-o): path            # Name of the result symlink
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Copy paths between stores.
export extern "nix copy" [
    (
        --from: string          # URL of the source Nix store
        | --to: string          # URL of the destination Nix store
    )?
    --no-check-sigs                  # Do not require that paths are signed by trusted keys
    --substitute-on-destination(-s)  # Whether to try substitutes on the destination store (only supported by SSH stores)
    ...nix-flags-1
    --inputs-from: nix-installable   # Use the inputs of the specified flake as registry entries
    --all                            # Apply the operation to every store path
    --no-recursive                   # Apply operation to specified paths only
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Open the Nix expression of a package in $EDITOR.
@example "Open the source of the Nix expression of a package from nixpkgs in your `$EDITOR`" "nix edit <nixpkgs_pkg>"
export extern "nix edit" [
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Evaluate a Nix expression.
@at-most-one [--json --raw --write-to]
@at-most-one [--json --raw]
@example "Evaluate Nix flake attributes in the current directory" "nix eval .#<attributes>"
@example "Evaluate a given Nix expression" "nix eval --expr '<your_expression>'"
@example "Evaluate a Nix expression from a specified file" "nix eval --file <path_to_file>"
@example "Print the store path of the specified package from nixpkgs" "nix eval <nixpkgs_pkg> --raw"
@example "Evaluate attributes from a flake directly from GitHub" "nix eval <github_owner_repo_attributes>"
@example "Evaluate a given lambda function passing the specified package as argument" "nix eval <nixpkgs_pkg> --apply '<lambda_function>'"
export extern "nix eval" [
    --apply: string                 # Apply this function to each result
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --raw                           # Print strings without quotes or escaping
    --read-only                     # Don't instantiate the derivations evaluated
    --write-to: path                # Write a string, or an attrset of strings, to this path
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Reformat code with the flake's formatter.
export extern "nix fmt" [
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show the build log of a store path or installable.
export extern "nix log" [
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Query information about store paths.
export extern "nix path-info" [
    --closure-size(-S)              # Print the sum of the sizes of the NAR serialisations of the closure of each path
    --human-readable(-h)            # With -s and -S, print sizes in a human-friendly format such as 5.67G
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --sigs                          # Show signatures
    --size(-s)                      # Print the size of the NAR serialisation of each path
    ...nix-flags-1
    ...nix-flags-4
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manage the flake registry.
@example "See documentation about what Nix flake registries are" "nix registry --help"
export extern "nix registry" []

# Add a flake registry entry.
@example "Add a new entry that always points to the latest version of a GitHub repository, updating automatically" "nix registry add <entry> <github_owner_repo>"
export extern "nix registry add" [
    --registry: path               # The registry file to change
    ...nix-flags-3
    from_url: string@nix-flakes    # The flake reference to redirect, like nixpkgs
    to_url: string@nix-flakes      # The flake reference it should resolve to
]

# List the flake registries.
export extern "nix registry list" []

# Pin a flake to its current version in the user registry.
@example "Pin the `nixpkgs` revision to the current version of the upstream repository" "nix registry pin <nixpkgs>"
@example "Pin an entry to the latest version of the branch, or a particular revision of a GitHub repository" "nix registry pin <entry> <github_owner_repo_branch_or_revision>"
export extern "nix registry pin" [
    --registry: path               # The registry file to change
    ...nix-flags-3
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Remove a flake registry entry.
@example "Remove a registry entry" "nix registry remove <entry>"
export extern "nix registry remove" [
    --registry: path                      # The registry file to change
    url: string@nix-registry-entries      # The registry entry to remove
]

# Show why a package depends on another.
@example "Show why the currently running NixOS system requires a certain store path" "nix why-depends <run_current-system> /nix/store/<checksum-package-version_ext>"
@example "Show why a package from nixpkgs requires another package as a build-time dependency" "nix why-depends --derivation <nixpkgs_dependent> <nixpkgs_dependency>"
export extern "nix why-depends" [
    --all(-a)                       # Show every path to the dependency, not only the shortest
    --precise                       # Show the files of each package that cause the dependency
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Run the Nix daemon.
export extern "nix daemon" [
    --stdio               # Attach to standard I/O instead of a Unix socket
]

# Describe the store types and their settings.
export extern "nix describe-stores" [
    --json                # Produce output in JSON format, suitable for consumption by another program
]

# Compute and convert cryptographic hashes.
export extern "nix hash" []

# Convert hashes between encodings.
export extern "nix hash convert" [
    --hash-algo: string@[blake3 md5 sha1 sha256 sha512]  # Hash algorithm, for hashes that do not name one
    --from: string@[base16 nix32 base64 sri]             # Encoding of the hashes given (default: guessed)
    --to: string@[base16 nix32 base64 sri]               # Encoding to convert to
    ...hashes: string                                    # Hashes to convert
]

# Print the hash of files.
export extern "nix hash file" [
    --base16                                 # Print the hash in base-16 format
    --base32                                 # Print the hash in base-32 (Nix-specific) format
    --base64                                 # Print the hash in base-64 format
    --sri                                    # Print the hash in SRI format
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm ('md5', 'sha1', 'sha256', or 'sha512')
    ...paths: path                           # Files to hash
]

# Print the hash of the NAR serialisation of paths.
export extern "nix hash path" [
    --base16                                 # Print the hash in base-16 format
    --base32                                 # Print the hash in base-32 (Nix-specific) format
    --base64                                 # Print the hash in base-64 format
    --sri                                    # Print the hash in SRI format
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm ('md5', 'sha1', 'sha256', or 'sha512')
    ...paths: path                           # Paths to hash
]

# Convert hashes to base-16.
export extern "nix hash to-base16" [
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm, for hashes that do not name one
    ...hashes: string                   # Hashes to convert
]

# Convert hashes to the Nix base-32 encoding.
export extern "nix hash to-base32" [
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm, for hashes that do not name one
    ...hashes: string                   # Hashes to convert
]

# Convert hashes to base-64.
export extern "nix hash to-base64" [
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm, for hashes that do not name one
    ...hashes: string                   # Hashes to convert
]

# Convert hashes to SRI.
export extern "nix hash to-sri" [
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm, for hashes that do not name one
    ...hashes: string                   # Hashes to convert
]

# Generate and convert Nix signing keys.
export extern "nix key" []

# Print the public key of a secret key read from stdin.
export extern "nix key convert-secret-to-public" []

# Generate a secret key for signing store paths.
export extern "nix key generate-secret" [
    --key-name: string    # Name of the key, as cache.example.org-1
]

# Create or inspect NAR files.
export extern "nix nar" []

# Print the contents of a file inside a NAR file.
export extern "nix nar cat" [
    nar: path             # The NAR file
    path: string     # The file inside the NAR to print, like /share/man/man1/hello.1.gz
]

# Serialise a path to stdout in NAR format.
export extern "nix nar dump-path" [
    path: path            # The path to serialise
]

# Serialise a path to stdout in NAR format.
export extern "nix nar pack" [
    path: path            # The path to serialise
]

# List the contents of a NAR file.
export extern "nix nar ls" [
    --directory(-d)       # Show directories rather than their contents
    --json                # Produce output in JSON format, suitable for consumption by another program
    --long(-l)            # Show detailed file information
    --recursive(-R)       # List subdirectories recursively
    nar: path             # The NAR file
    path: string     # The directory inside the NAR to list, like /
]

# Print shell code for the build environment of a derivation.
export extern "nix print-dev-env" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --profile: path                 # The profile to update
    --redirect                      # Redirect a store path to a mutable location
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manage content-addressed derivation realisations.
export extern "nix realisation" []

# Query information about realisations.
export extern "nix realisation info" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    ...nix-flags-1
    ...nix-flags-4
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show the configuration (deprecated alias of config show).
export extern "nix show-config" [
    --json                # Produce output in JSON format, suitable for consumption by another program
    name?: string@nix-settings.name  # Only show the value of this setting
]

# Show the contents of store derivations (deprecated alias of derivation show).
export extern "nix show-derivation" [
    --recursive(-r)                 # Include the dependencies of the specified derivations
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Work with store derivations.
export extern "nix derivation" []

# Add a store derivation, read as JSON from stdin.
export extern "nix derivation add" []

# Show the contents of store derivations.
export extern "nix derivation show" [
    --recursive(-r)                 # Include the dependencies of the specified derivations
    ...nix-flags-1
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manipulate a Nix store.
@example "List a contents of the store path, on a remote store" "nix store --store <https_cache_nixos_org> ls /nix/store/<checksum-package-version_ext>"
export extern "nix store" []

# Add a file to the store.
export extern "nix store add-file" [
    --dry-run                # Show what this command would do without doing it
    --name(-n): string  # Name of the store path
    path: path               # The file to add
]

# Add a path to the store.
export extern "nix store add-path" [
    --dry-run                # Show what this command would do without doing it
    --name(-n): string  # Name of the store path
    path: path               # The path to add
]

# Print the contents of a file in the store.
export extern "nix store cat" [
    path: path            # The file in the store to print
]

# Copy signatures between stores.
export extern "nix store copy-sigs" [
    --substituter(-s): string  # Store to read signatures from
    ...nix-flags-1
    ...nix-flags-4
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Delete paths from the store.
@example "Delete a specific store path (must be unused)" "nix store delete /nix/store/<checksum-package-version_ext>"
export extern "nix store delete" [
    --ignore-liveness               # Do not check whether the paths are reachable from a root
    ...nix-flags-1
    ...nix-flags-4
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show the differences between two closures.
@example "Show the differences in versions between two store paths, with their respective dependencies" "nix store diff-closures /nix/store/<checksum-package-version_ext> /nix/store/<checksum-package-version_ext>"
export extern "nix store diff-closures" [
    ...nix-flags-1
    --inputs-from: string     # Use the inputs of the specified flake as registry entries
    before: nix-installable        # The closure to compare from
    after: nix-installable         # The closure to compare to
]

# Serialise a store path to stdout in NAR format.
export extern "nix store dump-path" [
    ...nix-flags-1
    ...nix-flags-4
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Collect garbage in the store.
export extern "nix store gc" [
    --dry-run             # Show what this command would do without doing it
    --max: string    # Stop after freeing n bytes of disk space
]

# List the contents of a store path.
export extern "nix store ls" [
    --directory(-d)       # Show directories rather than their contents
    --json                # Produce output in JSON format, suitable for consumption by another program
    --long(-l)            # Show detailed file information
    --recursive(-R)       # List subdirectories recursively
    path: path            # The store path to list
]

# Rewrite paths to be content-addressed.
export extern "nix store make-content-addressed" [
    (
        --from: string         # URL of the source Nix store
        | --to: string         # URL of the destination Nix store
    )?
    --json                          # Produce output in JSON format, suitable for consumption by another program
    ...nix-flags-1
    ...nix-flags-4
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Replace identical files in the store with hard links.
export extern "nix store optimise" []

# Test the connection to a store.
export extern "nix store ping" [
    --json                # Print the result as JSON
]

# Print the store path with a hash part.
export extern "nix store path-from-hash-part" [
    hash_part: string  # The hash part of the store path
    --store: string    # The store to query
]

# Download a file into the store.
export extern "nix store prefetch-file" [
    --executable                                  # Make the file executable (hashes it as a NAR)
    --expected-hash: string                       # The expected hash of the file
    --hash-type: string@[md5 sha1 sha256 sha512]  # Hash algorithm ('md5', 'sha1', 'sha256', or 'sha512')
    --json                                        # Produce output in JSON format, suitable for consumption by another program
    --name: string                           # Name of the store path (default: the file's name)
    --unpack                                      # Unpack the archive into the store
    url: string                              # The URL to download
]

# Repair store paths.
export extern "nix store repair" [
    ...nix-flags-1
    ...nix-flags-4
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Sign store paths.
export extern "nix store sign" [
    --key-file(-k): path            # File holding the secret key
    ...nix-flags-1
    ...nix-flags-4
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Verify the integrity of store paths.
export extern "nix store verify" [
    --no-contents                   # Do not verify the contents of each store path
    --no-trust                      # Do not verify whether each store path is trusted
    --sigs-needed(-n): int          # Signatures each path needs
    --substituter(-s): string  # Store to read signatures from
    ...nix-flags-1
    ...nix-flags-4
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Copy build logs between stores.
export extern "nix store copy-log" [
    (
        --from: string        # URL of the source Nix store
        | --to: string        # URL of the destination Nix store
    )?
    ...nix-flags-1
    --inputs-from: string     # Use the inputs of the specified flake as registry entries
    ...installables: nix-installable  # Packages whose build logs to copy
]

# Check the Nix installation for problems.
export extern "nix doctor" []

# Upgrade Nix to the latest stable version.
export extern "nix upgrade-nix" [
    --dry-run                   # Show what this command would do without doing it
    --nix-store-paths-url: string  # URL of the file containing store paths of the latest Nix release
    --profile(-p): path    # The profile Nix is installed in
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
