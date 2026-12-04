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

# Build, run and manage software with Nix.
export extern nix [
    --offline                                          # Disable substituters and consider all previously downloaded files up-to-date
    --option*: [name: string@nix-settings.name, value: string@nix-settings.value]  # Set a nix.conf setting: --option NAME VALUE
    --refresh                                          # Consider all previously downloaded files out-of-date
    --debug                                            # Set the logging verbosity level to 'debug'
    --log-format: string@[raw internal-json bar bar-with-logs]  # Set the format of log output; one of raw, internal-json, bar or bar-with-logs
    --print-build-logs(-L)                             # Print full build logs on standard error
    (
        --quiet                                        # Decrease the logging verbosity level
        | --verbose(-v)                                # Increase the logging verbosity level
    )?
    --[no-]accept-flake-config                         # Enable the accept-flake-config setting
    --access-tokens: string@none                       # Set the access-tokens setting
    --[no-]allow-dirty                                 # Enable the allow-dirty setting
    --[no-]allow-import-from-derivation                # Enable the allow-import-from-derivation setting
    --[no-]allow-new-privileges                        # Enable the allow-new-privileges setting
    --[no-]allow-symlinked-store                       # Enable the allow-symlinked-store setting
    --[no-]allow-unsafe-native-code-during-evaluation  # Enable the allow-unsafe-native-code-during-evaluation setting
    --allowed-impure-host-deps: string@none            # Set the allowed-impure-host-deps setting
    --allowed-uris: string@none                        # Set the allowed-uris setting
    --allowed-users: string@none                       # Set the allowed-users setting
    --[no-]auto-optimise-store                         # Enable the auto-optimise-store setting
    --bash-prompt: string@none                         # Set the bash-prompt setting
    --bash-prompt-suffix: string@none                  # Set the bash-prompt-suffix setting
    --build-hook: string@none                          # Set the build-hook setting
    --build-poll-interval: string@none                 # Set the build-poll-interval setting
    --build-users-group: string@none                   # Set the build-users-group setting
    --builders: string@none                            # Set the builders setting
    --[no-]builders-use-substitutes                    # Enable the builders-use-substitutes setting
    --commit-lockfile-summary: string@none             # Set the commit-lockfile-summary setting
    --[no-]compress-build-log                          # Enable the compress-build-log setting
    --connect-timeout: string@none                     # Set the connect-timeout setting
    --cores: string@none                               # Set the cores setting
    --diff-hook: string@none                           # Set the diff-hook setting
    --download-attempts: string@none                   # Set the download-attempts setting
    --[no-]enforce-determinism                         # Enable the enforce-determinism setting
    --[no-]eval-cache                                  # Enable the eval-cache setting
    --experimental-features: string@none               # Set the experimental-features setting
    --extra-access-tokens: string@none                 # Append to the access-tokens setting
    --extra-allowed-impure-host-deps: string@none      # Append to the allowed-impure-host-deps setting
    --extra-allowed-uris: string@none                  # Append to the allowed-uris setting
    --extra-allowed-users: string@none                 # Append to the allowed-users setting
    --extra-experimental-features: string@none         # Append to the experimental-features setting
    --extra-extra-platforms: string@none               # Append to the extra-platforms setting
    --extra-hashed-mirrors: string@none                # Append to the hashed-mirrors setting
    --extra-ignored-acls: string@none                  # Append to the ignored-acls setting
    --extra-nix-path: string@none                      # Append to the nix-path setting
    --extra-platforms: string@none                     # Set the extra-platforms setting
    --extra-plugin-files: string@none                  # Append to the plugin-files setting
    --extra-sandbox-paths: string@none                 # Append to the sandbox-paths setting
    --extra-secret-key-files: string@none              # Append to the secret-key-files setting
    --extra-substituters: string@none                  # Append to the substituters setting
    --extra-system-features: string@none               # Append to the system-features setting
    --extra-trusted-public-keys: string@none           # Append to the trusted-public-keys setting
    --extra-trusted-substituters: string@none          # Append to the trusted-substituters setting
    --extra-trusted-users: string@none                 # Append to the trusted-users setting
    --[no-]fallback                                    # Enable the fallback setting
    --[no-]filter-syscalls                             # Enable the filter-syscalls setting
    --flake-registry: string@none                      # Set the flake-registry setting
    --[no-]fsync-metadata                              # Enable the fsync-metadata setting
    --gc-reserved-space: string@none                   # Set the gc-reserved-space setting
    --hashed-mirrors: string@none                      # Set the hashed-mirrors setting
    --http-connections: string@none                    # Set the http-connections setting
    --[no-]http2                                       # Enable the http2 setting
    --ignored-acls: string@none                        # Set the ignored-acls setting
    --[no-]impersonate-linux-26                        # Enable the impersonate-linux-26 setting
    --[no-]keep-build-log                              # Enable the keep-build-log setting
    --[no-]keep-derivations                            # Enable the keep-derivations setting
    --[no-]keep-env-derivations                        # Enable the keep-env-derivations setting
    --[no-]keep-failed                                 # Enable the keep-failed setting
    --[no-]keep-going                                  # Enable the keep-going setting
    --[no-]keep-outputs                                # Enable the keep-outputs setting
    --log-lines: string@none                           # Set the log-lines setting
    --max-build-log-size: string@none                  # Set the max-build-log-size setting
    --max-free: string@none                            # Set the max-free setting
    --max-jobs: string@none                            # Set the max-jobs setting
    --max-silent-time: string@none                     # Set the max-silent-time setting
    --min-free: string@none                            # Set the min-free setting
    --min-free-check-interval: string@none             # Set the min-free-check-interval setting
    --nar-buffer-size: string@none                     # Set the nar-buffer-size setting
    --narinfo-cache-negative-ttl: string@none          # Set the narinfo-cache-negative-ttl setting
    --narinfo-cache-positive-ttl: string@none          # Set the narinfo-cache-positive-ttl setting
    --netrc-file: string@none                          # Set the netrc-file setting
    --nix-path: string@none                            # Set the nix-path setting
    --plugin-files: string@none                        # Set the plugin-files setting
    --post-build-hook: string@none                     # Set the post-build-hook setting
    --pre-build-hook: string@none                      # Set the pre-build-hook setting
    --[no-]preallocate-contents                        # Enable the preallocate-contents setting
    --[no-]print-missing                               # Enable the print-missing setting
    --[no-]pure-eval                                   # Enable the pure-eval setting
    --relaxed-sandbox                                  # Enable sandboxing, but allow builds to disable it
    --repeat: string@none                              # Set the repeat setting
    --[no-]require-sigs                                # Enable the require-sigs setting
    --[no-]restrict-eval                               # Enable the restrict-eval setting
    --[no-]run-diff-hook                               # Enable the run-diff-hook setting
    --[no-]sandbox                                     # Enable sandboxing
    --sandbox-build-dir: string@none                   # Set the sandbox-build-dir setting
    --sandbox-dev-shm-size: string@none                # Set the sandbox-dev-shm-size setting
    --[no-]sandbox-fallback                            # Enable the sandbox-fallback setting
    --sandbox-paths: string@none                       # Set the sandbox-paths setting
    --secret-key-files: string@none                    # Set the secret-key-files setting
    --[no-]show-trace                                  # Enable the show-trace setting
    --stalled-download-timeout: string@none            # Set the stalled-download-timeout setting
    --store: string@none                               # Set the store setting
    --[no-]substitute                                  # Enable the substitute setting
    --substituters: string@none                        # Set the substituters setting
    --[no-]sync-before-registering                     # Enable the sync-before-registering setting
    --system: string@none                              # Set the system setting
    --system-features: string@none                     # Set the system-features setting
    --tarball-ttl: string@none                         # Set the tarball-ttl setting
    --timeout: string@none                             # Set the timeout setting
    --[no-]trace-function-calls                        # Enable the trace-function-calls setting
    --trusted-public-keys: string@none                 # Set the trusted-public-keys setting
    --trusted-substituters: string@none                # Set the trusted-substituters setting
    --trusted-users: string@none                       # Set the trusted-users setting
    --[no-]use-case-hack                               # Enable the use-case-hack setting
    --[no-]use-registries                              # Enable the use-registries setting
    --[no-]use-sqlite-wal                              # Enable the use-sqlite-wal setting
    --user-agent-suffix: string@none                   # Set the user-agent-suffix setting
    --[no-]warn-dirty                                  # Enable the warn-dirty setting
]

