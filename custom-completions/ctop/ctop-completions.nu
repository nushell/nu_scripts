# Completions for ctop (bcicen/ctop: main.go, container/sort.go, connector/{docker,runc,mock}.go).

const CTOP_SORT_FIELDS = {
    id: "Sort by container ID"
    name: "Sort alphabetically by container name"
    cpu: "Sort by CPU utilization"
    mem: "Sort by memory usage in bytes"
    "mem %": "Sort by memory usage percentage"
    net: "Sort by combined network RX + TX bytes"
    pids: "Sort by container PID count"
    io: "Sort by combined block I/O read + write bytes"
    state: "Sort by container state (default: running > paused > exited)"
    uptime: "Sort by container running uptime"
}

const CTOP_CONNECTORS = {
    docker: "Docker daemon socket / environment connector (default)"
    runc: "Local OpenContainers runc root directory connector"
    mock: "Synthetic in-memory mock container connector (non-release builds)"
}

# Top-like interactive terminal monitor for container metrics (Go stdlib `flag` single/double-dash grammar)
@example "Show only active containers" "ctop -a"
@example "Reverse the container sort order" "ctop -r"
@example "Invert the default colors" "ctop -i"
@example "Display help" "ctop -h"
export extern ctop [
    -a(--a)[=]: bool                                  # Show active containers only
    -f(--f): string                                   # Filter containers by name regular expression
    -s(--s): string@$CTOP_SORT_FIELDS                 # Select container sort field
    -r(--r)[=]: bool                                  # Reverse container sort order
    -i(--i)[=]: bool                                  # Invert default terminal color palette
    -connector(--connector): string@$CTOP_CONNECTORS  # Container runtime connector backend
    -v(--v)[=]: bool                                  # Output version information and exit
    -h(--h -help --help)                              # Display help dialog and exit
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
