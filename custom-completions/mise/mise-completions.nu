# Completions for mise (mise-en-place), polyglot dev-tools, env vars, and task runner.
# Load with `use mise-completions.nu *`.

# --- Constant value sets --------------------------------------------------------------------------

const MISE_LOG_LEVELS = {
    trace: "Verbose trace diagnostics"
    debug: "Detailed debug logging"
    info: "Standard informational output"
    warn: "Warnings and errors only"
    warning: "Alias for warn"
    error: "Errors only"
}

const MISE_SHELLS = {
    bash: "Bourne Again SHell"
    elvish: "Elvish shell"
    fish: "Friendly Interactive SHell"
    nu: "Nushell"
    pwsh: "PowerShell"
    powershell: "Alias for pwsh"
    xonsh: "Xonsh Python-powered shell"
    zsh: "Z shell"
}

const MISE_COMPLETION_SHELLS = {
    bash: "Bourne Again SHell completions"
    fish: "Friendly Interactive SHell completions"
    nu: "Nushell completions"
    nushell: "Alias for nu"
    powershell: "PowerShell completions"
    pwsh: "Alias for powershell"
    zsh: "Z shell completions"
}

const MISE_BACKENDS = {
    aqua: "Aqua declarative CLI binary registry"
    asdf: "asdf-vm community plugin ecosystem"
    cargo: "Rust crates compiled or installed via cargo/binstall"
    conda: "Conda / Mambaforge package ecosystem"
    core: "Built-in native mise core tool implementations"
    dotnet: "NET global tools via dotnet tool"
    forgejo: "Forgejo release artifacts"
    gem: "RubyGems executables"
    github: "GitHub release assets"
    gitlab: "GitLab release assets"
    go: "Go binaries installed via go install"
    http: "Direct HTTP/tarball archive downloads"
    npm: "Node.js packages via npm/bun/pnpm"
    packslip: "Packslip attested packages"
    pipx: "Isolated Python CLI apps via uvx/pipx"
    pypi: "Alias for pipx/PyPI packages"
    s3: "Amazon S3 bucket artifacts"
    spinel: "Spinel package backend"
    spm: "Swift Package Manager CLI tools"
    vfox: "VersionFox plugin ecosystem"
}

const MISE_CORE_TOOLS = {
    node: "Node.js JavaScript runtime"
    python: "Python programming language"
    go: "Go programming language"
    rust: "Rust toolchain via rustup"
    ruby: "Ruby programming language"
    java: "Java Development Kit"
    bun: "Bun all-in-one JavaScript runtime"
    deno: "Deno JavaScript and TypeScript runtime"
    zig: "Zig programming language and toolchain"
    erlang: "Erlang/OTP runtime"
    elixir: "Elixir programming language"
    swift: "Swift programming language"
    uv: "Astral fast Python package and project manager"
    pnpm: "Performant Node package manager"
    yarn: "Yarn package manager"
    jq: "Command-line JSON processor"
    ripgrep: "Fast line-oriented regex search tool"
    fd: "Fast user-friendly alternative to find"
    fzf: "Command-line fuzzy finder"
    gh: "GitHub official CLI"
    just: "Command runner"
    watchexec: "Execute commands in response to file modifications"
    usage: "CLI specification and completion tool"
    direnv: "Directory-scoped environment loader"
    terraform: "Infrastructure as code tool"
    kubectl: "Kubernetes command-line tool"
    helm: "Kubernetes package manager"
    neovim: "Hyperextensible Vim-based text editor"
    cmake: "Cross-platform build-system generator"
    ninja: "Small build system with a focus on speed"
    golangci-lint: "Fast Go linters runner"
    shellcheck: "Static analysis tool for shell scripts"
    shfmt: "Shell parser, formatter, and interpreter"
    stylua: "Opinionated Lua code formatter"
    sops: "Secrets OPerationS encrypted file editor"
    age: "Simple modern file encryption tool"
}

const MISE_VERSION_TAGS = {
    latest: "Newest available stable release"
    lts: "Latest Long-Term Support release"
    system: "Bypass mise and fall through to system binary"
}

const MISE_TASK_OUTPUTS = {
    prefix: "Prefix each output line with the task name"
    interleave: "Print task stdout/stderr directly as lines arrive"
    keep-order: "Stream first task live and print others in definition order"
    replacing: "Replace previous stdout status line with each new line"
    summary: "Hold task output until completion and print full output on failure"
    timed: "Display only stdout lines remaining on screen over 1 second"
    quiet: "Deprecated alias for interleave with suppressed metadata"
    silent: "Suppress all task and mise output except errors"
}

const MISE_TASK_CACHE_MODES = {
    read-write: "Read entries on cache hits and upload new task artifacts (default)"
    read-only: "Read cached task artifacts without uploading"
    write-only: "Upload newly built task artifacts without reading cache"
    local-only: "Use local disk task cache only and skip remote server"
    none: "Disable task artifact caching for this invocation"
}

const MISE_AUDIT_FORMATS = {
    table: "Human-readable vulnerability table (default)"
    json: "Machine-readable JSON vulnerability report"
    sarif: "Static Analysis Results Interchange Format (SARIF)"
}

const MISE_TOML_TYPES = {
    infer: "Infer TOML scalar or collection type automatically (default)"
    string: "Store value as TOML string"
    integer: "Store value as TOML integer"
    float: "Store value as TOML float"
    bool: "Store value as TOML boolean"
    list: "Store value as TOML array"
    set: "Store value as deduplicated TOML array"
}

const MISE_SEARCH_MATCH_TYPES = {
    fuzzy: "Fuzzy subsequence match (default)"
    contains: "Case-insensitive substring match"
    equal: "Exact tool short-name match"
}

const MISE_TASK_SORT_COLUMNS = {
    name: "Sort tasks alphabetically by name (default)"
    alias: "Sort tasks by configured aliases"
    description: "Sort tasks by description text"
    source: "Sort tasks by defining config file path"
}

const MISE_SORT_ORDERS = {
    asc: "Sort ascending (default)"
    desc: "Sort descending"
}

const MISE_PLATFORMS = {
    linux-x64: "Linux x86_64 (glibc)"
    linux-arm64: "Linux aarch64 (glibc)"
    linux-x64-musl: "Linux x86_64 (musl)"
    linux-arm64-musl: "Linux aarch64 (musl)"
    macos-arm64: "macOS Apple Silicon (arm64)"
    macos-x64: "macOS Intel (x86_64)"
    windows-x64: "Windows x86_64"
    windows-arm64: "Windows ARM64"
}

const MISE_CHECKSUM_ALGORITHMS = {
    blake3: "BLAKE3 cryptographic hash (default)"
    sha256: "SHA-256 cryptographic hash"
}

const MISE_WINDOWS_LAUNCHERS = {
    cmd: "Generate .cmd batch wrapper script (default)"
    exe: "Copy native mise-shim.exe launcher"
}

const MISE_OCI_ENGINES = {
    auto: "Prefer podman and fall back to docker (default)"
    podman: "Run OCI container with Podman"
    docker: "Run OCI container with Docker"
}

const MISE_WATCH_CLEAR_MODES = {
    clear: "Clear terminal screen before each run"
    reset: "Reset terminal state and scrollback before each run"
}

const MISE_WATCH_ON_BUSY = {
    do-nothing: "Ignore file events while tasks are running (default)"
    queue: "Queue one follow-up run after current run finishes"
    restart: "Terminate running tasks and restart immediately"
    signal: "Send configured signal to running tasks"
}

const MISE_WATCH_WRAP_MODES = {
    group: "Run task inside a process group (default)"
    session: "Run task inside a new process session"
    none: "Do not wrap the spawned task process"
}

const MISE_WATCH_EMIT_EVENTS = {
    none: "Do not emit file event metadata to child tasks (default)"
    environment: "Pass trigger events in WATCHEXEC_* environment variables"
    stdio: "Pass trigger events as plain lines on stdin"
    file: "Write trigger events to a temporary file"
    json-stdio: "Pass trigger events as JSON lines on stdin"
    json-file: "Write trigger events as JSON lines to a temporary file"
}

const MISE_WATCH_FS_EVENTS = {
    access: "File or directory read/access events"
    create: "File or directory creation events"
    remove: "File or directory deletion events"
    rename: "File or directory rename/move events"
    modify: "File data modification events"
    metadata: "Permissions or timestamp metadata events"
}

const MISE_COLOR_MODES = {
    auto: "Detect terminal color support automatically (default)"
    always: "Always emit ANSI color escapes"
    never: "Disable ANSI color escapes"
}

const MISE_BOOTSTRAP_PARTS = {
    plugins: "Package manager plugins declared in [bootstrap.plugins]"
    packages: "System packages declared in [bootstrap.packages]"
    accounts: "OS user and group accounts"
    files: "Managed system files and directories"
    ssh: "Authorized SSH keys and ~/.ssh/config entries"
    services: "Managed user and system services"
    firewall: "Host firewall rules"
    compose: "Docker Compose projects"
    repos: "Cloned Git repositories"
    dotfiles: "Tracked user dotfiles"
    mise-shell-activate: "Shell startup mise activation lines"
    macos-defaults: "macOS defaults preferences"
    settings: "Bootstrap settings plugins"
    macos-launchd-agents: "macOS LaunchAgents"
    macos-launchd-daemons: "macOS LaunchDaemons"
    linux-systemd-units: "Linux systemd user units"
    user: "User login shell configuration"
    tools: "Configured mise development tools"
    task: "Bootstrap post-setup task"
    final-hook: "Bootstrap final completion hook"
}

const MISE_SETTINGS = {
    activate_aggressive: "Keep mise tool directories ahead of PATH entries added after activate"
    activate_shims: "Add shims directory during mise activate"
    all_compile: "Compile Node.js, Python, Ruby, and Erlang from source"
    always_keep_download: "Retain downloaded archives after installation"
    always_keep_install: "Retain partial installation directory on failure"
    arch: "Override target CPU architecture for precompiled binaries"
    asdf_compat: "Write .tool-versions files compatible with asdf"
    auto_env: "Automatically load platform config environments"
    auto_install: "Install missing tools automatically on demand"
    auto_install_disable_tools: "Tools excluded from automatic on-demand installation"
    cache_prune_age: "Maximum age of unused cache files before pruning"
    cargo.binstall: "Use cargo-binstall for precompiled cargo crates"
    ceiling_paths: "Parent directory boundaries where config discovery stops"
    ci: "Enable non-interactive CI behavior"
    color: "Enable ANSI colors in terminal output"
    color_theme: "Interactive picker theme (auto, default, charm, base16, catppuccin, dracula)"
    debug: "Enable debug logging globally"
    default_config_filename: "Default filename for newly created project config files"
    default_tool_versions_filename: "Filename read for .tool-versions compatibility"
    disable_backends: "Backends disabled during tool resolution"
    disable_default_registry: "Disable short-name mapping through built-in tool registry"
    disable_hints: "Hint IDs to suppress (or * for all)"
    disable_tools: "Tools ignored even when listed in config files"
    download_cache: "Reuse finished archive downloads across installs"
    enable_backends: "Allowlist of permitted tool backends"
    enable_tools: "Allowlist of permitted configured tools"
    env: "Active configuration environments (e.g. development, staging)"
    env_cache: "Cache computed environments on disk across nested invocations"
    env_file: "Dotenv filenames automatically loaded from project directories"
    env_shell_expand: "Expand $VAR and ${VAR:-default} expressions inside [env]"
    exec_auto_install: "Automatically install missing tools during mise exec"
    experimental: "Enable experimental mise features and subcommands"
    fetch_remote_versions_cache: "TTL for cached remote version listings"
    fetch_remote_versions_timeout: "HTTP timeout when querying remote versions"
    github_attestations: "Verify GitHub artifact attestations on supported downloads"
    global_config_file: "Override path to global config.toml"
    gpg_verify: "Verify OpenPGP signatures on Node.js and Swift downloads"
    http_timeout: "HTTP connection and read timeout"
    idiomatic_version_file_enable_tools: "Tools allowed to read idiomatic files (.nvmrc, .python-version)"
    install_before: "Global minimum release age filter for installs"
    jobs: "Number of parallel install or task jobs"
    legacy_version_file: "Deprecated alias for idiomatic_version_file_enable_tools"
    lockfile: "Read and update mise.lock lockfiles"
    locked: "Require pre-resolved download URLs from mise.lock"
    log_level: "Minimum diagnostic log level (trace, debug, info, warn, error)"
    node.compile: "Compile Node.js from source instead of downloading binaries"
    node.corepack: "Enable Corepack automatically on new Node.js installations"
    node.mirror_url: "Custom mirror URL for Node.js distributions"
    not_found_auto_install: "Auto-install missing tools from shell command-not-found hook"
    npm.bun: "Use bun instead of npm for npm: backend installs"
    npm.package_manager: "Package manager for npm: backend (npm, bun, pnpm, aube)"
    offline: "Run without network requests using cached metadata only"
    paranoid: "Strict security hardening flags (config, env_files, plugins, provenance)"
    pin: "Pin exact resolved tool versions when running mise use"
    pipx.uvx: "Use uvx instead of pipx for pipx:/pypi: backend tools"
    plugin_autoupdate_last_check_duration: "Interval between plugin update checks"
    python.compile: "Compile CPython from source instead of precompiled indygreg builds"
    python.uv_venv_auto: "Automatically create and activate uv virtualenvs"
    quiet: "Suppress non-error informational messages"
    raw: "Connect tool installs and tasks directly to terminal stdio"
    silent: "Suppress all mise and task output except errors"
    status.missing_tools: "When prompt hook warns about uninstalled tools"
    status.show_env: "Display active environment variable summary on directory change"
    status.show_tools: "Display active tool versions on directory change"
    task.output: "Default task runner output mode (prefix, interleave, keep-order, summary)"
    task.remote_no_cache: "Bypass local cache for remote task files"
    task.run_auto_install: "Auto-install missing tools before running tasks"
    task.timings: "Print elapsed duration after each completed task"
    trusted_config_paths: "Directories whose mise.toml files are trusted automatically"
    unix_default_file_shell_args: "Default shell and flags for file-based tasks on Unix"
    unix_default_inline_shell_args: "Default shell and flags for inline TOML tasks on Unix"
    verbose: "Show verbose installation and task execution details"
    yes: "Automatically answer yes to interactive prompts"
}

