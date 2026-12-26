# Completions for luajit, the Just-In-Time compiler for Lua (LuaJIT 2.1 src/luajit.c & src/jit/*.lua).
# Load with `use luajit-completions.nu *`.

const LUAJIT_STDLIB_MODULES = [
    [value description];
    [bit "Bitwise operations library (LuaJIT bit.*)"]
    [ffi "Foreign Function Interface library (LuaJIT ffi.*)"]
    [jit "JIT compiler control library (LuaJIT jit.*)"]
    ["jit.opt" "JIT optimizer flag and parameter control"]
    ["jit.util" "JIT introspection utilities"]
    ["jit.profile" "Low-overhead sampling profiler API"]
    ["string.buffer" "High-performance mutable string buffer and serializer"]
    ["table.new" "Pre-allocated table constructor"]
    ["table.clear" "Fast table clearing utility"]
    [coroutine "Coroutine manipulation library"]
    [debug "Debug interface and introspection library"]
    [io "Buffered input and output facilities"]
    [math "Standard mathematical functions"]
    [os "Operating system facilities"]
    [package "Module loader and package search paths"]
    [string "String manipulation and pattern matching"]
    [table "Table manipulation functions"]
]

const LUAJIT_OPT_LEVELS = {
    "0": "Turn off all JIT optimizations"
    "1": "Minimal optimizations (fold, cse, dce)"
    "2": "Moderate optimizations (level 1 + narrow, loop)"
    "3": "Default full optimizations (level 2 + fwd, dse, abc, sink, fuse)"
}

const LUAJIT_OPT_FLAGS = {
    fold: "Constant folding, algebraic simplifications, and strength reduction"
    cse: "Common-subexpression elimination"
    dce: "Dead-code elimination"
    fwd: "Load/store forwarding (L2L, S2L) and alias analysis"
    dse: "Dead-store elimination"
    narrow: "Narrowing of numbers to integers"
    loop: "Loop optimizations (code hoisting and unrolling)"
    abc: "Array bounds check elimination"
    sink: "Allocation and store sinking"
    fuse: "Fusion of operands into machine instructions"
    fma: "Fused multiply-add optimization"
}

const LUAJIT_OPT_PARAMS = {
    maxtrace: "Maximum number of traces in cache (default: 1000)"
    maxrecord: "Maximum number of recorded IR instructions (default: 4000)"
    maxirconst: "Maximum number of IR constants of a trace (default: 500)"
    maxside: "Maximum number of side traces of a root trace (default: 100)"
    maxsnap: "Maximum number of snapshots for a trace (default: 500)"
    minstitch: "Minimum number of IR instructions for a stitched trace (default: 0)"
    hotloop: "Iterations required to detect a hot loop or call (default: 56)"
    hotexit: "Taken exits required to start a side trace (default: 10)"
    tryside: "Attempts to compile a side trace (default: 4)"
    instunroll: "Maximum unroll factor for unstable loops (default: 4)"
    loopunroll: "Maximum unroll factor for loop ops in side traces (default: 15)"
    callunroll: "Maximum unroll factor for recursive calls (default: 3)"
    recunroll: "Minimum unroll factor for true recursion (default: 2)"
    sizemcode: "Size of each machine code area in KiB (default: 64)"
    maxmcode: "Maximum total size of all machine code areas in KiB (default: 2048)"
}

const LUAJIT_JCMDS = {
    on: "Enable the JIT compiler"
    off: "Disable the JIT compiler (interpreter only)"
    flush: "Flush compiled trace cache (or a specific trace number)"
    v: "Print one verbose line per compiled or aborted trace (jit.v)"
    dump: "Dump traced bytecode, IR, snapshots, and machine code (jit.dump)"
    bc: "List bytecode of all parsed functions (jit.bc)"
    bcsave: "Save or list LuaJIT bytecode (jit.bcsave)"
    p: "Run built-in low-overhead sampling profiler (jit.p)"
    zone: "Manage hierarchical profiler zones (jit.zone)"
    opt: "Control JIT optimizer levels, flags, and parameters (jit.opt)"
    dis_x86: "x86 (32-bit) machine code disassembler"
    dis_x64: "x86-64 (64-bit) machine code disassembler"
    dis_arm: "ARM (32-bit) machine code disassembler"
    dis_arm64: "AArch64 little-endian machine code disassembler"
    dis_arm64be: "AArch64 big-endian machine code disassembler"
    dis_ppc: "PowerPC machine code disassembler"
    dis_mips: "MIPS32 big-endian machine code disassembler"
    dis_mipsel: "MIPS32 little-endian machine code disassembler"
    dis_mips64: "MIPS64 big-endian machine code disassembler"
    dis_mips64el: "MIPS64 little-endian machine code disassembler"
    dis_mips64r6: "MIPS64 Release 6 big-endian machine code disassembler"
    dis_mips64r6el: "MIPS64 Release 6 little-endian machine code disassembler"
}

