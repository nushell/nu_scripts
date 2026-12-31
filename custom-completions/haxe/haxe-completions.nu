# Completions for haxe, the Haxe 4/5 cross-platform compiler (from HaxeFoundation/haxe src/compiler/args.ml).
# Load with `use haxe-completions.nu *`.

# Resolve the active Haxelib repository directory (local `.haxelib` walking up from PWD, or global repo).
def haxe-repo-dir []: nothing -> string {
    try {
        mut cur = $env.PWD
        while true {
            let local_repo = ($cur | path join ".haxelib")
            if ($local_repo | path exists) and (($local_repo | path type) == "dir") {
                return $local_repo
            }
            let parent = ($cur | path dirname)
            if $parent == $cur { break }
            $cur = $parent
        }

        let env_repo = ($env.HAXELIB_PATH? | default "" | str trim)
        if ($env_repo | is-not-empty) {
            let expanded = ($env_repo | path expand)
            if ($expanded | path exists) { return $expanded }
        }

        for cfg in [("~/.haxelib" | path expand) "/etc/.haxelib"] {
            if ($cfg | path exists) and (($cfg | path type) == "file") {
                let p = (open --raw $cfg | str trim | path expand)
                if ($p | is-not-empty) and ($p | path exists) { return $p }
            }
        }

        for fallback in ["/usr/share/haxe/lib" "/usr/local/lib/haxe/lib" "/usr/lib/haxe/lib"] {
            if ($fallback | path exists) { return $fallback }
        }
        ""
    } catch { "" }
}

# Installed Haxelib libraries and versions from the active `.haxelib` or global repository.
@refresh 5sec
def haxe-installed-libs []: nothing -> table<lib: string, ver: string, description: string> {
    try {
        let repo = (haxe-repo-dir)
        if ($repo | is-empty) or not ($repo | path exists) { return [] }
        %ls --short-names $repo
        | where type == dir
        | get name
        | where {|n| not ($n | str starts-with ".") }
        | each {|raw_lib|
            let lib_dir = ($repo | path join $raw_lib)
            let lib_name = ($raw_lib | str replace --all "," ".")
            let cur_file = ($lib_dir | path join ".current")
            let dev_file = ($lib_dir | path join ".dev")
            let cur_ver = if ($cur_file | path exists) { open --raw $cur_file | str trim } else { "" }
            let dev_rows = if ($dev_file | path exists) {
                let dev_target = (open --raw $dev_file | str trim)
                [{lib: $lib_name, ver: "dev", description: $"Development directory: ($dev_target)"}]
            } else { [] }
            let ver_rows = (
                try {
                    %ls --short-names $lib_dir
                    | where type == dir
                    | get name
                    | where {|rv| not ($rv | str starts-with ".") }
                    | each {|raw_v|
                        let v = ($raw_v | str replace --all "," ".")
                        let desc = if $v == $cur_ver { $"Installed ($lib_name), active" } else { $"Installed ($lib_name)" }
                        {lib: $lib_name, ver: $v, description: $desc}
                    }
                } catch { [] }
            )
            $dev_rows | append $ver_rows
        }
        | flatten
        | sort-by lib ver
    } catch { [] }
}

# Haxe build files (`*.hxml`) below the working directory.
@refresh once
def haxe-hxml-files []: nothing -> table<value: string, description: string> {
    try {
        glob --depth 4 --no-dir "**/*.hxml" --exclude ["**/.*/**" "**/bin/**" "**/export/**"]
        | each {|f| {value: ($f | path relative-to $env.PWD), description: "Haxe build file"} }
        | sort-by value
    } catch { [] }
}

const HAXE_DCE_MODES = {
    std: "Eliminate unused code in standard library paths (default)"
    full: "Eliminate all unused code across the entire project"
    no: "Disable dead code elimination"
}

const HAXE_COMMON_DEFINES = {
    "analyzer-optimize": "Perform static analyzer optimizations"
    "dce": "Set dead code elimination mode (std, full, no)"
    "debug": "Activated when compiling with --debug"
    "dump": "Dump typed AST into dump/ subdirectory (pretty, record, position, legacy)"
    "fdb": "Enable full Flash debug info for FDB"
    "flash-strict": "Enforce strict Flash API typing"
    "hxcpp-smart-strings": "Use UTF-16/UTF-32 smart strings in hxcpp"
    "js-es": "Target specific ECMAScript version (3, 5, 6)"
    "js-enums-as-arrays": "Represent enums as arrays in JavaScript"
    "js-source-map": "Generate JavaScript source map"
    "js-unflatten": "Use nested objects instead of flattened names in JS"
    "keep-inline-positions": "Preserve original positions of inlined expressions"
    "loop-unroll-max-cost": "Maximum cost threshold for loop unrolling"
    "message.reporting": "Diagnostic message format (classic, pretty, indent)"
    "no-compilation": "Disable post-codegen native C++/Java/C# compilation"
    "no-debug": "Strip all debug information from output"
    "no-deprecation-warnings": "Suppress deprecation warnings"
    "no-inline": "Disable function inlining"
    "no-opt": "Disable AST optimizations"
    "no-traces": "Strip all trace() calls from generated code"
    "real-position": "Keep physical source positions without @:pos overrides"
    "source-header": "Custom header comment in generated files"
    "utf16": "Enable UTF-16 strings on target platform"
}

type haxe-lib-spec = [lib: oneof<string@haxe-installed-libs.lib, string> (":" ver: oneof<string@haxe-installed-libs.ver, string>)?]
type haxe-define-key = string@$HAXE_COMMON_DEFINES | string
type haxe-define-spec = [key: haxe-define-key ("=" val: text)?]
type haxe-resource-spec = [file: path ("@" name: string)?]
type haxe-remap-spec = [pkg: string ":" target: string]
type haxe-custom-target = [name: string ("=" out: path)?]
type haxe-net-lib = [file: path ("@std")?]
type haxe-swf-header = [width: int ":" height: int ":" fps: int ":" color: string] | string
type haxe-host-port = [(host: oneof<string@hosts, string> ":")? port: int]