# --- Dynamic local config & filesystem providers (`mise.toml`, `.tool-versions`, `installs/`) ------

def mise-resolve-data-dir []: nothing -> string {
    let env_dir = ($env | get -o MISE_DATA_DIR | default "")
    if not ($env_dir | is-empty) {
        return ($env_dir | path expand)
    }
    let xdg_data = ($env | get -o XDG_DATA_HOME | default "")
    if not ($xdg_data | is-empty) {
        return ($xdg_data | path join "mise")
    }
    let home = ($nu.home-dir | default ($env | get -o HOME | default ""))
    ($home | path join ".local" "share" "mise")
}

def mise-discover-configs []: nothing -> list<string> {
    mut found = []
    mut dir = $env.PWD
    let names = [
        "mise.local.toml"
        ".mise.local.toml"
        "mise.toml"
        ".mise.toml"
        ".mise/config.toml"
        ".config/mise.toml"
        ".config/mise/config.toml"
    ]
    loop {
        for n in $names {
            let candidate = ($dir | path join $n)
            if ($candidate | path exists) and (($candidate | path type) == "file") {
                $found = ($found | append $candidate)
            }
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            break
        }
        $dir = $parent
    }
    let global_cfg = (($env | get -o MISE_GLOBAL_CONFIG_FILE | default "") | str trim)
    if not ($global_cfg | is-empty) and (($global_cfg | path expand | path exists)) {
        $found = ($found | append ($global_cfg | path expand))
    } else {
        let home = ($nu.home-dir | default ($env | get -o HOME | default ""))
        let xdg_cfg = ($env | get -o XDG_CONFIG_HOME | default ($home | path join ".config"))
        let default_global = ($xdg_cfg | path join "mise" "config.toml")
        if ($default_global | path exists) {
            $found = ($found | append $default_global)
        }
    }
    $found | uniq
}

def mise-find-project-root []: nothing -> string {
    mut dir = $env.PWD
    let markers = ["mise.toml" ".mise.toml" ".mise" ".config/mise.toml" ".config/mise" ".tool-versions"]
    loop {
        for m in $markers {
            if (($dir | path join $m) | path exists) {
                return $dir
            }
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            break
        }
        $dir = $parent
    }
    $env.PWD
}

def mise-read-toml [file: string]: nothing -> record {
    try {
        open --raw $file | from toml
    } catch {
        {}
    }
}

# Tasks from `[tasks]` across `mise*.toml` and executable scripts in `.mise/tasks/` or `mise-tasks/`.
export def mise-tasks []: nothing -> table<value: string, description: string> {
    mut out = []
    for cfg in (mise-discover-configs) {
        let data = (mise-read-toml $cfg)
        let tasks_tbl = ($data | get -o tasks | default {})
        if (($tasks_tbl | describe) | str starts-with "record") {
            let src = ($cfg | path basename)
            for entry in ($tasks_tbl | transpose k v) {
                let vtype = ($entry.v | describe)
                if ($vtype | str starts-with "record") {
                    let hide = ($entry.v | get -o hide | default false)
                    if not $hide {
                        let desc = ($entry.v | get -o description | default $"Task in ($src)")
                        $out = ($out | append {value: $entry.k, description: ($desc | into string)})
                        let aliases = ($entry.v | get -o alias | default [])
                        let alist = if (($aliases | describe) == "string") { [$aliases] } else { $aliases }
                        for a in $alist {
                            $out = ($out | append {value: ($a | into string), description: $"Alias for ($entry.k) in ($src)"})
                        }
                    }
                } else if $vtype == "string" {
                    $out = ($out | append {value: $entry.k, description: $"($entry.v) (($src))"})
                } else {
                    $out = ($out | append {value: $entry.k, description: $"Task in ($src)"})
                }
            }
        }
    }
    let root = (mise-find-project-root)
    for rel_dir in [".mise/tasks" "mise-tasks" ".mise-tasks" ".config/mise/tasks"] {
        let tdir = ($root | path join $rel_dir)
        if ($tdir | path exists) and (($tdir | path type) == "dir") {
            let files = (try { glob $"($tdir)/**/*" } catch { [] })
            for f in $files {
                if (($f | path type) == "file") {
                    let rel = ($f | path relative-to $tdir | str replace -a "\\" "/")
                    let base = ($rel | path basename)
                    if not ($base | str starts-with "_") and not ($base | str starts-with ".") {
                        let stem_rel = if ($rel | str contains "/") {
                            let parent = ($rel | path dirname)
                            let stem = ($rel | path parse | get stem)
                            $"($parent)/($stem)"
                        } else {
                            ($rel | path parse | get stem)
                        }
                        let task_name = ($stem_rel | str replace -a "/" ":")
                        $out = ($out | append {value: $task_name, description: $"File task (($rel_dir)/($rel))"})
                    }
                }
            }
        }
    }
    if ($out | is-empty) { return [] }
    $out | uniq-by value
}

# Configured tools in `[tools]` and `.tool-versions`, keyed by `tool` for relational sequence joins.
export def mise-configured-tools []: nothing -> table<tool: string, description: string> {
    mut out = []
    for cfg in (mise-discover-configs) {
        let data = (mise-read-toml $cfg)
        let tools_tbl = ($data | get -o tools | default {})
        if (($tools_tbl | describe) | str starts-with "record") {
            let src = ($cfg | path basename)
            for entry in ($tools_tbl | transpose k v) {
                let vtype = ($entry.v | describe)
                let summary = if $vtype == "string" {
                    $entry.v
                } else if ($vtype | str starts-with "list") {
                    ($entry.v | each {|x| $x | into string } | str join ", ")
                } else if ($vtype | str starts-with "record") {
                    ($entry.v | get -o version | default "configured" | into string)
                } else {
                    ($entry.v | into string)
                }
                $out = ($out | append {tool: $entry.k, description: $"Configured (($summary)) in ($src)"})
            }
        }
    }
    let root = (mise-find-project-root)
    let tv_file = ($root | path join ".tool-versions")
    if ($tv_file | path exists) {
        let lines = (try { open --raw $tv_file | lines } catch { [] })
        for line in $lines {
            let trimmed = ($line | str trim)
            if not ($trimmed | is-empty) and not ($trimmed | str starts-with "#") {
                let parts = ($trimmed | split words)
                if ($parts | length) >= 2 {
                    let t = ($parts | first)
                    let vers = ($parts | skip 1 | str join ", ")
                    $out = ($out | append {tool: $t, description: $"Configured (($vers)) in .tool-versions"})
                }
            }
        }
    }
    let installs_dir = ((mise-resolve-data-dir) | path join "installs")
    if ($installs_dir | path exists) {
        let dirs = (try { %ls $installs_dir | where type == dir } catch { [] })
        for d in $dirs {
            let t = ($d.name | path basename)
            $out = ($out | append {tool: $t, description: "Installed in mise data directory"})
        }
    }
    if ($out | is-empty) { return [] }
    $out | uniq-by tool
}

# Installed and configured `(tool, version)` rows for narrowing `<tool>@<version>`.
export def mise-installed-versions []: nothing -> table<tool: string, version: string, description: string> {
    mut out = []
    let installs_dir = ((mise-resolve-data-dir) | path join "installs")
    if ($installs_dir | path exists) {
        let tool_dirs = (try { %ls $installs_dir | where type == dir } catch { [] })
        for td in $tool_dirs {
            let t = ($td.name | path basename)
            let ver_entries = (try { %ls $td.name } catch { [] })
            for ve in $ver_entries {
                let v = ($ve.name | path basename)
                if not ($v | str starts-with ".") {
                    $out = ($out | append {tool: $t, version: $v, description: $"Installed ($t) ($v)"})
                }
            }
        }
    }
    for cfg in (mise-discover-configs) {
        let data = (mise-read-toml $cfg)
        let tools_tbl = ($data | get -o tools | default {})
        if (($tools_tbl | describe) | str starts-with "record") {
            let src = ($cfg | path basename)
            for entry in ($tools_tbl | transpose k v) {
                let vtype = ($entry.v | describe)
                if $vtype == "string" {
                    $out = ($out | append {tool: $entry.k, version: $entry.v, description: $"Configured in ($src)"})
                } else if ($vtype | str starts-with "list") {
                    for item in $entry.v {
                        $out = ($out | append {tool: $entry.k, version: ($item | into string), description: $"Configured in ($src)"})
                    }
                } else if ($vtype | str starts-with "record") {
                    let ver = ($entry.v | get -o version | default "")
                    if not ($ver | is-empty) {
                        $out = ($out | append {tool: $entry.k, version: ($ver | into string), description: $"Configured in ($src)"})
                    }
                }
            }
        }
    }
    $out
}

# Environment profile names from `mise.<env>.toml`, `[env_sets]`, and common conventions.
export def mise-env-names []: nothing -> table<value: string, description: string> {
    mut out = []
    let root = (mise-find-project-root)
    let tomls = (try { %ls $root | where type == file } catch { [] })
    for f in $tomls {
        let base = ($f.name | path basename)
        # `mise.<ENV>.toml` or `mise.<ENV>.local.toml`, optionally dot-prefixed; plain `mise.toml` has none
        let mid = ($base | parse -r '^\.?mise\.(?<env>.+?)(?:\.local)?\.toml$' | get -o 0.env)
        if $mid != null and $mid != "local" {
            $out = ($out | append {value: $mid, description: $"Environment config (($base))"})
        }
    }
    for std_env in [
        {value: "development", description: "Development environment (mise.development.toml)"}
        {value: "dev", description: "Short development environment (mise.dev.toml)"}
        {value: "staging", description: "Staging environment (mise.staging.toml)"}
        {value: "production", description: "Production environment (mise.production.toml)"}
        {value: "prod", description: "Short production environment (mise.prod.toml)"}
        {value: "test", description: "Test environment (mise.test.toml)"}
        {value: "ci", description: "Continuous integration environment (mise.ci.toml)"}
    ] {
        $out = ($out | append $std_env)
    }
    $out | uniq-by value
}

