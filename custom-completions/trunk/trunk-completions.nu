# Completions for trunk, which builds and serves Rust WebAssembly web apps, written in the
# completion language.
#
# Profiles, features, examples and proxy backends come from the project's Cargo.toml and
# Trunk.toml. Switches that Trunk.toml can also set take an optional true or false.

# The config of the project: Trunk.toml or .trunk.toml.
def trunk-config []: nothing -> record {
    for file in [Trunk.toml .trunk.toml] {
        if ($file | path exists) { return (try { open --raw $file | from toml } catch { {} }) }
    }
    {}
}

# The crate's Cargo.toml.
def trunk-cargo []: nothing -> record {
    if ('Cargo.toml' | path exists) { try { open --raw Cargo.toml | from toml } catch { {} } } else { {} }
}

# Cargo profiles: Trunk.toml's, dev, release and those of Cargo.toml.
def trunk-profiles []: nothing -> table<value: string, description: string> {
    let configured = trunk-config | get -o build.cargo_profile | if ($in | is-empty) { [] } else { [{value: ($in | into string), description: 'Set in Trunk.toml'}] }
    let custom = trunk-cargo | get -o profile | default {} | columns | each {|p| {value: $p, description: 'Profile of Cargo.toml'} }
    $configured ++ [[value description]; [dev 'Development profile'] [release 'Release profile']] ++ $custom | uniq-by value
}

# The crate's features.
def trunk-features []: nothing -> table<value: string, description: string> {
    trunk-cargo | get -o features | default {} | columns | each {|f| {value: $f, description: 'Feature'} }
}

# The crate's examples: those of Cargo.toml and of examples/.
def trunk-examples []: nothing -> table<value: string, description: string> {
    let declared = trunk-cargo | get -o example | default [] | where { get -o name | is-not-empty } | each {|e| {value: $e.name, description: 'Example'} }
    let files = if ('examples' | path exists) { %ls examples | where type == file and ($it.name | str ends-with .rs) | each {|f| {value: ($f.name | path parse | get stem), description: 'Example'} } } else { [] }
    $declared ++ $files | uniq-by value
}

# The proxy backends of Trunk.toml.
def trunk-proxy-backends []: nothing -> table<value: string, description: string> {
    trunk-config | get -o proxy | default [] | where { get -o backend | is-not-empty } | each {|p|
        let rewrite = $p | get -o rewrite | default ''
        {value: ($p.backend | into string), description: (if ($rewrite | is-empty) { 'Proxy of Trunk.toml' } else { $"Proxy of Trunk.toml, rewriting ($rewrite)" })}
    }
}

# Options of a build
type trunk-build-flags = (
    --html-output: string                           # The name of the HTML file to write in the output directory
    --release?: bool                                # Build in release mode
    --cargo-profile: string@trunk-profiles.value    # Build with this cargo profile
    --dist(-d): directory                           # Where to write the app (default: dist)
    --frozen?: bool                                 # Require Cargo.lock and the cache to be up to date
    --locked?: bool                                 # Require Cargo.lock to be up to date
    --public-url: string                            # The URL the app is served from
    --public-url-no-trailing-slash-fix?: bool       # Don't add a trailing slash to --public-url
    --no-default-features?: bool                    # Disable the default features
    (
        --all-features?: bool                       # Enable all features
        | --features*: list<string@trunk-features.value>  # Enable these features
    )?
    --filehash?: bool                               # Put a hash of the content in the file names
    --example: string@trunk-examples.value          # Build this example
    --root-certificate: path                        # Trust this root certificate when downloading tools
    --accept-invalid-certs?: bool                   # Accept invalid certificates when downloading tools
    --minify(-M)?: bool                             # Minify the assets
    --no-sri?: bool                                 # Don't add subresource integrity attributes
    --allow-self-closing-script?: bool              # Warn about self-closing script tags instead of failing
    --required-version: string                      # Fail unless trunk's version matches this requirement
    --help(-h)                                      # Print help
)

# Options of watching
type trunk-watch-flags = (
    --watch(-w)*: path                              # Watch this file or directory
    --ignore(-i)*: string                           # Don't watch paths matching this pattern
    --poll                                          # Poll for changes instead of using events
    --poll-interval: string                         # How often to poll, as 5s
    --enable-cooldown                               # Ignore changes made while a build runs
    --clear(-c)                                     # Clear the screen before each build
)

