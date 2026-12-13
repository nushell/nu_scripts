# Completions for `swipl` (SWI-Prolog), written in the completion language.
# Checked against SWI-Prolog/swipl-devel master (`src/pl-init.c`, `library/qsave.pl`, and `app/*.pl`).
# Load with `use swipl-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const SWIPL_BOOLS = {
    options: {case_sensitive: false}
    completions: {
        true: "Enable option"
        false: "Disable option"
        yes: "Enable option"
        no: "Disable option"
        y: "Enable option"
        n: "Disable option"
    }
}

const SWIPL_DUMP_FORMATS = {
    sh: "POSIX Bourne shell variable assignments (default)"
    cmd: "Windows cmd.exe SET variable assignments"
}

const SWIPL_ERROR_STYLES = {
    print: "Print diagnostic message and continue"
    halt: "Print diagnostic message and halt with exit code 1"
    status: "Continue and exit with non-zero status on halt"
}

const SWIPL_MEM_UNITS = {options: {case_sensitive: false}, completions: {
    b: "Bytes"
    k: "Kilobytes (1024 bytes)"
    m: "Megabytes (1024^2 bytes)"
    g: "Gigabytes (1024^3 bytes)"
}}

const SWIPL_QSAVE_CLASSES = {
    runtime: "Standalone runtime application state (ignores Prolog CLI options)"
    development: "Full development state preserving compiler and debugger"
    prolog: "Same as development state"
}

const SWIPL_QSAVE_OPS = {
    save: "Preserve current operator table from compilation environment"
    standard: "Initialize saved state with standard ISO Prolog operators"
}

const SWIPL_QSAVE_UNDEFINED = {
    ignore: "Do not fail when undefined predicates are detected"
    error: "Abort saved-state creation if undefined predicates exist"
}

const SWIPL_FOREIGN_MODES = {
    save: "Embed shared foreign libraries inside the saved state archive"
    copy: "Copy required foreign libraries alongside the state"
}

const SWIPL_APPS = {
    app: "List and inspect installed SWI-Prolog CLI applications"
    pack: "Manage SWI-Prolog add-on packs (list, info, install, upgrade, remove)"
    qlf: "Compile and inspect Quick Load Format (.qlf) files"
    splfr: "Compile foreign C/C++ predicates into shared libraries"
}

type swipl-mem-size = [amount: int (unit: string@$SWIPL_MEM_UNITS)?]
type swipl-init-file = path | string@[none]
type swipl-file-search-path = [alias: string "=" dir: path]
type swipl-prolog-define = [name: string ("=" val: text)?]
type swipl-foreign-spec = string@$SWIPL_FOREIGN_MODES | list<string>
type swipl-input = path | string@$SWIPL_APPS

# --- swipl ----------------------------------------------------------------------------------------

# Display SWI-Prolog help, version, ABI, architecture, or runtime link variables and exit.
@example "Execute a command without showing any output" 'swipl --quiet -t "<command>"'
@example "Execute a script" "swipl <path_to_file_pl>"
@example "Print all shell configuration variables" "swipl --dump-runtime-variables"
@example "Display version" "swipl --version"
@example "Consult file.pl, run goal mygoal(3,foo) and then halt the interpreter without entering interactive mode" 'swipl -s file.pl -g "mygoal(3,foo)." -t halt.'
export extern swipl [
    (
        --help  # Display usage summary and exit
        | --version  # Display SWI-Prolog version and exit
        | --arch  # Display target architecture identifier and exit
        | --abi-version(--abi_version)  # Display ABI compatibility key and exit
        | --dump-runtime-variables(--dump_runtime_variables)[=]: string@$SWIPL_DUMP_FORMATS  # Dump C/linker embedding variables in sh or cmd format
    )
]

