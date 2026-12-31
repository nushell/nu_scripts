# Completions for nibble (backendsystems/nibble: main.go & internal/parameters/parameters.go).
# Go stdlib `flag` accepts both single-dash (`-demo`, `-version`) and double-dash (`--demo`, `--version`).

type nibble-port-range = [
    start: int ("-" end: int)?
]

type nibble-ports = [
    "-"
    | ranges: list<nibble-port-range>
]

type nibble-targets = [
    file: path
    | cidrs: list<string>
]

# Fast terminal and headless network host & TCP port scanner
@requires [-p] [-i]
@requires [-o] [-i]
export extern nibble [
    -demo(--demo)[=]: bool      # Use synthetic demo network interfaces and hosts
    --version(-v --v -version)  # Print version and exit
    -i(--i): nibble-targets     # Headless mode: comma-separated IPv4/CIDR targets or target file
    -p(--p): nibble-ports       # Custom TCP ports (`22,80,8000-8100` or `-` for 1-65535; requires -i)
    -o(--o): path               # Write headless scan JSON output to file (requires -i)
    --help(-h)           # Show usage information
]
