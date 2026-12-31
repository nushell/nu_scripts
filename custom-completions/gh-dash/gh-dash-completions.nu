# Completions for gh-dash (GitHub CLI dashboard extension and standalone TUI)

type gh-dash-flags = (
  --config(-c): path        # Use this YAML configuration file
  --debug                   # Write debug output to debug.log
  --cpuprofile: path        # Write CPU profile to file
  --help(-h)                # Display help for gh-dash
  --version(-v)             # Display gh-dash version
)

# Open the GitHub dashboard TUI as a gh extension
export extern "gh dash" [
  ...gh-dash-flags
  repo_path?: directory@cwd # Optional repository directory
]

# List current GitHub Sponsors for gh-dash
export extern "gh dash sponsors" [
  --config(-c): path        # Use this YAML configuration file
  --help(-h)                # Display help for sponsors
]

# Open the standalone GitHub dashboard TUI
export extern gh-dash [
  ...gh-dash-flags
  repo_path?: directory@cwd # Optional repository directory
]

# List current GitHub Sponsors for gh-dash
export extern "gh-dash sponsors" [
  --config(-c): path        # Use this YAML configuration file
  --help(-h)                # Display help for sponsors
]