# Configured `[env]` variable keys in `mise*.toml`.
export def mise-env-keys []: nothing -> table<value: string, description: string> {
    mut out = []
    for cfg in (mise-discover-configs) {
        let data = (mise-read-toml $cfg)
        let env_tbl = ($data | get -o env | default {})
        if (($env_tbl | describe) | str starts-with "record") {
            let src = ($cfg | path basename)
            for entry in ($env_tbl | transpose k v) {
                if $entry.k != "_" {
                    $out = ($out | append {value: $entry.k, description: $"Configured in [env] of ($src)"})
                }
            }
        }
    }
    if ($out | is-empty) { return [] }
    $out | uniq-by value
}

# Configured `[shell_alias]` / `[alias]` entries in `mise*.toml`.
export def mise-shell-aliases []: nothing -> table<value: string, description: string> {
    mut out = []
    for cfg in (mise-discover-configs) {
        let data = (mise-read-toml $cfg)
        let sa_tbl = ($data | get -o shell_alias | default {})
        if (($sa_tbl | describe) | str starts-with "record") {
            let src = ($cfg | path basename)
            for entry in ($sa_tbl | transpose k v) {
                $out = ($out | append {value: $entry.k, description: $"Shell alias -> ($entry.v | into string) (($src))"})
            }
        }
    }
    if ($out | is-empty) { return [] }
    $out | uniq-by value
}

# Configured `[vars]` keys in `mise*.toml`.
export def mise-vars-names []: nothing -> table<value: string, description: string> {
    mut out = []
    for cfg in (mise-discover-configs) {
        let data = (mise-read-toml $cfg)
        let vars_tbl = ($data | get -o vars | default {})
        if (($vars_tbl | describe) | str starts-with "record") {
            let src = ($cfg | path basename)
            for entry in ($vars_tbl | transpose k v) {
                $out = ($out | append {value: $entry.k, description: $"Var in ($src)"})
            }
        }
    }
    if ($out | is-empty) { return [] }
    $out | uniq-by value
}

# Dotted TOML keys in the active `mise*.toml` files for `mise config get|set|explain`.
export def mise-config-keys []: nothing -> table<value: string, description: string> {
    mut out = []
    for cfg in (mise-discover-configs) {
        let data = (mise-read-toml $cfg)
        let src = ($cfg | path basename)
        for top in ($data | transpose k v) {
            $out = ($out | append {value: $top.k, description: $"Top-level section in ($src)"})
            if (($top.v | describe) | str starts-with "record") {
                for sub in ($top.v | transpose sk sv) {
                    $out = ($out | append {value: $"($top.k).($sub.sk)", description: $"Key in ($src)"})
                }
            }
        }
    }
    if ($out | is-empty) { return [] }
    $out | uniq-by value
}

# --- Named open choice aliases & word sequences ---------------------------------------------------

type mise-open-env = string@mise-env-names | string
type mise-open-task = string@mise-tasks | string
type mise-open-backend = string@$MISE_BACKENDS | string
type mise-open-shell = string@$MISE_SHELLS | string
type mise-open-setting = string@$MISE_SETTINGS | string
type mise-open-config-key = string@mise-config-keys | string
type mise-open-shell-alias = string@mise-shell-aliases | string
type mise-open-tool = string@mise-configured-tools.tool | string@$MISE_CORE_TOOLS | string
type mise-open-signal = string@signals | string

type mise-tool-spec = [
    (
        backend: string@$MISE_BACKENDS ":" pkg: text
        | tool: string@mise-configured-tools.tool
        | tool: string@$MISE_CORE_TOOLS
        | tool: text
    )
    (
        "@"
        (
            version: string@mise-installed-versions.version
            | version: string@$MISE_VERSION_TAGS
            | version: text
        )
    )?
]

type mise-env-assign = [
    (key: string@mise-env-keys | key: string@env | key: text)
    ("=" value: text)?
]

type mise-setting-assign = [
    (key: string@$MISE_SETTINGS | key: text)
    ("=" value: text)?
]

type mise-var-assign = [
    (key: string@mise-vars-names | key: text)
    ("=" value: text)?
]

type mise-kv = [key: text "=" value: text]

# Sandbox & environment isolation flags shared by `mise exec` and `mise run`
type mise-sandbox-flags = (
    --allow-env*: string@env                            # Pass only specific env var through (implies --deny-env)
    --allow-net*: string                                # Allow network access only to specified host
    --allow-read*: path                                 # Allow filesystem reads from specified path
    --allow-write*: path                                # Allow filesystem writes to specified path
    --allow-unix*: path                                 # Allow connections to Unix socket path
    --deny-all                                          # Block reads, writes, network, and inherited env vars
    --deny-env                                          # Block environment variable inheritance except core vars
    --deny-net                                          # Block all outbound and inbound network access
    --deny-read                                         # Block filesystem reads outside system and tool dirs
    --deny-write                                        # Block filesystem writes outside temporary and device dirs
    --deny-unix                                         # Block Unix domain socket connections outside sandbox
    --fresh-env                                         # Bypass environment cache and recompute environment
    --no-deps                                           # Skip automatic dependency preparation before running
    (--secrets: list<string> | --secrets-all)?          # Grant specific comma-separated secrets or all project secrets
)

# Task definition fields shared by `mise tasks add` and `mise tasks set`
type mise-task-field-flags = (
    --alias(-a)*: string                                # Task alias name
    --depends(-d)*: mise-open-task                      # Upstream task dependency to run before this task
    --dir(-D): directory                                # Working directory to run the task inside
    --hide(-H)                                          # Hide task from default task listings
    --quiet(-q)                                         # Suppress mise metadata messages for this task
    --raw(-r)                                           # Connect task directly to terminal stdin/stdout/stderr
    --sources(-s)*: glob                                # Source file globs tracked for freshness checks
    --wait-for(-w)*: mise-open-task                     # Wait for task if it is also scheduled in the run
    --confirm: string                                   # Confirmation prompt message shown before running task
    --depends-post*: mise-open-task                     # Downstream task triggered after this task succeeds
    --description: string                               # Human-readable one-line task summary
    --env-var*: mise-kv                                 # Environment variable assignment KEY=VALUE for task
    --outputs*: glob                                    # Output file globs produced by the task
    --run-windows: string                               # Command string executed instead on Windows hosts
    --shell: string                                     # Custom shell command used to execute TOML task
    --silent                                            # Suppress all task and mise output except errors
    --tools*: mise-tool-spec                            # Extra tool@version dependencies required by task
    --usage: string                                     # Embedded usage KDL CLI spec for task arguments
)

# --- Root `mise` readings (`@global` options + root task shorthand & `--version`) -----------------

# Global workspace, environment, parallelism, and logging options accepted across all subcommands.
@global
export extern mise [
    --cd(-C): directory@cwd                             # Change working directory before running mise
    (
        --env(-E)*: list<mise-open-env>                 # Load mise.<ENV>.toml configuration environments
        | --profile(-P)*: list<mise-open-env>           # Set configuration profile (legacy alias for --env)
    )?
    --jobs(-j): int                                     # Number of parallel install or task jobs
    --yes(-y)                                           # Answer yes to all interactive confirmation prompts
    --raw                                               # Connect tasks and install commands directly to terminal
    --locked                                            # Require pre-resolved URLs from mise.lock
    (
        --quiet(-q)                                     # Suppress non-error informational messages
        | --silent                                      # Suppress all task and mise output except errors
        | --verbose(-v)*                                # Show extra diagnostic output (-vv for trace details)
        | --debug                                       # Set diagnostic log level to debug
        | --trace                                       # Set diagnostic log level to trace
        | --log-level: string@$MISE_LOG_LEVELS          # Set explicit diagnostic log level
    )?
    --help(-h)                                          # Print help information
]

# Run a configured task directly (`mise <task> [args...]`) or display the mise version.
export extern mise [
    --version(-V)                                       # Print mise version and exit
    --no-config                                         # Do not load any mise configuration files
    --no-env                                            # Do not load environment variables from config files
    --no-hooks                                          # Do not execute lifecycle hooks from config files
    --continue-on-error(-c)                             # Continue running remaining tasks even if one fails
    --force(-f)                                         # Run task even when declared outputs are up to date
    --dry-run(-n)                                       # Show tasks that would run without executing them
    --shell(-s): string                                 # Shell used to run TOML tasks
    --tool(-t)*: mise-tool-spec                         # Extra tools loaded alongside configured project tools
    --output: string@$MISE_TASK_OUTPUTS                 # Task output streaming style
    --timings                                           # Print elapsed time after each task finishes
    --no-timings                                        # Hide elapsed time printed after each task finishes
    task?: mise-open-task                               # Task to execute (shorthand for `mise run <task>`)
    ...task_args: string                                # Arguments forwarded to the task
]

# --- Shell activation & environment commands ------------------------------------------------------

# Generate shell initialization code to activate mise in the current interactive shell.
export extern "mise activate" [
    shell_type?: string@$MISE_SHELLS                    # Target shell to generate activation script for
    --shell(-s): string@$MISE_SHELLS                    # Target shell (legacy flag form)
    --quiet(-q)                                         # Suppress non-error warnings in generated script
    --no-hook-env                                       # Skip registering automatic prompt/chpwd hook-env calls
    --shims                                             # Prepend shims directory instead of dynamic PATH hook
    --status                                            # Show active tool and environment summary on activation
]

# Disable mise modifications in the current shell session.
export extern "mise deactivate" []

# Start a new interactive subshell with the project's mise tools and environment loaded.
export extern "mise en" [
    dir?: directory                                     # Project directory to enter (defaults to current directory)
    --shell(-s): string                                 # Shell executable to launch (defaults to $SHELL)
]

# Export environment variables and PATH entries computed by mise for a shell or JSON consumer.
export extern "mise env(e)" [
    ...tool: mise-tool-spec                             # Additional tool@version specs to include in PATH
    (
        --dotenv(-D)                                    # Format output as a .env KEY=VALUE file
        | --json(-J)                                    # Format output as a JSON key-value object
        | --json-extended                               # Format output as JSON with source metadata per variable
        | --shell(-s): string@$MISE_SHELLS              # Format output as shell export statements
    )?
    --redacted                                          # Include or inspect variables marked for redaction
    --values                                            # Print variable values only
    --paths                                             # Print computed PATH directories only
]

# Execute a shell command string with the configured mise tools and environment on PATH.
export extern "mise exec(x)" [
    --command(-c): string@(script sh)                         # Shell command string to execute (supports pipes)
    --allow-connect-port*: int                          # Allow outbound TCP connections to port (Linux Landlock)
    --jobs(-j): int                                     # Parallelism when auto-installing missing tools
    --raw                                               # Connect install commands directly to terminal stdio
    ...mise-sandbox-flags
    ...tool: mise-tool-spec                             # Tool@version overrides loaded before running command
]

# Execute an external command after `--` with the configured mise tools and environment on PATH.
export extern "mise exec(x)" [
    --allow-connect-port*: int                          # Allow outbound TCP connections to port (Linux Landlock)
    --jobs(-j): int                                     # Parallelism when auto-installing missing tools
    --raw                                               # Connect install commands directly to terminal stdio
    ...mise-sandbox-flags
    tool1?: mise-tool-spec                              # First tool@version override
    tool2?: mise-tool-spec                              # Second tool@version override
    tool3?: mise-tool-spec                              # Third tool@version override
    --
    ...command: string@command                          # Executable and arguments to run with mise environment
]

# Set tool versions strictly within the current interactive shell session (`MISE_<TOOL>_VERSION`).
export extern "mise shell(sh)" [
    --jobs(-j): int                                     # Parallelism when installing missing tools
    --unset(-u)                                         # Unset session-scoped tool version overrides
    --all                                               # Unset or apply across all session overrides
    --raw                                               # Connect install commands directly to terminal stdio
    ...tool: mise-tool-spec                             # Tool@version specs to activate in current shell
]

# Print directories that mise adds to PATH for active or specified tools.
export extern "mise bin-paths" [
    --bin-names                                         # List executable binary names instead of directories
    --json(-J)                                          # Output binary path entries as JSON
    ...tool: mise-tool-spec                             # Filter bin paths to specific tool@version entries
]

# --- Tool installation, selection, locking & inspection -------------------------------------------

