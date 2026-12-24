# Start an Atlassian Rovo CLI session
export extern rovo [
  --help                # List commands and options
]

# Start a session or run a single instruction
export extern "rovo run" [
  --config-file: path   # Use a specific configuration file
  --web                 # Open the web interface
]

# Start the Rovo server
export extern "rovo serve" [
  port: int             # Port to listen on
  --help                # Show command help
]

# Edit the Rovo configuration
export extern "rovo config" [
  --help                # Show command help
]

# Edit the MCP server configuration
export extern "rovo mcp" [
  --help                # Show command help
]

# Check the Rovo installation
export extern "rovo doctor" [
  --help                # Show command help
]

# Update Rovo CLI
export extern "rovo upgrade" [
  --help                # Show command help
]