# Print help or the version.
@example "Initialize trunk in a repository" "trunk init"
@example "Run all applicable linters and formatters on changed files" "trunk check"
@example "Run linters and formatters on specific files" "trunk check <path_to_file1> <path_to_file2>"
@example "Format files in place" "trunk fmt"
@example "Print an action's execution history" "trunk actions history <action>"
export extern trunk [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Build, bundle and serve Rust WebAssembly web apps.
@global [--config --verbose --quiet --log --skip-version-check --offline --color --no-color]
export extern trunk [
    --config: path                                  # The Trunk.toml to use, or its directory
    (
        --verbose(-v)*                              # Log more (-vv: trace)
        | --quiet(-q)                               # Log only warnings and errors
        | --log: string                             # Log with this RUST_LOG filter
    )?
    --skip-version-check                            # Don't check for a newer trunk
    --offline?: bool                                # Don't access the network
    (
        --color: string@[auto always never]         # When to use colours
        | --no-color                                # Don't use colours
    )?
]

# Build the app and its assets.
@example "Build for production at a specific output directory" "trunk build --release -d <path_to_distribution>"
@example "Build with a specific public URL path for hosting in a subdirectory" "trunk build --release --public-url /<path_to_app_subdirectory>"
export extern "trunk build" [
    target?: path                                   # The HTML file to build from (default: index.html)
    ...trunk-build-flags
]

# Build the app, and again on changes.
export extern "trunk watch" [
    target?: path                                   # The HTML file to build from (default: index.html)
    ...trunk-watch-flags
    ...trunk-build-flags
]

# Build the app on changes and serve it.
@requires [--proxy-rewrite --proxy-ws --proxy-insecure --proxy-no-system-proxy --proxy-no-redirect] [--proxy-backend]
@example "Build the application in release mode and serve it locally" "trunk serve --release"
@example "Build the application and serve it on a specific port" "trunk serve -p <port>"
export extern "trunk serve" [
    target?: path                                   # The HTML file to build from (default: index.html)
    --address(-a)*: string                          # Listen on this address
    --prefer-address-family(-A): string@[ipv4 ipv6] # Prefer this address family for localhost
    --port(-p): int                                 # Listen on this port (default: 8080)
    --alias*: string                                # Also accept requests for this host name
    --disable-address-lookup?: bool                 # Don't list the network addresses at start
    --open?: bool                                   # Open the app in the browser
    --no-autoreload?: bool                          # Don't reload the page on changes
    --no-error-reporting?: bool                     # Don't show build errors in the page
    --no-spa?: bool                                 # Don't serve index.html for unknown paths
    --ws-protocol: string@[ws wss]                  # The protocol of the reload socket
    --ws-base: string                               # The path of the reload socket
    --tls-key-path: path                            # Serve HTTPS with this private key
    --tls-cert-path: path                           # Serve HTTPS with this certificate
    --serve-base: string                            # Serve the app under this path
    --disable-csp?: bool                            # Don't send a Content-Security-Policy header
    --proxy-backend: string@trunk-proxy-backends.value  # Proxy requests to this backend
    --proxy-rewrite: string                         # Rewrite this path prefix when proxying
    --proxy-ws                                      # Proxy WebSocket connections too
    --proxy-insecure                                # Accept invalid certificates of the backend
    --proxy-no-system-proxy                         # Don't use the system's proxy to reach the backend
    --proxy-no-redirect                             # Don't follow redirects of the backend
    ...trunk-watch-flags
    ...trunk-build-flags
]

# Delete the output directory.
export extern "trunk clean" [
    --dist(-d): directory                           # The output directory (default: dist)
    --cargo                                         # Also run cargo clean
    --preserve*: string                             # Keep the files matching this pattern
    --tools(-t)                                     # Also delete the downloaded tools
    --help(-h)                                      # Print help
]

# Show trunk's config.
export extern "trunk config" [
    --help(-h)                                      # Print help
]

# Print the config, before the command line's options.
export extern "trunk config show" [
    --help(-h)                                      # Print help
]

# Print the JSON schema of Trunk.toml.
export extern "trunk config generate-schema" [
    output?: path                                   # Write it to this file (default: stdout)
    --help(-h)                                      # Print help
]

# Show the tools trunk uses.
@example "List all available tools and their status" "trunk tools list"
@example "Enable a tool at a specific version" "trunk tools enable <tool>@<version>"
export extern "trunk tools" [
    --help(-h)                                      # Print help
]

# Print the installed and default versions of the tools.
export extern "trunk tools show" [
    --help(-h)                                      # Print help
]

# Print a completion script.
export extern "trunk completions" [
    --help(-h)                                      # Print help
]

# Print the completion script of Bash.
export extern "trunk completions bash" []

# Print the completion script of Elvish.
export extern "trunk completions elvish" []

# Print the completion script of Fish.
export extern "trunk completions fish" []

# Print the completion script of PowerShell.
export extern "trunk completions power-shell" []

# Print the completion script of Zsh.
export extern "trunk completions zsh" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