# Install tool versions and record them in `mise.toml` (or global config with `-g`).
@example "Set global version for a package" "mise use -g <name>@<version>"
@example "Set local version for a package" "mise use <name>@<version>"
@example "Pass plugin options" 'mise use <name>\[<option1>=<option1_value>,<option2>=<option2_value>\]@<version>'
export extern "mise use(u)" [
    (
        --global(-g)                                    # Write tool versions to global ~/.config/mise/config.toml
        | --env(-e): mise-open-env                      # Write tool versions to mise.<ENV>.toml
        | --path(-p): path                              # Write tool versions to a specific config file path
        | --override                                    # Write tool versions to global config.override.toml
    )?
    --force(-f)                                         # Reinstall tool versions even if already installed
    --jobs(-j): int                                     # Number of tools to install in parallel
    --dry-run(-n)                                       # Preview config and install actions without changes
    --dry-run-code                                      # Exit non-zero in dry-run mode when work is needed
    (--pin | --fuzzy)?                                  # Pin exact resolved versions or save fuzzy prefixes
    --minimum-release-age(--before): string             # Require releases older than duration or date (alias --before)
    --raw                                               # Connect install stdio directly to terminal
    --remove*: mise-open-tool                           # Remove specified tools from target config file
    --postinstall: string                               # Shell command executed after installing tool
    --tool-option*: mise-kv                             # Per-tool backend option KEY=VALUE saved in config
    ...tool: mise-tool-spec                             # Tool@version specs to install and add to config
]

# Remove tool entries from `mise.toml` (or global config) and optionally prune unused installs.
export extern "mise unuse(rm remove)" [
    (
        --global(-g)                                    # Remove tools from global config.toml
        | --env(-e): mise-open-env                      # Remove tools from mise.<ENV>.toml
        | --path(-p --file): path                       # Remove tools from a specific config file
        | --override                                    # Remove tools from global config.override.toml
    )?
    --no-prune                                          # Keep installed tool binaries on disk without pruning
    ...installed_tool: mise-tool-spec                   # Configured tool[@version] entries to remove
]

# Install missing tool versions declared in `mise.toml` or specified explicitly on the command line.
@example "Install a specific version of a package" "mise install <name>@<version>"
export extern "mise install(i)" [
    --force(-f)                                         # Force reinstall even if version is already present
    --jobs(-j): int                                     # Number of parallel tool installations
    --dry-run(-n)                                       # Show what would be installed without downloading
    --dry-run-code                                      # Exit with non-zero code if any tools need installation
    --verbose(-v)*                                      # Print detailed build and download logs
    --include-task-tools                                # Also install tools declared inside [tasks.*.tools]
    --include-lazy                                      # Also install tools marked lazy
    --minimum-release-age(--before): string             # Require releases older than duration or timestamp
    --monorepo                                          # Install tools across all monorepo config roots
    --raw                                               # Connect installer output directly to terminal
    (
        --shared: directory                             # Install tools into a shared multi-user directory
        | --system                                      # Install tools into the system-wide mise directory
    )?
    ...tool: mise-tool-spec                             # Specific tool@version specs to install
]

# Install a single tool@version directly into a target filesystem directory.
export extern "mise install-into" [
    tool: mise-tool-spec                                # Tool@version to download and install
    path: directory                                     # Destination directory for the installation
]

# Symlink a prebuilt local directory as an installed version of a mise tool.
export extern "mise link(ln)" [
    --force(-f)                                         # Overwrite an existing installed version or symlink
    tool: mise-tool-spec                                # Tool@version identifier to register
    path: directory                                     # Existing installation directory to symlink
]

# Remove installed tool versions from disk without editing config files.
export extern "mise uninstall" [
    (--all(-a) | --project)?                            # Remove all versions of named tools or all project tools
    --dry-run(-n)                                       # Preview tool versions that would be deleted
    --dry-run-code                                      # Exit non-zero if any versions would be deleted
    ...installed_tool: mise-tool-spec                   # Installed tool@version specs to delete
]

# Upgrade installed tools to newer releases and update version pins where applicable.
@requires [--pin] [--bump]
export extern "mise upgrade(up)" [
    --bump(-b)                                          # Upgrade beyond configured prefix to latest release and update config
    --pin                                               # Write exact pinned versions when bumping config
    --interactive(-i)                                   # Select tools to upgrade interactively
    --jobs(-j): int                                     # Number of concurrent tool upgrades
    --dry-run(-n)                                       # Preview available upgrades without installing
    --dry-run-code                                      # Exit non-zero if upgrades are available
    --exclude(-x)*: mise-open-tool                      # Exclude specific tools from upgrading
    --vulnerable                                        # Upgrade only tools with known security advisories
    (
        --inactive                                      # Include installed tools not referenced by active config
        | --global                                      # Upgrade only tools declared in global config
        | --no-global(--local)                          # Upgrade only tools declared in project configs
    )?
    --minimum-release-age(--before): string             # Require target versions older than duration or date
    (--prune | --no-prune)?                             # Delete or retain superseded tool versions
    --raw                                               # Connect installer output directly to terminal
    ...tool: mise-tool-spec                             # Specific tool[@version] entries to upgrade
]

# Show installed and active tool versions across loaded configurations.
export extern "mise ls(list)" [
    --backend(-b)*: mise-open-backend                   # Filter listed tools to specific backends
    --current(-c)                                       # Show only currently active versions from config
    (
        --global(-g)                                    # Show only tools declared in global config
        | --local(-l)                                   # Show only tools declared in local project config
        | --no-global                                   # Exclude global config tools
        | --project                                     # Show only tools declared in current project root
        | --all-sources                                 # List every source file requesting each version
    )?
    (--installed(-i) | --missing(-m))?                  # Filter to installed-only or missing-only versions
    (
        --json(-J)                                      # Output tool inventory in JSON format
        | --grouped                                     # Group output rows by tool or source
    )?
    --no-header                                         # Omit table column headers
    --monorepo                                          # Include tools across all monorepo config roots
    --outdated                                          # Check and annotate outdated versions
    --prefix: string                                    # Filter versions matching version prefix
    --prunable                                          # Show only unused versions eligible for pruning
    --truncate                                          # Truncate wide columns to terminal width
    --no-truncate                                       # Do not truncate wide table columns
    ...installed_tool: mise-open-tool                   # Filter listing to specific tools
]

# List upstream versions available to install for a tool (or `--all` tools).
@requires [--strict-metadata] [--json]
@example "List runtime versions available for install" "mise ls-remote <name>"
export extern "mise ls-remote(list-remote list-all)" [
    --all                                               # List remote versions across every known tool
    --minimum-release-age(--before): string             # Only include versions older than duration or date
    --json(-J)                                          # Output version list with release timestamps as JSON
    --no-versions-host                                  # Query upstream directly instead of mise versions mirror
    --prerelease                                        # Include alpha, beta, and rc prerelease versions
    --strict-metadata                                   # Fail if release timestamps cannot be retrieved
    plugin?: mise-tool-spec                             # Tool (optionally tool@prefix) to query remote versions for
    prefix?: string                                     # Version prefix filter
]

# Print the latest available (or latest installed) version matching a tool specification.
@at-most-one [--installed --minimum-release-age]
@at-most-one [--installed --minimum-release-age]
export extern "mise latest" [
    --installed(-i)                                     # Resolve latest among locally installed versions only
    --minimum-release-age(--before): string             # Require release older than duration or date
    tool: mise-tool-spec                                # Tool (optionally tool@prefix) to resolve
]

# Check configured or installed tools for newer available releases.
export extern "mise outdated" [
    --bump(-b)                                          # Compare against newest overall release beyond pinned range
    --json(-J)                                          # Output outdated tool report as JSON
    (
        --inactive                                      # Include installed tools not active in current config
        | --global                                      # Check only tools from global config
        | --no-global(--local)                          # Check only tools from project config files
    )?
    --no-header                                         # Omit table column headers
    ...tool: mise-tool-spec                             # Specific tool[@version] entries to check
]

# Show currently active tool versions (legacy asdf-style summary).
export extern "mise current" [
    plugin?: mise-open-tool                             # Show active version of a single tool only
]

# Print the installation directory path of an installed tool version.
export extern "mise where" [
    tool: mise-tool-spec                                # Installed tool[@version] to locate on disk
]

# Locate the real binary path behind a mise-managed executable or shim.
export extern "mise which" [
    --tool(-t): mise-tool-spec                          # Look up binary inside a specific tool@version
    (--plugin | --version)?                             # Print owning tool name or version instead of path
    bin_name?: string@command                           # Executable name to resolve
]

# Inspect detailed backend, source, security, and version metadata for one tool.
export extern "mise tool" [
    --json(-J)                                          # Format tool metadata as JSON
    (
        --active                                        # Print active versions only
        | --backend                                     # Print resolved backend identifier only
        | --config-source                               # Print defining config file path only
        | --description                                 # Print tool description only
        | --installed                                   # Print installed versions only
        | --requested                                   # Print requested version specs only
        | --tool-options                                # Print configured per-tool options only
        | --url                                         # Print upstream project URL only
    )?
    tool: mise-open-tool                                # Tool short name or backend:pkg identifier
]

# Execute a TOML tool stub file directly with arguments forwarded to the tool.
@options-first
export extern "mise tool-stub" [
    file: path                                          # Path to TOML tool stub file
    ...args: string                                     # Arguments passed through to the stubbed tool
]

# Search the mise tool registry for available tools.
export extern "mise search" [
    --all(-a)                                           # Include non-recommended and secondary registry backends
    (
        --interactive(-i)                               # Browse search results in an interactive TUI picker
        | --match-type(-m): string@$MISE_SEARCH_MATCH_TYPES # Matching mode (fuzzy, contains, equal)
    )?
    --no-header                                         # Omit table column headers
    name?: string                                       # Search pattern or tool name
]

# List short tool names mapped in the built-in mise registry.
@requires [--security] [--json]
export extern "mise registry" [
    --backend(-b): mise-open-backend                    # Filter registry entries supporting backend
    --hide-aliased                                      # Hide entries that alias another canonical tool name
    --json(-J)                                          # Output registry metadata as JSON
    --security                                          # Include provenance and attestation capabilities in JSON
    name?: mise-open-tool                               # Show backends for a single registry tool
]

# Audit configured or installed tool versions against known vulnerability databases.
export extern "mise audit" [
    (
        --json(-J)                                      # Output vulnerability report as JSON
        | --format: string@$MISE_AUDIT_FORMATS          # Output report format (table, json, sarif)
    )?
    --monorepo                                          # Audit tools across all monorepo config roots
    --no-global                                         # Exclude global config tools from audit
    --no-header                                         # Omit table column headers
    ...tool: mise-tool-spec                             # Specific tool[@version] entries to audit
]

# Resolve and update `mise.lock` platform URLs and cryptographic digests.
export extern "mise lock" [
    --global(-g)                                        # Update global and system config lockfiles only
    --jobs(-j): int                                     # Number of concurrent lock resolution jobs
    --dry-run(-n)                                       # Preview lockfile changes without writing disk
    --platform(-p)*: list<string@$MISE_PLATFORMS | string>  # Comma-separated target OS-arch platforms to lock
    --bump                                              # Re-resolve version prefixes to latest releases
    --json                                              # Output lockfile version changes as JSON
    --local                                             # Update mise.local.lock instead of mise.lock
    --minimum-release-age(--before): string             # Only lock versions older than duration or date
    --upgrade                                           # Upgrade lockfiles to the newest schema format
    --sidecars                                          # List native dependency sidecar directories
    --check                                             # Verify lockfile is up to date without modifying it
    ...tool: mise-tool-spec                             # Specific tools to lock
]

# Delete unused installed tool versions and stale tracked config records.
export extern "mise prune" [
    --dry-run(-n)                                       # Preview items that would be pruned without deleting
    --dry-run-code                                      # Exit non-zero if prunable items exist
    (--configs | --system | --tools)?                   # Restrict pruning to stale configs, system dir, or tool versions
    ...installed_tool: mise-tool-spec                   # Prune unused versions of specific tools only
]

# Rebuild executable shims in `~/.local/share/mise/shims`.
export extern "mise reshim" [
    --force(-f)                                         # Delete and recreate all mise-owned shims cleanly
    --system                                            # Rebuild system-wide shims for --system installations
]

