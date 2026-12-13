# Completions for gomuks, written in the completion language.
#
# Modern gomuks (https://github.com/tulir/gomuks, `go.mau.fi/gomuks`) is a Matrix client backend
# and embedded web/desktop server.
# Directory paths are configured via `GOMUKS_*` environment variables rather than CLI flags.
# This module also models the companion binaries `gomuks-terminal` (TUI client) and
# `archivemuks` (room history pagination archiver).

const GOMUKS_BOOLS = {
    true: "Enable boolean mauflag option"
    false: "Disable boolean mauflag option"
}

# Discover candidate gomuks backend URLs from `config.yaml` (`listen_address`) alongside defaults.
def gomuks-backend-urls []: nothing -> table<url: string, description: string> {
    let cfg_dir = if ($env.GOMUKS_CONFIG_HOME? | default "") != "" {
        $env.GOMUKS_CONFIG_HOME
    } else if ($env.GOMUKS_ROOT? | default "") != "" {
        $env.GOMUKS_ROOT | path join "config"
    } else if ($env.XDG_CONFIG_HOME? | default "") != "" {
        $env.XDG_CONFIG_HOME | path join "gomuks"
    } else {
        $nu.home-dir | path join ".config" "gomuks"
    }
    let cfg_file = ($cfg_dir | path expand | path join "config.yaml")
    let configured = if ($cfg_file | path exists) {
        try {
            let doc = (open --raw $cfg_file | from yaml)
            let addr = ($doc.listen_address? | default "")
            if $addr != "" and (not ($addr | str starts-with "/")) {
                let host_addr = if ($addr | str starts-with ":") { $"localhost($addr)" } else { $addr }
                [{url: $"http://($host_addr)", description: $"Configured listen_address in ($cfg_file)"}]
            } else { [] }
        } catch { [] }
    } else { [] }
    let defaults = [
        {url: "http://localhost:29325", description: "Default local gomuks backend address"}
        {url: "http://127.0.0.1:29325", description: "Loopback IPv4 gomuks backend address"}
    ]
    ($configured | append $defaults | uniq-by url)
}

# Matrix client backend and embedded web/desktop server
export extern gomuks [
    --help(-h)[=]: string@$GOMUKS_BOOLS # Print command-line usage help and exit
    --version(-v)[=]: string@$GOMUKS_BOOLS # Print human-readable gomuks version and exit
    --version-json[=]: string@$GOMUKS_BOOLS # Print JSON object with gomuks, OS/arch, and mautrix versions and exit
    --update(-u)[=]: string@$GOMUKS_BOOLS # Self-update the gomuks binary in place from CI artifacts and exit
    --desktop[=]: string@$GOMUKS_BOOLS # Run as a desktop-app subprocess reading GOMUKS_DESKTOP_KEY
]

# Companion terminal Matrix TUI frontend for gomuks
export extern gomuks-terminal []

# Companion Matrix room history archiver connecting to a running gomuks RPC backend
export extern archivemuks [
    --help(-h)[=]: string@$GOMUKS_BOOLS # Print command-line usage help and exit
    --address(-a): string@gomuks-backend-urls.url | string # HTTP/WebSocket base URL of the running gomuks backend
    --username(-u): string # Basic-auth username for the gomuks backend
    --password(-p): string # Basic-auth password for the gomuks backend
    --room(-r): string # Matrix room ID (!room:server) to paginate into JSONL
]
