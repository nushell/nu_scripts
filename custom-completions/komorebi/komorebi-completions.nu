# Completions for komorebi, a tiling window manager for Windows, written in the completion language.
#
# Covers the `komorebi` daemon and the `komorebic` CLI. Everything is static: the subcommands
# with their descriptions, and the fixed values (directions, layouts, behaviours) of those whose
# arguments are known; other subcommands take their arguments as free text.

# komorebic's subcommands; `own` marks those with an extern of their own below.
const komorebic_commands = [
    [value own description];
    [quickstart yes "Gather example configurations for a new-user quickstart"]
    [start yes "Start komorebi.exe as a background process"]
    [stop yes "Stop the komorebi.exe process and restore all hidden windows"]
    [check yes "Check komorebi configuration and related files for common errors"]
    [configuration yes "Show the path to komorebi.json"]
    [bar-configuration yes "Show the path to komorebi.bar.json"]
    [whkdrc yes "Show the path to whkdrc"]
    [state yes "Show a JSON representation of the current window manager state"]
    [global-state yes "Show a JSON representation of the current global state"]
    [gui yes "Launch the komorebi-gui debugging tool"]
    [visible-windows yes "Show a JSON representation of visible windows"]
    [monitor-information yes "Show information about connected monitors"]
    [query yes "Query the current window manager state"]
    [subscribe-socket yes "Subscribe to komorebi events using a Unix Domain Socket"]
    [unsubscribe-socket yes "Unsubscribe from komorebi events"]
    [subscribe-pipe yes "Subscribe to komorebi events using a Named Pipe"]
    [unsubscribe-pipe yes "Unsubscribe from komorebi events"]
    [log yes "Tail komorebi.exe's process logs (cancel with Ctrl-C)"]
    [quick-save-resize yes "Quicksave the current resize layout dimensions"]
    [quick-load-resize yes "Load the last quicksaved resize layout dimensions"]
    [save-resize yes "Save the current resize layout dimensions to a file"]
    [load-resize yes "Load the resize layout dimensions from a file"]
    [focus yes "Change focus to the window in the specified direction"]
    [move yes "Move the focused window in the specified direction"]
    [minimize yes "Minimize the focused window"]
    [close yes "Close the focused window"]
    [force-focus yes "Forcibly focus the window at the cursor with a left mouse click"]
    [cycle-focus yes "Change focus to the window in the specified cycle direction"]
    [cycle-move yes "Move the focused window in the specified cycle direction"]
    [stack yes "Stack the focused window in the specified direction"]
    [unstack yes "Unstack the focused window"]
    [cycle-stack yes "Cycle the focused stack in the specified cycle direction"]
    [focus-stack-window yes "Focus the specified window index in the focused stack"]
    [stack-all yes "Stack all windows on the focused workspace"]
    [unstack-all yes "Unstack all windows in the focused container"]
    [resize-edge yes "Resize the focused window in the specified direction"]
    [resize-axis yes "Resize the focused window or primary column along the specified axis"]
    [move-to-monitor yes "Move the focused window to the specified monitor"]
    [cycle-move-to-monitor no "Move the focused window to the monitor in the given cycle direction"]
    [move-to-workspace yes "Move the focused window to the specified workspace"]
    [move-to-named-workspace yes "Move the focused window to the specified workspace"]
    [move-to-last-workspace yes "Move the focused window to the last focused workspace"]
    [cycle-move-to-workspace no "Move the focused window to the workspace in the given cycle direction"]
    [send-to-monitor yes "Send the focused window to the specified monitor"]
    [cycle-send-to-monitor no "Send the focused window to the monitor in the given cycle direction"]
    [send-to-workspace yes "Send the focused window to the specified workspace"]
    [send-to-named-workspace yes "Send the focused window to the specified workspace"]
    [send-to-last-workspace yes "Send the focused window to the last focused workspace"]
    [cycle-send-to-workspace no "Send the focused window to the workspace in the given cycle direction"]
    [send-to-monitor-workspace yes "Send the focused window to the specified monitor workspace"]
    [move-to-monitor-workspace yes "Move the focused window to the specified monitor workspace"]
    [focus-monitor yes "Focus the specified monitor"]
    [focus-last-workspace yes "Focus the last focused workspace on the focused monitor"]
    [focus-workspace yes "Focus the specified workspace on the focused monitor"]
    [focus-workspaces yes "Focus the specified workspace on all monitors"]
    [focus-monitor-workspace yes "Focus the specified workspace on the target monitor"]
    [focus-named-workspace yes "Focus the specified workspace"]
    [cycle-monitor yes "Focus the monitor in the given cycle direction"]
    [cycle-workspace yes "Focus the workspace in the given cycle direction"]
    [move-workspace-to-monitor no "Move the focused workspace to the specified monitor"]
    [cycle-move-workspace-to-monitor no "Move the focused workspace monitor in the given cycle direction"]
    [swap-workspaces-with-monitor yes "Swap focused monitor workspaces with specified monitor"]
    [new-workspace yes "Create and append a new workspace on the focused monitor"]
    [resize-delta no "Set the resize delta (used by resize-edge and resize-axis)"]
    [invisible-borders no "Set the invisible border dimensions around each window"]
    [global-work-area-offset no "Set offsets to exclude parts of the work area from tiling"]
    [monitor-work-area-offset no "Set offsets for a monitor to exclude parts of the work area from tiling"]
    [focused-workspace-container-padding no "Set container padding on the focused workspace"]
    [focused-workspace-padding no "Set workspace padding on the focused workspace"]
    [adjust-container-padding yes "Adjust container padding on the focused workspace"]
    [adjust-workspace-padding yes "Adjust workspace padding on the focused workspace"]
    [change-layout yes "Set the layout on the focused workspace"]
    [cycle-layout yes "Cycle between available layouts"]
    [flip-layout yes "Flip the layout on the focused workspace (BSP only)"]
    [promote yes "Promote the focused window to the top of the tree"]
    [promote-focus yes "Promote the user focus to the top of the tree"]
    [promote-window yes "Promote the window in the specified direction"]
    [retile yes "Force the retiling of all managed windows"]
    [monitor-index-preference no "Set the monitor index preference for a monitor identified using its size"]
    [display-index-preference no "Set the display index preference for a monitor identified using its display name"]
    [ensure-workspaces yes "Create at least this many workspaces for the specified monitor"]
    [ensure-named-workspaces yes "Create these many named workspaces for the specified monitor"]
    [container-padding yes "Set the container padding for the specified workspace"]
    [named-workspace-container-padding yes "Set the container padding for the specified workspace"]
    [workspace-padding yes "Set the workspace padding for the specified workspace"]
    [named-workspace-padding yes "Set the workspace padding for the specified workspace"]
    [workspace-layout yes "Set the layout for the specified workspace"]
    [named-workspace-layout yes "Set the layout for the specified workspace"]
    [workspace-layout-rule no "Add a dynamic layout rule for the specified workspace"]
    [named-workspace-layout-rule no "Add a dynamic layout rule for the specified workspace"]
    [clear-workspace-layout-rules no "Clear all dynamic layout rules for the specified workspace"]
    [clear-named-workspace-layout-rules no "Clear all dynamic layout rules for the specified workspace"]
    [workspace-tiling yes "Enable or disable window tiling for the specified workspace"]
    [named-workspace-tiling yes "Enable or disable window tiling for the specified workspace"]
    [workspace-name yes "Set the workspace name for the specified workspace"]
    [toggle-window-container-behaviour yes "Toggle the behaviour for new windows (stacking or dynamic tiling)"]
    [toggle-float-override no "Toggle float override, so every new window opens floating"]
    [toggle-workspace-window-container-behavior no "Toggle the behaviour for new windows (stacking or dynamic tiling) on the focused workspace"]
    [toggle-workspace-float-override no "Toggle float override, so every new window opens floating, on the focused workspace"]
    [toggle-workspace-layer yes "Toggle between the tiling and floating layers of the focused workspace"]
    [toggle-pause yes "Toggle window tiling on the focused workspace"]
    [toggle-tiling yes "Toggle window tiling on the focused workspace"]
    [toggle-float yes "Toggle floating mode for the focused window"]
    [toggle-monocle yes "Toggle monocle mode for the focused container"]
    [toggle-maximize yes "Toggle native maximization for the focused window"]
    [restore-windows no "Restore all hidden windows (debugging command)"]
    [manage no "Force komorebi to manage the focused window"]
    [unmanage no "Unmanage a window that was forcibly managed"]
    [replace-configuration yes "Replace the configuration of a running instance of komorebi from a static configuration file"]
    [reload-configuration no "Reload legacy komorebi.ahk or komorebi.ps1 configurations (if they exist)"]
    [watch-configuration yes "Enable or disable watching of legacy komorebi.ahk or komorebi.ps1 configurations (if they exist)"]
    [complete-configuration yes "For legacy komorebi.ahk or komorebi.ps1 configurations, signal that the final configuration option has been sent"]
    [window-hiding-behaviour yes "Set the window behaviour when switching workspaces / cycling stacks"]
    [cross-monitor-move-behaviour yes "Set the behaviour when moving windows across monitor boundaries"]
    [toggle-cross-monitor-move-behaviour yes "Toggle the behaviour when moving windows across monitor boundaries"]
    [unmanaged-window-operation-behaviour yes "Set the operation behaviour when the focused window is not managed"]
    [ignore-rule yes "Add a rule to ignore the specified application"]
    [manage-rule yes "Add a rule to always manage the specified application"]
    [initial-workspace-rule no "Add a rule to associate an application with a workspace on first show"]
    [initial-named-workspace-rule no "Add a rule to associate an application with a named workspace on first show"]
    [workspace-rule no "Add a rule to associate an application with a workspace"]
    [named-workspace-rule no "Add a rule to associate an application with a named workspace"]
    [clear-workspace-rules no "Remove all application association rules for a workspace by monitor and workspace index"]
    [clear-named-workspace-rules no "Remove all application association rules for a named workspace"]
    [clear-all-workspace-rules no "Remove all application association rules for all workspaces"]
    [identify-object-name-change-application yes "Identify an application that sends EVENT_OBJECT_NAMECHANGE on launch"]
    [identify-tray-application yes "Identify an application that closes to the system tray"]
    [identify-layered-application yes "Identify an application that has WS_EX_LAYERED, but should still be managed"]
    [remove-title-bar no "Whitelist an application for title bar removal"]
    [toggle-title-bars yes "Toggle title bars for whitelisted applications"]
    [border yes "Enable or disable borders"]
    [border-colour yes "Set the colour for a window border kind"]
    [border-width yes "Set the border width"]
    [border-offset yes "Set the border offset"]
    [border-style yes "Set the border style"]
    [border-implementation yes "Set the border implementation"]
    [stackbar-mode yes "Set when the stackbar is shown"]
    [stackbar-label yes "Set what the stackbar's tabs show"]
    [stackbar-height yes "Set the height of the stackbar"]
    [transparency yes "Enable or disable transparency for unfocused windows"]
    [transparency-alpha yes "Set the alpha value for unfocused window transparency"]
    [toggle-transparency no "Toggle transparency for unfocused windows"]
    [animation yes "Enable or disable movement animations"]
    [animation-duration yes "Set the duration for movement animations in ms"]
    [animation-fps yes "Set the frames per second for movement animations"]
    [animation-style yes "Set the ease function for movement animations"]
    [mouse-follows-focus yes "Enable or disable mouse follows focus on all workspaces"]
    [toggle-mouse-follows-focus no "Toggle mouse follows focus on all workspaces"]
    [ahk-app-specific-configuration no "Generate common app-specific configurations and fixes to use in komorebi.ahk"]
    [pwsh-app-specific-configuration no "Generate common app-specific configurations and fixes in a PowerShell script"]
    [convert-app-specific-configuration no "Convert a v1 ASC YAML file to a v2 ASC JSON file"]
    [fetch-app-specific-configuration no "Fetch the latest version of applications.json from komorebi-application-specific-configuration"]
    [application-specific-configuration-schema yes "Generate a JSON Schema for applications.json"]
    [notification-schema yes "Generate a JSON Schema of subscription notifications"]
    [socket-schema yes "Generate a JSON Schema of socket messages"]
    [static-config-schema yes "Generate a JSON Schema of the static configuration file"]
    [generate-static-config yes "Generates a static configuration JSON file based on the current window manager state"]
    [enable-autostart no "Generates the komorebi.lnk shortcut in Startup to autostart komorebi"]
    [disable-autostart no "Deletes the komorebi.lnk shortcut in Startup to disable autostart"]
    [help yes "Print this message or the help of the given subcommand(s)"]
]

