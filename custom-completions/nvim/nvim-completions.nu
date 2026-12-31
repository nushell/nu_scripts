# Completions for Neovim (`nvim`), an extensible Vim-based text editor.

const nvim_config_specials = {
    NONE: "Skip all initialization files and plugins"
    NORC: "Skip init.lua/init.vim while still loading plugins"
}

const nvim_shada_specials = {
    NONE: "Disable reading and writing ShaDa state"
}

# Verbose level and/or log file glued to `-V[N][file]`
type nvim-verbose-spec = [level: int (file: path)? | file: path]

# Config path or special `NONE` / `NORC` token for `-u`
type nvim-vimrc-target = string@$nvim_config_specials | path

# Shared options accepted by Neovim before files or `-l`
type nvim-common-flags = (
    -A                                  # Start in Arabic right-to-left mode
    -b                                  # Edit files in binary mode
    -c*: string                         # Execute Ex command after loading first file
    "-c<cmd>"*: string                  # Execute glued Ex command after first file
    --cmd*: string                      # Execute Ex command before loading any config
    -d                                  # Start in diff mode
    -D                                  # Enter Vimscript debugger on first command
    -e                                  # Start in interactive Ex mode
    -E                                  # Start in Ex mode reading stdin as text
    -es                                 # Silent batch Ex mode (stdin as Ex commands)
    -Es                                 # Silent batch Ex mode (stdin as buffer text)
    -f                                  # Run GUI in foreground (compatibility option)
    --help(-h)                          # Print help message and exit
    -?                                  # Print help message and exit
    -H                                  # Start in Hebrew right-to-left mode
    -i: string@$nvim_shada_specials | path  # Use specified ShaDa file (or NONE)
    -L                                  # List swap files or recover crashed session
    -m                                  # Disable writing modifications to files
    -M                                  # Disable buffer modifications and file writes
    -n                                  # Disable swap file (use memory only)
    -N                                  # Nocompatible mode (default in Neovim)
    -o<count>?: int                     # Open N horizontal split windows (default 1/file)
    -O<count>?: int                     # Open N vertical split windows (default 1/file)
    -p<count>?: int                     # Open N tab pages (default 1/file)
    -q?: path                           # QuickFix mode with optional error file
    "-q<errorfile>": path               # QuickFix mode with glued error file
    -r?: path                           # List swap files or recover specified file
    -R                                  # Read-only mode
    -s: path                            # Read Normal-mode keystrokes from script file
    -S?: path                           # Source session file after first file (Session.vim)
    -t: string                          # Edit file containing specified ctags tag
    "-t<tag>": string                   # Edit file containing glued ctags tag
    -u: nvim-vimrc-target               # Use specified init config file (or NONE/NORC)
    -U: nvim-vimrc-target               # Use specified ginit file (compatibility option)
    --version(-v)                       # Print version information and exit
    -V<spec>?: nvim-verbose-spec        # Set verbose level and optional log file (-V[N][file])
    -w: oneof<int, path>                # Append typed keys to file or set window height
    "-w<height>": int                   # Set initial window height
    -W: path                            # Overwrite file with recorded typed keys
    -X                                  # Do not connect to X server (compatibility no-op)
    -Z                                  # Restricted mode (disable shell/external commands)
    --api-info                          # Write msgpack-encoded API metadata to stdout
    --clean                             # Factory defaults (skip user config, plugins, ShaDa)
    --embed                             # Use stdin/stdout as a msgpack-rpc channel
    --headless                          # Start without attaching a user interface
    --listen: string                    # Serve msgpack-rpc API at socket path or host:port
    --literal                           # Treat file arguments literally (always enabled)
    --luamod-dev                        # Load built-in Lua modules directly from source
    --noplugin                          # Skip loading plugin scripts
    --server: string                    # Connect remote commands to Nvim server address
    --startuptime: path                 # Write startup timing breakdown to file
    --remote-ui                         # Attach built-in TUI to server at --server
    --remote                            # Edit files on remote Nvim server
    --remote-silent                     # Edit files on remote server without warning
    --remote-wait                       # Edit files on remote server and wait for unload
    --remote-wait-silent                # Edit files on remote server and wait quietly
    --remote-tab                        # Edit files in new tabs on remote server
    --remote-tab-silent                 # Edit files in new tabs on remote server quietly
    --remote-tab-wait                   # Edit files in new tabs on remote server and wait
    --remote-tab-wait-silent            # Edit files in new tabs on remote server and wait quietly
    --remote-send: string               # Send key sequence to remote server and exit
    --remote-expr: string               # Evaluate expression on remote server and print result
    +*                                  # Position cursor on last line of first file
    "+/<pattern>"*: string              # Position cursor on first match of pattern
    "+<cmd>"*: string                   # Jump to line number or execute Ex command
)

# Edit files or communicate with an RPC server in Neovim
@at-most-one [--embed -es]
@at-most-one [--embed -Es]
@example "Open a file" "nvim <path_to_file>"
export extern nvim [
    ...nvim-common-flags
    -l: (lua_script: path, --, ...lua_args: string)  # Execute Lua script and exit, passing it the remaining words
    --
    ...files: path                      # Files to edit (or - to read text from stdin)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
