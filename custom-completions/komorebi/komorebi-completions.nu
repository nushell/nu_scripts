# Completions for komorebi, a tiling window manager for Windows, written in the completion language.
#
# Covers the `komorebi` daemon and the `komorebic` CLI. Everything is static: the subcommands
# with their descriptions, and the fixed values (directions, layouts, behaviours) of those whose
# arguments are known; other subcommands take their arguments as free text.

# komorebic's subcommands; `own` marks those with an extern of their own below.
const komorebic_commands = [
    [value own description];
    [quickstart no "Gather example configurations for a new-user quickstart"]
    [start yes "Start komorebi.exe as a background process"]
    [stop yes "Stop the komorebi.exe process and restore all hidden windows"]
    [check no "Check komorebi configuration and related files for common errors"]
    [configuration no "Show the path to komorebi.json"]
    [bar-configuration no "Show the path to komorebi.bar.json"]
    [whkdrc no "Show the path to whkdrc"]
    [state no "Show a JSON representation of the current window manager state"]
    [global-state no "Show a JSON representation of the current global state"]
    [gui no "Launch the komorebi-gui debugging tool"]
    [visible-windows no "Show a JSON representation of visible windows"]
    [monitor-information no "Show information about connected monitors"]
    [query yes "Query the current window manager state"]
    [subscribe-socket no "Subscribe to komorebi events using a Unix Domain Socket"]
    [unsubscribe-socket no "Unsubscribe from komorebi events"]
    [subscribe-pipe no "Subscribe to komorebi events using a Named Pipe"]
    [unsubscribe-pipe no "Unsubscribe from komorebi events"]
    [log no "Tail komorebi.exe's process logs (cancel with Ctrl-C)"]
    [quick-save-resize no "Quicksave the current resize layout dimensions"]
    [quick-load-resize no "Load the last quicksaved resize layout dimensions"]
    [save-resize yes "Save the current resize layout dimensions to a file"]
    [load-resize yes "Load the resize layout dimensions from a file"]
    [focus yes "Change focus to the window in the specified direction"]
    [move yes "Move the focused window in the specified direction"]
    [minimize no "Minimize the focused window"]
    [close no "Close the focused window"]
    [force-focus no "Forcibly focus the window at the cursor with a left mouse click"]
    [cycle-focus yes "Change focus to the window in the specified cycle direction"]
    [cycle-move yes "Move the focused window in the specified cycle direction"]
    [stack yes "Stack the focused window in the specified direction"]
    [unstack no "Unstack the focused window"]
    [cycle-stack yes "Cycle the focused stack in the specified cycle direction"]
    [focus-stack-window no "Focus the specified window index in the focused stack"]
    [stack-all no "Stack all windows on the focused workspace"]
    [unstack-all no "Unstack all windows in the focused container"]
    [resize-edge yes "Resize the focused window in the specified direction"]
    [resize-axis yes "Resize the focused window or primary column along the specified axis"]
    [move-to-monitor no "Move the focused window to the specified monitor"]
    [cycle-move-to-monitor no "Move the focused window to the monitor in the given cycle direction"]
    [move-to-workspace no "Move the focused window to the specified workspace"]
    [move-to-named-workspace no "Move the focused window to the specified workspace"]
    [cycle-move-to-workspace no "Move the focused window to the workspace in the given cycle direction"]
    [send-to-monitor no "Send the focused window to the specified monitor"]
    [cycle-send-to-monitor no "Send the focused window to the monitor in the given cycle direction"]
    [send-to-workspace no "Send the focused window to the specified workspace"]
    [send-to-named-workspace no "Send the focused window to the specified workspace"]
    [cycle-send-to-workspace no "Send the focused window to the workspace in the given cycle direction"]
    [send-to-monitor-workspace no "Send the focused window to the specified monitor workspace"]
    [move-to-monitor-workspace no "Move the focused window to the specified monitor workspace"]
    [focus-monitor no "Focus the specified monitor"]
    [focus-last-workspace no "Focus the last focused workspace on the focused monitor"]
    [focus-workspace no "Focus the specified workspace on the focused monitor"]
    [focus-workspaces no "Focus the specified workspace on all monitors"]
    [focus-monitor-workspace no "Focus the specified workspace on the target monitor"]
    [focus-named-workspace no "Focus the specified workspace"]
    [cycle-monitor yes "Focus the monitor in the given cycle direction"]
    [cycle-workspace yes "Focus the workspace in the given cycle direction"]
    [move-workspace-to-monitor no "Move the focused workspace to the specified monitor"]
    [cycle-move-workspace-to-monitor no "Move the focused workspace monitor in the given cycle direction"]
    [swap-workspaces-with-monitor no "Swap focused monitor workspaces with specified monitor"]
    [new-workspace no "Create and append a new workspace on the focused monitor"]
    [resize-delta no "Set the resize delta (used by resize-edge and resize-axis)"]
    [invisible-borders no "Set the invisible border dimensions around each window"]
    [global-work-area-offset no "Set offsets to exclude parts of the work area from tiling"]
    [monitor-work-area-offset no "Set offsets for a monitor to exclude parts of the work area from tiling"]
    [focused-workspace-container-padding no "Set container padding on the focused workspace"]
    [focused-workspace-padding no "Set workspace padding on the focused workspace"]
    [adjust-container-padding no "Adjust container padding on the focused workspace"]
    [adjust-workspace-padding no "Adjust workspace padding on the focused workspace"]
    [change-layout yes "Set the layout on the focused workspace"]
    [cycle-layout yes "Cycle between available layouts"]
    [flip-layout yes "Flip the layout on the focused workspace (BSP only)"]
    [promote no "Promote the focused window to the top of the tree"]
    [promote-focus no "Promote the user focus to the top of the tree"]
    [promote-window yes "Promote the window in the specified direction"]
    [retile no "Force the retiling of all managed windows"]
    [monitor-index-preference no "Set the monitor index preference for a monitor identified using its size"]
    [display-index-preference no "Set the display index preference for a monitor identified using its display name"]
    [ensure-workspaces no "Create at least this many workspaces for the specified monitor"]
    [ensure-named-workspaces no "Create these many named workspaces for the specified monitor"]
    [container-padding no "Set the container padding for the specified workspace"]
    [named-workspace-container-padding no "Set the container padding for the specified workspace"]
    [workspace-padding no "Set the workspace padding for the specified workspace"]
    [named-workspace-padding no "Set the workspace padding for the specified workspace"]
    [workspace-layout no "Set the layout for the specified workspace"]
    [named-workspace-layout no "Set the layout for the specified workspace"]
    [workspace-layout-rule no "Add a dynamic layout rule for the specified workspace"]
    [named-workspace-layout-rule no "Add a dynamic layout rule for the specified workspace"]
    [clear-workspace-layout-rules no "Clear all dynamic layout rules for the specified workspace"]
    [clear-named-workspace-layout-rules no "Clear all dynamic layout rules for the specified workspace"]
    [workspace-tiling no "Enable or disable window tiling for the specified workspace"]
    [named-workspace-tiling no "Enable or disable window tiling for the specified workspace"]
    [workspace-name no "Set the workspace name for the specified workspace"]
    [toggle-window-container-behaviour no "Toggle the behaviour for new windows (stacking or dynamic tiling)"]
    [toggle-float-override no "Toggle float override, so every new window opens floating"]
    [toggle-workspace-window-container-behavior no "Toggle the behaviour for new windows (stacking or dynamic tiling) on the focused workspace"]
    [toggle-workspace-float-override no "Toggle float override, so every new window opens floating, on the focused workspace"]
    [toggle-pause no "Toggle window tiling on the focused workspace"]
    [toggle-tiling no "Toggle window tiling on the focused workspace"]
    [toggle-float no "Toggle floating mode for the focused window"]
    [toggle-monocle no "Toggle monocle mode for the focused container"]
    [toggle-maximize no "Toggle native maximization for the focused window"]
    [restore-windows no "Restore all hidden windows (debugging command)"]
    [manage no "Force komorebi to manage the focused window"]
    [unmanage no "Unmanage a window that was forcibly managed"]
    [replace-configuration yes "Replace the configuration of a running instance of komorebi from a static configuration file"]
    [reload-configuration no "Reload legacy komorebi.ahk or komorebi.ps1 configurations (if they exist)"]
    [watch-configuration yes "Enable or disable watching of legacy komorebi.ahk or komorebi.ps1 configurations (if they exist)"]
    [complete-configuration no "For legacy komorebi.ahk or komorebi.ps1 configurations, signal that the final configuration option has been sent"]
    [window-hiding-behaviour yes "Set the window behaviour when switching workspaces / cycling stacks"]
    [cross-monitor-move-behaviour yes "Set the behaviour when moving windows across monitor boundaries"]
    [toggle-cross-monitor-move-behaviour no "Toggle the behaviour when moving windows across monitor boundaries"]
    [unmanaged-window-operation-behaviour yes "Set the operation behaviour when the focused window is not managed"]
    [ignore-rule no "Add a rule to ignore the specified application"]
    [manage-rule no "Add a rule to always manage the specified application"]
    [initial-workspace-rule no "Add a rule to associate an application with a workspace on first show"]
    [initial-named-workspace-rule no "Add a rule to associate an application with a named workspace on first show"]
    [workspace-rule no "Add a rule to associate an application with a workspace"]
    [named-workspace-rule no "Add a rule to associate an application with a named workspace"]
    [clear-workspace-rules no "Remove all application association rules for a workspace by monitor and workspace index"]
    [clear-named-workspace-rules no "Remove all application association rules for a named workspace"]
    [clear-all-workspace-rules no "Remove all application association rules for all workspaces"]
    [identify-object-name-change-application no "Identify an application that sends EVENT_OBJECT_NAMECHANGE on launch"]
    [identify-tray-application no "Identify an application that closes to the system tray"]
    [identify-layered-application no "Identify an application that has WS_EX_LAYERED, but should still be managed"]
    [remove-title-bar no "Whitelist an application for title bar removal"]
    [toggle-title-bars no "Toggle title bars for whitelisted applications"]
    [border yes "Enable or disable borders"]
    [border-colour no "Set the colour for a window border kind"]
    [border-width no "Set the border width"]
    [border-offset no "Set the border offset"]
    [border-style yes "Set the border style"]
    [border-implementation yes "Set the border implementation"]
    [transparency yes "Enable or disable transparency for unfocused windows"]
    [transparency-alpha no "Set the alpha value for unfocused window transparency"]
    [toggle-transparency no "Toggle transparency for unfocused windows"]
    [animation yes "Enable or disable movement animations"]
    [animation-duration no "Set the duration for movement animations in ms"]
    [animation-fps no "Set the frames per second for movement animations"]
    [animation-style no "Set the ease function for movement animations"]
    [mouse-follows-focus yes "Enable or disable mouse follows focus on all workspaces"]
    [toggle-mouse-follows-focus no "Toggle mouse follows focus on all workspaces"]
    [ahk-app-specific-configuration no "Generate common app-specific configurations and fixes to use in komorebi.ahk"]
    [pwsh-app-specific-configuration no "Generate common app-specific configurations and fixes in a PowerShell script"]
    [convert-app-specific-configuration no "Convert a v1 ASC YAML file to a v2 ASC JSON file"]
    [fetch-app-specific-configuration no "Fetch the latest version of applications.json from komorebi-application-specific-configuration"]
    [application-specific-configuration-schema no "Generate a JSON Schema for applications.json"]
    [notification-schema no "Generate a JSON Schema of subscription notifications"]
    [socket-schema no "Generate a JSON Schema of socket messages"]
    [static-config-schema no "Generate a JSON Schema of the static configuration file"]
    [generate-static-config no "Generates a static configuration JSON file based on the current window manager state"]
    [enable-autostart no "Generates the komorebi.lnk shortcut in Startup to autostart komorebi"]
    [disable-autostart no "Deletes the komorebi.lnk shortcut in Startup to disable autostart"]
    [help yes "Print this message or the help of the given subcommand(s)"]
]

const komorebi_directions = [left right up down]

const komorebi_cycle_directions = [previous next]

const komorebi_axes = [horizontal vertical horizontal-and-vertical]

const komorebi_sizings = [increase decrease]

const komorebi_states = [enable disable]

const komorebi_layouts = [
    [value description];
    [bsp "Binary space partitioning"]
    [columns "Side-by-side columns"]
    [rows "Stacked rows"]
    [vertical-stack "A main window and a vertical stack"]
    [horizontal-stack "A main window and a horizontal stack"]
    [ultrawide-vertical-stack "A main window between two vertical stacks"]
    [grid "A grid"]
    [right-main-vertical-stack "A main window on the right and a vertical stack"]
    [scrolling "Scrolling columns"]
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