const komorebi_directions = [left right up down]

const komorebi_cycle_directions = [previous next]

const komorebi_axes = [horizontal vertical horizontal-and-vertical]

const komorebi_sizings = [increase decrease]

const komorebi_states = [enable disable]

const komorebi_layouts = {
    bsp: "Binary space partitioning"
    columns: "Side-by-side columns"
    rows: "Stacked rows"
    vertical-stack: "A main window and a vertical stack"
    horizontal-stack: "A main window and a horizontal stack"
    ultrawide-vertical-stack: "A main window between two vertical stacks"
    grid: "A grid"
    right-main-vertical-stack: "A main window on the right and a vertical stack"
    scrolling: "Scrolling columns"
}

const komorebi_window_kinds = [exe class title]

const komorebi_stackbar_modes = [always never on-stack]

const komorebi_animation_styles = [
    linear ease-in-sine ease-out-sine ease-in-out-sine ease-in-quad ease-out-quad ease-in-out-quad
    ease-in-cubic ease-out-cubic ease-in-out-cubic ease-in-quart ease-out-quart ease-in-out-quart
    ease-in-quint ease-out-quint ease-in-out-quint ease-in-expo ease-out-expo ease-in-out-expo
    ease-in-circ ease-out-circ ease-in-out-circ ease-in-back ease-out-back ease-in-out-back
]

