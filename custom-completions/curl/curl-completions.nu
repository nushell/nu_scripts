# Completions for curl (flags from `curl --help all`, curl 8.22), in the completion language.
# Load with `use curl-completions.nu *`.
#
# Structured values are typed, so they complete and highlight part by part: headers
# (`-H 'Content-Type: '` offers media types), `-w '%{…}'` write-out variables, `--resolve` and
# `--connect-to` host:port maps, proxies, byte ranges, `-F name=@file;type=…` form fields,
# `-d @file`, `--proto` lists. Protocols and help categories are read from the installed curl.

# --- Sources --------------------------------------------------------------------------------------

# Run the installed curl quietly: its stdout lines, or none when it fails.
def curl-lines [args: list<string>]: nothing -> list<string> {
    let out = try { ^curl ...$args | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines
}

const CURL_PROTOCOLS = [[value description];
    [dict "DICT dictionary lookups"]
    [file "Local files"]
    [ftp "FTP"]
    [ftps "FTP over TLS"]
    [gopher "Gopher"]
    [gophers "Gopher over TLS"]
    [http "HTTP"]
    [https "HTTP over TLS"]
    [imap "IMAP mail"]
    [imaps "IMAP over TLS"]
    [ipfs "IPFS content, through a gateway"]
    [ipns "IPNS names, through a gateway"]
    [ldap "LDAP directory queries"]
    [ldaps "LDAP over TLS"]
    [mqtt "MQTT publish and subscribe"]
    [mqtts "MQTT over TLS"]
    [pop3 "POP3 mail"]
    [pop3s "POP3 over TLS"]
    [rtmp "RTMP streaming"]
    [rtsp "RTSP streaming"]
    [scp "SCP over SSH"]
    [sftp "SFTP over SSH"]
    [smb "SMB file shares"]
    [smbs "SMB over TLS"]
    [smtp "SMTP mail sending"]
    [smtps "SMTP over TLS"]
    [telnet "TELNET"]
    [tftp "TFTP"]
    [ws "WebSocket"]
    [wss "WebSocket over TLS"]
]

const CURL_PROXY_SCHEMES = {
    http: "HTTP proxy (the default)"
    https: "HTTP proxy over TLS"
    socks4: "SOCKS4 proxy"
    socks4a: "SOCKS4a proxy (the proxy resolves names)"
    socks5: "SOCKS5 proxy"
    socks5h: "SOCKS5 proxy (the proxy resolves names)"
}

const CURL_PORTS = {
    "443": "HTTPS"
    "80": "HTTP"
    "8443": "HTTPS (alternate)"
    "8080": "HTTP (alternate)"
    "21": "FTP"
    "990": "FTPS"
    "22": "SSH: SFTP, SCP"
    "25": "SMTP"
    "465": "SMTPS"
    "587": "SMTP submission"
    "143": "IMAP"
    "993": "IMAPS"
    "110": "POP3"
    "995": "POP3S"
    "1080": "SOCKS"
    "3128": "HTTP proxy (Squid)"
}

const CURL_METHODS = {
    GET: "Fetch a resource (the default)"
    HEAD: "Fetch only the headers (prefer -I)"
    POST: "Send data (implied by -d and -F)"
    PUT: "Replace a resource (implied by -T)"
    PATCH: "Modify a resource in part"
    DELETE: "Delete a resource"
    OPTIONS: "Ask which methods are allowed"
    CONNECT: "Open a tunnel through a proxy"
    TRACE: "Echo the request back"
}

# Request headers, with what they say.
const CURL_HEADERS = [[name description];
    [Accept "Media types the client takes"]
    [Accept-Encoding "Content codings the client takes (prefer --compressed)"]
    [Accept-Language "Natural languages the client prefers"]
    [Authorization "Credentials for the server"]
    [Cache-Control "Caching directives"]
    [Connection "Options for this connection"]
    [Content-Encoding "Coding applied to the body"]
    [Content-Length "Size of the body in bytes"]
    [Content-Type "Media type of the body"]
    [Cookie "Cookies (prefer -b)"]
    [Expect "Expectations, such as 100-continue (`Expect:` removes it)"]
    [Forwarded "Proxy information about the client"]
    [Host "Host and port of the server"]
    [If-Match "Only if the ETag matches"]
    [If-Modified-Since "Only if modified since this date (prefer -z)"]
    [If-None-Match "Only if the ETag does not match"]
    [If-Range "Send the range only if unchanged"]
    [If-Unmodified-Since "Only if unmodified since this date"]
    [Origin "Origin of a cross-site request"]
    [Pragma "HTTP/1.0 caching directives"]
    [Prefer "Preferred server behaviour"]
    [Proxy-Authorization "Credentials for the proxy"]
    [Range "Byte ranges to get (prefer -r)"]
    [Referer "Address of the previous page (prefer -e)"]
    [TE "Transfer codings the client takes"]
    [Upgrade "Switch to another protocol"]
    [User-Agent "Client software (prefer -A)"]
    [X-Forwarded-For "Client address, through proxies"]
    [X-Forwarded-Host "Original Host, through proxies"]
    [X-Forwarded-Proto "Original scheme, through proxies"]
    [X-HTTP-Method-Override "Method to use instead of the request's"]
    [X-Requested-With "Marks an XMLHttpRequest"]
]

const CURL_MIME_TYPES = [[value description];
    [application/json "JSON"]
    [application/x-www-form-urlencoded "URL-encoded form (what -d sends)"]
    [multipart/form-data "Multipart form (what -F sends)"]
    [text/plain "Plain text"]
    [text/html "HTML"]
    [text/csv "CSV"]
    [text/event-stream "Server-sent events"]
    [application/xml "XML"]
    [application/x-ndjson "Newline-delimited JSON"]
    [application/graphql-response+json "GraphQL response"]
    [application/octet-stream "Arbitrary bytes"]
    [application/pdf "PDF"]
    [image/png "PNG image"]
    [image/jpeg "JPEG image"]
]

# Values of other well-known request headers, by header name.
const CURL_HEADER_VALUES = [[name value description];
    [Accept "*/*" "Anything"]
    [Accept-Encoding "gzip, deflate, br, zstd" "Every common coding"]
    [Accept-Encoding gzip "gzip only"]
    [Accept-Encoding identity "No coding"]
    [Accept-Language "en-US,en;q=0.9" "US English, then any English"]
    [Authorization "Bearer " "A bearer token follows"]
    [Authorization "Basic " "Base64 of user:password follows (prefer -u)"]
    [Cache-Control no-cache "Revalidate before using a cached copy"]
    [Cache-Control no-store "Do not cache"]
    [Cache-Control max-age=0 "Treat cached copies as stale"]
    [Connection close "Close the connection after this request"]
    [Connection keep-alive "Keep the connection open"]
    [Expect 100-continue "Wait for 100 Continue before sending the body"]
    [Pragma no-cache "Revalidate (HTTP/1.0)"]
    [Prefer return=minimal "Reply without a body"]
    [Prefer return=representation "Reply with the resource"]
    [Prefer respond-async "Reply at once, process later"]
    [TE trailers "Trailer fields are welcome"]
    [Upgrade websocket "Switch to WebSocket"]
    [Upgrade h2c "Switch to cleartext HTTP/2"]
    [X-Requested-With XMLHttpRequest "From script"]
]

# Response headers for `%header{…}` (curl matches names in any case).
const CURL_RESPONSE_HEADERS = {options: {case_sensitive: false}, completions: {
    content-type: "Media type of the body"
    content-length: "Size of the body"
    content-encoding: "Coding of the body"
    location: "Redirect target"
    etag: "Entity tag"
    last-modified: "Modification date"
    cache-control: "Caching directives"
    age: "Seconds in a cache"
    date: "Date the response was sent"
    server: "Server software"
    set-cookie: "Cookies set"
    retry-after: "When to retry"
    www-authenticate: "Authentication challenge"
    strict-transport-security: "HSTS policy"
    alt-svc: "Alternative services"
    vary: "Request headers the response varies on"
    x-request-id: "Request identifier"
}}

const CURL_WRITE_OUT = {
    http_code: "Response code of the last HTTP or FTP transfer"
    response_code: "Same as http_code"
    http_connect: "Response code of the last proxy CONNECT"
    http_version: "HTTP version used"
    method: "Method of the last request"
    scheme: "URL scheme used"
    content_type: "Content-Type of the document"
    url: "URL that was fetched"
    url_effective: "URL fetched last (after redirects)"
    urlnum: "Index of the URL on the command line, from 0"
    redirect_url: "Where a redirect would go without -L"
    num_redirects: "Redirects followed"
    referer: "Referer header sent"
    filename_effective: "File curl wrote to"
    ftp_entry_path: "Initial FTP path after login"
    exitcode: "curl's exit code for the transfer"
    errormsg: "Error message"
    onerror: "Print the rest only if the transfer failed"
    json: "Every variable, as a JSON object"
    header_json: "Response headers, as a JSON object"
    stdout: "Print the rest to stdout"
    stderr: "Print the rest to stderr"
    time_namelookup: "Seconds until the name was resolved"
    time_connect: "Seconds until TCP connected"
    time_appconnect: "Seconds until the TLS/SSH handshake finished"
    time_pretransfer: "Seconds until the transfer was about to start"
    time_posttransfer: "Seconds until the last byte was sent"
    time_starttransfer: "Seconds until the first byte arrived"
    time_redirect: "Seconds spent on redirects"
    time_queue: "Seconds the transfer was queued"
    time_total: "Seconds for the whole operation"
    size_download: "Body bytes downloaded"
    size_upload: "Body bytes uploaded"
    size_header: "Header bytes downloaded"
    size_request: "Bytes sent in the HTTP request"
    size_delivered: "Bytes written to the output"
    speed_download: "Average download speed, bytes/second"
    speed_upload: "Average upload speed, bytes/second"
    num_connects: "New connections made"
    num_headers: "Response headers in the last response"
    num_retries: "Retries made (--retry)"
    num_certs: "Server certificates received"
    certs: "Server certificate chain, with details"
    ssl_verify_result: "Result of verifying the peer's certificate (0: OK)"
    proxy_ssl_verify_result: "Result of verifying the proxy's certificate (0: OK)"
    proxy_used: "1 if a proxy was used"
    local_ip: "Local IP address"
    local_port: "Local port"
    remote_ip: "Remote IP address"
    remote_port: "Remote port"
    conn_id: "Connection ID"
    xfer_id: "Transfer ID"
    tls_earlydata: "Bytes sent as TLS early data (negative: rejected)"
    "url.scheme": "Scheme of the URL"
    "url.user": "User of the URL"
    "url.password": "Password of the URL"
    "url.options": "Login options of the URL"
    "url.host": "Host of the URL"
    "url.port": "Port of the URL (or the scheme's default)"
    "url.path": "Path of the URL"
    "url.query": "Query of the URL"
    "url.fragment": "Fragment of the URL"
    "url.zoneid": "IPv6 zone ID of the URL"
    "urle.scheme": "Scheme of the effective URL"
    "urle.user": "User of the effective URL"
    "urle.password": "Password of the effective URL"
    "urle.options": "Login options of the effective URL"
    "urle.host": "Host of the effective URL"
    "urle.port": "Port of the effective URL"
    "urle.path": "Path of the effective URL"
    "urle.query": "Query of the effective URL"
    "urle.fragment": "Fragment of the effective URL"
    "urle.zoneid": "IPv6 zone ID of the effective URL"
}

# strftime fields for `%time{…}` (UTC).
const CURL_TIME_FIELDS = {
    Y: "Year"
    m: "Month (01..12)"
    d: "Day of the month (01..31)"
    H: "Hour (00..23)"
    M: "Minute (00..59)"
    S: "Second (00..60)"
    f: "Microseconds (curl's own)"
    s: "Seconds since the epoch"
    F: "Date: YYYY-MM-DD"
    T: "Time: HH:MM:SS"
    z: "Offset from UTC"
    Z: "Time zone name (GMT)"
    a: "Abbreviated weekday name"
    b: "Abbreviated month name"
    j: "Day of the year (001..366)"
    "%": "A literal %"
}

const CURL_ESCAPES = {
    n: "Newline"
    r: "Carriage return"
    t: "Tab"
    "\\": "A literal backslash"
}

const CURL_CERT_TYPES = {
    PEM: "PEM (the default)"
    DER: "DER"
    ENG: "From an OpenSSL engine"
    P12: "PKCS#12 bundle"
}

const CURL_KEY_TYPES = {
    PEM: "PEM (the default)"
    DER: "DER"
    ENG: "From an OpenSSL engine"
}

const CURL_TLS_MAX = {
    default: "The newest version the TLS library supports"
    "1.0": "TLS 1.0"
    "1.1": "TLS 1.1"
    "1.2": "TLS 1.2"
    "1.3": "TLS 1.3"
}

const CURL_CURVES = {
    X25519: "Curve25519 ECDH"
    X25519MLKEM768: "Hybrid post-quantum key exchange"
    P-256: "NIST P-256"
    P-384: "NIST P-384"
    P-521: "NIST P-521"
    X448: "Curve448 ECDH"
}

const CURL_ECH = {
    "false": "Do not attempt ECH (the default)"
    grease: "Send a GREASE ECH extension"
    "true": "Use ECH if possible, without requiring it"
    hard: "Use ECH, and fail if that is not possible"
    "ecl:": "A base64 ECHConfigList to use follows"
    "pn:": "A name to override the public_name with follows (OpenSSL)"
}

const CURL_IP_TOS = {
    CS0: "Class selector 0 (best effort)"
    CS1: "Class selector 1"
    CS2: "Class selector 2"
    CS3: "Class selector 3"
    CS4: "Class selector 4"
    CS5: "Class selector 5"
    CS6: "Class selector 6"
    CS7: "Class selector 7"
    AF11: "Assured forwarding 1, low drop"
    AF12: "Assured forwarding 1, medium drop"
    AF13: "Assured forwarding 1, high drop"
    AF21: "Assured forwarding 2, low drop"
    AF22: "Assured forwarding 2, medium drop"
    AF23: "Assured forwarding 2, high drop"
    AF31: "Assured forwarding 3, low drop"
    AF32: "Assured forwarding 3, medium drop"
    AF33: "Assured forwarding 3, high drop"
    AF41: "Assured forwarding 4, low drop"
    AF42: "Assured forwarding 4, medium drop"
    AF43: "Assured forwarding 4, high drop"
    EF: "Expedited forwarding"
    VOICE-ADMIT: "Capacity-admitted voice"
    LE: "Lower effort"
    ECT0: "ECN-capable transport (0)"
    ECT1: "ECN-capable transport (1)"
    CE: "Congestion experienced"
    LOWDELAY: "Minimize delay (RFC 1349)"
    THROUGHPUT: "Maximize throughput (RFC 1349)"
    RELIABILITY: "Maximize reliability (RFC 1349)"
    MINCOST: "Minimize cost (RFC 1349)"
    LOWCOST: "Same as MINCOST"
}

const CURL_TRACE = {
    all: "Every component"
    ids: "Transfer and connection IDs (as --trace-ids)"
    time: "Time stamps (as --trace-time)"
    protocol: "Every protocol component"
    network: "Every network component"
    proxy: "Every proxy component"
    tcp: "TCP connections"
    ssl: "TLS handshakes and data"
    ssls: "TLS session cache"
    "http/2": "HTTP/2 frames"
    "http/3": "HTTP/3 frames"
    http-proxy: "HTTP proxy tunnels"
    doh: "DNS-over-HTTPS"
    multi: "Transfer scheduling"
    read: "Reading request data"
    write: "Writing response data"
}

const CURL_FTP_METHODS = {
    multicwd: "One CWD for each part of the path (the default)"
    nocwd: "No CWD; the full path in every command"
    singlecwd: "One CWD to the full directory"
}

const CURL_DELEGATION = {
    none: "Do not delegate credentials"
    policy: "Delegate if the Kerberos policy allows (OK-AS-DELEGATE)"
    always: "Always delegate"
}

const CURL_KRB_LEVELS = {
    clear: "No protection"
    safe: "Integrity"
    confidential: "Encryption"
    private: "Integrity and encryption"
}

const CURL_SIZE_UNITS = {
    k: "KiB"
    M: "MiB"
    G: "GiB"
    T: "TiB"
    P: "PiB"
}

const CURL_RATE_UNITS = {
    s: "Per second"
    m: "Per minute"
    h: "Per hour"
    d: "Per day"
}

const CURL_FORM_ENCODERS = {
    binary: "No encoding"
    "8bit": "8-bit data"
    "7bit": "7-bit data (fails on 8-bit bytes)"
    quoted-printable: "Quoted-printable"
    base64: "Base64"
}

const CURL_UPLOAD_FLAGS = {
    answered: "\\Answered"
    deleted: "\\Deleted"
    draft: "\\Draft"
    flagged: "\\Flagged"
    seen: "\\Seen"
}

# The protocols this curl was built with (`curl --version`), described.
@refresh once
def curl-protocols []: nothing -> table<value: string, description: string> {
    curl-lines [--version] | where $it starts-with 'Protocols:' | each { split row ' ' | skip 1 } | flatten
    | where $it != '' | wrap value | join --left $CURL_PROTOCOLS value | default '' description
}

# `scheme://` beginnings for URLs, from the protocols this curl supports.
@refresh once
def curl-url-schemes []: nothing -> table<value: string, description: string> {
    curl-protocols | update value {|row| $"($row.value)://" }
}

# The help categories of this curl (`curl --help category`), with `all` and `category`.
@refresh once
def curl-help-categories []: nothing -> table<value: string, description: string> {
    curl-lines [--help category] | parse --regex '^ (?<value>\S+)\s+(?<description>.+)$'
    | append [[value description]; [all "Every option"] [category "List the categories"]]
}

# Values for well-known request headers; the `name` column narrows them to the header typed.
@refresh once
def curl-header-values []: nothing -> table<name: string, value: string, description: string> {
    let rows = [Accept Content-Type] | each {|name| $CURL_MIME_TYPES | insert name $name } | flatten
        | append $CURL_HEADER_VALUES
    $rows | append ($rows | update name { str lowercase })
}

# This machine's network interfaces, described as up or down.
@refresh 30sec
def curl-interfaces []: nothing -> table<value: string, description: string> {
    if ('/sys/class/net' | path exists) {
        %ls /sys/class/net | get name | each {|dir|
            let state = try { open --raw ($dir | path join operstate) | str trim } catch { '' }
            {value: ($dir | path basename), description: $state}
        }
    } else {
        let all = try { ^ifconfig -l | complete } catch { return [] }
        if $all.exit_code != 0 { return [] }
        let up = try { ^ifconfig -l -u | complete | get stdout | str trim | split row ' ' } catch { [] }
        $all.stdout | str trim | split row ' ' | each {|name|
            {value: $name, description: (if $name in $up { 'up' } else { 'down' })}
        }
    }
}

# A URL: an optional scheme, then the rest.
type curl-url = [(scheme: string@curl-protocols "://")? address: string]

# HOST[:PORT]
type curl-host-port = [host: string@hosts (":" port: int@$CURL_PORTS)?]

# [scheme://][user[:password]@]host[:port]
type curl-proxy = [
    (scheme: string@$CURL_PROXY_SCHEMES "://")?
    (user: string (":" password: string)? "@")?
    host: string@hosts (":" port: int@$CURL_PORTS)?
]

# [+|-]HOST:PORT:ADDRESS[,ADDRESS]…: `+` makes the entry time out, `-HOST:PORT` removes one.
type curl-resolve = [
    ("+" | "-")? host: string@hosts ":" port: int@$CURL_PORTS (":" addresses: list<string>)?
]

# HOST1:PORT1:HOST2:PORT2: connect to HOST2:PORT2 for HOST1:PORT1 (an empty part matches any).
type curl-connect-to = [
    (host: string@hosts)? ":" (port: int@$CURL_PORTS)?
    ":" (to_host: string@hosts)? ":" (to_port: int@$CURL_PORTS)?
]

# USER[:PASSWORD] (curl asks for the password when it is left out).
type curl-user = [user: string (":" password: string)?]

# A client certificate file, or name, and its password.
type curl-cert = [certificate: path (":" password: string)?]

# 'Name: value', 'Name:' to remove a header curl would send, 'Name;' to send it empty, or @file.
type curl-header = [(name: string@$CURL_HEADERS | name: text) (":" (" ")* (value: string@curl-header-values)? | ";")]
    | ["@" file: path]

# Data, or @file to read it from a file (`@-` for stdin).
type curl-data = ["@" file: path] | [data: string]

# content, =content, name=content, @file or name@file: URL-encoded as --data-urlencode does.
type curl-urlencode = [(name: string)? ("=" content: string | "@" file: path)]
    | [content: string]

# name=value, name=@file (a file to upload) or name=<file (its contents as the value), then
# `;type=`, `;filename=`, `;headers=` or `;encoder=` options.
type curl-form = [
    name: string "=" (("@" | "<") file: path | value: string)
    (";" (
            "type=" mime: string@$CURL_MIME_TYPES
        | "filename=" filename: string
        | "headers=" header: string
        | "encoder=" encoder: string@$CURL_FORM_ENCODERS
    ))*
]

# Text with %{variables}, %header{name}, %output{file}, %time{format} and \-escapes, or @file.
type curl-write-out = [(
    text
    | "%{" variable: string@$CURL_WRITE_OUT "}"
    | "%header{" header: string@$CURL_RESPONSE_HEADERS "}"
    | "%output{" (">>")? file: path "}"
    | "%time{" (text | "%" field: string@$CURL_TIME_FIELDS)* "}"
    | "%%"
    | "\\" escape: string@$CURL_ESCAPES
)*] | ["@" file: path]

# A protocol to allow or deny: +name (add), -name (remove), =name (only these); `all` for every one.
type curl-proto = [("+" | "-" | "=")? (protocol: string@curl-protocols | "all")]

# A byte range: N-M, N- (from N on) or -N (the last N bytes).
type curl-range = [(first: int)? "-" (last: int)?]

# A number of bytes, with an optional unit.
type curl-size = [bytes: int (unit: string@$CURL_SIZE_UNITS)?]

# N or N/unit: transfers to start per time unit.
type curl-rate = [count: int ("/" unit: string@$CURL_RATE_UNITS)?]

# A port, or a range of ports: N or N-M.
type curl-port-range = [from: int ("-" to: int)?]

# A trace component to turn on, or with `-` off.
type curl-trace = [("-" | "+")? component: string@$CURL_TRACE]

# An IMAP flag to set, or with `-` clear.
type curl-upload-flag = [("-")? flag: string@$CURL_UPLOAD_FLAGS]

# A telnet option: the terminal type, the X display, or environment variables.
type curl-telnet = ["TTYPE=" TTYPE: string | "XDISPLOC=" XDISPLOC: string | "NEW_ENV=" NEW_ENV: string]

# A date or a file whose time is used: newer than it, or with `-` older.
type curl-time-cond = [("-")? when: path]

# name=text or name@file, or %NAME to import an environment variable (=default, @file).
type curl-variable = ["%" env: string@env ("=" default: string | "@" file: path)?]
    | [name: string ("=" content: string | "@" file: path)]

# provider1[:provider2[:region[:service]]], as aws:amz:us-east-1:s3
type curl-aws-sigv4 = [
    provider: string@[aws] (":" provider2: string@[amz] (":" region: string (":" service: string)?)?)?
]

# --- curl -----------------------------------------------------------------------------------------

# Show curl's help (for a category, `all`, or an option), its manual or its version.
@example "Make an HTTP GET request and dump the contents in `stdout`" "curl <https_example_com>"
@example "Make an HTTP GET request, follow any `3xx` redirects, and dump the reply headers and contents to `stdout`" "curl -L -D - <https_example_com>"
@example "Download a file, saving the output under the filename indicated by the URL" "curl -O <https_example_com_filename_zip>"
@example "Send form-encoded data (POST request of type `application/x-www-form-urlencoded`)" "curl -X POST -d '<name_bob>' <http_example_com_form>"
@example "Send a request with an extra header, using a custom HTTP method and over a proxy (such as BurpSuite), ignoring insecure self-signed certificates" "curl -k -x <http_127_0_0_1_8080> -H '<Authorization_Bearer_token>' -X <GET_PUT_POST_DELETE_PATCH> <https_example_com>"
@example "Send data in JSON format, specifying the appropriate Content-Type header" "curl -d '<name_bob>}' -H '<Content-Type_application_json>' <http_example_com_users_1234>"
@example "Pass client certificate and private key for the request, skipping certificate validation" "curl -E <client_pem> --key <key_pem> -k <https_example_com>"
@example "Resolve a hostname to a custom IP address, with verbose output (similar to editing the `/etc/hosts` file for custom DNS resolution)" "curl -v --resolve <example_com>:<80>:<127_0_0_1> <http_example_com>"
@example "Download a file from a URL and save it with a specific name" "curl -o filename.ext http://example.com/file.txt"
@example "Download a file from a URL and save it with the original filename" "curl -O http://example.com/file.txt"
@example "Download a file and limit the download speed" "curl --limit-rate 100K http://example.com/file.txt"
@example "Follow redirects if the URL has moved" "curl -L http://example.com"
@example "Send POST data to a server" 'curl -d "name=value" http://example.com/resource'
@example "Send JSON data with a POST request" r#'curl -H "Content-Type: application/json" -d '{"key":"value"}' http://example.com/resource'#
@example "Include headers in the output" "curl -i http://example.com"
@example "Display only the HTTP headers for a GET request" "curl -I http://example.com"
@example "Send a request with a custom header" 'curl -H "Custom-Header: Value" http://example.com'
@example "Authenticate with a username and password" "curl -u username:password http://example.com"
@example "Use a different request method like PUT or DELETE" "curl -X PUT http://example.com/resource"
@example "Download multiple URLs in sequence" "curl -O http://example.com/file1.txt -O http://example.com/file2.txt"
@example "Resume a failed or interrupted download" "curl -C - -O http://example.com/largefile.zip"
@example "Transfer a file using FTP" "curl -T localfile.txt ftp://ftp.example.com/upload/"
@example "Specify a proxy for the request" "curl -x http://proxy-server:port http://example.com"
@example "Send data with the URL encoded format" 'curl --data-urlencode "key=value" http://example.com/resource'
@example "Save the response headers to a file" "curl -D headers.txt http://example.com"
@example "Download a file and run it through a pipe (e.g., to `grep`)" 'curl http://example.com/file.txt | grep "search-string"'
@example "Download a file" "curl <url>"
@example "Download and rename a file" "curl <url> -o <outfile>"
@example "Download multiple files" "curl -O <url> -O <url>"
@example "Download all sequentially numbered files (1-24)" "curl http://example.com/pic[1-24].jpg"
@example "Download a file and pass HTTP authentication" "curl -u <username>:<password> <url>"
@example "Download a file with a proxy" "curl -x <proxy-host>:<port> <url>"
@example "Download a file over FTP" "curl -u <username>:<password> -O ftp://example.com/pub/file.zip"
@example "Get an FTP directory listing" "curl ftp://username:password@example.com"
@example "Resume a previously failed download" "curl -C - -o <partial-file> <url>"
@example "Fetch only the HTTP headers from a response" "curl -I <url>"
@example "Fetch your external IP and network info as JSON" "curl http://ifconfig.me/all.json"
@example "Limit the rate of a download" "curl --limit-rate 1000B -O <outfile>"
@example "Get your global IP" "curl httpbin.org/ip"
@example "Get only the HTTP status code" r#'curl -o /dev/null -w '%{http_code}\n' -s -I URL'#
@example "Show weather info for current location" 'curl -s "wttr.in"  | grep -v "New feature"  | grep -v Follow'
@example "Show weather info for a specific location" 'curl -s "wttr.in/<location>"  | grep -v "New feature"  | grep -v Follow'
@example "Send a http request" "curl -X <method> <url>"
@example "Send a http request and write the output to a file" "curl -X <method> <url> -o <filename>"
@example "Send a get http request and follow redirects" "curl -L <url>"
@example "Send a get http request exit with a non-zero status code on failure" "curl --fail <url>"
@example "Send an authenticated http request" "curl -u <username>:<password> -X <method> <url>"
@example "Send a http request with a json body" "curl -X <method> <url>  -H 'Content-Type: application/json' -d '<json>'"
@example "Send a http request with a form body" "curl <url> -d <bodykey>=<bodyvalue>"
@example "Send a http request and see the request as well as the response" "curl -v <url>"
@example "Send a http request with a body from a file" 'curl -X <method> <url> --data-binary "@<file>"'
@example "Send a http request with a custom header" 'curl -X <method> <url> -H "<headername>: <headervalue>"'
export extern curl [
    (
        --help(-h)?: string@curl-help-categories  # Show help, for a category or `all` for every option
        | --manual(-M)  # Show the full manual
        | --version(-V)  # Show the version, protocols and features
    )
]

# Transfer data from or to servers, with URLs (HTTP, FTP, SFTP, SMTP, IMAP, MQTT, ...).
export extern curl [
    ...urls: string@curl-url-schemes  # URLs to transfer; {a,b} and [1-9] expand to several
    --abstract-unix-socket: string  # Connect through this abstract Unix domain socket
    --alt-svc: path  # Read and write the alt-svc cache in this file
    --anyauth  # Use the most secure HTTP authentication the server offers
    --[no-]append(-a)  # Append to the remote file when uploading (FTP, SFTP)
    --aws-sigv4: curl-aws-sigv4  # Sign the request with AWS V4: provider1[:provider2[:region[:service]]]
    --[no-]basic  # Use HTTP Basic authentication
    --[no-]ca-native  # Verify the peer with the operating system's CA store
    --cacert: path  # CA certificate bundle to verify the peer with
    --capath: directory  # Directory of CA certificates to verify the peer with
    --cert(-E): curl-cert  # Client certificate file and password: file[:password]
    --[no-]cert-status  # Verify the server certificate's status (OCSP stapling)
    --cert-type: string@$CURL_CERT_TYPES  # Type of the client certificate
    --ciphers: string  # TLS 1.2 (and older) cipher suites to use
    --[no-]compressed  # Ask for a compressed response and decompress it
    --[no-]compressed-ssh  # Use SSH compression
    --config(-K)*: path  # Read options from this file (`-` for stdin)
    --connect-timeout: float  # Most seconds to wait for a connection
    --connect-to*: curl-connect-to  # Connect to another host and port: HOST1:PORT1:HOST2:PORT2
    --continue-at(-C): string@[-]  # Resume at this byte offset (`-`: where the output file ends)
    --cookie(-b)*: path  # Send cookies `name=value; …`, or those of a cookie file
    --cookie-jar(-c): path  # Write all cookies to this file after the transfer
    --[no-]create-dirs  # Create the local directories --output needs
    --create-file-mode: string  # Octal mode of created remote files (SFTP, SCP, FILE)
    --[no-]crlf  # Convert LF to CRLF when uploading (FTP, SMTP)
    --crlfile: path  # Certificate revocation list (PEM) to check the peer against
    --curves: [string@$CURL_CURVES (":" string@$CURL_CURVES)*]  # TLS key exchange groups, colon-separated
    --data(-d --data-ascii)*: curl-data  # HTTP POST data, or @file (not with -F, -I or -T)
    --data-binary*: curl-data  # HTTP POST data exactly as given, or @file (no newline stripping)
    --data-raw*: string  # HTTP POST data; a leading `@` is not special
    --data-urlencode*: curl-urlencode  # HTTP POST data, URL-encoded: content, name=content, name@file
    --delegation: string@$CURL_DELEGATION  # When GSS-API may delegate credentials
    --[no-]digest  # Use HTTP Digest authentication
    --[no-]disable(-q)  # Do not read .curlrc (must be the first option)
    --[no-]disable-eprt  # Do not use EPRT or LPRT for active FTP
    --[no-]disable-epsv  # Do not use EPSV for passive FTP
    --[no-]disallow-username-in-url  # Refuse URLs that contain a user name
    --dns-interface: string@curl-interfaces  # Interface to send DNS requests from
    --dns-ipv4-addr: string  # Local IPv4 address to send DNS requests from
    --dns-ipv6-addr: string  # Local IPv6 address to send DNS requests from
    --dns-servers: list<string>  # DNS servers to use instead of the system's: ip[:port],…
    --[no-]doh-cert-status  # Verify the DoH server certificate's status (OCSP stapling)
    --[no-]doh-insecure  # Do not verify the DoH server's certificate
    --doh-url: curl-url  # Resolve host names with this DNS-over-HTTPS server
    --dump-ca-embed  # Print the CA bundle built into curl
    --dump-header(-D): path  # Write the response headers to this file (`-` for stdout)
    --ech: string@$CURL_ECH  # Encrypted Client Hello: false, grease, true, hard, ecl:… or pn:…
    --egd-file: path  # Ignored (deprecated)
    --engine: string@[list]  # OpenSSL crypto engine to use (`list` prints them)
    --etag-compare: path  # Send the ETag in this file as If-None-Match
    --etag-save: path  # Save the response's ETag to this file
    --expect100-timeout: float  # Most seconds to wait for 100 Continue
    (
        --[no-]fail(-f)  # Exit with code 22 and no output on HTTP errors
        | --[no-]fail-with-body  # Exit with code 22 on HTTP errors, still saving the body
    )?
    --[no-]fail-early  # Stop at the first failed transfer
    --[no-]false-start  # Use TLS False Start (no TLS library supports it now)
    --[no-]follow  # Follow redirects, changing the method only as the HTTP spec says
    --form(-F)*: curl-form  # Multipart form field: name=value, name=@file or name=<file
    --[no-]form-escape  # Escape `"` and `\` in form field and file names with backslashes
    --form-string*: [name: string "=" value: string]  # Multipart form field, taken literally
    --ftp-account: string  # Account data to send with ACCT (FTP)
    --ftp-alternative-to-user: string  # Command to send when USER fails (FTP)
    --[no-]ftp-create-dirs  # Create missing remote directories (FTP, SFTP)
    --ftp-method: string@$CURL_FTP_METHODS  # How to reach a file's directory (FTP)
    --ftp-pasv  # Use passive mode (the default, FTP)
    --ftp-port(-P): string@curl-interfaces  # Use active mode, listening on this interface, address or host
    --[no-]ftp-pret  # Send PRET before PASV (FTP)
    --[no-]ftp-skip-pasv-ip  # Ignore the address the server sends for PASV (FTP)
    --[no-]ftp-ssl-ccc  # Clear the command channel after logging in (FTP)
    --ftp-ssl-ccc-mode: string@[active passive]  # Who shuts down TLS for --ftp-ssl-ccc
    --[no-]ftp-ssl-control  # Require TLS for the login, but not for the transfer (FTP)
    --[no-]get(-G)  # Send the --data as a GET query string
    --[no-]globoff(-g)  # Do not expand {} and [] in URLs
    --happy-eyeballs-timeout-ms: int  # Milliseconds to try IPv6 before trying IPv4 too
    --haproxy-clientip: string  # Client address to send in the HAProxy PROXY header
    --[no-]haproxy-protocol  # Send a HAProxy PROXY protocol v1 header
    --[no-]head(-I)  # Fetch only the headers (or a file's size, FTP and FILE)
    --header(-H)*: curl-header  # Extra request header: 'Name: value', 'Name:' to remove, or @file
    --hostpubmd5: string  # MD5 of the host's public key to accept (SFTP, SCP)
    --hostpubsha256: string  # Base64 SHA-256 of the host's public key to accept (SFTP, SCP)
    --hsts: path  # Read and write the HSTS cache in this file
    --[no-]http0.9  # Accept HTTP/0.9 responses
    (
        --http1.0(-0)  # Use HTTP/1.0
        | --http1.1  # Use HTTP/1.1
        | --http2  # Use HTTP/2, upgrading from HTTP/1.1 for http://
        | --http2-prior-knowledge  # Use HTTP/2 at once, without the HTTP/1.1 upgrade
        | --http3  # Use HTTP/3, falling back to older versions
        | --http3-only  # Use HTTP/3 only
    )?
    --httpsig-algo: string  # Algorithm for HTTP Message Signatures (experimental)
    --httpsig-headers: string  # Components to sign for HTTP Message Signatures (experimental)
    --httpsig-key: path  # Key, or key file, for HTTP Message Signatures (experimental)
    --httpsig-keyid: string  # Key identifier for HTTP Message Signatures (experimental)
    --[no-]ignore-content-length  # Ignore the Content-Length header
    --[no-]include(-i)  # Include the response headers in the output
    --[no-]show-headers  # Include the response headers in the output (as --include)
    --[no-]insecure(-k)  # Do not verify the server's TLS certificate
    --interface: string@curl-interfaces  # Connect from this interface, address or host
    --ip-tos: string@$CURL_IP_TOS | int  # IP Type of Service or Traffic Class: a name, or 1-255
    --ipfs-gateway: curl-url  # Gateway for ipfs:// and ipns:// URLs
    (
        --ipv4(-4)  # Resolve names to IPv4 addresses only
        | --ipv6(-6)  # Resolve names to IPv6 addresses only
    )?
    --json*: curl-data  # POST JSON, or @file, setting Content-Type and Accept
    --[no-]junk-session-cookies(-j)  # Discard session cookies read from a file
    --keepalive-cnt: int  # Keepalive probes to send before giving up
    --keepalive-time: int  # Idle seconds before sending keepalive probes
    --key: path  # Private key file (or URI) for the client certificate
    --key-type: string@$CURL_KEY_TYPES  # Type of the private key
    --knownhosts: path  # known_hosts file to verify SSH hosts with
    --krb: string@$CURL_KRB_LEVELS  # Kerberos security level (FTP; deprecated, no effect)
    --libcurl: path  # Write C code that does this transfer with libcurl to this file
    --limit-rate: curl-size  # Limit the transfer speed, in bytes per second
    --[no-]list-only(-l)  # List names only (FTP, SFTP, POP3)
    --local-port: curl-port-range  # Local port, or range of ports, to connect from
    --[no-]location(-L)  # Follow redirects
    --[no-]location-trusted  # Follow redirects, sending credentials to other hosts too
    --login-options: string  # Login options (IMAP, LDAP, POP3, SMTP), such as AUTH=PLAIN
    --mail-auth: string  # Address of the original sender (SMTP AUTH)
    --mail-from: string  # Sender's address (SMTP)
    --mail-rcpt*: string  # Recipient's address (SMTP); repeat for several
    --[no-]mail-rcpt-allowfails  # Go on when some recipients are rejected (SMTP)
    --max-filesize: curl-size  # Do not download files larger than this
    --max-redirs: int  # Follow at most this many redirects (-1: no limit)
    --max-time(-m): float  # Most seconds the whole transfer may take
    --[no-]metalink  # Disabled (metalink support was removed)
    --[no-]mptcp  # Use Multipath TCP
    --[no-]negotiate  # Use HTTP Negotiate (SPNEGO) authentication
    --[no-]netrc(-n)  # Read the user name and password from ~/.netrc
    --netrc-file: path  # Read the user name and password from this netrc file
    --[no-]netrc-optional  # Use ~/.netrc if it has credentials for the host
    --next(-:)  # Start a new set of options for the URLs that follow
    --no-alpn  # Do not send the TLS ALPN extension
    --no-buffer(-N)  # Do not buffer the output
    --no-clobber  # Do not overwrite output files; add a number to the name
    --no-keepalive  # Do not use TCP keepalive
    --no-npn  # No effect (curl never uses NPN)
    --no-progress-meter  # Hide the progress meter, but not other messages
    --no-sessionid  # Do not reuse TLS sessions
    --noproxy: list<string@hosts>  # Hosts to reach without the proxy (`*` for all)
    --[no-]ntlm  # Use HTTP NTLM authentication (removed in curl 8.24)
    --[no-]ntlm-wb  # Deprecated (NTLM through winbind is no longer supported)
    --oauth2-bearer: string  # OAuth 2.0 bearer token
    --[no-]out-null  # Discard the response body
    --output(-o)*: path  # Write the body to this file instead of stdout (one per URL)
    --output-dir: directory  # Directory to write output files in
    --[no-]parallel(-Z)  # Run the transfers in parallel
    --[no-]parallel-immediate  # Open new connections at once instead of waiting to multiplex
    --parallel-max: int  # Most transfers to run in parallel (default 50)
    --parallel-max-host: int  # Most connections to one host in parallel
    --pass: string  # Passphrase for the private key
    --[no-]path-as-is  # Do not squash /../ and /./ in the URL path
    --pinnedpubkey: string  # Public key file, or sha256//base64 hashes, the server must have
    --[no-]post301  # Keep POST after a 301 redirect
    --[no-]post302  # Keep POST after a 302 redirect
    --[no-]post303  # Keep POST after a 303 redirect
    --preproxy: curl-proxy  # SOCKS proxy to go through before the HTTP(S) proxy
    --[no-]progress-bar(-#)  # Show progress as a bar
    --proto: list<curl-proto>  # Protocols to allow: +add, -remove, =only these
    --proto-default: string@curl-protocols  # Protocol for URLs without a scheme
    --proto-redir: list<curl-proto>  # Protocols to allow after a redirect
    --proxy(-x): curl-proxy  # Use this proxy: [scheme://][user:password@]host[:port]
    --[no-]proxy-anyauth  # Use the most secure authentication the proxy offers
    --[no-]proxy-basic  # Use Basic authentication with the proxy
    --[no-]proxy-ca-native  # Verify the proxy with the operating system's CA store
    --proxy-cacert: path  # CA certificate bundle to verify the proxy with
    --proxy-capath: directory  # Directory of CA certificates to verify the proxy with
    --proxy-cert: curl-cert  # Client certificate for the HTTPS proxy: file[:password]
    --proxy-cert-type: string@$CURL_CERT_TYPES  # Type of the proxy client certificate
    --proxy-ciphers: string  # TLS cipher suites to use with the proxy
    --proxy-crlfile: path  # Certificate revocation list to check the proxy against
    --[no-]proxy-digest  # Use Digest authentication with the proxy
    --proxy-header*: curl-header  # Extra header for the proxy: 'Name: value', or @file
    (
        --[no-]proxy-http2  # Use HTTP/2 with an HTTPS proxy
        | --[no-]proxy-http3  # Use HTTP/3 with an HTTPS proxy (experimental)
    )?
    --[no-]proxy-insecure  # Do not verify the HTTPS proxy's certificate
    --proxy-key: path  # Private key for the proxy client certificate
    --proxy-key-type: string@$CURL_KEY_TYPES  # Type of the proxy private key
    --[no-]proxy-negotiate  # Use Negotiate (SPNEGO) authentication with the proxy
    --[no-]proxy-ntlm  # Use NTLM authentication with the proxy
    --proxy-pass: string  # Passphrase for the proxy private key
    --proxy-pinnedpubkey: string  # Public key file, or sha256//base64 hashes, the proxy must have
    --proxy-service-name: string  # SPNEGO service name for the proxy
    --[no-]proxy-ssl-allow-beast  # Allow the BEAST TLS flaw with the proxy, for interoperability
    --[no-]proxy-ssl-auto-client-cert  # Use a client certificate from the OS for the proxy (Schannel)
    --proxy-tls13-ciphers: string  # TLS 1.3 cipher suites to use with the proxy
    --proxy-tlsauthtype: string@[SRP]  # TLS authentication type for the proxy
    --proxy-tlspassword: string  # TLS-SRP password for the proxy
    --proxy-tlsuser: string  # TLS-SRP user name for the proxy
    --proxy-tlsv1  # Use TLS 1.0 or later with the proxy
    --proxy-user(-U): curl-user  # User name and password for the proxy: user[:password]
    --proxy1.0: curl-host-port  # Use this HTTP/1.0 proxy: host[:port]
    --[no-]proxytunnel(-p)  # Tunnel through the HTTP proxy with CONNECT
    --pubkey: path  # SSH public key file
    --quote(-Q)*: string  # Raw command to send before the transfer (FTP, SFTP; `-cmd`: after)
    --random-file: path  # Ignored (deprecated)
    --range(-r): list<curl-range>  # Byte ranges to get: N-M, N- or -N, comma-separated
    --rate: curl-rate  # Most transfers to start per time unit: N/s, N/m, N/h or N/d
    --[no-]raw  # Pass HTTP content and transfer encodings through undecoded
    --referer(-e): string  # Referer URL to send (`;auto` to set it when following redirects)
    --[no-]remote-header-name(-J)  # Name the -O file after the Content-Disposition header
    --remote-name(-O)*  # Name the output file after the URL's file name (one per URL)
    --[no-]remote-name-all  # Use -O for every URL
    --[no-]remote-time(-R)  # Give the output file the remote file's modification time
    --[no-]remove-on-error  # Remove the output file when the transfer fails
    --request(-X): string@$CURL_METHODS | string  # Request method (or FTP, IMAP, POP3 or SMTP command) to use
    --request-target: string  # Send this as the request target instead of the URL's path
    --resolve*: curl-resolve  # Resolve HOST:PORT to these addresses: [+-]host:port:addr[,addr]
    --retry: int  # Retry this many times on transient errors
    --[no-]retry-all-errors  # Retry on any error (with --retry)
    --[no-]retry-connrefused  # Also retry when the connection is refused (with --retry)
    --retry-delay: int  # Seconds to wait between retries (default: doubling from 1)
    --retry-max-time: int  # Stop retrying after this many seconds
    --sasl-authzid: string  # Authorization identity for SASL PLAIN
    --[no-]sasl-ir  # Send the SASL initial response at once
    --service-name: string  # SPNEGO service name (default: HTTP)
    --[no-]show-error(-S)  # Show errors even with --silent
    --sigalgs: string  # TLS signature algorithms to offer
    --[no-]silent(-s)  # No progress meter or error messages
    --[no-]skip-existing  # Skip the download if the output file already exists
    --socks4: curl-host-port  # Use this SOCKS4 proxy: host[:port]
    --socks4a: curl-host-port  # Use this SOCKS4a proxy: host[:port]
    --socks5: curl-host-port  # Use this SOCKS5 proxy: host[:port]
    --[no-]socks5-basic  # Allow user name and password authentication with SOCKS5 proxies
    --[no-]socks5-gssapi  # Allow GSS-API authentication with SOCKS5 proxies
    --[no-]socks5-gssapi-nec  # Leave GSS-API negotiation unprotected (NEC SOCKS5 servers)
    --socks5-gssapi-service: string  # GSS-API service name for SOCKS5 (default: rcmd)
    --socks5-hostname: curl-host-port  # Use this SOCKS5 proxy, which resolves names: host[:port]
    --speed-limit(-Y): int  # Abort when slower than this many bytes per second for --speed-time
    --speed-time(-y): int  # Seconds below --speed-limit before aborting (default 30)
    --[no-]ssl  # Try TLS (FTP, IMAP, POP3, SMTP, LDAP), going on without it
    --[no-]ssl-allow-beast  # Allow the BEAST TLS flaw, for interoperability
    --[no-]ssl-auto-client-cert  # Use a client certificate from the OS (Schannel)
    --[no-]ssl-no-revoke  # Do not check certificate revocation (Schannel)
    --[no-]ssl-reqd  # Require TLS (FTP, IMAP, POP3, SMTP, LDAP)
    --[no-]ssl-revoke-best-effort  # Ignore revocation lists that are offline or missing (Schannel)
    --ssl-sessions: path  # Load and save TLS session tickets in this file (experimental)
    --sslv2(-2)  # Ignored (SSLv2 support was removed)
    --sslv3(-3)  # Ignored (SSLv3 support was removed)
    --stderr: path  # Write error output to this file (`-` for stdout)
    --[no-]styled-output  # Show HTTP header names in bold on a terminal (the default)
    --[no-]suppress-connect-headers  # Leave the proxy's CONNECT response headers out of the output
    --[no-]tcp-fastopen  # Use TCP Fast Open
    --[no-]tcp-nodelay  # Set TCP_NODELAY (the default)
    --telnet-option(-t)*: curl-telnet  # Telnet option to negotiate: TTYPE=, XDISPLOC= or NEW_ENV=
    --tftp-blksize: int  # TFTP block size (default 512)
    --[no-]tftp-no-options  # Send no TFTP options
    --time-cond(-z): curl-time-cond  # Only if newer than this date or file's time (`-date`: older)
    --[no-]tls-earlydata  # Send TLS 1.3 early data (0-RTT)
    --tls-max: string@$CURL_TLS_MAX  # Newest TLS version to use
    --tls13-ciphers: string  # TLS 1.3 cipher suites to use, colon-separated
    --tlsauthtype: string@[SRP]  # TLS authentication type
    --tlspassword: string  # TLS-SRP password
    --tlsuser: string  # TLS-SRP user name
    (
        --tlsv1(-1)  # Use TLS 1.0 or later
        | --tlsv1.0  # Use TLS 1.0 or later
        | --tlsv1.1  # Use TLS 1.1 or later
        | --tlsv1.2  # Use TLS 1.2 or later
        | --tlsv1.3  # Use TLS 1.3 or later
    )?
    --[no-]tr-encoding  # Ask for a compressed Transfer-Encoding and decode it
    --trace: path  # Write a full trace, with hex dumps, to this file (`-` for stdout)
    --trace-ascii: path  # Write a trace without hex dumps to this file (`-` for stdout)
    --trace-config: list<curl-trace>  # What to trace: components, ids, time; -name turns one off
    --[no-]trace-ids  # Add transfer and connection IDs to the trace
    --[no-]trace-time  # Add time stamps to the trace
    --unix-socket: path  # Connect through this Unix domain socket
    --upload-file(-T)*: path  # Upload this file (`-` for stdin); PUT for HTTP (one per URL)
    --upload-flags: list<curl-upload-flag>  # IMAP flags for the uploaded message; -flag clears one
    --url*: curl-url  # URL to transfer, like a positional URL
    --url-query*: [("+")? curl-urlencode]  # Add to the URL's query, URL-encoded (`+`: as is)
    --[no-]use-ascii(-B)  # Transfer in ASCII mode (FTP, LDAP)
    --user(-u): curl-user  # User name and password for the server: user[:password]
    --user-agent(-A): string  # User-Agent to send
    --variable*: curl-variable  # Set a variable for --expand-* options: name=text, name@file or %ENV
    --[no-]verbose(-v)  # Show the request, the response headers and connection details
    --vlan-priority: int  # VLAN priority (0-7)
    --write-out(-w): curl-write-out  # Print this after the transfer: text with %{variables}, or @file
    --[no-]xattr  # Store the URL and media type in extended attributes of the output file
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
