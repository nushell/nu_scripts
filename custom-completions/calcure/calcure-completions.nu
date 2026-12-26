# Completions for calcure, written in the completion language.
#
# calcure (https://github.com/anufrievroman/calcure) is a modern TUI calendar and task manager
# using Python `argparse` (`@prefix` long-option abbreviation enabled by default). `--event`
# expects `YYYY-MM-DD-title` and is typed as a structured sequence so year, month, day, and
# event title are highlighted and validated in place.

# Event specification `YYYY-MM-DD-title` parsed by `args.event.split("-", 3)`.
type calcure-event = [year: int "-" month: int "-" day: int "-" title: text]

# Print help or version information and exit.
@prefix
export extern calcure [
    (
        --help(-h)     # Show help message and exit
        | --version(-v) # Show program's version number and exit
    )
]

# Launch the calcure TUI calendar/journal or add a task/event from the command line.
@prefix
@at-most-one [-j -d -w]
export extern calcure [
    -j                       # Start on the journal (tasks) view
    -d                       # Start on the daily calendar view
    -w                       # Start on the weekly calendar view
    -p                       # Enable privacy mode (obfuscate task and event titles)
    -i                       # Use the Persian (Solar Hijri) calendar
    --folder: directory      # Folder containing events.csv and tasks.csv data files
    --config: path           # Path to an alternate config.ini file
    --task: string           # Add a task to tasks.csv and exit immediately
    --event: calcure-event   # Add an event (`YYYY-MM-DD-title`) to events.csv and exit
]
