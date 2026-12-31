# Completions for superfile (spf), a modern terminal file manager.
# Load with `use spf-completions.nu *`.

# Common superfile config.toml keys for --with-config-override.
@refresh once
def spf-config-keys []: nothing -> table<value: string, description: string> {
    [
        {value: "editor", description: "File editor command"}
        {value: "dir_editor", description: "Directory editor command"}
        {value: "auto_check_update", description: "Automatically check for updates (true/false)"}
        {value: "cd_on_quit", description: "Write last directory on quit (true/false)"}
        {value: "default_open_file_preview", description: "Open preview panel by default (true/false)"}
        {value: "show_image_preview", description: "Display image previews (true/false)"}
        {value: "show_panel_footer_info", description: "Show file info footer in panels (true/false)"}
        {value: "default_directory", description: "Initial directory when opened without paths"}
        {value: "file_size_use_si", description: "Use decimal SI size units instead of IEC (true/false)"}
        {value: "default_sort_type", description: "Sort order (0: name, 1: size, 2: mtime, 3: type, 4: natural)"}
        {value: "sort_order_reversed", description: "Reverse sort direction (true/false)"}
        {value: "case_sensitive_sort", description: "Enable case-sensitive sorting (true/false)"}
        {value: "shell_close_on_success", description: "Close command bar on success (true/false)"}
        {value: "page_scroll_size", description: "Lines per PgUp/PgDown scroll (0 for full page)"}
        {value: "debug", description: "Enable debug logging (true/false)"}
        {value: "ignore_missing_fields", description: "Silence missing config field warnings (true/false)"}
        {value: "theme", description: "Color theme name"}
        {value: "code_previewer", description: "Syntax previewer (\"\" for chroma or \"bat\")"}
        {value: "nerdfont", description: "Enable Nerd Fonts icons (true/false)"}
        {value: "show_select_icons", description: "Show checkbox icons in select mode (true/false)"}
        {value: "transparent_background", description: "Use transparent terminal background (true/false)"}
    ]
}

# TOML `key=value` configuration override pair.
type spf-config-override = [key: string@spf-config-keys.value "=" val: text]

# Modern terminal file manager.
@example "Launch `spf` with a specific path" "spf <path_to_directory>"
@example "Launch `spf` with multiple paths" "spf <path_to_directory1> <path_to_directory2>"
@example "Fix hotkey settings by appending missing keys" "spf --fh"
@example "Fix the configuration file by appending missing entries" "spf --fch"
@example "Use specific configuration and hotkey files" "spf -c <path_to_config_toml> --hf <path_to_hotkey_toml>"
@example "Write the path of the first selected file to this file and exit" "spf --cf <path_to_chooser_result>"
export extern spf [
    (
        --debug-info  # Print system, config, and dependency debug info
        | --di  # Print system, config, and dependency debug info
    )?
    (
        --fix-hotkeys  # Add any missing hotkeys to the hotkey config file
        | --fh  # Add any missing hotkeys to the hotkey config file
    )?
    (
        --fix-config-file  # Add any missing fields to the config file
        | --fch  # Add any missing fields to the config file
    )?
    (
        --print-last-dir  # Print last visited directory to stdout on exit
        | --pld  # Print last visited directory to stdout on exit
    )?
    --config-file(-c): path  # Use a custom configuration file
    (
        --hotkey-file: path  # Use a custom hotkeys TOML file
        | --hf: path  # Use a custom hotkeys TOML file
    )?
    (
        --chooser-file: path  # Write chosen file path on open to file and exit
        | --cf: path  # Write chosen file path on open to file and exit
    )?
    (
        --with-config-override: spf-config-override  # Override a config setting via TOML key=value
        | --wco: spf-config-override  # Override a config setting via TOML key=value
    )*
    --version(-v)  # Print version information
    --help(-h)  # Print help information
    ...paths: path  # Initial panel paths to open
]

# Print paths to superfile configuration, hotkeys, log, and data directories.
@example "Show internal configuration and data directory paths" "spf pl"
export extern "spf path-list(pl)" [
    (
        --lastdir-file  # Print only the path to the lastdir state file
        | --ld  # Print only the path to the lastdir state file
    )?
    --help(-h)  # Print help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