# Set or remove tool versions in global config (legacy command; prefer `mise use -g`).
export extern "mise global" [
    (--pin | --fuzzy)?                                  # Save exact versions or fuzzy prefixes
    --path                                              # Print path to global config file
    --remove*: mise-open-tool                           # Remove specified tools from global config
    ...tool: mise-tool-spec                             # Tool@version specs to record globally
]

# Set or remove tool versions in local project config (legacy command; prefer `mise use`).
export extern "mise local(l)" [
    --parent(-p)                                        # Target config file in parent directory
    (--pin | --fuzzy)?                                  # Save exact versions or fuzzy prefixes
    --path                                              # Print path to local config file
    --remove*: mise-open-tool                           # Remove specified tools from local config
    ...tool: mise-tool-spec                             # Tool@version specs to record locally
]

# Run smoke tests verifying registry or configured tools install and execute cleanly.
export extern "mise test-tool" [
    (--all(-a) | --all-config)?                         # Test all supported registry tools or all configured tools
    --jobs(-j): int                                     # Number of tools to test concurrently
    --include-non-defined                               # Test tools lacking explicit test definitions via --version
    --raw                                               # Stream installer stdio directly to terminal
    ...tools: mise-tool-spec                            # Specific tool[@version] entries to test
]

# Inspect and select identity-layout tool installations.
export extern "mise installs" []

# List identity-layout installations on disk.
export extern "mise installs ls(list)" [
    --json(-J)                                          # Output installation records as JSON
    --no-header                                         # Omit table column headers
    ...tool: mise-open-tool                             # Filter installations by tool name
]

# Migrate legacy tool installation directories into identity layout.
export extern "mise installs migrate" [
    --dry-run(-n)                                       # Show planned directory migrations without modifying disk
    ...tool: mise-tool-spec                             # Specific tool[@version] entries to migrate
]

# Select an active installation directory under identity layout.
export extern "mise installs select" [
    installation: string                                # Installation directory name or path
]

# --- Task runner, task management & file watching (`run`, `watch`, `tasks *`) ---------------------

# Execute one or more configured tasks (`:::` separates multiple task invocations).
@requires [--affected-base --affected-committed --affected-explain --affected-head --affected-json --affected-uncommitted --affected-untracked] [--affected]
@requires [--at-setup] [--at]
@requires [--task-cache-explain-json] [--dry-run]
@at-most-one [--affected-explain --affected-json]
@at-most-one [--dry-run --report-file]
@at-most-one [--dry-run --task-cache-stats]
@at-most-one [--task-cache-explain --task-cache-explain-json]
export extern "mise run(r)" [
    --affected                                          # Run matching tasks only in Git-affected projects
    --affected-base: string                             # Git base revision compared by --affected
    --affected-head: string                             # Git head revision compared by --affected
    --affected-committed                                # Include committed diffs between base and head
    --affected-uncommitted                              # Include staged and unstaged working tree changes
    --affected-untracked                                # Include non-ignored untracked files
    --affected-explain                                  # Explain why each project or task was marked affected
    --affected-json                                     # Print affected projects and tasks as JSON without running
    --at: string                                        # Run tasks against another Git revision in a temp worktree
    --at-setup: string                                  # Setup command run in --at worktree before tasks
    (
        --all                                           # Open interactive picker across all monorepo projects
        | --global                                      # Open interactive picker with global tasks only
        | --no-global                                   # Open interactive picker excluding global tasks
    )?
    --multi                                             # Open interactive checklist picker to run multiple tasks
    --continue-on-error(-c)                             # Keep running independent tasks after a task failure
    --cd(-C): directory@cwd                             # Working directory override before running tasks
    --force(-f)                                         # Execute tasks even when declared outputs are fresh
    --jobs(-j): int                                     # Maximum concurrent tasks
    --dry-run(-n)                                       # Print ordered execution plan without running tasks
    --output(-o): string@$MISE_TASK_OUTPUTS             # Task output display style
    --quiet(-q)                                         # Hide mise progress and informational messages
    --silent(-S)                                        # Hide all output except task/mise errors
    --raw(-r)                                           # Attach tasks directly to terminal stdio
    --report-file: path                                 # Write JSON execution report to file on completion
    --shell(-s): string                                 # Default shell used for TOML tasks
    --tool(-t)*: mise-tool-spec                         # Extra tool@version dependencies made available to tasks
    --no-cache                                          # Bypass local cache when fetching remote task files
    --no-timings                                        # Hide elapsed duration lines after tasks finish
    --skip-deps                                         # Run only named tasks without upstream dependencies
    --skip-tools                                        # Skip installing missing tools before running tasks
    --task-cache: string@$MISE_TASK_CACHE_MODES | string  # Artifact cache policy
    --task-cache-explain                                # Explain cache-key inputs for each task
    --task-cache-explain-json                           # Emit cache-key input breakdown as JSON Lines (with --dry-run)
    --task-cache-stats                                  # Print artifact cache hit/byte statistics
    --tag*: string                                      # Run only matching tasks carrying tag
    --timeout: duration                                 # Abort task run after duration (e.g. 30sec, 5min)
    --lock-timeout: duration                            # Fail task waiting longer than duration for task lock
    ...mise-sandbox-flags
    task?: mise-open-task                               # Task name or pattern to execute
    ...args: string                                     # Arguments forwarded to the task (or `:::` next task)
]

# Watch task source files and re-run tasks automatically via watchexec when files change.
@at-most-one [--restart --on-busy-update]
@at-most-one [--restart --signal]
@at-most-one [--fs-events --no-meta]
export extern "mise watch(w)" [
    --task-flag(-t)*: mise-open-task                    # Explicit task flag when passing multiple tasks
    --glob(-g)*: glob                                   # Extra file glob patterns to watch
    --skip-deps                                         # Run watched tasks without upstream dependencies
    --once                                              # Wait for first file change, run once, and exit
    --watch(-w)*: path                                  # File or directory to watch recursively
    --watch-non-recursive(-W)*: directory               # Directory to watch without recursing into subdirectories
    --watch-file(-F): path                              # File listing paths to watch (one per line)
    --clear(-c)?: string@$MISE_WATCH_CLEAR_MODES        # Clear or reset terminal screen before each run
    --on-busy-update(-o): string@$MISE_WATCH_ON_BUSY    # Action when files change during an active run
    --restart(-r)                                       # Terminate and restart active run when files change
    --signal(-s): mise-open-signal                      # Signal sent to running tasks on file change
    --stop-signal: mise-open-signal                     # Signal used to stop tasks before restart (default SIGTERM)
    --stop-timeout: string                              # Grace period before SIGKILL on stop (default 10s)
    --map-signal*: string                               # Map incoming signal to child signal (SIGNAL:SIGNAL)
    --debounce(-d): string                              # Debounce delay before triggering run (default 50ms)
    --stdin-quit                                        # Exit watcher when standard input closes
    --exit-on-error                                     # Stop watching and exit when a task run fails
    --no-vcs-ignore                                     # Do not respect .gitignore or VCS ignore rules
    --no-project-ignore                                 # Do not respect project ignore files
    --no-global-ignore                                  # Do not respect global user ignore files
    --no-default-ignore                                 # Disable built-in watchexec ignore patterns
    --no-discover-ignore                                # Skip discovering ignore files in parent directories
    --ignore-nothing                                    # Disable all ignore rules
    --postpone(-p)                                      # Wait for first filesystem change before initial run
    --delay-run: string                                 # Delay duration between change detection and task launch
    --poll?: string                                     # Use polling watcher with optional interval (default 30s)
    --shell: string                                     # Custom shell used by watchexec
    -n                                                  # Shorthand for --shell=none
    --emit-events-to: string@$MISE_WATCH_EMIT_EVENTS    # How file change events are passed to tasks
    --only-emit-events                                  # Emit filesystem events to stdout without running commands
    --watchexec-env*: mise-kv                           # Extra KEY=VALUE environment variable for watched command
    --wrap-process: string@$MISE_WATCH_WRAP_MODES       # Process group/session wrapping mode
    --notify(-N)                                        # Send desktop notifications when runs start and finish
    --color: string@$MISE_COLOR_MODES                   # Terminal color mode
    --timings                                           # Print execution time of each run
    --watchexec-quiet                                   # Suppress watchexec start/stop status lines
    --bell                                              # Ring terminal bell on command completion
    --project-origin: directory                         # Override detected project root directory
    --exts(-e)*: list<string>                           # Comma-separated file extensions to watch (e.g. ts,rs)
    --filter(-f)*: string                               # Glob pattern of paths to include
    --filter-file*: path                                # File containing filter patterns
    --filter-prog(-J)*: string                          # Experimental filter expression program
    --ignore(-i)*: string                               # Glob pattern of paths to ignore
    --ignore-file*: path                                # File containing ignore patterns
    --fs-events: list<string@$MISE_WATCH_FS_EVENTS>     # Comma-separated filesystem event kinds to react to
    --no-meta                                           # Ignore metadata-only filesystem events
    --print-events                                      # Print triggering filesystem events before each run
    --manual                                            # Display watchexec manual page
    task?: mise-open-task                               # Task to watch and re-run
    ...args: string                                     # Arguments forwarded to watched task
]

# List, inspect, create, edit, and validate project and global tasks.
export extern "mise tasks(t task)" [
    (
        --global(-g)                                    # List global tasks only
        | --local(-l)                                   # List non-global project tasks only (deprecated alias)
        | --no-global                                   # Exclude global tasks
        | --include-global                              # Include global tasks alongside project tasks
    )?
    --json(-J)                                          # Format task list as JSON
    --extended(-x)                                      # Display all task metadata columns
    --all(-a)                                           # Include tasks from all monorepo projects
    --hidden                                            # Include tasks marked hide = true
    --name-only                                         # Output bare task names one per line
    --tag*: string                                      # Filter tasks matching tag
    --no-header                                         # Omit table column headers
    --sort: string@$MISE_TASK_SORT_COLUMNS              # Column used to sort tasks
    --sort-order: string@$MISE_SORT_ORDERS              # Sort direction (asc or desc)
    task?: mise-open-task                               # Optional task name to inspect directly
]

# List available tasks across active configurations.
@at-most-one [--name-only --json]
@at-most-one [--name-only --extended]
export extern "mise tasks ls(list)" [
    (
        --global(-g)                                    # List global tasks only
        | --local(-l)                                   # List non-global tasks only
        | --no-global                                   # Exclude global tasks
        | --include-global                              # Include global tasks alongside project tasks
    )?
    --json(-J)                                          # Format task list as JSON
    --extended(-x)                                      # Display all task metadata columns
    --all(-a)                                           # Include tasks from all monorepo projects
    --hidden                                            # Include hidden tasks
    --name-only                                         # Print task names only (one per line)
    --tag*: string                                      # Filter tasks by tag
    --no-header                                         # Omit table column headers
    --sort: string@$MISE_TASK_SORT_COLUMNS              # Column to sort tasks by
    --sort-order: string@$MISE_SORT_ORDERS              # Sort order (asc or desc)
]

# Create a new TOML or file-based task in `mise.toml` or `.mise/tasks/`.
export extern "mise tasks add" [
    (
        --global(-g)                                    # Add task to global config
        | --env(-e): mise-open-env                      # Add task to mise.<ENV>.toml
        | --path(-p): path                              # Add task to a specific config file
    )?
    --file(-f)                                          # Create an executable script task in .mise/tasks/
    --force(-F)                                         # Overwrite an existing task with the same name
    --dry-run(-n)                                       # Preview TOML/file changes without writing
    --json(-J)                                          # Output created task report as JSON
    ...mise-task-field-flags
    task: mise-open-task                                # Name of the task to create
    --
    ...run: string@command                              # Command and arguments executed by the task
]

# Update properties or command of an existing TOML task.
export extern "mise tasks set" [
    (
        --global(-g)                                    # Modify task in global config
        | --env(-e): mise-open-env                      # Modify task in mise.<ENV>.toml
        | --path(-p): path                              # Modify task in a specific config file
    )?
    --dry-run(-n)                                       # Preview TOML edits without writing
    --json(-J)                                          # Output modified task report as JSON
    --unset(-u)*: string                                # Remove specified field names from the task table
    ...mise-task-field-flags
    task: mise-open-task                                # Name of the existing task to update
    --
    ...run: string@command                              # Replacement command executed by the task
]

