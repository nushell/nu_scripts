# Completions for Soft Serve (self-hostable Git server)

const SOFT_SHELLS = {
  bash: "Generate Bash completion script"
  zsh: "Generate Zsh completion script"
  fish: "Generate Fish completion script"
  powershell: "Generate PowerShell completion script"
}

# Self-hostable Git server and TUI repository browser
export extern soft [
  --help(-h)                                            # Show help for soft
  --version(-v)                                         # Show soft version
  repo_path?: directory@cwd                             # Optional repository directory to browse
]

# Start the Soft Serve SSH, HTTP, Git, and stats server
export extern "soft serve" [
  --sync-hooks                                          # Synchronize hooks for all repos before serving
  --help(-h)                                            # Show help for serve
]

# Browse a local Git repository in the terminal UI
export extern "soft browse" [
  --help(-h)                                            # Show help for browse
  repo_path?: directory@cwd                             # Path to local Git repository
]

# Administrate the Soft Serve database and hooks
export extern "soft admin" [
  --help(-h)                                            # Show help for admin
]

# Migrate the Soft Serve database to the latest schema version
export extern "soft admin migrate" [
  --help(-h)                                            # Show help for migrate
]

# Roll back the Soft Serve database to the previous version
export extern "soft admin rollback" [
  --help(-h)                                            # Show help for rollback
]

# Regenerate server Git hooks across all hosted repositories
export extern "soft admin sync-hooks" [
  --help(-h)                                            # Show help for sync-hooks
]

# Run internal Soft Serve Git server hooks
@global
export extern "soft hook" [
  --config: path                                        # Path to config file (deprecated)
  --help(-h)                                            # Show help for hook
]

# Run Git pre-receive server hook
export extern "soft hook pre-receive" []

# Run Git update server hook
export extern "soft hook update" [
  ref_name: string                                      # Updated Git ref name
  old_sha: string                                       # Old object SHA
  new_sha: string                                       # New object SHA
]

# Run Git post-receive server hook
export extern "soft hook post-receive" []

# Run Git post-update server hook
export extern "soft hook post-update" [
  ...refs: string                                       # Updated Git ref names
]

# Generate troff man pages for Soft Serve
export extern "soft man" [
  --help(-h)                                            # Show help for man
]

# Generate shell completion scripts
export extern "soft completion" [
  shell?: string@$SOFT_SHELLS                           # Target shell
  --help(-h)                                            # Show help for completion
]