const LUAJIT_DUMP_MODES = {
    t: "Print a line for each started, ended, or aborted trace"
    b: "Dump traced bytecode"
    i: "Dump IR (intermediate representation)"
    r: "Augment IR with register and stack slots"
    s: "Dump snapshot map"
    m: "Dump generated machine code"
    x: "Print each taken trace exit"
    X: "Print each taken trace exit with register contents"
    a: "Print IR of aborted traces"
    T: "Plain text output format"
    A: "ANSI-colored text output format"
    H: "Colorized HTML + CSS output format"
    im: "Dump IR and generated machine code"
    is: "Dump IR and snapshot map"
    "+aH": "Add aborted-trace IR and format as colorized HTML"
}

const LUAJIT_PROF_MODES = {
    f: "Stack dump with function names (default)"
    F: "Stack dump always prepending module names"
    l: "Stack dump with module:line locations"
    s: "Split stack dump after first stack level"
    p: "Show full path for module names"
    v: "Group samples by VM states (Compiled, Interpreted, C, GC, JIT)"
    z: "Group samples by profiler zones"
    r: "Show raw sample counts instead of percentages"
    a: "Annotate excerpts from source code files"
    A: "Annotate complete source code files"
    G: "Raw folded output suitable for flame graphs"
    vl: "Combine VM states with module:line stack dumps"
    vf: "Combine VM states with function stack dumps"
}

const LUAJIT_BC_TYPES = {
    raw: "Raw LuaJIT bytecode file (default)"
    c: "C source file exporting luaJIT_BC_<name>[]"
    cc: "C++ source file exporting luaJIT_BC_<name>[]"
    h: "C/C++ header file defining luaJIT_BC_<name>[]"
    o: "Linkable native object file (.o)"
    obj: "Linkable native object file (.obj)"
}

const LUAJIT_BC_ARCHS = {
    x86: "32-bit x86 little-endian"
    x64: "64-bit x86-64 little-endian"
    arm: "32-bit ARM little-endian"
    arm64: "64-bit AArch64 little-endian"
    arm64be: "64-bit AArch64 big-endian"
    ppc: "32-bit PowerPC big-endian"
    mips: "32-bit MIPS big-endian"
    mipsel: "32-bit MIPS little-endian"
    mips64: "32-bit/64-bit MIPS64 big-endian"
    mips64el: "64-bit MIPS64 little-endian"
    mips64r6: "64-bit MIPS64r6 big-endian"
    mips64r6el: "64-bit MIPS64r6 little-endian"
}

const LUAJIT_BC_OSES = {
    linux: "Linux ELF target"
    windows: "Windows PE/COFF target"
    osx: "macOS Mach-O target"
    freebsd: "FreeBSD ELF target"
    netbsd: "NetBSD ELF target"
    openbsd: "OpenBSD ELF target"
    dragonfly: "DragonFly BSD ELF target"
    solaris: "Solaris ELF target"
}

# Shallow scan (up to 2 levels) turning local .lua/.so/.dll files into dotted module names.
def luajit-scan-root [root: string, desc: string]: nothing -> list<record<value: string, description: string>> {
    if not ($root | path exists) { return [] }
    let lvl1 = try { %ls --short-names $root } catch { return [] }
    let top_mods = (
        $lvl1
        | where type == file and name =~ '\.(lua|so|dll)$'
        | each {|e| {value: ($e.name | str replace --regex '\.(lua|so|dll)$' ''), description: $desc} }
    )
    let sub_mods = (
        $lvl1
        | where type == dir and not ($it.name | str starts-with ".")
        | each {|d|
            let sub = try { %ls --short-names ($root | path join $d.name) } catch { [] }
            $sub
            | where type == file and name =~ '\.(lua|so|dll)$'
            | each {|f|
                let stem = ($f.name | str replace --regex '\.(lua|so|dll)$' '')
                let mod = if $stem == "init" { $d.name } else { $"($d.name).($stem)" }
                {value: $mod, description: $desc}
            }
        }
        | flatten
    )
    $top_mods | append $sub_mods
}

