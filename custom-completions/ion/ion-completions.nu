# Completions for Ion, the Redox OS shell, in the completion language.

# Line-editor keybinding layouts accepted by `ion -o`.
const ion_keybindings = {
    emacs: "Emacs-style Readline/Liner keybindings"
    vi: "Vi-style modal Liner keybindings"
}

# Shared Ion shell flags across script/REPL and `-c` command evaluation modes.
type ion-common-flags = (
    --fake-interactive(-f)                      # Use fake interactive mode where errors do not exit the shell
    --help(-h)                                  # Print Ion help page and exit
    --interactive(-i)                           # Force interactive mode
    --login(-l)                                 # Run as a login shell (compatibility no-op)
    --no-execute(-n)                            # Perform syntax checking only without executing commands
    -o: string@$ion_keybindings                 # Interactive shortcut keybinding layout (vi or emacs)
    --version(-v)                               # Print version, platform, and revision then exit
    -x                                          # Print commands before execution
)

# Modern Rust system shell from Redox OS (script or interactive REPL mode)
@options-first
export extern ion [
    ...ion-common-flags
    script?: path                               # Ion script file to execute
    ...args: string                             # Script arguments exposed in @args
]

# Evaluate Ion commands from an inline string (`-c` cannot be combined with script files)
export extern ion [
    ...ion-common-flags
    (-c: string)                                # Evaluate given commands instead of reading from file or stdin
]