# Remove one or more tasks from configuration or `.mise/tasks/`.
export extern "mise tasks rm(remove)" [
    (
        --global(-g)                                    # Remove task from global config
        | --env(-e): mise-open-env                      # Remove task from mise.<ENV>.toml
        | --path(-p): path                              # Remove task from a specific config file
    )?
    --dry-run(-n)                                       # Preview removal without modifying files
    --json(-J)                                          # Output removal report as JSON
    ...tasks: mise-open-task                            # Task names to delete
]

# Open a task's defining TOML config or script file in `$EDITOR`.
export extern "mise tasks edit" [
    --path(-p)                                          # Print path to task file instead of launching editor
    task: mise-open-task                                # Task to edit
]

# Display detailed configuration, dependencies, sources, and outputs of a task.
export extern "mise tasks info" [
    --json(-J)                                          # Format task details as JSON
    task: mise-open-task                                # Task name to inspect
]

# Visualize the dependency tree of configured tasks.
@at-most-one [--compact --dot]
export extern "mise tasks deps" [
    --compact                                           # Collapse repeated dependencies after first appearance
    --dot                                               # Render task dependency graph in Graphviz DOT format
    --hidden                                            # Include hidden tasks in dependency tree
    ...tasks: mise-open-task                            # Root tasks to inspect (defaults to all tasks)
]

# Display the workspace project graph for monorepo task orchestration.
@at-most-one [--json --explain]
export extern "mise tasks graph" [
    --json(-J)                                          # Output workspace project graph as JSON
    --explain                                           # Explain dependency edges between workspace projects
    --no-header                                         # Omit table column headers
]

# Show recorded execution history of recent task runs.
export extern "mise tasks history" [
    --summary(-s)                                       # Aggregate run counts and durations per task
    --json(-J)                                          # Output task run history as JSON
    task?: mise-open-task                               # Filter history to a single task
]

# View captured output log from a previous task execution.
export extern "mise tasks log" [
    --path                                              # Print log file path instead of file contents
    task: mise-open-task                                # Task whose log to view
]

# Validate task definitions, dependencies, `#USAGE` specs, and glob syntax.
export extern "mise tasks validate" [
    --errors-only                                       # Report validation errors only and hide warnings
    --json                                              # Output validation report in JSON format
    ...tasks: mise-open-task                            # Specific tasks to validate (defaults to all)
]

# --- Configuration, settings, environment variables, vars & trust ---------------------------------

# List, inspect, explain, or mutate `mise.toml` configuration files.
export extern "mise config(cfg toml)" [
    --json(-J)                                          # Output loaded config file inventory as JSON
    --no-header                                         # Omit table column headers
    --tracked-configs                                   # List every tracked config file across all projects
    --truncate                                          # Truncate wide table columns to terminal width
    --no-truncate                                       # Do not truncate wide table columns
]

# List config files currently loaded by mise in precedence order.
export extern "mise config ls(list)" [
    --json(-J)                                          # Output loaded config files as JSON
    --no-header                                         # Omit table column headers
    --tracked-configs                                   # List all tracked config files across the machine
    --truncate                                          # Truncate wide table columns to terminal width
    --no-truncate                                       # Do not truncate wide table columns
]

# Read a dotted TOML key path from a mise configuration file.
export extern "mise config get" [
    (
        --file(-f --path): path                         # Specific config file or directory to read
        | --global(-g)                                  # Read global ~/.config/mise/config.toml
        | --system                                      # Read system /etc/mise/config.toml
        | --override                                    # Read global config.override.toml
    )?
    key?: mise-open-config-key                          # Dotted TOML key path (e.g. tools.node)
]

# Write or update a dotted TOML key path in a mise configuration file.
export extern "mise config set" [
    (
        --file(-f --path): path                         # Specific config file or directory to edit
        | --global(-g)                                  # Edit global ~/.config/mise/config.toml
        | --system                                      # Edit system /etc/mise/config.toml
        | --override                                    # Edit global config.override.toml
    )?
    (--append | --remove)?                              # Append unique item to list or remove item from list
    --type(-t): string@$MISE_TOML_TYPES                 # Explicit TOML value type (default infer)
    key: mise-open-config-key                           # Dotted TOML key path (or KEY=VALUE)
    value?: string                                      # Value to assign
]

# Describe schema documentation and deprecations for keys in a config file.
export extern "mise config explain" [
    (
        --file(-f --path): path                         # Specific config file or directory to explain
        | --global(-g)                                  # Explain global ~/.config/mise/config.toml
        | --system                                      # Explain system /etc/mise/config.toml
        | --override                                    # Explain global config.override.toml
    )?
    --json(-J)                                          # Print explained keys and diagnostics as JSON
    key?: mise-open-config-key                          # Optional dotted key prefix to filter explanation
]

# Open `mise.toml` (or interactive tool editor) in `$EDITOR`.
export extern "mise edit" [
    (
        --global(-g)                                    # Edit global ~/.config/mise/config.toml
        | --path(-p): path                              # Specific config file path to edit
        | path: path                                    # Specific config file path to edit
    )?
    --dry-run(-n)                                       # Print resulting config without saving to disk
    --force(-f)                                         # Create or overwrite target config without prompting
    --tool-versions(-t): path                           # Seed new config from an existing .tool-versions file
]

# Format `mise.toml` configuration files canonically.
export extern "mise fmt" [
    --all(-a)                                           # Format every loaded config file, not just local directory
    --check(-c)                                         # Verify formatting without rewriting files (exit 1 on diff)
    --stdin(-s)                                         # Format TOML from stdin and write formatted TOML to stdout
]

# View or modify mise global/local settings (`mise settings [KEY[=VAL]]`).
export extern "mise settings" [
    --all(-a)                                           # Include all settings with their default values
    --local(-l)                                         # Read or write settings in nearest project mise.toml
    (
        --json(-J)                                      # Output settings as JSON
        | --json-extended                               # Output settings with types, sources, and descriptions
        | --toml(-T)                                    # Output settings in TOML format
    )?
    setting?: mise-setting-assign                       # Setting key (or KEY=VALUE assignment)
    value?: string                                      # Value when setting a key
]

# List active mise settings.
export extern "mise settings ls(list)" [
    --all(-a)                                           # Include every setting even when at default value
    --local(-l)                                         # Read explicit settings from local project config only
    (
        --json(-J)                                      # Output settings as JSON
        | --json-extended                               # Output settings as JSON with source metadata
        | --toml(-T)                                    # Output settings as TOML
    )?
    setting?: mise-open-setting                         # Optional setting name or prefix filter
]

# Print the current effective value of one mise setting.
export extern "mise settings get" [
    --local(-l)                                         # Read setting from nearest local project config only
    setting: mise-open-setting                          # Setting key to read
]

# Set a mise setting in global or local config.
export extern "mise settings set(create)" [
    (--local(-l) | --override)?                         # Write to nearest project config or global override file
    setting: mise-setting-assign                        # Setting key (or KEY=VALUE)
    value?: string                                      # New setting value
]

# Append a value to a list/set mise setting.
export extern "mise settings add" [
    (--local(-l) | --override)?                         # Write to nearest project config or global override file
    setting: mise-setting-assign                        # List setting key (or KEY=VALUE)
    value?: string                                      # Item value to append
]

# Remove a setting override from global or local config.
export extern "mise settings unset(rm remove delete del)" [
    (--local(-l) | --override)?                         # Edit nearest project config or global override file
    key: mise-open-setting                              # Setting key to remove
]

# Set or list `[env]` environment variables in `mise.toml`.
@requires [--age-key-file --age-recipient --age-ssh-recipient] [--age-encrypt]
@at-most-one [--prompt --stdin]
@example "Set environment variable in configuration" "mise set <variable>=<value>"
export extern "mise set(ev env-vars)" [
    (
        --env(-E): mise-open-env                        # Write variables to mise.<ENV>.toml
        | --global(-g)                                  # Write variables to global config.toml
        | --override                                    # Write variables to global config.override.toml
        | --file(--path): path                          # Write variables to a specific config or dotenv file
    )?
    --age-encrypt                                       # Encrypt variable value using age before storing
    --age-key-file: path                                # Age identity file used to derive recipient public key
    --age-recipient*: string                            # Explicit age1... recipient public key
    --age-ssh-recipient*: string                        # SSH public key or path used as age recipient
    --no-redact                                         # Display unredacted values when listing variables
    --prompt                                            # Prompt interactively for variable values without echoing
    --stdin                                             # Read variable value raw from standard input
    ...env_vars: mise-env-assign                        # Variable names to inspect or KEY=VALUE pairs to set
]

# Remove `[env]` environment variables from `mise.toml`.
export extern "mise unset" [
    (
        --file(-f --path): path                         # Specific config file to edit
        | --global(-g)                                  # Remove variables from global config.toml
        | --override                                    # Remove variables from global config.override.toml
    )?
    ...keys: string@mise-env-keys | string@env | string  # Environment variable names to remove
]

# Inspect or store template variables (`[vars]`).
export extern "mise vars" [
    (
        --json(-J)                                      # Output vars as JSON object
        | --json-extended                               # Output vars with defining source file metadata
        | --no-header                                   # Omit table column headers
    )?
    ...args: mise-var-assign                            # Variable names to read or NAME=VALUE pairs to store
]

# List all configured template variables (`[vars]`).
export extern "mise vars ls(list)" [
    (
        --json(-J)                                      # Output vars as JSON object
        | --json-extended                               # Output vars with defining source file metadata
        | --no-header                                   # Omit table column headers
    )?
]

# Prompt interactively for template variables or save `NAME=VALUE` answers.
export extern "mise vars prompt" [
    ...args: mise-var-assign                            # Variable names to prompt for or NAME=VALUE pairs
]

# Forget saved answers for template variables.
export extern "mise vars unset(rm remove)" [
    ...names: string@mise-vars-names | string           # Variable names to unset
]

# Mark `mise.toml` configuration files as trusted (or inspect/revoke trust).
export extern "mise trust" [
    (
        --all(-a)                                       # Trust all untrusted config files in current hierarchy
        | --ignore                                      # Permanently ignore untrusted config file without trusting
        | --untrust                                     # Revoke trust for the target config file
        | --worktrees                                   # Share trust across linked Git worktrees of repository
    )?
    --show                                              # Display current trust status of config files
    config_file?: path                                  # Specific config file or directory to trust
]

# Revoke trust for a `mise.toml` configuration file.
export extern "mise untrust" [
    config_file?: path                                  # Specific config file or directory to untrust
]

# --- Aliases (`tool-alias` / `alias`, `shell-alias`) ----------------------------------------------

# Manage tool backend and version aliases (`mise alias` / `mise tool-alias`).
export extern "mise tool-alias(alias aliases)" [
    --tool(-p): mise-open-tool                          # Filter listed version aliases by tool
    --no-header                                         # Omit table column headers
]

# List configured and backend-provided tool version aliases.
export extern "mise tool-alias ls(list)" [
    --no-header                                         # Omit table column headers
    tool?: mise-open-tool                               # Filter version aliases to a single tool
]

# Resolve the target version or backend of a tool alias.
export extern "mise tool-alias get" [
    tool: mise-open-tool                                # Tool short name
    alias: string                                       # Version alias name (e.g. lts, my-ver)
]

# Create or update a tool version or backend alias.
export extern "mise tool-alias set(add create)" [
    tool: mise-open-tool                                # Tool short name
    alias: string                                       # Version alias name (or backend target when value omitted)
    value?: string                                      # Target version prefix when setting a version alias
]

# Remove a tool version or backend alias.
export extern "mise tool-alias unset(rm remove delete del)" [
    tool: mise-open-tool                                # Tool short name
    alias?: string                                      # Version alias to remove (omit to remove backend alias)
]

# Manage `[shell_alias]` command shortcuts declared in `mise.toml`.
export extern "mise shell-alias" [
    --no-header                                         # Omit table column headers
]

# List configured `[shell_alias]` shortcuts.
export extern "mise shell-alias ls(list)" [
    --no-header                                         # Omit table column headers
]