# Discover LuaJIT modules from lua_modules/, src/, lib/, the current directory, and built-in libraries.
def luajit-modules []: nothing -> table<value: string, description: string> {
    let local_top = try {
        %ls --short-names . | where type == file and name =~ '\.lua$' | each {|e|
            {value: ($e.name | str replace --regex '\.lua$' ''), description: "Local Lua module"}
        }
    } catch { [] }
    let src_mods = (luajit-scan-root "src" "Project Lua module (src/)")
    let lib_mods = (luajit-scan-root "lib" "Project Lua module (lib/)")
    let rock_share = (luajit-scan-root "lua_modules/share/lua/5.1" "Installed LuaRocks 5.1 module")
    let rock_lib = (luajit-scan-root "lua_modules/lib/lua/5.1" "Installed LuaRocks 5.1 C module")
    $rock_share
    | append $rock_lib
    | append $src_mods
    | append $lib_mods
    | append $local_top
    | append $LUAJIT_STDLIB_MODULES
    | uniq-by value
}

type luajit-opt-item = [
    level: string@$LUAJIT_OPT_LEVELS
    | ("+" | "-")? flag: string@$LUAJIT_OPT_FLAGS
    | param: string@$LUAJIT_OPT_PARAMS "=" val: int
]

type luajit-dump-mode = string@$LUAJIT_DUMP_MODES | text
type luajit-prof-mode = string@$LUAJIT_PROF_MODES | text
type luajit-out-target = path | string@["-"]

type luajit-jcmd = [
    "opt=" opts: list<luajit-opt-item>
    | "dump=" mode: luajit-dump-mode ("," out: luajit-out-target)?
    | "p=" mode: luajit-prof-mode ("," out: luajit-out-target)?
    | "v=" out: luajit-out-target
    | "bc=" out: luajit-out-target
    | "flush=" trace: int
    | cmd: string@$LUAJIT_JCMDS ("=" args: text)?
]

# Run LuaJIT scripts, one-liners, or interactive REPL with JIT control and optimization options.
@options-first
@example "Execute a Lua script" "luajit <path_to_script_lua> <--optional-argument>"
@example "Execute a Lua expression" "luajit -e '<print_Hello_World>'"
export extern luajit [
    -e*: string  # Execute Lua chunk string
    -l*: string@luajit-modules.value | string  # Require library 'name' before running script
    -j*: luajit-jcmd  # Perform LuaJIT control command or start jit.* add-on module
    -O<opts>*: list<luajit-opt-item>  # Control LuaJIT optimization levels, flags, and parameters
    -O*  # Reset LuaJIT optimizations to default level
    -i  # Enter interactive REPL mode after executing script
    -v  # Show LuaJIT version information
    -E  # Ignore environment variables (LUA_PATH, LUA_CPATH, LUA_INIT)
    script?: path | string@["-"]  # Lua script to execute, or '-' to read from STDIN
    ...args: string  # Arguments passed to the Lua script in the global 'arg' table
]

# Save or list LuaJIT bytecode (-b[options] input [output], via jit.bcsave).
@options-first
export extern luajit [
    (
        -b  # Save or list LuaJIT bytecode (opens bcsave options)
        | -bl  # List LuaJIT bytecode to stdout or output file
        | -bs  # Save LuaJIT bytecode with debug info stripped
        | -bg  # Save LuaJIT bytecode keeping debug info
        | -bd  # Save LuaJIT bytecode deterministically
        | -bW  # Save 32-bit (non-GC64) LuaJIT bytecode
        | -bX  # Save 64-bit (GC64) LuaJIT bytecode
        | -be  # Compile input chunk string directly to LuaJIT bytecode
        | -bt: string@$LUAJIT_BC_TYPES  # Save LuaJIT bytecode with explicit output file type
        | -ba: string@$LUAJIT_BC_ARCHS  # Save LuaJIT bytecode object for target CPU architecture
        | -bo: string@$LUAJIT_BC_OSES  # Save LuaJIT bytecode object for target OS
        | -bn: string  # Save LuaJIT bytecode with explicit module symbol name
        | -bF: string  # Save LuaJIT bytecode with overridden debug source filename
    )
    input: path | string  # Input Lua file, '-' for STDIN, or chunk string (with -e/-be)
    output?: path | string@["-"]  # Output bytecode file, or '-' for STDOUT
]

# Additional jit.bcsave flags available once `luajit -b` is active.
export extern "luajit -b" [
    -l  # Only list bytecode instead of saving
    (
        -s  # Strip debug info (default)
        | -g  # Keep debug info
    )?
    (
        -W  # Generate 32-bit (non-GC64) bytecode
        | -X  # Generate 64-bit (GC64) bytecode
    )?
    -d  # Generate bytecode in a deterministic manner
    -e  # Use input argument as a Lua chunk string
    -n: string  # Set module symbol name (default: auto-detected from input name)
    -t: string@$LUAJIT_BC_TYPES  # Set output file type
    -a: string@$LUAJIT_BC_ARCHS  # Override target CPU architecture for object files
    -o: string@$LUAJIT_BC_OSES  # Override target operating system for object files
    -F: string  # Override filename stored in bytecode debug info
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
