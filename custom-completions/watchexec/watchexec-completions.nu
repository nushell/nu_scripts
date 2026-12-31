# Completions for watchexec, which runs a command when files change, written in the completion
# language.
#
# Checked against watchexec 2.3. Its options come before the command; the words from the command
# on are the command's.

const WATCHEXEC_SHELLS = [bash elvish fish nu powershell zsh]

const WATCHEXEC_ON_BUSY = {
    do-nothing: "Ignore the events"
    queue: "Run again once the command finishes (default)"
    restart: "Stop the command and run it again"
    signal: "Send --signal to the command"
}

const WATCHEXEC_EMIT = {
    environment: "Set WATCHEXEC_*_PATH variables (default)"
    stdio: "Write the events to the command's stdin"
    file: "Write the events to a file named by $WATCHEXEC_EVENTS_FILE"
    json-stdio: "Write the events as JSON lines to the command's stdin"
    json-file: "Write the events as JSON lines to a file named by $WATCHEXEC_EVENTS_FILE"
    none: "Don't pass the events on"
}

const WATCHEXEC_FS_EVENTS = {
    access: "Read or accessed"
    create: "Created"
    remove: "Removed"
    rename: "Renamed or moved"
    modify: "Written to"
    metadata: "Permissions, times or attributes changed"
}

const WATCHEXEC_RUN_SHELLS = {
    none: "Run the command directly"
    sh: "POSIX shell"
    bash: "Bash"
    zsh: "Zsh"
    fish: "Fish"
    nu: "Nushell"
    pwsh: "PowerShell"
    cmd: "Windows cmd"
}

# A signal: a name, with or without SIG, or a number.
type watchexec-signal = string@signals | string

# Print help, the version, the manual or a completion script.
@example "Call `ls -la` when any file in the current directory changes" "watchexec <ls_-la>"
@example "Run `make` when any JavaScript, CSS, and HTML file in the current directory changes" "watchexec -e <js_css_html> make"
@example "Run `make` when any file in the `lib` or `src` directory changes" "watchexec -w <lib> -w <src> <make>"
@example "Call/restart `my_server` when any file in the current directory changes, sending `SIGKILL` to stop the child process" "watchexec -r --stop-signal <SIGKILL> <my_server>"
@example "Restart the execution of a command when any Java source file in the current directory changes, sending `SIGKILL` and only checking for updates every `10000` ms" "watchexec -r --stop-signal <SIGKILL> --poll 10000 -e <java> <command>"
export extern watchexec [
    (
        --help(-h)                                 # Print help
        | --version(-V)                            # Print the version
        | --manual                                 # Show the manual
        | --completions: string@$WATCHEXEC_SHELLS  # Print the completion script of a shell
    )
]

# Run a command when files change.
@options-first
export extern watchexec [
    ...command: string@(script sh)                 # The command to run on changes
    --watch(-w)*: path                             # Watch this file or directory
    --watch-non-recursive(-W)*: directory          # Watch this directory, not its subdirectories
    --watch-file(-F): path                         # Watch the paths listed in this file (- for stdin)
    --clear(-c)?: string@[clear reset]             # Clear the screen before each run, or reset the terminal
    (
        --on-busy-update(-o): string@$WATCHEXEC_ON_BUSY  # What to do with events while the command runs
        | --restart(-r)                            # Restart the command on events
    )?
    --signal(-s): watchexec-signal                 # Send this signal to the command on events
    --stop-signal: watchexec-signal                # The signal that stops the command
    --stop-timeout: string                         # How long to wait for the command to stop, as 10s
    --map-signal*: [from: watchexec-signal ":" (to: watchexec-signal)?]  # Send the command another signal for one received
    --timeout: string                              # Stop a run that takes longer than this, as 5m
    --debounce(-d): string                         # Wait this long for more events, as 50ms
    --stdin-quit                                   # Exit when stdin closes
    --interactive(-I)                              # Read keys from the terminal: r to restart, q to quit
    --exit-on-error                                # Exit when the command fails
    --postpone(-p)                                 # Wait for a change before the first run
    --delay-run: string                            # Wait this long before each run, as 1s
    --poll?: string                                # Poll for changes, every 30s or this often
    --shell: string@$WATCHEXEC_RUN_SHELLS | string # The shell to run the command with
    -n                                             # Run the command without a shell
    --emit-events-to: string@$WATCHEXEC_EMIT       # How to pass the events to the command
    --only-emit-events                             # Print the events instead of running a command
    --env(-E)*: [key: string@env "=" value: text]  # Set an environment variable for the command
    --wrap-process: string@[group session none]    # Run the command in a process group or session
    --socket*: string                              # Pass the command a listening socket, as 8080 or udp::53
    --notify(-N)                                   # Notify when the command starts and ends
    --color: string@[auto always never]            # When to use colours
    --timings                                      # Print how long each run took
    --quiet(-q)                                    # Don't print the starting and stopping messages
    --bell                                         # Ring the bell when the command ends
    --project-origin: directory                    # The project's root, for ignore files
    --workdir: directory@cwd                       # Run the command in this directory
    --exts(-e)*: list<string>                      # Only watch files with these extensions
    --filter(-f)*: string                          # Only watch files matching this pattern
    --filter-file*: path                           # Read filter patterns from this file
    --filter-prog(-j)*: string                     # Filter the events with this jaq program
    --ignore(-i)*: string                          # Ignore files matching this pattern
    --ignore-file*: path                           # Read ignore patterns from this file
    --no-vcs-ignore                                # Don't read .gitignore files
    --no-project-ignore                            # Don't read the project's ignore files
    --no-global-ignore                             # Don't read the global ignore files
    --no-default-ignore                            # Don't ignore the usual editor and VCS files
    --no-discover-ignore                           # Don't look for ignore files at all
    --ignore-nothing                               # Ignore nothing
    (
        --fs-events*: list<string@$WATCHEXEC_FS_EVENTS>  # Only react to these kinds of change
        | --no-meta                                # Ignore metadata changes
    )?
    --print-events                                 # Print the events that trigger runs
    --verbose(-v)*                                 # Log more (repeatable)
    --log-file?: path                              # Write the log to this file, or to the current directory
    --
    ...after: string@(script sh)                   # The command to run, after --
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