# Shared Haxe 4/5 compiler flags
type haxe-compiler-flags = (
    --js(-js)*: path  # Generate JavaScript code into target file
    --lua(-lua)*: path  # Generate Lua code into target file
    --swf(-swf)*: path  # Generate Flash SWF bytecode into target file
    --neko(-neko)*: path  # Generate Neko bytecode into target file
    --php(-php)*: directory  # Generate PHP code into target directory
    --cpp(-cpp)*: directory  # Generate C++ code into target directory
    --cppia(-cppia)*: path  # Generate Cppia bytecode into target file
    --cs(-cs)*: directory  # Generate C# code into target directory (Haxe 4)
    --java(-java)*: directory  # Generate Java code into target directory (Haxe 4)
    --jvm(-jvm)*: path  # Generate JVM bytecode JAR into target file
    --python(-python)*: path  # Generate Python code into target file
    --hl(-hl)*: path  # Generate HashLink .hl bytecode or .c code into target file
    --custom-target(-custom)*: haxe-custom-target  # Generate code for a custom target (`name[=path]`)
    --interp  # Interpret the program using the internal macro system
    -x*: string  # Interpret startup class via macro system without terminating options
    --class-path(-p -cp)*: directory  # Add a directory to search for Haxe source files
    -libcp*: directory  # Add a library class path directory
    -libcp-of*: (lib: string@haxe-installed-libs.lib | string, dir: directory)  # Associate class path directory with library
    --main(-m -main)*: string  # Select startup entry-point class
    --library(-L -lib)*: haxe-lib-spec  # Use a haxelib library (`name[:version]`)
    --define(-D)*: haxe-define-spec  # Define a conditional compilation flag (`key[=value]`)
    --undefine*: haxe-define-key  # Remove a conditional compilation flag
    --verbose(-v)  # Turn on verbose compiler output
    --debug(-debug)  # Add debug information to the compiled code
    --dce(-dce)*: string@$HAXE_DCE_MODES  # Set dead code elimination mode (`std`, `full`, or `no`)
    --swf-version(-swf-version): string  # Set target Flash SWF version
    --swf-header(-swf-header): haxe-swf-header  # Define SWF header (`width:height:fps:color`)
    --flash-strict  # Enforce stricter Flash target API typing
    --swf-lib(-swf-lib)*: path  # Embed SWF library into compiled SWF
    --swf-lib-extern(-swf-lib-extern)*: path  # Reference SWF library for type checking only
    --neko-lib-path*: directory  # Add Neko native NDLL search directory
    --java-lib(-java-lib)*: path  # Add external JAR file or directory of JARs
    --java-lib-extern*: path  # Reference external JAR or directory for type checking only
    --net-lib(-net-lib)*: haxe-net-lib  # Add external .NET assembly DLL (`file[@std]`)
    --net-std(-net-std)*: directory  # Add root standard .NET DLL search directory
    --c-arg(-c-arg)*: string  # Pass option directly to native Java or C# compiler
    --resource(-r -resource)*: haxe-resource-spec  # Embed a named resource file (`file[@name]`)
    --prompt(-prompt)  # Prompt interactively on compilation error
    --cmd(-cmd)*: string@(script sh)  # Run shell command after successful compilation
    --no-traces  # Do not compile trace() calls into the program
    --next(-next)*  # Separate multiple Haxe compilations in a batch
    --each(-each)  # Prepend preceding parameters to all `--next` compilations
    --display: string  # Query IDE completion or type tips (e.g. `Main.hx@0@toplevel`)
    --xml(-xml): path  # Generate XML type descriptions to file
    --json: path  # Generate JSON type descriptions to file
    --hxb: path  # Generate Haxe binary representation (.hxb) archive
    --hxb-lib(-hxb-lib)*: path  # Add a precompiled Haxe binary (.hxb) library
    --no-output  # Typecheck and compile without writing output files
    --times  # Measure and report compilation phase timings
    --no-inline  # Disable function inlining
    --no-opt  # Disable code optimizations
    --remap(-remap)*: haxe-remap-spec  # Remap a package namespace to another (`pkg:target`)
    --custom-extension: string  # Custom file extension shadowing modules (`Module.custom.hx`)
    --macro(-macro)*: string  # Execute initialization macro expression before typing
    --server-listen(--wait): string@["stdio"] | haxe-host-port  # Listen on `[host:]port` or `stdio` as compilation server
    --server-connect: haxe-host-port  # Connect compilation server to IDE on `[host:]port`
    --connect: haxe-host-port  # Send build request to running compilation server on `[host:]port`
    --cwd(-C): directory@cwd  # Set working directory for compilation
    --haxelib-global  # Pass `--global` when resolving haxelib libraries
    -w*: string  # Enable or disable specific compiler warnings
    --version(-version)  # Print compiler version and exit
    --help(-h -help)  # Show extended help information
    --help-defines  # Print help for all compiler-specific defines
    --help-user-defines  # Print help for all user and library defines
    --help-metas  # Print help for all compiler metadata tags
    --help-user-metas  # Print help for all user and library metadata tags
)

# Compile Haxe source modules or `.hxml` build files to target platforms.
export extern haxe [
    ...haxe-compiler-flags
    --run: (module: string, --, ...args: string)  # Interpret a Haxe module, passing the remaining words to its main()
    ...inputs: string@haxe-hxml-files | path | string  # Build files (*.hxml), startup classes, or module dot-paths
]
