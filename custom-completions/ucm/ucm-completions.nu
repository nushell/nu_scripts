# Completions for `ucm` (`unison`), the Unison Codebase Manager, written in the completion language.
# Checked against unisonweb/unison trunk (`unison-cli/src/ArgParse.hs` and `unison-cli-main/package.yaml`).
# Load with `use ucm-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const UCM_JIT_MODES = {
    off: "Disable native LLVM JIT compilation"
    on: "Compile hot definitions with the LLVM JIT"
    eager: "Eagerly JIT-compile definitions ahead of execution"
}

type ucm-jit-dump-target = directory | string@["-"]
type ucm-project-branch = [project: string ("/" branch: string)?]

# Codebase server and session flags valid only when launching UCM interactively or via `ucm headless`.
type ucm-launch-flags = (
    --token: string  # API authentication token (UCM_TOKEN)
    --host: string  # Codebase server bind host (UCM_HOST)
    --port: int  # Codebase server port (UCM_PORT)
    --allow-cors-host: string  # Host allowed to access the codebase API via CORS (UCM_ALLOW_CORS_HOST)
    --ui: directory  # Path to codebase Web UI root directory (UCM_WEB_UI)
    --project(-p): ucm-project-branch  # Launch session at `project` or `project/branch`
    --no-file-watch  # Do not watch `.u` scratch files automatically
)

# --- ucm ------------------------------------------------------------------------------------------

# Unison Codebase Manager interactive shell, server, runner, and transcript tool.
@global [--codebase --codebase-create --exit --lsp-format --jit --jit-dump-ir]
@at-most-one [--codebase --codebase-create]
export extern ucm [
    --codebase(-c): directory  # Path to an existing Unison codebase
    --codebase-create(-C): directory  # Path to an existing or newly created Unison codebase
    --exit  # Exit the REPL immediately after startup/command
    --lsp-format  # Enable experimental formatting of source files via LSP
    --jit: string@$UCM_JIT_MODES  # LLVM JIT mode (overrides UNISON_JIT)
    --jit-dump-ir: ucm-jit-dump-target  # Write generated LLVM IR `.ll` files to DIR, or `-` for stderr
    ...ucm-launch-flags
    --version(-v)  # Print Unison version and exit
    --help(-h)  # Show usage instructions
]

# Upstream builds the executable as `unison` (`unison-cli-main`) and ships `ucm` alongside it.
export alias unison = ucm

# Print the version of Unison currently running.
@at-most-one [--codebase --codebase-create]
export extern "ucm version" [
    --help(-h)  # Show command help
]

# Run the Model Context Protocol (MCP) server over stdin/stdout.
@at-most-one [--codebase --codebase-create]
export extern "ucm mcp" [
    --help(-h)  # Show command help
]

# Removed command stub (use `--codebase-create` / `-C` instead).
@deprecated "Use `ucm --codebase-create <dir>` (`-C`) instead of `ucm init`."
@at-most-one [--codebase --codebase-create]
export extern "ucm init" [
    --help(-h)  # Show command help
]

# Run the Unison codebase server headlessly without the interactive CLI REPL.
@at-most-one [--codebase --codebase-create]
export extern "ucm headless" [
    ...ucm-launch-flags
    --help(-h)  # Show command help
]

# Execute a definition from the codebase (`@project/branch:.path.to.main` or `.path.to.main`).
@at-most-one [--codebase --codebase-create]
export extern "ucm run" [
    --help(-h)  # Show command help
    symbol: string  # Project/branch-qualified or codebase path definition to execute
    ...args: string  # Arguments passed to the Unison program
    --
    ...raw_args: string  # Flag-like arguments forwarded to the Unison program
]

# Execute a definition from a `.u` source file.
@at-most-one [--codebase --codebase-create]
export extern "ucm run.file" [
    --help(-h)  # Show command help
    file: path  # Unison `.u` source file
    symbol: string  # Main definition symbol inside the file
    ...args: string  # Arguments passed to the Unison program
    --
    ...raw_args: string  # Flag-like arguments forwarded to the Unison program
]

# Execute a definition read from standard input.
@at-most-one [--codebase --codebase-create]
export extern "ucm run.pipe" [
    --help(-h)  # Show command help
    symbol: string  # Main definition symbol in piped source
    ...args: string  # Arguments passed to the Unison program
    --
    ...raw_args: string  # Flag-like arguments forwarded to the Unison program
]

# Execute a previously compiled `.uc` Unison object file.
@at-most-one [--codebase --codebase-create]
export extern "ucm run.compiled" [
    --help(-h)  # Show command help
    file: path  # Compiled Unison `.uc` file
    ...args: string  # Arguments passed to the Unison program
    --
    ...raw_args: string  # Flag-like arguments forwarded to the Unison program
]

# Bundle a codebase definition and `unisonrt` into a self-contained executable.
@at-most-one [--codebase --codebase-create]
export extern "ucm bundle" [
    --help(-h)  # Show command help
    definition: string  # Definition path (`myproject/mybranch:path.to.main`)
    output?: path  # Output executable path (defaults to definition name)
]

# Execute transcript Markdown files in a fresh temporary codebase.
@at-most-one [--codebase --codebase-create]
export extern "ucm transcript" [
    --save-codebase  # Keep the temporary codebase directory after completion
    --save-codebase-to(-S): directory  # Save resulting codebase to DIR (implies --save-codebase)
    --rts-stats: path  # Write JSON summary of GHC RTS statistics to FILE
    --help(-h)  # Show command help
    (...files: path)+  # One or more `<transcript>.md` files to execute in sequence
]

# Execute transcript Markdown files in a sandboxed fork of the existing codebase.
@at-most-one [--codebase --codebase-create]
export extern "ucm transcript.fork" [
    --save-codebase  # Keep the forked temporary codebase directory after completion
    --save-codebase-to(-S): directory  # Save forked codebase to DIR (implies --save-codebase)
    --rts-stats: path  # Write JSON summary of GHC RTS statistics to FILE
    --help(-h)  # Show command help
    (...files: path)+  # One or more `<transcript>.md` files to execute in sequence
]

# Execute transcript Markdown files directly in place on the target codebase.
@at-most-one [--codebase --codebase-create]
export extern "ucm transcript.in-place" [
    --rts-stats: path  # Write JSON summary of GHC RTS statistics to FILE
    --help(-h)  # Show command help
    (...files: path)+  # One or more `<transcript>.md` files to execute in sequence
]
