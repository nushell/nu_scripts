# Completions for mitmproxy interactive console UI (mitmproxy/mitmproxy: mitmproxy/{tools/cmdline.py,options.py}).

const MITM_SET_OPTIONS = {
    add_upstream_certs_to_client_chain: "Append upstream server cert chain to client cert"
    allow_hosts: "Regex allowlist of hosts to intercept"
    anticache: "Strip conditional caching headers (If-None-Match, If-Modified-Since)"
    anticomp: "Request uncompressed responses from upstream servers"
    block_global: "Block connections from public IP addresses"
    block_private: "Block connections from private LAN IP addresses"
    cert_passphrase: "Passphrase for decrypting custom certificate private key"
    certs: "Custom TLS certificates (`[domain=]path`)"
    ciphers_client: "OpenSSL cipher list for client-to-proxy TLS"
    ciphers_server: "OpenSSL cipher list for proxy-to-upstream TLS"
    client_certs: "Client TLS certificate file or directory"
    client_replay: "Replay client requests from saved flow file"
    client_replay_concurrency: "In-flight client replay concurrency (`1` or `-1`)"
    command_history: "Persist interactive command history across sessions"
    confdir: "mitmproxy configuration directory (default: ~/.mitmproxy)"
    connect_addr: "Local outbound IP address to bind upstream connections to"
    connection_strategy: "Upstream connection timing (`eager` or `lazy`)"
    content_view_lines_cutoff: "Line cutoff when formatting large flow bodies"
    ExportFormats: "Supported flow export formats"
    flow_detail: "Flow summary detail verbosity (0..4)"
    http2: "Enable HTTP/2 framing support"
    http2_ping_keepalive: "Idle seconds before sending HTTP/2 PING keepalive"
    http3: "Enable QUIC and HTTP/3 support"
    http_connect_send_host_header: "Send Host header in HTTP CONNECT requests"
    ignore_hosts: "Regex denylist of hosts forwarded without interception"
    intercept: "Flow filter expression pausing matching flows"
    intercept_active: "Whether intercept filter is currently active"
    keepserving: "Continue serving after client/script replay finishes"
    key_size: "RSA/ECDSA key size for generated certificates"
    listen_host: "IP address to bind proxy server listener"
    listen_port: "TCP/UDP port to bind proxy server listener"
    map_local: "Map remote URLs to local files (`[/filter]/url-regex/path`)"
    map_remote: "Map remote URLs to alternate URLs (`[/filter]/url-regex/url`)"
    mode: "Proxy server modes (`regular`, `transparent`, `socks5`, `reverse:...`, `wireguard`)"
    modify_body: "Regex body replacement (`[/filter]/regex/[@]replacement`)"
    modify_headers: "Header mutation (`[/filter]/name/[@]value`)"
    normalize_outbound_headers: "Lowercase HTTP/2 header names forwarded to HTTP/1"
    onboarding: "Serve mitm.it certificate onboarding app"
    onboarding_host: "Virtual hostname for certificate onboarding (default: mitm.it)"
    protobuf_definitions: "Path to `.proto` schema file for Protobuf decoding"
    proxy_debug: "Enable low-level proxy protocol debug logs"
    proxyauth: "Require proxy authentication (`user:pass`, `any`, `@htpasswd`, `ldap:...`)"
    rawtcp: "Enable raw TCP proxying for non-HTTP streams"
    readfile_filter: "Filter applied when loading flows via -r/--rfile"
    request_client_cert: "Request client mTLS certificate during TLS handshake"
    rfile: "Read saved flows from file on startup"
    save_stream_file: "Stream flows to file (`+path` to append)"
    save_stream_filter: "Filter selecting which flows are saved to stream file"
    scripts: "Python addon scripts to load"
    server: "Start proxy server listener"
    server_replay: "Replay server responses from saved flow file"
    server_replay_extra: "Policy for unmatched replay requests (`forward`, `kill`, or status)"
    server_replay_ignore_content: "Ignore request body when matching server replay"
    server_replay_ignore_host: "Ignore destination host when matching server replay"
    server_replay_ignore_params: "Query params ignored when matching server replay"
    server_replay_ignore_payload_params: "Form params ignored when matching server replay"
    server_replay_ignore_port: "Ignore destination port when matching server replay"
    server_replay_kill_extra: "Kill requests missing a saved server replay match"
    server_replay_refresh: "Refresh Date/Expires/Cookie timestamps on replayed responses"
    server_replay_reuse: "Allow replaying the same saved response multiple times"
    show_ignored_hosts: "Record ignored TLS hosts in UI flow list"
    showhost: "Use HTTP Host header for displayed URLs"
    ssl_insecure: "Skip upstream server TLS certificate verification"
    ssl_verify_upstream_trusted_ca: "Custom PEM CA bundle for upstream verification"
    ssl_verify_upstream_trusted_confdir: "OpenSSL `c_rehash` CA directory for upstream verification"
    stickyauth: "Flow filter for sticky Authorization header replay"
    stickycookie: "Flow filter for sticky Cookie replay"
    store_streamed_bodies: "Retain streamed request/response bodies in memory"
    stream_large_bodies: "Stream bodies exceeding size (`10m`, `1g`) without buffering"
    tcp_hosts: "Regex of hosts proxied as generic TLS-intercepted TCP"
    tcp_timeout: "Inactive TCP connection timeout in seconds"
    tls_ecdh_curve_client: "ECDHE curve name for client connections"
    tls_ecdh_curve_server: "ECDHE curve name for upstream connections"
    tls_version_client_max: "Maximum TLS version accepted from clients"
    tls_version_client_min: "Minimum TLS version accepted from clients"
    tls_version_server_max: "Maximum TLS version offered to upstream servers"
    tls_version_server_min: "Minimum TLS version offered to upstream servers"
    udp_hosts: "Regex of hosts proxied as generic DTLS/UDP"
    upstream_auth: "HTTP Basic `user:password` sent to upstream proxy"
    upstream_cert: "Connect to upstream server to mirror certificate fields"
    validate_inbound_headers: "Reject malformed HTTP headers"
    view_filter: "Flow list filter expression"
    websocket: "Enable WebSocket framing inspection"
}

