# Completions for sc-im (https://github.com/andmarti1424/sc-im).

const SCIM_BOOL = {
    "0": "Disable configuration variable"
    "1": "Enable configuration variable"
}

const SCIM_NEWLINE_ACTIONS = {
    "0": "Keep cursor on current cell after Enter"
    j: "Move cursor down one row after Enter"
    l: "Move cursor right one column after Enter"
}

const SCIM_TXTDELIMS = {
    ",": "Comma delimiter"
    ";": "Semicolon delimiter"
    '\t': "Tab delimiter (escaped \\t)"
    "\t": "Literal tab character"
    "|": "Pipe delimiter"
}

# Vim-like ncurses spreadsheet calculator (sc-improvised)
@no-terminator
export extern sc-im [
    --autocalc[=]: string@$SCIM_BOOL                              # Recalculate formulas automatically (default 1)
    --autobackup[=]: int                                          # Backup interval in seconds (0 disables autobackup)
    --autowrap[=]: string@$SCIM_BOOL                              # Automatically wrap text inside cells
    --command_timeout=: int                                   # Command timeout in milliseconds (default 3000)
    --copy_to_clipboard_delimited_tab[=]: string@$SCIM_BOOL       # Separate copied cells with tabs
    --copy_to_clipboard_wysiwyg[=]: string@$SCIM_BOOL             # Preserve formatted layout when copying to clipboard
    --debug[=]: string@$SCIM_BOOL                                 # Enable debug messages
    --default_copy_to_clipboard_cmd=: string@(script sh)     # Shell command used to copy cells to clipboard
    --default_paste_from_clipboard_cmd=: string@(script sh)  # Shell command used to paste from clipboard
    --default_open_file_under_cursor_cmd=: string@(script sh) # Shell command used to open file under cursor
    --exec_lua[=]: string@$SCIM_BOOL                              # Allow execution of Lua scripts (default 1)
    --export[=]: string@$SCIM_BOOL                                # Export active sheet to plain text without interaction
    --export_csv[=]: string@$SCIM_BOOL                            # Export active sheet to CSV without interaction
    --export_mkd[=]: string@$SCIM_BOOL                            # Export active sheet to Markdown without interaction
    --export_tab[=]: string@$SCIM_BOOL                            # Export active sheet to TSV without interaction
    --export_txt[=]: string@$SCIM_BOOL                            # Export active sheet to plain text without interaction
    --external_functions[=]: string@$SCIM_BOOL                    # Allow external shell functions inside formulas
    --half_page_scroll[=]: string@$SCIM_BOOL                      # Scroll half page instead of full page (default 1)
    --history_file[=]: string@$SCIM_BOOL                          # Persist command and insert histories to disk (default 1)
    --ignore_hidden[=]: string@$SCIM_BOOL                         # Ignore hidden rows and columns during operations
    --ignorecase[=]: string@$SCIM_BOOL                            # Ignore letter case when searching
    --import_delimited_to_text[=]: string@$SCIM_BOOL              # Import all delimited fields as text strings
    --input_bar_bottom[=]: string@$SCIM_BOOL                      # Place command/input bar at the bottom of the screen
    --input_edit_mode[=]: string@$SCIM_BOOL                       # Enable vi normal/insert editing in the input bar
    --mapping_timeout=: int                                   # Key-mapping sequence timeout in milliseconds (default 1500)
    --newline_action[=]: string@$SCIM_NEWLINE_ACTIONS             # Cursor movement action after pressing Enter
    --nocurses[=]: string@$SCIM_BOOL                              # Run interactively without the ncurses TUI
    --numeric[=]: string@$SCIM_BOOL                               # Treat bare digits in normal mode as numeric entry
    --numeric_decimal[=]: string@$SCIM_BOOL                       # Auto-insert decimal point according to precision (default 1)
    --numeric_zero[=]: string@$SCIM_BOOL                          # Display zero numeric values (default 1)
    --output=: path                                         # Write non-interactive output directly to FILE
    --overlap[=]: string@$SCIM_BOOL                               # Allow long cell strings to overlap adjacent empty cells
    --quiet[=]: string@$SCIM_BOOL                                 # Suppress informational status messages
    --quit_afterload[=]: string@$SCIM_BOOL                        # Quit immediately after loading and exporting files
    --sheet=: string                                        # Focus named worksheet after loading workbook
    --show_cursor[=]: string@$SCIM_BOOL                           # Make terminal cursor follow the active cell
    --tm_gmtoff=: int                                    # GMT offset in seconds for datetime conversion
    --trigger[=]: string@$SCIM_BOOL                               # Enable cell triggers (default 1)
    --truncate[=]: string@$SCIM_BOOL                              # Truncate long text strings at cell width
    --txtdelim=: string@$SCIM_TXTDELIMS                    # Field delimiter when opening .csv, .tsv, or .tab files
    --underline_grid[=]: string@$SCIM_BOOL                        # Draw underlined grid rows
    --xlsx_readformulas[=]: string@$SCIM_BOOL                     # Import formulas instead of cached values from .xlsx files
    --help                                                        # Print usage help and exit
    --version                                                     # Print version information and exit
    file?: path                                                   # Spreadsheet or delimited text file to load (or `-` for stdin)
]
