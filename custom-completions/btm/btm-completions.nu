# Completions for bottom (btm), a graphical process/system monitor, in the completion language.
# Load with `use btm-completions.nu *`.

# A duration: a number of milliseconds, or a number with a unit (`500ms`, `1s`, `10m`, `1h`).
type btm-time = [amount: int (unit: string@[ms s m h d])?]

# The built-in colour schemes.
const BTM_THEMES = {
    default: "The default dark theme"
    default-light: "The default, adjusted for lighter backgrounds"
    gruvbox: "A bright theme with retro groove colours"
    gruvbox-light: "gruvbox, adjusted for lighter backgrounds"
    nord: "An arctic, north-bluish colour palette"
    nord-light: "nord, adjusted for lighter backgrounds"
}

# Legend positions of the memory and network graphs.
const BTM_LEGEND = [none top-left top top-right left right bottom-left bottom bottom-right]

# Help or version instead of the monitor.
@example "Enable basic mode, removing charts and condensing data (similar to `top`)" "btm -b"
@example "Use big dots instead of small ones in charts" "btm -m"
@example "Show also battery charge and health status" "btm --battery"
@example "Refresh every 250 milliseconds and show the last 30 seconds in the charts" "btm -r 250 -t 30000"
export extern btm [
  (
      --help(-h)  # Print help
    | --version(-V)  # Print version
  )
]

# Show a graphical process and system monitor in the terminal.
export extern btm [
    --autohide_time  # Hide the time scale automatically after zooming
    --basic(-b)  # Hide graphs and use a basic, htop-like look
    --config_location(-C): path  # Location of the TOML config file
    --default_time_value(-t): btm-time  # Default graph time value (ms or duration, e.g. 60s)
    --default_widget_count: int  # Use the Nth widget of the default type
    --default_widget_type: string@[cpu mem net network proc process processes temp temperature disk batt battery]  # Widget selected by default
    --disable_click  # Disable mouse clicks
    --disable_keys  # Disable keyboard shortcuts, including quitting
    --dot_marker(-m)  # Use a dot marker for graphs
    --expanded(-e)  # Expand the default widget on start
    --hide_time  # Hide the time scale
    --rate(-r): btm-time  # Refresh rate (ms or duration, e.g. 1s)
    --retention: btm-time  # How long to keep data (ms or duration, e.g. 10m)
    --show_table_scroll_position  # Show the scroll position in table widget titles
    --time_delta(-d): btm-time  # Zoom step (ms or duration, e.g. 15s)
    --case_sensitive(-S)  # Search processes case-sensitively by default
    --current_usage(-u)  # Process CPU% as a share of current usage
    --disable_advanced_kill  # Hide additional stopping options
    --read_only  # Prevent actions that affect the system
    --get_threads  # Also gather process thread information
    --process_default_sort: string@[cpu% mem mem% pid name command user state]  # Default process sort column
    --group_processes(-g)  # Group processes with the same name
    --process_memory_as_value  # Show process memory by value
    --process_command  # Show the full command instead of the name
    --regex(-R)  # Search with regex by default
    --tree(-T)  # Show processes as a tree
    --tree_collapse  # Collapse the process tree by default
    --unnormalized_cpu(-n)  # Do not average process CPU% over cores
    --whole_word(-W)  # Match whole words when searching
    (
        --celsius(-c)  # Show temperatures in Celsius (default)
        | --fahrenheit(-f)  # Show temperatures in Fahrenheit
        | --kelvin(-k)  # Show temperatures in Kelvin
    )?
    --cpu_left_legend(-l)  # Put the CPU legend on the left
    --default_cpu_entry: string@[all avg]  # CPU entry selected by default
    --hide_avg_cpu(-a)  # Hide the average CPU entry
    --memory_legend: string@$BTM_LEGEND  # Memory legend position
    --enable_cache_memory  # Collect and show cache and buffer memory
    --free_arc  # Subtract reclaimable ARC from memory
    --short_gpu_names  # Use short GPU names in the memory widget
    --disk_use_binary_prefix  # Show disk sizes with binary prefixes
    --network_legend: string@$BTM_LEGEND  # Network legend position
    --network_use_bytes  # Show network usage in bytes
    --network_use_binary_prefix  # Show network usage with binary prefixes
    --network_use_log  # Use a log scale for the network graph
    --use_old_network_legend  # (Deprecated) Use a separate network legend
    --show_packets  # Show packet rate and average packet size
    --network_start_zeroed  # Count network usage from app start
    --battery  # Show the battery widget
    --disable_gpu  # Disable GPU data collection
    --theme: string@$BTM_THEMES  # Built-in color scheme
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
