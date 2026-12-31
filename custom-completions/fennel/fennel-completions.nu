# Completions for fennel, the Lisp programming language that compiles to Lua.
#
# Modeled directly from Fennel man/man1/fennel.1, src/fennel.fnl, and
# src/fennel/binary.fnl.

const FENNEL_LUA_RUNTIMES = {
    lua: "Standard Lua interpreter"
    "lua5.4": "Lua 5.4 interpreter"
    "lua5.3": "Lua 5.3 interpreter"
    "lua5.2": "Lua 5.2 interpreter"
    "lua5.1": "Lua 5.1 interpreter"
    luajit: "LuaJIT just-in-time Lua runtime"
}

const FENNEL_LUA_VERSIONS = {
    "5.1": "Target Lua 5.1 / LuaJIT compatibility"
    "5.2": "Target Lua 5.2 semantics"
    "5.3": "Target Lua 5.3 native bitwise/integer semantics"
    "5.4": "Target Lua 5.4 <close> to-be-closed semantics"
}

# Compiler, path, sandbox, and runtime options shared across Fennel modes.
type fennel-common-flags = (
    --no-searcher                                                           # Do not install fennel.searcher into Lua require
    --indent: string                                                        # Indentation string for compiled Lua output
    --add-package-path*: string                                             # Prepend pattern to Lua package.path
    --add-fennel-path*: string                                              # Prepend pattern to fennel.path module search
    --add-macro-path*: string                                               # Prepend pattern to fennel.macro-path search
    (
        --globals: string@["*"] | list<string>                              # Allowed extra globals (or '*' to disable check)
        | --globals-only: list<string>                                      # Exact allowed globals list excluding defaults
    )?
    --require-as-include                                                    # Inline required modules during AOT compilation
    --[no-]metadata                                                         # Enable or disable function docstring/arglist metadata
    --correlate                                                             # Align compiled Lua line numbers with Fennel lines
    --to-be-closed                                                          # Compile with-open using Lua 5.4 <close> variables
    --assert-as-repl                                                        # Replace assert with interactive debug assert-repl
    --lambda-as-fn                                                          # Compile lambda without runtime arity checks
    --use-bit-lib                                                           # Emit LuaJIT bit.* calls for bitwise operators
    --no-compiler-sandbox                                                   # Run compile-time macros in unsandboxed Lua env
    --raw-errors                                                            # Disable friendly Fennel source-snippet errors
    --keywords: list<string>                                                # Additional identifiers treated as reserved Lua words
    --lua: string@$FENNEL_LUA_RUNTIMES | string@command                     # Run under specified Lua interpreter executable
    --lua-version: string@$FENNEL_LUA_VERSIONS                              # Target specific Lua version features during compile
    --load(-l)*: path                                                       # Load specified Lua or Fennel file before running
    --plugin*: path                                                         # Load compiler plugin module from path
    --help(-h)                                                              # Print Fennel CLI help message and exit
    --version(-v)                                                           # Print Fennel version and exit
)

# Run Fennel interactive REPL, AOT compiler, one-liner, or script with arguments.
@options-first
export extern fennel [
    ...fennel-common-flags
    (
        --repl                                                              # Start an interactive Fennel REPL session
        | --compile(-c): path                                               # Compile Fennel file (or '-') to Lua on stdout
        | --eval(-e): string                                                # Evaluate Fennel expression and print result
        | --compile-binary: (file: path, out: path, lua_lib: path, lua_dir: directory) # Compile Fennel file to standalone executable
    )?
    script?: path                                                           # Fennel script (.fnl) to execute
    ...args: string                                                         # Arguments passed to the Fennel script `arg` table
]