const komorebi_queries = [
    focused-monitor-index focused-workspace-index focused-container-index focused-window-index
    focused-workspace-name focused-workspace-layout focused-container-kind version
]

# Run the komorebi tiling window manager.
export extern komorebi [
    --ffm(-f)                  # Use komorebi's own focus-follows-mouse implementation
    --await-configuration(-a)  # Wait for `komorebic complete-configuration` before processing events
    --tcp-port(-t): int        # Start a TCP server on this port for SocketMessages
    --config(-c): path         # Static configuration JSON file
    --clean-state              # Don't restore the previous window manager state
]

# Print komorebi's help or version.
export extern komorebi [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Control komorebi.
export extern komorebic [
    command?: string@$komorebic_commands.value(own: no)  # Subcommand to run
    ...command_arguments: string                         # Arguments of the subcommand
]

# Print komorebic's help or version.
export extern komorebic [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Start komorebi.exe as a background process.
export extern "komorebic start" [
    --ffm(-f)                  # Use komorebi's own focus-follows-mouse implementation
    --config(-c): path         # Static configuration JSON file
    --await-configuration(-a)  # Wait for `komorebic complete-configuration` before processing events
    --tcp-port(-t): int        # Start a TCP server on this port for SocketMessages
    (
        --whkd                 # Start whkd in a background process
        | --ahk                # Start the AutoHotkey configuration
    )?
    --bar                      # Start komorebi-bar in a background process
    --masir                    # Start masir in a background process
    --clean-state              # Don't restore the previous window manager state
    --help(-h)                 # Print help
]

# Stop komorebi.exe and restore every hidden window.
export extern "komorebic stop" [
    --whkd            # Also stop whkd
    --ahk             # Also stop the AutoHotkey configuration
    --bar             # Also stop komorebi-bar
    --masir           # Also stop masir
    --ignore-restore  # Don't restore the windows after stopping
    --help(-h)        # Print help
]

# Query the current window manager state.
export extern "komorebic query" [
    --help(-h)                             # Print help
    state_query: string@$komorebi_queries  # What to query
]

# Save the current resize layout dimensions to a file.
export extern "komorebic save-resize" [
    --help(-h)  # Print help
    path: path  # File to save to
]

# Load the resize layout dimensions from a file.
export extern "komorebic load-resize" [
    --help(-h)  # Print help
    path: path  # File to load from
]

# Focus the window in a direction.
export extern "komorebic focus" [
    --help(-h)                                        # Print help
    operation_direction: string@$komorebi_directions  # Where to move the focus
]

# Move the focused window in a direction.
export extern "komorebic move" [
    --help(-h)                                        # Print help
    operation_direction: string@$komorebi_directions  # Where to move the window
]

# Focus the window in a cycle direction.
export extern "komorebic cycle-focus" [
    --help(-h)                                          # Print help
    cycle_direction: string@$komorebi_cycle_directions  # Which way to cycle
]

# Move the focused window in a cycle direction.
export extern "komorebic cycle-move" [
    --help(-h)                                          # Print help
    cycle_direction: string@$komorebi_cycle_directions  # Which way to cycle
]

# Stack the focused window in a direction.
export extern "komorebic stack" [
    --help(-h)                                        # Print help
    operation_direction: string@$komorebi_directions  # Where to stack the window
]

# Cycle the focused stack.
export extern "komorebic cycle-stack" [
    --help(-h)                                          # Print help
    cycle_direction: string@$komorebi_cycle_directions  # Which way to cycle
]

# Resize the focused window at an edge.
export extern "komorebic resize-edge" [
    --help(-h)                         # Print help
    edge: string@$komorebi_directions  # The edge to move
    sizing: string@$komorebi_sizings   # Grow or shrink
]

# Resize the focused window or primary column along an axis.
export extern "komorebic resize-axis" [
    --help(-h)                        # Print help
    axis: string@$komorebi_axes       # The axis to resize along
    sizing: string@$komorebi_sizings  # Grow or shrink
]

# Focus the monitor in a cycle direction.
export extern "komorebic cycle-monitor" [
    --help(-h)                                          # Print help
    cycle_direction: string@$komorebi_cycle_directions  # Which way to cycle
]

# Focus the workspace in a cycle direction.
export extern "komorebic cycle-workspace" [
    --help(-h)                                          # Print help
    cycle_direction: string@$komorebi_cycle_directions  # Which way to cycle
]

# Set the layout of the focused workspace.
export extern "komorebic change-layout" [
    --help(-h)                                # Print help
    default_layout: string@$komorebi_layouts  # The layout
]

# Cycle between the available layouts.
export extern "komorebic cycle-layout" [
    --help(-h)                                          # Print help
    cycle_direction: string@$komorebi_cycle_directions  # Which way to cycle
]

# Flip the layout of the focused workspace (BSP only).
export extern "komorebic flip-layout" [
    --help(-h)                   # Print help
    axis: string@$komorebi_axes  # The axis to flip on
]

# Promote the window in a direction.
export extern "komorebic promote-window" [
    --help(-h)                                        # Print help
    operation_direction: string@$komorebi_directions  # Where the window is
]

# Replace the configuration of the running komorebi with a static configuration file.
export extern "komorebic replace-configuration" [
    --help(-h)  # Print help
    path: path  # Static configuration JSON file
]

# Watch the legacy komorebi.ahk or komorebi.ps1 configuration, or stop.
export extern "komorebic watch-configuration" [
    --help(-h)                              # Print help
    boolean_state: string@$komorebi_states  # Enable or disable
]

# Set how windows are hidden when switching workspaces or cycling stacks.
export extern "komorebic window-hiding-behaviour" [
    --help(-h)                                      # Print help
    hiding_behaviour: string@[hide minimize cloak]  # How to hide windows
]

# Set what happens when windows move across monitor boundaries.
export extern "komorebic cross-monitor-move-behaviour" [
    --help(-h)                                  # Print help
    move_behaviour: string@[swap insert no-op]  # Swap with, or insert into, the target monitor's windows
]

# Set whether commands act on a focused window that is not managed.
export extern "komorebic unmanaged-window-operation-behaviour" [
    --help(-h)                              # Print help
    operation_behaviour: string@[op no-op]  # Process or ignore the commands
]

# Enable or disable borders.
export extern "komorebic border" [
    --help(-h)                              # Print help
    boolean_state: string@$komorebi_states  # Enable or disable
]

# Set the border style.
export extern "komorebic border-style" [
    --help(-h)                             # Print help
    style: string@[system rounded square]  # The style
]

# Set the border implementation.
export extern "komorebic border-implementation" [
    --help(-h)                        # Print help
    style: string@[komorebi windows]  # The implementation
]

# Enable or disable transparency of unfocused windows.
export extern "komorebic transparency" [
    --help(-h)                              # Print help
    boolean_state: string@$komorebi_states  # Enable or disable
]

# Enable or disable animations.
export extern "komorebic animation" [
    --animation-type(-a): string@[movement transparency]  # The animation to change (default all)
    --help(-h)                                            # Print help
    boolean_state: string@$komorebi_states                # Enable or disable
]

# Enable or disable mouse follows focus on every workspace.
export extern "komorebic mouse-follows-focus" [
    --help(-h)                              # Print help
    boolean_state: string@$komorebi_states  # Enable or disable
]

# Print the help of komorebic or of a subcommand.
export extern "komorebic help" [
    command?: string@$komorebic_commands  # The subcommand to describe
]

# Gather example configurations for a new-user quickstart.
export extern "komorebic quickstart" [
    --help(-h)  # Print help
]

# Check komorebi configuration and related files for common errors.
export extern "komorebic check" [
    --help(-h)  # Print help
    --komorebi-config(-c): path  # Path to komorebi.json
]

# Show the path to komorebi.json.
export extern "komorebic configuration" [
    --help(-h)  # Print help
]

# Show the path to komorebi.bar.json.
export extern "komorebic bar-configuration" [
    --help(-h)  # Print help
]

# Show the path to whkdrc.
export extern "komorebic whkdrc" [
    --help(-h)  # Print help
]

# Show a JSON representation of the current window manager state.
export extern "komorebic state" [
    --help(-h)  # Print help
]

# Show a JSON representation of the current global state.
export extern "komorebic global-state" [
    --help(-h)  # Print help
]

# Launch the komorebi-gui debugging tool.
export extern "komorebic gui" [
    --help(-h)  # Print help
]

# Show a JSON representation of visible windows.
export extern "komorebic visible-windows" [
    --help(-h)  # Print help
]

# Show information about connected monitors.
export extern "komorebic monitor-information" [
    --help(-h)  # Print help
]

# Subscribe to komorebi events using a Unix domain socket.
export extern "komorebic subscribe-socket" [
    --help(-h)  # Print help
    socket: string  # Socket filename or path
]

# Unsubscribe a Unix domain socket from komorebi events.
export extern "komorebic unsubscribe-socket" [
    --help(-h)  # Print help
    socket: string  # Socket filename or path
]

# Subscribe to komorebi events using a Windows named pipe.
export extern "komorebic subscribe-pipe" [
    --help(-h)  # Print help
    named_pipe: string  # Named pipe identifier
]

# Unsubscribe a named pipe from komorebi events.
export extern "komorebic unsubscribe-pipe" [
    --help(-h)  # Print help
    named_pipe: string  # Named pipe identifier
]

# Tail komorebi.exe process logs.
export extern "komorebic log" [
    --help(-h)  # Print help
]

# Quicksave the current resize layout dimensions.
export extern "komorebic quick-save-resize" [
    --help(-h)  # Print help
]

# Load the last quicksaved resize layout dimensions.
export extern "komorebic quick-load-resize" [
    --help(-h)  # Print help
]

# Minimize the focused window.
export extern "komorebic minimize" [
    --help(-h)  # Print help
]

# Close the focused window.
export extern "komorebic close" [
    --help(-h)  # Print help
]

# Force focus the window under the cursor.
export extern "komorebic force-focus" [
    --help(-h)  # Print help
]

# Unstack the focused window.
export extern "komorebic unstack" [
    --help(-h)  # Print help
]

# Stack all windows on the current workspace.
export extern "komorebic stack-all" [
    --help(-h)  # Print help
]

# Unstack all windows on the current workspace.
export extern "komorebic unstack-all" [
    --help(-h)  # Print help
]

# Promote the focused window to the top of the tree.
export extern "komorebic promote" [
    --help(-h)  # Print help
]

# Focus the primary window position in the layout.
export extern "komorebic promote-focus" [
    --help(-h)  # Print help
]

# Force the tiling engine to retile all managed windows.
export extern "komorebic retile" [
    --help(-h)  # Print help
]

# Toggle pausing of window tiling across all monitors.
export extern "komorebic toggle-pause" [
    --help(-h)  # Print help
]

# Toggle window tiling on the focused workspace.
export extern "komorebic toggle-tiling" [
    --help(-h)  # Print help
]

# Toggle floating mode for the focused window.
export extern "komorebic toggle-float" [
    --help(-h)  # Print help
]

# Toggle monocle mode for the focused container.
export extern "komorebic toggle-monocle" [
    --help(-h)  # Print help
]

# Toggle native maximization for the focused window.
export extern "komorebic toggle-maximize" [
    --help(-h)  # Print help
]

# Toggle between tiling new windows and stacking them.
export extern "komorebic toggle-window-container-behaviour" [
    --help(-h)  # Print help
]

# Toggle between the tiling and floating workspace layers.
export extern "komorebic toggle-workspace-layer" [
    --help(-h)  # Print help
]

# Toggle cross-monitor window move behaviour.
export extern "komorebic toggle-cross-monitor-move-behaviour" [
    --help(-h)  # Print help
]

# Toggle window title bars for matched applications.
export extern "komorebic toggle-title-bars" [
    --help(-h)  # Print help
]

# Focus the specified monitor index.
export extern "komorebic focus-monitor" [
    --help(-h)  # Print help
    target: int  # Zero-based monitor index
]

# Focus the last focused workspace on the focused monitor.
export extern "komorebic focus-last-workspace" [
    --help(-h)  # Print help
]

# Focus the specified workspace index on the focused monitor.
export extern "komorebic focus-workspace" [
    --help(-h)  # Print help
    target: int  # Zero-based workspace index
]

# Focus the specified workspace index across all monitors.
export extern "komorebic focus-workspaces" [
    --help(-h)  # Print help
    target: int  # Zero-based workspace index
]

# Focus the specified workspace on the specified monitor.
export extern "komorebic focus-monitor-workspace" [
    --help(-h)  # Print help
    monitor: int    # Zero-based monitor index
    workspace: int  # Zero-based workspace index
]

# Focus a workspace by name.
export extern "komorebic focus-named-workspace" [
    --help(-h)  # Print help
    workspace: string  # Workspace name
]

# Focus a specific window index inside the current stack.
export extern "komorebic focus-stack-window" [
    --help(-h)  # Print help
    target: int  # Zero-based stack index
]

# Move the focused window to a monitor and follow focus.
export extern "komorebic move-to-monitor" [
    --help(-h)  # Print help
    target: int  # Zero-based monitor index
]

# Move the focused window to the last workspace and follow focus.
export extern "komorebic move-to-last-workspace" [
    --help(-h)  # Print help
]

# Move the focused window to a workspace and follow focus.
export extern "komorebic move-to-workspace" [
    --help(-h)  # Print help
    target: int  # Zero-based workspace index
]

# Move the focused window to a monitor/workspace and follow focus.
export extern "komorebic move-to-monitor-workspace" [
    --help(-h)  # Print help
    monitor: int    # Zero-based monitor index
    workspace: int  # Zero-based workspace index
]

# Move the focused window to a named workspace and follow focus.
export extern "komorebic move-to-named-workspace" [
    --help(-h)  # Print help
    workspace: string  # Workspace name
]

# Send the focused window to a monitor without moving focus.
export extern "komorebic send-to-monitor" [
    --help(-h)  # Print help
    target: int  # Zero-based monitor index
]

# Send the focused window to the last workspace without moving focus.
export extern "komorebic send-to-last-workspace" [
    --help(-h)  # Print help
]

# Send the focused window to a workspace without moving focus.
export extern "komorebic send-to-workspace" [
    --help(-h)  # Print help
    target: int  # Zero-based workspace index
]

# Send the focused window to a monitor/workspace without moving focus.
export extern "komorebic send-to-monitor-workspace" [
    --help(-h)  # Print help
    monitor: int    # Zero-based monitor index
    workspace: int  # Zero-based workspace index
]

# Send the focused window to a named workspace without moving focus.
export extern "komorebic send-to-named-workspace" [
    --help(-h)  # Print help
    workspace: string  # Workspace name
]

# Swap focused monitor workspaces with another monitor.
export extern "komorebic swap-workspaces-with-monitor" [
    --help(-h)  # Print help
    target: int  # Target monitor index
]

# Create and append a new workspace on the focused monitor.
export extern "komorebic new-workspace" [
    --help(-h)  # Print help
]

# Ensure a monitor has at least count workspaces.
export extern "komorebic ensure-workspaces" [
    --help(-h)  # Print help
    monitor: int  # Zero-based monitor index
    count: int    # Minimum number of workspaces
]

# Ensure named workspaces exist on a monitor.
export extern "komorebic ensure-named-workspaces" [
    --help(-h)  # Print help
    monitor: int         # Zero-based monitor index
    ...names: string     # Ordered workspace names
]

# Set the display name of a workspace.
export extern "komorebic workspace-name" [
    --help(-h)  # Print help
    monitor: int    # Zero-based monitor index
    workspace: int  # Zero-based workspace index
    name: string    # New workspace name
]

# Set the layout of a workspace by monitor and workspace index.
export extern "komorebic workspace-layout" [
    --help(-h)  # Print help
    monitor: int                   # Zero-based monitor index
    workspace: int                 # Zero-based workspace index
    layout: string@$komorebi_layouts    # Tiling layout
]

# Enable or disable tiling on a specific workspace.
export extern "komorebic workspace-tiling" [
    --help(-h)  # Print help
    monitor: int                   # Zero-based monitor index
    workspace: int                 # Zero-based workspace index
    state: string@$komorebi_states      # Enable or disable
]

# Set container padding pixels on a workspace.
export extern "komorebic container-padding" [
    --help(-h)  # Print help
    monitor: int    # Zero-based monitor index
    workspace: int  # Zero-based workspace index
    size: int       # Padding in pixels
]

# Set outer workspace padding pixels on a workspace.
export extern "komorebic workspace-padding" [
    --help(-h)  # Print help
    monitor: int    # Zero-based monitor index
    workspace: int  # Zero-based workspace index
    size: int       # Padding in pixels
]

# Increase or decrease container padding on the focused workspace.
export extern "komorebic adjust-container-padding" [
    --help(-h)  # Print help
    sizing: string@$komorebi_sizings  # Increase or decrease
    adjustment: int             # Pixel delta
]

# Increase or decrease workspace padding on the focused workspace.
export extern "komorebic adjust-workspace-padding" [
    --help(-h)  # Print help
    sizing: string@$komorebi_sizings  # Increase or decrease
    adjustment: int             # Pixel delta
]

# Set the layout of a named workspace.
export extern "komorebic named-workspace-layout" [
    --help(-h)  # Print help
    workspace: string            # Workspace name
    layout: string@$komorebi_layouts  # Tiling layout
]

# Enable or disable tiling on a named workspace.
export extern "komorebic named-workspace-tiling" [
    --help(-h)  # Print help
    workspace: string          # Workspace name
    state: string@$komorebi_states  # Enable or disable
]

# Set container padding on a named workspace.
export extern "komorebic named-workspace-container-padding" [
    --help(-h)  # Print help
    workspace: string  # Workspace name
    size: int          # Padding in pixels
]

# Set workspace padding on a named workspace.
export extern "komorebic named-workspace-padding" [
    --help(-h)  # Print help
    workspace: string  # Workspace name
    size: int          # Padding in pixels
]

# Set active/stack/monocle/unfocused window border RGB colour.
export extern "komorebic border-colour" [
    --help(-h)  # Print help
    --window-kind(-w): string@[single stack monocle unfocused floating]  # Target window kind
    r: int  # Red channel (0-255)
    g: int  # Green channel (0-255)
    b: int  # Blue channel (0-255)
]

# Set window border thickness in pixels.
export extern "komorebic border-width" [
    --help(-h)  # Print help
    width: int  # Width in pixels
]

# Set window border offset in pixels.
export extern "komorebic border-offset" [
    --help(-h)  # Print help
    offset: int  # Signed offset in pixels
]

# Set unfocused window transparency alpha (0-255).
export extern "komorebic transparency-alpha" [
    --help(-h)  # Print help
    alpha: int  # Alpha value (0-255)
]

# Set window animation duration in milliseconds.
export extern "komorebic animation-duration" [
    --help(-h)  # Print help
    --animation-type(-a): string@[movement transparency]  # Animation channel
    duration: int                                    # Duration in ms
]

# Set window animation frame rate.
export extern "komorebic animation-fps" [
    --help(-h)  # Print help
    fps: int  # Frames per second
]

# Set window animation easing curve.
export extern "komorebic animation-style" [
    --help(-h)  # Print help
    --animation-type(-a): string@[movement transparency]  # Animation channel
    style: string@$komorebi_animation_styles              # Easing function
]

# Set when stackbars are shown above stacked containers.
export extern "komorebic stackbar-mode" [
    --help(-h)  # Print help
    mode: string@$komorebi_stackbar_modes  # Display mode
]

# Set stackbar height in pixels.
export extern "komorebic stackbar-height" [
    --help(-h)  # Print help
    height: int  # Height in pixels
]

# Set stackbar tab label source.
export extern "komorebic stackbar-label" [
    --help(-h)  # Print help
    label: string@[title process]  # Label source
]

# Always manage windows matching the identifier.
export extern "komorebic manage-rule" [
    --help(-h)  # Print help
    identifier: string@$komorebi_window_kinds  # Match target (exe, class, title)
    id: string                            # Identifier pattern
]

# Ignore windows matching the identifier.
export extern "komorebic ignore-rule" [
    --help(-h)  # Print help
    identifier: string@$komorebi_window_kinds  # Match target (exe, class, title)
    id: string                            # Identifier pattern
]

# Identify an application that minimizes to the system tray.
export extern "komorebic identify-tray-application" [
    --help(-h)  # Print help
    identifier: string@$komorebi_window_kinds  # Match target (exe, class, title)
    id: string                            # Identifier pattern
]

# Identify a WS_EX_LAYERED application window.
export extern "komorebic identify-layered-application" [
    --help(-h)  # Print help
    identifier: string@$komorebi_window_kinds  # Match target (exe, class, title)
    id: string                            # Identifier pattern
]

# Identify an app sending EVENT_OBJECT_NAMECHANGE.
export extern "komorebic identify-object-name-change-application" [
    --help(-h)  # Print help
    identifier: string@$komorebi_window_kinds  # Match target (exe, class, title)
    id: string                            # Identifier pattern
]

# Signal that static configuration loading has completed.
export extern "komorebic complete-configuration" [
    --help(-h)  # Print help
]

# Generate a static JSON configuration from running state.
export extern "komorebic generate-static-config" [
    --help(-h)  # Print help
]

# Print JSON Schema for komorebi.json.
export extern "komorebic static-config-schema" [
    --help(-h)  # Print help
]

# Print JSON Schema for applications.json.
export extern "komorebic application-specific-configuration-schema" [
    --help(-h)  # Print help
]

# Print JSON Schema for event socket notifications.
export extern "komorebic notification-schema" [
    --help(-h)  # Print help
]

# Print JSON Schema for inbound socket messages.
export extern "komorebic socket-schema" [
    --help(-h)  # Print help
]