const MITM_SIMPLE_MODES = {
    regular: "Standard explicit HTTP/HTTPS proxy (default, port 8080)"
    transparent: "Transparent OS-redirected packet proxy"
    socks5: "SOCKS5 proxy server (default port 1080)"
    local: "Local OS-level process/all-traffic redirector"
    dns: "DNS server mode (default port 53)"
    osproxy: "Operating-system proxy integration"
}

const MITM_SERVER_REPLAY_EXTRA = {
    forward: "Forward unmatched requests to real upstream server (default)"
    kill: "Terminate unmatched client connections immediately"
    "200": "Return empty HTTP 200 OK"
    "204": "Return empty HTTP 204 No Content"
    "404": "Return empty HTTP 404 Not Found"
    "502": "Return empty HTTP 502 Bad Gateway"
}

type mitm-set-kv = [
    option: string@$MITM_SET_OPTIONS ("=" value: text)?
]

type mitm-listen-suffix = [
    "@" (host: string@hosts ":")? port: int
]

type mitm-mode = [
    (
        simple: string@$MITM_SIMPLE_MODES
        | ("reverse:" | "upstream:") target_url: text
        | "wireguard" (":" key_path: path)?
        | "local:" apps: text
        | "tun" (":" iface_name: string)?
    ) (bind: mitm-listen-suffix)?
]

type mitm-cert-spec = [
    domain: string "=" pem: path
    | pem: path
]

type mitm-auth-pair = [
    user: string ":" password: text
]

type mitm-proxyauth = [
    "any"
    | "@" htpasswd: path
    | ("ldap:" | "ldaps:") ldap_spec: text
    | user: string ":" password: text
]

type mitm-save-stream = [
    "+" append_file: path
    | file: path
]

