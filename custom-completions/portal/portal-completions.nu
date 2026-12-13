# Completions for `portal`, an encrypted peer-to-peer CLI file transfer utility.

const portal_tui_styles = {
    rich: "Full interactive TUI with progress tables"
    raw: "Plain stdout/stdin mode suitable for scripts"
}

const portal_space_words = [
    apollo asteroid aurora axis binary blackhole boson celestial cluster comet
    corona cosmic cosmos crater darkmatter doppler eclipse electron elliptical
    equinox exoplanet flare fusion galaxy gamma gemini gravity halo horizon
    hubble hypernova inertia interstellar ion jupiter kepler kuiper lagoon
    lightyear lunar magnetar mars mercury meridian meteor milkyway moon nadir
    nebula neptune neutrino neutron nova orbit orion parallax parsec perihelion
    photon planet plasma pluto pulsar quantum quasar radiant redshift
    relative rocket satellite saturn scatter sigma singularity solar solid
    solstice space spectrum spin sputnik star starlight static stellar storm
    stratosphere sunspot supernova syzygy system telescope titan transit umbra
    universe uranus vacuum vanallen venus void vortex wormhole zenith zodiac
]

type portal-word = string@$portal_space_words | string

# One-time portal rendezvous password (`<id>-<word>-<word>-<word>`).
type portal-password = [id: int "-" word1: portal-word "-" word2: portal-word "-" word3: portal-word]

# Quick encrypted file transfer utility between any two computers.
@global [--verbose]
export extern portal [
    --verbose(-v)                       # Log debug output to .portal-[command].log
    --help(-h)                          # Show help for portal
]

# Archive, compress, and send one or more files or directories.
export extern "portal send" [
    --relay(-r): string                 # Relay server address (e.g. 127.0.0.1:8080)
    --tui-style(-s): string@$portal_tui_styles # TUI output style (rich or raw)
    --help(-h)                          # Show help for send
    file: path                          # First file or folder to send
    ...files: path                      # Additional files or folders to send
]

# Receive files from a sender using the matching transfer password.
export extern "portal receive" [
    --relay(-r): string                 # Relay server address (e.g. 127.0.0.1:8080)
    --yes(-y)                           # Overwrite existing files without prompting
    --tui-style(-s): string@$portal_tui_styles # TUI output style (rich or raw)
    --help(-h)                          # Show help for receive
    password: portal-password           # Transfer password (<id>-<word>-<word>-<word>)
]

# Run a self-hosted portal rendezvous and relay server.
export extern "portal serve" [
    --port(-p): int                     # TCP port to bind the relay server on
    --help(-h)                          # Show help for serve
]

# Display the installed version of portal.
export extern "portal version" [
    --help(-h)                          # Show help for version
]

# View and manage portal configuration in ~/.config/portal/config.yml.
export extern "portal config" [
    --help(-h)                          # Show help for config
]

# Output the filesystem path of the active portal configuration file.
export extern "portal config path" [
    --help(-h)                          # Show help for config path
]

# Print the current portal configuration file with syntax highlighting.
export extern "portal config view" [
    --help(-h)                          # Show help for config view
]

# Open the portal configuration file in $EDITOR.
export extern "portal config edit" [
    --help(-h)                          # Show help for config edit
]

# Reset the portal configuration file back to default values.
export extern "portal config reset" [
    --help(-h)                          # Show help for config reset
]

# Generate shell autocompletion scripts for portal.
export extern "portal completion" [
    --help(-h)                          # Show help for completion
]

# Generate the autocompletion script for bash.
export extern "portal completion bash" [
    --no-descriptions                   # Disable completion descriptions
    --help(-h)                          # Show help for completion bash
]

# Generate the autocompletion script for zsh.
export extern "portal completion zsh" [
    --no-descriptions                   # Disable completion descriptions
    --help(-h)                          # Show help for completion zsh
]

# Generate the autocompletion script for fish.
export extern "portal completion fish" [
    --no-descriptions                   # Disable completion descriptions
    --help(-h)                          # Show help for completion fish
]

# Generate the autocompletion script for PowerShell.
export extern "portal completion powershell" [
    --no-descriptions                   # Disable completion descriptions
    --help(-h)                          # Show help for completion powershell
]

# Show help about any portal subcommand.
export extern "portal help" [
    command?: string@[send receive serve config version completion] # Subcommand name
]
