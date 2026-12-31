# Completions for cargo-generate (`cargo generate`, `cargo gen`), which starts a project from a
# template, in the completion language. Load with `use cargo-generate-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_GEN_HOSTS = {
    "gh:": "A GitHub repository, as gh:owner/repo"
    "gl:": "A GitLab repository, as gl:owner/repo"
    "bb:": "A Bitbucket repository, as bb:owner/repo"
    "sr:": "A SourceHut repository, as sr:owner/repo"
    "https://": "A git URL"
    "ssh://": "A git URL over ssh"
}

# The cargo-generate config: the file --config names, or $CARGO_HOME/cargo-generate.toml.
def cargo-gen-config [config?: string]: nothing -> record {
    let home = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo)
    let file = $config | default ($home | path join cargo-generate.toml)
    if ($file | path exists) { try { open --raw $file | from toml } catch { {} } } else { {} }
}

# The favorite templates of the config.
def cargo-gen-favorites [--config(-c): string]: nothing -> table<name: string, description: string> {
    cargo-gen-config $config | get -o favorites | default {} | transpose name spec
    | each {|f| {name: $f.name, description: ($f.spec.description? | default ($f.spec.git? | default ($f.spec.path? | default '')))} }
}

# The placeholders of ./cargo-generate.toml and the default values of the config.
def cargo-gen-variables [--config(-c): string]: nothing -> table<value: string, description: string> {
    let local = if ('cargo-generate.toml' | path exists) {
        try {
            open cargo-generate.toml | get -o placeholders | default {} | transpose value spec
            | each {|p| {value: $p.value, description: ($p.spec.prompt? | default '')} }
        } catch { [] }
    } else { [] }
    let defaults = cargo-gen-config $config | get -o values | default {} | transpose value default
        | each {|v| {value: $v.value, description: $"default: ($v.default)"} }
    $local ++ $defaults | uniq-by value
}

# A template repository: a host prefix with owner/repo, or a URL.
type cargo-gen-repo = [host: string@$CARGO_GEN_HOSTS owner: text "/" repo: string]

# --- cargo generate -------------------------------------------------------------------------------

# Generate a project from a template.
@at-most-one [--git --path --favorite --test --list-favorites]
@at-most-one [--branch --tag --revision]
@at-most-one [--lib --bin]
@at-most-one [--verbose --quiet]
@requires [--quiet] [--continue-on-error]
@requires [--silent] [--name]
export extern "cargo generate(gen)" [
    template?: string@cargo-gen-favorites.name | cargo-gen-repo | path  # Favorite, repository or directory of the template
    subfolder?: string  # Subfolder of the template repository
    --list-favorites  # List the favorites of the config
    --git(-g): cargo-gen-repo  # Git repository of the template
    --branch(-b): string  # Branch of the repository
    --tag(-t): string  # Tag of the repository
    --revision(-r --rev): string  # Revision of the repository
    --path(-p): directory  # Local directory of the template
    --favorite: string@cargo-gen-favorites.name  # Favorite of the config
    --test  # Expand this directory as a template and run `cargo test` on it
    --skip-submodules  # Don't clone the submodules
    --identity(-i): path  # SSH key to clone with
    --gitconfig: path  # gitconfig to use
    --name(-n): string  # Project name
    --force(-f)  # Keep the project name as given, instead of kebab-case
    --destination: directory  # Directory to create the project in
    --init  # Generate into the current directory, without a project directory
    --overwrite(-o)  # Overwrite files that exist
    --vcs: string@[git none]  # Version control to initialize (default: git)
    --force-git-init  # Initialize git even inside another repository
    --lib  # Set crate_type to lib
    --bin  # Set crate_type to bin
    --define(-d)*: [key: string@cargo-gen-variables "=" value: string]  # Set a template value, KEY=VALUE
    --values-file(--template-values-file): path  # TOML file with template values
    --silent(-s)  # Don't prompt; fail on a value that is missing
    --config(-c): path  # cargo-generate config to use
    --allow-commands(-a)  # Run the template's hooks without asking
    --continue-on-error  # Keep going after an error
    --no-workspace  # Don't add the project to a workspace it lands in
    --verbose(-v)  # Say more
    --quiet(-q)  # Say only errors (needs --continue-on-error)
    --help(-h)  # Print help
    --version(-V)  # Print the version
    --
    ...test_args: string  # Arguments for `cargo test`, with --test
]