type mitm-common-flags = (
    --version                                            # Show mitmproxy version and exit
    --options                                            # Dump all options with their defaults and exit
    --commands                                           # Dump all interactive commands and signatures and exit
    --set*: mitm-set-kv                                  # Set any option (`option=value` or `bool_option`)
    --quiet(-q)                                          # Suppress console event output
    --verbose(-v)                                        # Increase event log verbosity to debug
    --mode(-m)*: mitm-mode                               # Proxy server mode (`regular`, `socks5@1080`, `reverse:https://...`, `wireguard`)
    --[no-]anticache                                     # Strip headers that elicit HTTP 304 responses
    --[no-]showhost                                      # Use Host header when displaying request URLs
    --[no-]show-ignored-hosts                            # Record non-intercepted ignored hosts in UI
    --rfile(-r): path                                    # Read saved flows from file on startup
    --scripts(-s)*: path                                 # Execute Python addon script (`script.py`)
    --stickycookie: string                               # Flow filter expression for sticky cookies
    --stickyauth: string                                 # Flow filter expression for sticky auth headers
    --save-stream-file(-w): mitm-save-stream             # Stream flows to file as they arrive (`+file` appends)
    --[no-]anticomp                                      # Request uncompressed responses from servers
    --listen-host: string@hosts                          # Address to bind proxy server listener
    --listen-port(-p): int                               # TCP/UDP port to bind proxy server listener
    (--server | --no-server(-n))?                        # Start proxy server listener (`-n` disables server)
    --ignore-hosts*: string                              # Regex of hosts forwarded without TLS interception
    --allow-hosts*: string                               # Regex allowlist of hosts to intercept
    --tcp-hosts*: string                                 # Regex of hosts proxied as generic TLS-intercepted TCP
    --upstream-auth: mitm-auth-pair                      # Upstream proxy HTTP Basic credentials (`user:pass`)
    --proxyauth: mitm-proxyauth                          # Require client proxy auth (`user:pass`, `any`, `@htpasswd`)
    --[no-]store-streamed-bodies                         # Keep streamed flow bodies in memory
    --[no-]rawtcp                                        # Enable raw TCP proxying
    --[no-]http2                                         # Enable HTTP/2 protocol support
    --certs*: mitm-cert-spec                             # Custom TLS certificate (`[domain=]path.pem`)
    --cert-passphrase: string                            # Passphrase for encrypted `--certs` private key
    --[no-]ssl-insecure(-k)                              # Skip upstream TLS certificate verification
    --[no-]emudhra                                       # Sign certs with eMudhra intermediate key
    --[no-]emudhra-old                                   # Like --emudhra with Sectigo cross-sign
    --client-replay(-C)*: path                           # Replay client requests from saved flow file
    --server-replay(-S)*: path                           # Replay server responses from saved flow file
    --[no-]server-replay-kill-extra                      # Kill unmatched requests during server replay
    --server-replay-extra: string@$MITM_SERVER_REPLAY_EXTRA # Handling for unmatched server replay requests
    --[no-]server-replay-reuse                           # Allow replaying saved server responses repeatedly
    --[no-]server-replay-refresh                         # Refresh Date/Expires/Cookie headers on replay
    --map-remote(-M)*: string                            # Map URLs to remote target (`[/filter]/regex/url`)
    --map-local*: string                                 # Map URLs to local path (`[/filter]/regex/path`)
    --modify-body(-B)*: string                           # Modify bodies (`[/filter]/regex/[@]replacement`)
    --modify-headers(-H)*: string                        # Modify headers (`[/filter]/header/[@]value`)
    --help(-h)                                           # Show help message and exit
)

const MITM_CONSOLE_LAYOUTS = {
    single: "Single full-screen pane (default)"
    vertical: "Side-by-side vertical split"
    horizontal: "Top-and-bottom horizontal split"
}

# Interactive TLS-capable intercepting HTTP/HTTPS/HTTP2/HTTP3/WebSocket proxy TUI
@example "Start `mitmproxy` bound to a custom address and port" "mitmproxy --listen-host <ip_address> -p <port>"
@example "Start `mitmproxy` using a script to process traffic" "mitmproxy -s <path_to_script_py>"
@example "Specify mode of operation of the proxy server (`regular` is the default)" "mitmproxy -m <regular_transparent_socks5>"
@example "Set the console layout" "mitmproxy --console-layout <horizontal_single_vertical>"
@example "Save all proxied traffic to a file for later analysis" "mitmproxy -w <path_to_dump_mitm>"
@example "Replay a previously saved HTTP flow file" "mitmproxy -nr <path_to_dump_mitm>"
export extern mitmproxy [
    ...mitm-common-flags
    --console-layout: string@$MITM_CONSOLE_LAYOUTS                # Console pane split layout
    --[no-]console-layout-headers                        # Show pane title headers in console layout
    --intercept: string                                           # Flow filter pausing matching requests/responses
    --view-filter: string                                         # Flow filter limiting visible console flow list
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