# Print help or the version.
export extern nix [
    (
        --help       # Show usage information
        | --version  # Show version information
    )
]

# Build derivations and link their results.
export extern "nix build" [
    (
        --dry-run                   # Show what this command would do without doing it
        | --rebuild                 # Rebuild an already built package and compare the result to the existing store paths
    )?
    --json                          # Produce output in JSON format, suitable for consumption by another program
    (
        --no-link                   # Do not create symlinks to the build results
        | --out-link(-o): path      # Path
    )?
    --print-out-paths               # Print the resulting output paths
    --stdin                         # Read installables from standard input
    --profile: path                 # The profile to update
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Start a shell with the build environment of a derivation.
export extern "nix develop" [
    (
        --build                          # Run the build phase
        | --check                        # Run the check phase
        | --command(-c): string@command  # Command to run in the environment
        | --configure                    # Run the configure phase
        | --install                      # Run the install phase
        | --installcheck                 # Run the installcheck phase
        | --phase                        # The stdenv phase to run (e.g. build or configure)
        | --unpack                       # Run the unpack phase
    )?
    --ignore-environment(-i)             # Clear the entire environment (except those specified with --keep)
    --keep(-k): string@none              # Name
    --profile: path                      # The profile to update
    --redirect                           # Redirect a store path to a mutable location
    --unset(-u)                          # Name
    --arg: string@none                   # Pass the value expr as the argument name to Nix functions
    --argstr: string@none                # Pass the string string as the argument name to Nix functions
    --eval-store: string@none            # The Nix store to use for evaluations
    --impure                             # Allow access to mutable paths and repositories
    --include(-I): path                  # Path
    --override-flake: string@none        # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file               # Commit changes to the flake's lock file
        | --no-write-lock-file           # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable       # Use the inputs of the specified flake as registry entries
    --no-registries                      # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file            # Do not allow any updates to the flake's lock file
        | --recreate-lock-file           # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none        # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none          # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                         # Operate on the store derivation rather than its outputs
    (
        --expr: string@none              # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path               # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manage flakes.
export extern "nix flake" []

# Copy a flake and its inputs to a store.
export extern "nix flake archive" [
    --dry-run                       # Show what this command would do without doing it
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --to: string@none               # URI of the destination Nix store
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Check that a flake evaluates and its checks pass.
export extern "nix flake check" [
    --no-build                      # Do not build checks
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Clone a flake's repository.
export extern "nix flake clone" [
    --dest(-f): path                # Path
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show a flake's metadata (deprecated alias of metadata).
export extern "nix flake info" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Create a flake in the working directory from a template.
export extern "nix flake init" [
    --template(-t): nix-installable  # Template
    --arg: string@none               # Pass the value expr as the argument name to Nix functions
    --argstr: string@none            # Pass the string string as the argument name to Nix functions
    --eval-store: string@none        # The Nix store to use for evaluations
    --impure                         # Allow access to mutable paths and repositories
    --include(-I): path              # Path
    --override-flake: string@none    # Override the flake registries, redirecting original-ref to resolved-ref
]

# Create missing lock file entries.
export extern "nix flake lock" [
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    --commit-lock-file              # Commit changes to the flake's lock file
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show a flake's metadata.
export extern "nix flake metadata" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Create a flake in a new directory from a template.
export extern "nix flake new" [
    --template(-t): nix-installable  # Template
    --arg: string@none               # Pass the value expr as the argument name to Nix functions
    --argstr: string@none            # Pass the string string as the argument name to Nix functions
    --eval-store: string@none        # The Nix store to use for evaluations
    --impure                         # Allow access to mutable paths and repositories
    --include(-I): path              # Path
    --override-flake: string@none    # Override the flake registries, redirecting original-ref to resolved-ref
    dest_dir: path                   # The directory to create the flake in
]

# Download a flake's source into the store.
export extern "nix flake prefetch" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show a flake's outputs.
export extern "nix flake show" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --legacy                        # Show the contents of the legacyPackages output
    --all-systems                   # Show flake outputs for all systems, not just this one
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Update a flake's lock file.
export extern "nix flake update" [
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    --commit-lock-file              # Commit changes to the flake's lock file
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manage the configuration.
export extern "nix config" []

# Show the configuration.
export extern "nix config show" [
    --json                # Produce output in JSON format, suitable for consumption by another program
    name?: string@nix-settings.name  # Only show the value of this setting
]

# Show help about nix or a subcommand.
export extern "nix help" [
    ...subcommand: string@none  # The command to show help for, like flake show
]

# Manage profiles.
export extern "nix profile" []

# Show the closure differences between profile versions.
export extern "nix profile diff-closures" [
    --profile: path       # The profile to update
]

# Show all versions of a profile.
export extern "nix profile history" [
    --profile: path                # The profile to update
    --arg: string@none             # Pass the value expr as the argument name to Nix functions
    --argstr: string@none          # Pass the string string as the argument name to Nix functions
    --eval-store: string@none      # The Nix store to use for evaluations
    --impure                       # Allow access to mutable paths and repositories
    --include(-I): path            # Path
    --override-flake: string@none  # Override the flake registries, redirecting original-ref to resolved-ref
]

# Install packages into a profile.
export extern "nix profile install" [
    --profile: path                 # The profile to update
    --priority: string@none         # The priority of the package in the profile
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# List the packages of a profile.
export extern "nix profile list" [
    --json                         # Print the list as JSON
    --profile: path                # The profile to update
    --arg: string@none             # Pass the value expr as the argument name to Nix functions
    --argstr: string@none          # Pass the string string as the argument name to Nix functions
    --eval-store: string@none      # The Nix store to use for evaluations
    --impure                       # Allow access to mutable paths and repositories
    --include(-I): path            # Path
    --override-flake: string@none  # Override the flake registries, redirecting original-ref to resolved-ref
]

# Remove packages from a profile.
export extern "nix profile remove" [
    --profile: path                       # The profile to update
    --arg: string@none                    # Pass the value expr as the argument name to Nix functions
    --argstr: string@none                 # Pass the string string as the argument name to Nix functions
    --eval-store: string@none             # The Nix store to use for evaluations
    --impure                              # Allow access to mutable paths and repositories
    --include(-I): path                   # Path
    --override-flake: string@none         # Override the flake registries, redirecting original-ref to resolved-ref
    ...elements: string@nix-profile-elements  # Packages to remove, by name or index
]

# Roll a profile back to its previous version.
export extern "nix profile rollback" [
    --dry-run             # Show what this command would do without doing it
    --profile: path       # The profile to update
    --to: string@none     # The profile version to roll back to
]

# Upgrade packages of a profile to their latest versions.
export extern "nix profile upgrade" [
    --profile: path                       # The profile to update
    --arg: string@none                    # Pass the value expr as the argument name to Nix functions
    --argstr: string@none                 # Pass the string string as the argument name to Nix functions
    --eval-store: string@none             # The Nix store to use for evaluations
    --impure                              # Allow access to mutable paths and repositories
    --include(-I): path                   # Path
    --override-flake: string@none         # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file                # Commit changes to the flake's lock file
        | --no-write-lock-file            # Do not write the flake's newly generated lock file
    )?
    --inputs-from: string@none            # Use the inputs of the specified flake as registry entries
    --no-registries                       # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file             # Do not allow any updates to the flake's lock file
        | --recreate-lock-file            # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none         # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none           # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                          # Operate on the store derivation rather than its outputs
    (
        --expr: string@none               # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path                # File
    )?
    ...elements: string@nix-profile-elements  # Packages to upgrade, by name or index
]

# Delete the old versions of a profile.
export extern "nix profile wipe-history" [
    --dry-run                  # Show what this command would do without doing it
    --older-than: string@none  # Delete versions older than the specified age. age must be in the format Nd, where N denotes
    --profile: path            # The profile to update
]

# Start an interactive Nix expression evaluator.
export extern "nix repl" [
    --arg: string@none             # Pass the value expr as the argument name to Nix functions
    --argstr: string@none          # Pass the string string as the argument name to Nix functions
    --eval-store: string@none      # The Nix store to use for evaluations
    --impure                       # Allow access to mutable paths and repositories
    --include(-I): path            # Path
    --override-flake: string@none  # Override the flake registries, redirecting original-ref to resolved-ref
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Run an app or package.
export extern "nix run" [
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    installable?: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # The app or package to run
    ...program_arguments: string@none  # Arguments for the program (put -- before options)
]

# Search for packages.
export extern "nix search" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Start a shell with some packages available.
export extern "nix shell" [
    --command(-c): string@command   # Command to run in the shell, with its arguments
    --ignore-environment(-i)        # Clear the entire environment (except those specified with --keep)
    --keep(-k): string@none         # Name
    --unset(-u)                     # Name
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Bundle an application into a self-contained file.
export extern "nix bundle" [
    --bundler                       # Use a custom bundler instead of the default (github:NixOS/bundlers)
    --out-link(-o): path            # Path
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Copy paths between stores.
export extern "nix copy" [
    (
        --from: string@none          # URL of the source Nix store
        | --to: string@none          # URL of the destination Nix store
    )?
    --no-check-sigs                  # Do not require that paths are signed by trusted keys
    --substitute-on-destination(-s)  # Whether to try substitutes on the destination store (only supported by SSH stores)
    --arg: string@none               # Pass the value expr as the argument name to Nix functions
    --argstr: string@none            # Pass the string string as the argument name to Nix functions
    --eval-store: string@none        # The Nix store to use for evaluations
    --impure                         # Allow access to mutable paths and repositories
    --include(-I): path              # Path
    --override-flake: string@none    # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file           # Commit changes to the flake's lock file
        | --no-write-lock-file       # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable   # Use the inputs of the specified flake as registry entries
    --no-registries                  # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file        # Do not allow any updates to the flake's lock file
        | --recreate-lock-file       # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none    # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none      # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                            # Apply the operation to every store path
    --derivation                     # Operate on the store derivation rather than its outputs
    (
        --expr: string@none          # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path           # File
    )?
    --no-recursive                   # Apply operation to specified paths only
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Open the Nix expression of a package in $EDITOR.
export extern "nix edit" [
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Evaluate a Nix expression.
@at-most-one [--json --raw --write-to]
@at-most-one [--json --raw]
export extern "nix eval" [
    --apply                         # Apply the function expr to each argument
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --raw                           # Print strings without quotes or escaping
    --read-only                     # Do not instantiate each evaluated derivation. This improves performance, but can cause
    --write-to                      # Write a string or attrset of strings to path
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Reformat code with the flake's formatter.
export extern "nix fmt" [
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show the build log of a store path or installable.
export extern "nix log" [
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Query information about store paths.
export extern "nix path-info" [
    --closure-size(-S)              # Print the sum of the sizes of the NAR serialisations of the closure of each path
    --human-readable(-h)            # With -s and -S, print sizes in a human-friendly format such as 5.67G
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --sigs                          # Show signatures
    --size(-s)                      # Print the size of the NAR serialisation of each path
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                           # Apply the operation to every store path
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    --recursive(-r)                 # Apply operation to closure of the specified paths
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manage the flake registry.
export extern "nix registry" []

# Add a flake registry entry.
export extern "nix registry add" [
    --registry                     # The registry to operate on
    --arg: string@none             # Pass the value expr as the argument name to Nix functions
    --argstr: string@none          # Pass the string string as the argument name to Nix functions
    --eval-store: string@none      # The Nix store to use for evaluations
    --impure                       # Allow access to mutable paths and repositories
    --include(-I): path            # Path
    --override-flake: string@none  # Override the flake registries, redirecting original-ref to resolved-ref
    from_url: string@nix-flakes    # The flake reference to redirect, like nixpkgs
    to_url: string@nix-flakes      # The flake reference it should resolve to
]

# List the flake registries.
export extern "nix registry list" []

# Pin a flake to its current version in the user registry.
export extern "nix registry pin" [
    --registry                     # The registry to operate on
    --arg: string@none             # Pass the value expr as the argument name to Nix functions
    --argstr: string@none          # Pass the string string as the argument name to Nix functions
    --eval-store: string@none      # The Nix store to use for evaluations
    --impure                       # Allow access to mutable paths and repositories
    --include(-I): path            # Path
    --override-flake: string@none  # Override the flake registries, redirecting original-ref to resolved-ref
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Remove a flake registry entry.
export extern "nix registry remove" [
    --registry                            # The registry to operate on
    url: string@nix-registry-entries      # The registry entry to remove
]

# Show why a package depends on another.
export extern "nix why-depends" [
    --all(-a)                       # Show all edges in the dependency graph leading from package to dependency, rather than just
    --precise                       # For each edge in the dependency graph, show the files in the parent that cause the
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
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
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm ('md5', 'sha1', 'sha256', or 'sha512'). Optional as can also be gotten from
    ...hashes: string@none                   # Hashes to convert
]

# Convert hashes to the Nix base-32 encoding.
export extern "nix hash to-base32" [
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm ('md5', 'sha1', 'sha256', or 'sha512'). Optional as can also be gotten from
    ...hashes: string@none                   # Hashes to convert
]

# Convert hashes to base-64.
export extern "nix hash to-base64" [
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm ('md5', 'sha1', 'sha256', or 'sha512'). Optional as can also be gotten from
    ...hashes: string@none                   # Hashes to convert
]

# Convert hashes to SRI.
export extern "nix hash to-sri" [
    --type: string@[md5 sha1 sha256 sha512]  # Hash algorithm ('md5', 'sha1', 'sha256', or 'sha512'). Optional as can also be gotten from
    ...hashes: string@none                   # Hashes to convert
]

# Generate and convert Nix signing keys.
export extern "nix key" []

# Print the public key of a secret key read from stdin.
export extern "nix key convert-secret-to-public" []

# Generate a secret key for signing store paths.
export extern "nix key generate-secret" [
    --key-name            # Identifier of the key (e.g. cache.example.org-1)
]

# Create or inspect NAR files.
export extern "nix nar" []

# Print the contents of a file inside a NAR file.
export extern "nix nar cat" [
    nar: path             # The NAR file
    path: string@none     # The file inside the NAR to print, like /share/man/man1/hello.1.gz
]

# Serialise a path to stdout in NAR format.
export extern "nix nar dump-path" [
    path: path            # The path to serialise
]

# List the contents of a NAR file.
export extern "nix nar ls" [
    --directory(-d)       # Show directories rather than their contents
    --json                # Produce output in JSON format, suitable for consumption by another program
    --long(-l)            # Show detailed file information
    --recursive(-R)       # List subdirectories recursively
    nar: path             # The NAR file
    path: string@none     # The directory inside the NAR to list, like /
]

# Print shell code for the build environment of a derivation.
export extern "nix print-dev-env" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --profile: path                 # The profile to update
    --redirect                      # Redirect a store path to a mutable location
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manage content-addressed derivation realisations.
export extern "nix realisation" []

# Query information about realisations.
export extern "nix realisation info" [
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                           # Apply the operation to every store path
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    --recursive(-r)                 # Apply operation to closure of the specified paths
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show the configuration (deprecated alias of config show).
export extern "nix show-config" [
    --json                # Produce output in JSON format, suitable for consumption by another program
    name?: string@nix-settings.name  # Only show the value of this setting
]

# Show the contents of store derivations.
export extern "nix show-derivation" [
    --recursive(-r)                 # Include the dependencies of the specified derivations
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Manipulate a Nix store.
export extern "nix store" []

# Add a file to the store.
export extern "nix store add-file" [
    --dry-run                # Show what this command would do without doing it
    --name(-n): string@none  # Name
    path: path               # The file to add
]

# Add a path to the store.
export extern "nix store add-path" [
    --dry-run                # Show what this command would do without doing it
    --name(-n): string@none  # Name
    path: path               # The path to add
]

# Print the contents of a file in the store.
export extern "nix store cat" [
    path: path            # The file in the store to print
]

# Copy signatures between stores.
export extern "nix store copy-sigs" [
    --substituter(-s): string@none  # Store-uri
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                           # Apply the operation to every store path
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    --recursive(-r)                 # Apply operation to closure of the specified paths
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Delete paths from the store.
export extern "nix store delete" [
    --ignore-liveness               # Do not check whether the paths are reachable from a root
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                           # Apply the operation to every store path
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    --recursive(-r)                 # Apply operation to closure of the specified paths
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Show the differences between two closures.
export extern "nix store diff-closures" [
    --arg: string@none             # Pass the value expr as the argument name to Nix functions
    --argstr: string@none          # Pass the string string as the argument name to Nix functions
    --eval-store: string@none      # The Nix store to use for evaluations
    --impure                       # Allow access to mutable paths and repositories
    --include(-I): path            # Path
    --override-flake: string@none  # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file         # Commit changes to the flake's lock file
        | --no-write-lock-file     # Do not write the flake's newly generated lock file
    )?
    --inputs-from: string@none     # Use the inputs of the specified flake as registry entries
    --no-registries                # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file      # Do not allow any updates to the flake's lock file
        | --recreate-lock-file     # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none  # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none    # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                   # Operate on the store derivation rather than its outputs
    (
        --expr: string@none        # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path         # File
    )?
    before: nix-installable        # The closure to compare from
    after: nix-installable         # The closure to compare to
]

# Serialise a store path to stdout in NAR format.
export extern "nix store dump-path" [
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                           # Apply the operation to every store path
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    --recursive(-r)                 # Apply operation to closure of the specified paths
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Collect garbage in the store.
export extern "nix store gc" [
    --dry-run             # Show what this command would do without doing it
    --max: string@none    # Stop after freeing n bytes of disk space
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
        --from: string@none         # URL of the source Nix store
        | --to: string@none         # URL of the destination Nix store
    )?
    --json                          # Produce output in JSON format, suitable for consumption by another program
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                           # Apply the operation to every store path
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    --recursive(-r)                 # Apply operation to closure of the specified paths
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
    hash_part: string@none  # The hash part of the store path
    --store: string@none    # The store to query
]

# Download a file into the store.
export extern "nix store prefetch-file" [
    --executable                                  # Make the resulting file executable. Note that this causes the resulting hash to be a NAR
    --expected-hash                               # The expected hash of the file
    --hash-type: string@[md5 sha1 sha256 sha512]  # Hash algorithm ('md5', 'sha1', 'sha256', or 'sha512')
    --json                                        # Produce output in JSON format, suitable for consumption by another program
    --name: string@none                           # Override the name component of the resulting store path. It defaults to the base name of the file
    --unpack                                      # Unpack the archive into the store
    url: string@none                              # The URL to download
]

# Repair store paths.
export extern "nix store repair" [
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                           # Apply the operation to every store path
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    --recursive(-r)                 # Apply operation to closure of the specified paths
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Sign store paths.
export extern "nix store sign" [
    --key-file(-k): path            # File
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                           # Apply the operation to every store path
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    --recursive(-r)                 # Apply operation to closure of the specified paths
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Verify the integrity of store paths.
export extern "nix store verify" [
    --no-contents                   # Do not verify the contents of each store path
    --no-trust                      # Do not verify whether each store path is trusted
    --sigs-needed(-n)               # N
    --substituter(-s): string@none  # Store-uri
    --arg: string@none              # Pass the value expr as the argument name to Nix functions
    --argstr: string@none           # Pass the string string as the argument name to Nix functions
    --eval-store: string@none       # The Nix store to use for evaluations
    --impure                        # Allow access to mutable paths and repositories
    --include(-I): path             # Path
    --override-flake: string@none   # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file          # Commit changes to the flake's lock file
        | --no-write-lock-file      # Do not write the flake's newly generated lock file
    )?
    --inputs-from: nix-installable  # Use the inputs of the specified flake as registry entries
    --no-registries                 # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file       # Do not allow any updates to the flake's lock file
        | --recreate-lock-file      # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none   # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none     # Update a specific flake input (ignoring its previous entry in the lock file)
    --all                           # Apply the operation to every store path
    --derivation                    # Operate on the store derivation rather than its outputs
    (
        --expr: string@none         # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path          # File
    )?
    --recursive(-r)                 # Apply operation to closure of the specified paths
    ...installables: [flake: string@nix-flakes ("#" attr: string@nix-flake-attrs)?]  # Installables: FLAKE#ATTR
]

# Copy build logs between stores.
export extern "nix store copy-log" [
    (
        --from: string@none        # URL of the source Nix store
        | --to: string@none        # URL of the destination Nix store
    )?
    --arg: string@none             # Pass the value expr as the argument name to Nix functions
    --argstr: string@none          # Pass the string string as the argument name to Nix functions
    --eval-store: string@none      # The Nix store to use for evaluations
    --impure                       # Allow access to mutable paths and repositories
    --include(-I): path            # Path
    --override-flake: string@none  # Override the flake registries, redirecting original-ref to resolved-ref
    (
        --commit-lock-file         # Commit changes to the flake's lock file
        | --no-write-lock-file     # Do not write the flake's newly generated lock file
    )?
    --inputs-from: string@none     # Use the inputs of the specified flake as registry entries
    --no-registries                # Don't allow lookups in the flake registries. This option is deprecated; use
    (
        --no-update-lock-file      # Do not allow any updates to the flake's lock file
        | --recreate-lock-file     # Recreate the flake's lock file from scratch
    )?
    --override-input: string@none  # Override a specific flake input (e.g. dwarffs/nixpkgs). This implies --no-write-lock-file
    --update-input: string@none    # Update a specific flake input (ignoring its previous entry in the lock file)
    --derivation                   # Operate on the store derivation rather than its outputs
    (
        --expr: string@none        # Interpret installables as attribute paths relative to the Nix expression expr
        | --file(-f): path         # File
    )?
    ...installables: nix-installable  # Packages whose build logs to copy
]

# Check the Nix installation for problems.
export extern "nix doctor" []

# Upgrade Nix to the latest stable version.
export extern "nix upgrade-nix" [
    --dry-run                   # Show what this command would do without doing it
    --nix-store-paths-url       # The URL of the file that contains the store paths of the latest Nix release
    --profile(-p): string@none  # Profile-dir
]