# Print the command string bound to a `[shell_alias]` shortcut.
export extern "mise shell-alias get" [
    shell_alias: mise-open-shell-alias                  # Shell alias name to inspect
]

# Set or update a `[shell_alias]` shortcut in `mise.toml`.
export extern "mise shell-alias set(add create)" [
    shell_alias: mise-open-shell-alias                  # Alias name (or ALIAS=COMMAND)
    command?: string                                    # Target shell command string
]

# Remove a `[shell_alias]` shortcut from `mise.toml`.
export extern "mise shell-alias unset(rm remove delete del)" [
    shell_alias: mise-open-shell-alias                  # Shell alias name to delete
]

# --- Plugins, backends, cache, sync & deps --------------------------------------------------------

# Manage asdf and vfox plugins installed in mise.
export extern "mise plugins(p plugin plugin-list)" [
    --core(-c)                                          # List built-in core tools instead of external plugins
    --user                                              # List user-installed external plugins
    --urls(-u)                                          # Include Git remote URL, ref, and commit SHA
]

# List installed plugins (or built-in core tools with `--core`).
export extern "mise plugins ls(list)" [
    (--core(-c) | --user)?                              # Show built-in core tools or user-installed plugins
    --outdated(-o)                                      # Show only plugins behind their upstream Git remote
    --urls(-u)                                          # Include Git remote URL, ref, and commit SHA
]

# List all remote plugins registered in the default plugin registry.
@example "List all available plugins" "mise plugins list-all"
export extern "mise plugins ls-remote(list-remote list-all)" [
    --urls(-u)                                          # Include Git repository URLs alongside plugin names
    --only-names                                        # Print bare plugin names without installation markers
]

# Install an external asdf or vfox plugin.
@at-most-one [--all --force]
@example "Install a plugin" "mise plugins add <name>"
export extern "mise plugins install(i a add)" [
    --all(-a)                                           # Install all plugins referenced by active config files
    --force(-f)                                         # Reinstall plugin even if already present
    --jobs(-j): int                                     # Number of concurrent plugin installations
    --verbose(-v)*                                      # Verbose Git clone and plugin setup output
    new_plugin?: string                                 # Plugin short name (or Git URL)
    git_url?: string                                    # Explicit Git repository URL for plugin
]

# Symlink a local plugin checkout into mise's plugins directory.
export extern "mise plugins link(ln)" [
    --force(-f)                                         # Overwrite existing plugin directory or symlink
    name: string                                        # Plugin name (or local directory path if dir omitted)
    dir?: directory                                     # Local plugin directory path
]

# Uninstall one or more external plugins.
export extern "mise plugins uninstall(remove rm)" [
    --all(-a)                                           # Remove every installed external plugin
    --purge(-p)                                         # Also delete all tool versions installed by plugin
    ...plugin: string                                   # Plugin names to uninstall
]

# Update installed plugins from their Git remotes (`plugin#ref` pins branch/tag).
export extern "mise plugins update(up upgrade)" [
    --jobs(-j): int                                     # Number of plugins to update concurrently
    ...plugin: string                                   # Specific plugins to update (defaults to all)
]

# Inspect or switch active tool backends.
export extern "mise backends(b backend backend-list)" []

# List all supported tool backends enabled in mise.
export extern "mise backends ls(list)" []

# Switch configured tools from one backend to another while updating lockfiles.
export extern "mise backends switch" [
    --dry-run(-n)                                       # Preview backend migration without modifying files
    --global(-g)                                        # Switch backends in global config
    ...tool: mise-tool-spec                             # Tools to migrate to a new backend
]

# Manage mise download, metadata, and task artifact caches.
export extern "mise cache" []

# Delete cached remote version metadata, downloads, or task cache entries.
export extern "mise cache clear(c clean)" [
    --task: mise-open-task                              # Clear artifact cache entries for a specific task only
    ...tool: mise-open-tool                             # Clear cached metadata for specific tools only
]

# Print the filesystem path to mise's cache directory.
export extern "mise cache path(dir)" []

# Prune stale files from the mise cache directory.
export extern "mise cache prune(p)" [
    --verbose(-v)*                                      # List pruned cache entries
    --dry-run                                           # Show files that would be pruned without deleting
    ...tool: mise-open-tool                             # Restrict cache pruning to specific tools
]

# Inspect cached task artifact entries for a task.
export extern "mise cache task" [
    --json(-J)                                          # Output task cache entries as JSON
    task: mise-open-task                                # Task name or pattern to inspect
]

# Import tool versions already installed by other version managers (nvm, pyenv, uv, brew).
export extern "mise sync" []

# Symlink Node.js versions from Homebrew, nvm, or nodenv into mise.
export extern "mise sync node" [
    --brew                                              # Sync Node.js versions installed via Homebrew
    --nodenv                                            # Sync Node.js versions installed in ~/.nodenv
    --nvm                                               # Sync Node.js versions installed in ~/.nvm
]

# Symlink Python versions from pyenv or uv into mise.
export extern "mise sync python" [
    --pyenv                                             # Sync Python versions installed in ~/.pyenv
    --uv                                                # Sync Python versions managed by uv
]

# Symlink Ruby versions from Homebrew into mise.
export extern "mise sync ruby" [
    (--brew)                                            # Sync Ruby versions installed via Homebrew (required)
]

# Run or manage `[deps]` project dependency providers (npm, cargo, uv, go, etc.).
export extern "mise deps(dep prepare)" [
    --explain                                           # Explain why a dependency provider is fresh or stale
    --force(-f)                                         # Run dependency providers even when outputs are fresh
    --dry-run(-n)                                       # Show providers that would run without running them
    --list                                              # List configured dependency providers and freshness status
    --monorepo                                          # Run dependency providers across all monorepo roots
    --only*: string                                     # Run only named providers
    --skip*: string                                     # Skip named providers
    provider?: string                                   # Single dependency provider name
]

# Add packages through a `[deps]` dependency provider.
export extern "mise deps add" [
    --dev(-D)                                           # Add package as a development dependency
    ...packages: string                                 # Package specs (e.g. npm:react, npm:@types/node@22)
]

# Run `[deps]` dependency providers to synchronize project dependencies.
export extern "mise deps install" [
    --explain                                           # Explain provider freshness and exit non-zero if stale
    --force(-f)                                         # Force execution even when up to date
    --dry-run(-n)                                       # Preview providers that would run
    --list                                              # List configured providers and status
    --monorepo                                          # Run providers across all monorepo roots
    --only*: string                                     # Run only named providers
    --skip*: string                                     # Skip named providers
    provider?: string                                   # Single provider to run
]

# Remove packages through a `[deps]` dependency provider.
export extern "mise deps remove" [
    ...packages: string                                 # Package specs to remove (e.g. npm:lodash)
]

# --- Generators, completion, doctor, self-update & diagnostics ------------------------------------

# Generate project scaffolding files (CI actions, devcontainers, git hooks, stubs, docs).
export extern "mise generate(gen g)" []

# Generate or interactively create a `mise.toml` configuration file.
export extern "mise generate config" [
    (
        --global(-g)                                    # Generate global ~/.config/mise/config.toml
        | --path(-p): path                              # Destination config file path
        | path: path                                    # Destination config file path
    )?
    --dry-run(-n)                                       # Print generated TOML without writing disk
    --force(-f)                                         # Overwrite existing config file
    --tool-versions(-t): path                           # Import initial tools from a .tool-versions file
]

# Generate a `.devcontainer/devcontainer.json` configured with mise tools.
export extern "mise generate devcontainer" [
    --image(-i): string                                 # Base container image tag
    --mount-mise-data(-m)                               # Bind-mount host mise data directory into container
    --name(-n): string                                  # Display name for devcontainer
    --write(-w)                                         # Write directly to .devcontainer/devcontainer.json
]

# Generate a Git pre-commit hook script invoking a mise task.
export extern "mise generate git-pre-commit(pre-commit)" [
    --task(-t): mise-open-task                          # Task invoked by hook (default pre-commit)
    --write(-w)                                         # Write directly to .git/hooks/<hook> and mark executable
    --hook: string                                      # Git hook name (default pre-commit)
    --
    ...mise_args: string                                # Extra arguments passed to mise inside hook
]

# Generate a GitHub Actions workflow YAML file running a mise task.
export extern "mise generate github-action" [
    --task(-t): mise-open-task                          # Task executed by workflow (default ci)
    --write(-w)                                         # Write directly to .github/workflows/<name>.yml
    --name: string                                      # Workflow filename and display name (default ci)
]

# Generate a standalone bootstrap script that downloads and runs mise.
@requires [--windows] [--write]
export extern "mise generate install-script" [
    --localize(-l)                                      # Configure script to store mise data inside project dir
    --version(-V): string                               # Pin a specific mise release version in the script
    --write(-w)?: path                                  # Write script to path (defaults to ./bin/mise)
    --localized-dir: directory                          # Project-relative data directory (default .mise)
    --windows                                           # Also emit a companion Windows PowerShell/cmd script
]

# Generate Markdown documentation from configured project tasks.
export extern "mise generate task-docs" [
    --inject(-i)                                        # Inject docs between markers inside existing --output file
    --index(-I)                                         # Include a linked table of contents index
    --multi(-m)                                         # Write one Markdown page per task into output directory
    --output(-o): path                                  # Output Markdown file or directory path
]

# Generate executable wrapper scripts in `./bin/` for every configured task.
export extern "mise generate task-stubs" [
    --dir(-d): directory                                # Destination directory for task stubs (default bin)
    --mise-bin(-m): path                                # Path or command name for mise binary (default mise)
    --windows-launcher: string@$MISE_WINDOWS_LAUNCHERS  # Windows wrapper style (cmd or exe)
]

# Generate an executable TOML tool-stub script for on-demand binary execution.
@requires [--bootstrap-version] [--bootstrap]
export extern "mise generate tool-stub" [
    --bin(-b): string                                   # Executable path inside extracted archive
    --bootstrap                                         # Embed self-bootstrapping mise installer header
    --bootstrap-version: string                         # Pin mise version installed by --bootstrap
    --checksum-algorithm: string@$MISE_CHECKSUM_ALGORITHMS # Hash algorithm for downloaded artifacts
    (
        --fetch                                         # Fetch checksums and sizes for an existing tool stub
        | --lock                                        # Resolve and write lockfile entries for an existing stub
        | --skip-download                               # Write stub without downloading artifacts to inspect bins
    )?
    --platform-bin*: string                             # Per-platform binary path (PLATFORM:PATH)
    --platform-url*: string                             # Per-platform download URL (PLATFORM:URL)
    --url(-u): string                                   # Generic download URL template
    --version: string                                   # Tool version string (default latest)
    output: path                                        # Destination path for generated tool stub
]

# Generate shell tab-completion scripts for mise (or a usage-backed tool).
@requires [--force] [--install]
export extern "mise completion(complete completions)" [
    --shell(-s): string@$MISE_COMPLETION_SHELLS         # Shell type (flag form)
    --install                                           # Write completion script directly to standard shell location
    --force                                             # Overwrite existing installed completion file
    --tool: mise-open-tool                              # Generate completions for a specific installed tool
    shell?: string@$MISE_COMPLETION_SHELLS              # Shell type
]

# Diagnose mise configuration, PATH ordering, shims, and environment health.
export extern "mise doctor(dr)" [
    --json(-J)                                          # Output full diagnostic report as JSON
]

# Inspect active mise and system PATH entries in resolution order.
export extern "mise doctor path(paths)" [
    --full(-f)                                          # Print every PATH entry including non-mise directories
]

# Run project-defined doctor checks declared in `mise.toml`.
export extern "mise doctor project" [
    --json(-J)                                          # Output project check results as JSON
]

# Display mise version, build target, and update status.
export extern "mise version(v)" [
    --json(-J)                                          # Output version metadata as JSON
]

# Update the mise binary itself to the latest (or specified) release.
export extern "mise self-update" [
    --minimum-release-age: string                       # Require mise release older than duration or date
    --force(-f)                                         # Reinstall even when already on target version
    --yes(-y)                                           # Skip confirmation prompt
    --no-plugins                                        # Skip updating installed plugins after self-update
    version?: string                                    # Target mise version to install
]

