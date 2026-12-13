# Completions for joshuto v0.9.9, a ranger-like terminal file manager.
# Load with `use joshuto-completions.nu *`.

const JOSHUTO_SHELLS = {
    bash: "Generate Bash completions"
    elvish: "Generate Elvish completions"
    fish: "Generate Fish completions"
    powershell: "Generate PowerShell completions"
    zsh: "Generate Zsh completions"
}

const JOSHUTO_CONFIG_TYPES = {
    joshuto: "Main application config (joshuto.toml)"
    mimetype: "MIME type associations (mimetype.toml)"
    keymap: "Key bindings (keymap.toml)"
    theme: "Color and style theme (theme.toml)"
    preview: "File preview settings (preview.toml)"
    bookmarks: "Saved directory bookmarks (bookmarks.toml)"
    icons: "File and directory icons (icons.toml)"
}

# Ranger-inspired terminal file manager.
export extern joshuto [
    --change-directory  # Print final working directory on quit for shell cd integration
    --file-chooser  # Print selected file(s) instead of opening them
    --output-file: path  # Write stdout output (cwd or chosen files) to file
    --version(-v)  # Print version information
    --help(-h)  # Print help information
    ...paths: path  # Initial directory or paths to open
]

# Print shell completions for a target shell.
export extern "joshuto completions" [
    shell: string@$JOSHUTO_SHELLS  # Target shell
    --help(-h)  # Print help information
]

# Print embedded default TOML configuration for a config file type.
export extern "joshuto config" [
    config_type: string@$JOSHUTO_CONFIG_TYPES  # Configuration file type
    --help(-h)  # Print help information
]

# Print joshuto build version details.
export extern "joshuto version" [
    --help(-h)  # Print help information
]