# SWI-Prolog interactive top-level, script runner, app dispatcher, and `-c` saved-state compiler.
export extern swipl [
    --home[=]: directory  # Print SWI-Prolog home directory or override it with DIR
    --[no-]quiet(-q --noquiet)*[=]: string@$SWIPL_BOOLS  # Suppress (or enable) informational banner and load messages
    --[no-]debug(--nodebug)*[=]: string@$SWIPL_BOOLS  # Generate (or omit) VM debug metadata
    --[no-]debug-on-interrupt(--nodebug-on-interrupt --debug_on_interrupt --no-debug_on_interrupt --nodebug_on_interrupt)*[=]: string@$SWIPL_BOOLS  # Trap interactive debugger on SIGINT
    --[no-]signals(--nosignals)*[=]: string@$SWIPL_BOOLS  # Enable (or disable) Prolog signal handler installation
    --[no-]threads(--nothreads)*[=]: string@$SWIPL_BOOLS  # Enable (or disable) multi-threaded execution
    --[no-]packs(--nopacks)*[=]: string@$SWIPL_BOOLS  # Attach (or skip) installed add-on packs at startup
    --[no-]pce(--nopce)*[=]: string@$SWIPL_BOOLS  # Enable (or disable) the XPCE GUI subsystem
    --[no-]tty(--notty -tty)*[=]: string@$SWIPL_BOOLS  # Allow (or disallow) terminal ioctl/raw control
    --win-app(--win_app)  # Behave as a desktop Windows application (change cwd to user documents)
    --traditional  # Disable SWI-Prolog v7+ syntax extensions (`[]`, dict dot notation, double-quoted strings)
    --sigalert=: int  # Signal number (0..31) used to alert Prolog threads
    --on-error=: string@$SWIPL_ERROR_STYLES  # Action when an uncaught error occurs during startup/goals
    --on-warning=: string@$SWIPL_ERROR_STYLES  # Action when a warning is printed during startup/goals
    --stack-limit=: swipl-mem-size  # Maximum combined size of Prolog stacks (e.g. 1g, 512m)
    --table-space=: swipl-mem-size  # Maximum space reserved for thread-local SLG tabling
    --shared-table-space=: swipl-mem-size  # Maximum space reserved for shared SLG tables
    --pldoc[=]: int  # Start PlDoc HTTP documentation server (optionally on PORT)
    -O  # Enable optimized compilation (arithmetic and apply_macros inlining)
    -b  # Boot compilation mode (build boot.prc from boot Prolog files)
    -d*: list<string>  # Enable C-source debug channels (`topic,topic,...`)
    -l*: path  # Load Prolog source file
    -s*: path  # Load Prolog script source file
    -f: swipl-init-file  # User initialization file (`none` to skip `~/.config/swi-prolog/init.pl`)
    -F: string  # System initialization file basename (`none` to skip site init)
    -g*: string  # Goal executed after loading script files (may be repeated)
    -t: string  # Top-level goal executed after `-g` goals (e.g. `halt`, `prolog`)
    -p*: swipl-file-search-path  # Define a `file_search_path/2` alias (`alias=dir`)
    -D*: swipl-prolog-define  # Set a Prolog flag (`name=value` or boolean `name`)
    -x: path  # Boot from an existing saved-state file
    -o: path  # Output path for `-c` saved state or `-b` boot archive (default: a.out)
    -c*: ...path  # Compile Prolog source files into a saved-state executable
    ...files: swipl-input  # Prolog source files or built-in CLI app (`app`, `pack`, `qlf`, `splfr`)
    --
    ...args: string  # Application arguments exposed in Prolog flag `argv`
]

# `library(qsave)` options enabled when compiling a saved state via `swipl -c`.
export extern "swipl -c" [
    --emulator=: path  # Path to emulator binary embedded in the saved state
    --[no-]stand_alone(--stand-alone --no-stand-alone --nostand_alone --nostand-alone)*[=]: string@$SWIPL_BOOLS  # Embed the emulator inside the saved state for standalone execution
    --foreign=: swipl-foreign-spec  # Foreign library handling (`save`, `copy`, or comma-separated arch list)
    --class=: string@$SWIPL_QSAVE_CLASSES  # Saved-state execution class (`runtime`, `development`, `prolog`)
    --goal=: string  # Initialization goal run when the saved state starts
    --toplevel=: string  # Top-level goal run after initialization goal
    --init-file=: swipl-init-file  # Initialization file read by the saved state
    --[no-]autoload(--noautoload)*[=]: string@$SWIPL_BOOLS  # Resolve autoloadable predicates before saving state
    --op=: string@$SWIPL_QSAVE_OPS  # Operator table policy (`save` or `standard`)
    --map=: path  # Write a human-readable map of saved state contents to FILE
    --[no-]obfuscate(--noobfuscate)*[=]: string@$SWIPL_BOOLS  # Obfuscate predicate and atom names in the saved state
    --[no-]verbose(--noverbose)*[=]: string@$SWIPL_BOOLS  # Report progress during saved-state generation
    --undefined=: string@$SWIPL_QSAVE_UNDEFINED  # Policy when undefined predicates exist (`ignore` or `error`)
    --[no-]zip(--nozip)*[=]: string@$SWIPL_BOOLS  # Compress saved resources as a ZIP archive
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