# Completely remove mise binary, data, cache, and optionally config files from disk.
export extern "mise implode" [
    --dry-run(-n)                                       # List files and directories that would be deleted
    --config                                            # Also delete global mise configuration files
]

# --- Additional ecosystem subcommands (`token`, `secrets`, `skills`, `oci`, `daemons`, etc.) ------

# Inspect Git host authentication tokens resolved by mise.
export extern "mise token" []

# Show resolved GitHub token source for a host.
@requires [--refresh] [--oauth]
export extern "mise token github" [
    --oauth                                             # Use or inspect OAuth token flow
    --raw                                               # Print raw token value only
    --refresh                                           # Refresh OAuth token
    --unmask                                            # Print token without masking characters
    host?: string                                       # GitHub hostname (default github.com)
]

# Show resolved GitLab token source for a host.
export extern "mise token gitlab" [
    --unmask                                            # Print token without masking characters
    host?: string                                       # GitLab hostname (default gitlab.com)
]

# Show resolved Forgejo/Codeberg token source for a host.
export extern "mise token forgejo" [
    --unmask                                            # Print token without masking characters
    host?: string                                       # Forgejo hostname (default codeberg.org)
]

# Inspect injectable project secrets configured in `mise.toml`.
export extern "mise secrets" [
    --json(-J)                                          # Output secret metadata table as JSON
    --no-header                                         # Omit table column headers
]

# List configured project secret keys and scopes without revealing secret values.
export extern "mise secrets ls(list)" [
    --json(-J)                                          # Output secret metadata table as JSON
    --no-header                                         # Omit table column headers
]

# Add, list, sync, and upgrade declarative agent skills.
export extern "mise skills(skill)" []

# Add an agent skill repository to `mise.toml`.
export extern "mise skills add" [
    (
        --global(-g)                                    # Record skill in global config.toml
        | --path(-p): path                              # Record skill in a specific config file
        | --env(-e): mise-open-env                      # Record skill in mise.<ENV>.toml
    )?
    --ref: string                                       # Git branch, tag, or commit ref
    --name: string                                      # Custom local skill name
    --dry-run(-n)                                       # Preview config edits without saving
    --minimum-release-age: string                       # Require commits/releases older than duration or date
    source: string                                      # GitHub URL or github:owner/repo source
    ...paths: string                                    # Subpaths within repository to include
]

# List configured and installed agent skills.
export extern "mise skills ls(list)" [
    --json(-J)                                          # Output skills table as JSON
]

# Link installed agent skills into target directory.
export extern "mise skills sync" [
    (--dir: directory | --global(-g))?                  # Target directory or global skills location
    --prune                                             # Remove broken or unconfigured skill symlinks
]

# Upgrade declared agent skills to newest matching commits or versions.
export extern "mise skills upgrade" [
    --global(-g)                                        # Upgrade global skills only
    --dry-run(-n)                                       # Preview skill upgrades without modifying lockfile
    --minimum-release-age: string                       # Require commits/releases older than duration or date
    ...names: string                                    # Specific skill names to upgrade
]

# Build, push, and run OCI container images containing the project's mise tools.
export extern "mise oci" []

# Build a local OCI image directory containing configured project tools.
export extern "mise oci build" [
    --copy*: string                                     # Copy host path into image (HOST_PATH:IMAGE_PATH)
    --output(-o): directory                             # Output OCI layout directory (default ./mise-oci)
    --from: string                                      # Base container image reference
    --include-global                                    # Include global config tools in image
    --tag(-t): string                                   # Image tag metadata
    --mount-point: string                               # Tool mount prefix inside image
    --no-mise                                           # Omit mise binary from image layers
    --no-cache                                          # Rebuild layers without local OCI cache
    --owner: string                                     # Layer file ownership UID[:GID]
]

# Push a project tool OCI image directly to a container registry.
export extern "mise oci push" [
    --cache-from: string                                # Remote registry reference used for layer caching
    --from: string                                      # Base container image reference
    --image-dir: directory                              # Existing built OCI layout directory to push
    --include-global                                    # Include global config tools
    --mount-point: string                               # Tool mount prefix inside image
    --no-cache                                          # Disable layer caching
    --no-mise                                           # Omit mise binary from image
    --owner: string                                     # Layer file ownership UID[:GID]
    --update-index                                      # Merge platform manifest into existing multi-arch index
    reference: string                                   # Destination registry image reference
]

# Run a command inside an OCI container populated with the project's mise tools.
export extern "mise oci run" [
    --engine: string@$MISE_OCI_ENGINES                  # Container runtime (auto, podman, docker)
    --from: string                                      # Base container image reference
    --image-dir: directory                              # Existing OCI layout directory to run
    --include-global                                    # Include global config tools
    --keep                                              # Keep container after command exits
    --mount-point: string                               # Tool mount prefix inside container
    --no-mise                                           # Omit mise binary from image
    --owner: string                                     # Layer file ownership UID[:GID]
    --volume*: string                                   # Bind mount volume (HOST:CONTAINER)
    --env(-e)*: mise-kv                                 # Container environment variable KEY=VAL
    --interactive(-i)                                   # Keep container STDIN open
    --tty(-t)                                           # Allocate pseudo-TTY
    --workdir(-w): string                               # Working directory inside container
    --
    ...cmd: string@command                              # Command executed inside container
]

# Manage background project daemons declared in `mise.toml`.
export extern "mise daemons(daemon)" [
    --json                                              # Output daemon status table as JSON
]

# List project daemons and their active ports, PIDs, and URLs.
export extern "mise daemons ls(list)" [
    --json                                              # Output daemon status table as JSON
]

# Start project daemons and their dependencies.
export extern "mise daemons start" [
    ...args: string                                     # Daemon or group names to start
]

# Stop running project daemons.
export extern "mise daemons stop" [
    ...args: string                                     # Daemon or group names to stop
]

# Restart running project daemons with current configuration.
export extern "mise daemons restart" [
    ...args: string                                     # Daemon or group names to restart
]

# Show current status of project daemons.
export extern "mise daemons status" [
    ...args: string                                     # Daemon or group names to inspect
]

# Tail or view output logs of project daemons.
export extern "mise daemons logs" [
    ...args: string                                     # Daemon names and log flags
]

# Print HTTP/TCP URLs and ports exposed by project daemons.
export extern "mise daemons urls" [
    --json                                              # Output daemon URLs and ports as JSON
]

# Register project daemons for on-demand startup.
export extern "mise daemons register" []

# Open interactive TUI dashboard for project daemons.
export extern "mise daemons tui" [
    ...args: string                                     # Dashboard flags
]

# Remove stopped or orphaned daemon state directories.
export extern "mise daemons prune" [
    --dry-run(-n)                                       # Preview daemon state directories that would be removed
]

# Inspect and reset pinned packslip signers.
export extern "mise packslip" []

# List pinned packslip package signers.
export extern "mise packslip pins(list)" [
    --json(-J)                                          # Output pinned signers as JSON
]

# Remove a pinned packslip signer for a project.
export extern "mise packslip forget" [
    project: string                                     # Packslip project identifier
]

# Bootstrap a host or remote machine from a declarative `mise.toml` repository.
@requires [--replace-history --take-remote-all] [--adopt]
@requires [--from-dir --config-dir] [--from]
@at-most-one [--from --adopt]
@at-most-one [--only --skip]
export extern "mise bootstrap(bs)" [
    --from: string                                      # Git URL of bootstrap configuration repository
    --adopt: string                                     # Git URL or owner/repo to adopt on this host
    --replace-history                                   # Replace local history with adopted remote history
    --take-remote-all                                   # Prefer remote files on adoption conflicts
    --from-dir: directory                               # Local clone destination directory for --from
    --config-dir: directory                             # Subdirectory inside repository containing mise.toml
    --dry-run(-n)                                       # Simulate bootstrap changes without applying
    --yes(-y)                                           # Confirm all bootstrap steps non-interactively
    --skip-dirty                                        # Skip repositories with uncommitted local changes
    --force-dotfiles                                    # Overwrite conflicting untracked dotfiles
    --force-restart                                     # Restart managed services even if unchanged
    --prune-dotfiles                                    # Remove previously managed dotfiles removed from config
    --only: list<string@$MISE_BOOTSTRAP_PARTS>          # Comma-separated bootstrap parts to run exclusively
    --skip: list<string@$MISE_BOOTSTRAP_PARTS>          # Comma-separated bootstrap parts to skip
    --prompt-secrets                                    # Prompt interactively for missing bootstrap secrets
    --prompt-vars                                       # Prompt interactively for missing bootstrap vars
    --save-env                                          # Persist selected -E environments into global config
    --update                                            # Pull latest commits before applying bootstrap
    --upgrade                                           # Upgrade managed packages and tools during bootstrap
    --self-update                                       # Update mise binary before applying bootstrap
]

# Preview planned bootstrap changes without modifying the machine.
export extern "mise bootstrap plan" [
    --json(-J)                                          # Emit machine-readable plan as JSON
    --detailed-exitcode                                 # Exit 2 when changes are pending
    --prompt-secrets                                    # Prompt for missing secret inputs
    --unprivileged                                      # Plan user-level resources only without root elevation
]

# Show convergence status of configured bootstrap resources.
export extern "mise bootstrap status(ls)" [
    --json(-J)                                          # Output status table as JSON
    --last-applied                                      # Include timestamp and commit of last applied run
    --missing                                           # Exit non-zero if any declared resource is out of sync
    --prompt-secrets                                    # Prompt for missing secret inputs
]

# Manage tracked user dotfiles, history snapshots, and remote sync (`mise dotfiles` / `mise dot`).
export extern "mise dotfiles(dot)" [
    --local                                             # Operate on machine-local dotfile history only
]

# Show status of tracked and modified dotfiles.
export extern "mise dotfiles status(ls)" [
    target?: path                                       # Optional dotfile path filter
]

# Track and add a dotfile into mise dotfiles management.
export extern "mise dotfiles add" [
    --global(-g)                                        # Record dotfile in global config
    --path(-p): path                                    # Record dotfile in specific config file
    target?: path                                       # Dotfile path to add
]

# Apply configured dotfiles into `$HOME`.
export extern "mise dotfiles apply" [
    --dry-run(-n)                                       # Preview dotfile changes without writing
    --force(-f)                                         # Overwrite conflicting local files
    target?: path                                       # Optional dotfile path filter
]

# Show diffs between working dotfiles and recorded dotfile state.
export extern "mise dotfiles diff" [
    target?: path                                       # Optional dotfile path filter
]

# Synchronize dotfile history with configured Git origin.
export extern "mise dotfiles sync" []

# Start Language Server Protocol server over stdio for `mise.toml` editors.
export extern "mise lsp" []

# Start Model Context Protocol (MCP) server over stdio for AI coding tools.
export extern "mise mcp" []

# Open an SSH connection with optional GitHub credential relay and mise integration.
@options-first
@at-most-one [--github-relay-log-requests --github-relay-no-log-requests]
export extern "mise ssh" [
    --identity-file(-i): path                           # SSH private key identity file
    --port(-p): int                                     # Remote SSH port
    --ssh-option(-o)*: string                           # OpenSSH -o KEY=VALUE configuration option
    --github-relay-read-only                            # Restrict relayed GitHub API requests to read-only
    --github-relay-repo*: string                        # Allow GitHub credential relay for OWNER/REPO
    --github-relay-all-repos                            # Allow GitHub credential relay across all accessible repos
    --github-relay-log-requests                         # Log relayed GitHub requests locally
    --github-relay-no-log-requests                      # Disable logging of relayed GitHub requests
    --github-relay-log-format: string                   # Format string for GitHub relay logs
    --github-relay-max-duration: string                 # Maximum lifetime of GitHub relay session
    destination?: string@hosts                          # SSH host alias or user@host destination
    ...command: string                                  # Remote command and arguments
]

# List patrons supporting mise development.
export extern "mise patrons" [
    --json(-J)                                          # Output patrons list as JSON
    --refresh                                           # Refresh cached patrons list
]

# List organizations sponsoring mise and jdx open-source projects.
export extern "mise sponsors" []

# Hidden direnv integration helpers (`mise direnv activate`).
export extern "mise direnv" []

# Print `use_mise` direnv integration function for `.envrc`.
export extern "mise direnv activate" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
