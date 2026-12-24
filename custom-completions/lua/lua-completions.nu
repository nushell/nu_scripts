# Completions for lua, the stand-alone Lua interpreter (lua.c, Lua 5.1-5.5).
# Load with `use lua-completions.nu *`.

const LUA_STDLIB_MODULES = [
    [value description];
    [coroutine "Coroutine manipulation library"]
    [debug "Debug interface and introspection library"]
    [io "Buffered input and output facilities"]
    [math "Standard mathematical functions"]
    [os "Operating system facilities"]
    [package "Module loader and package search paths"]
    [string "String manipulation and pattern matching"]
    [table "Table manipulation functions"]
    [utf8 "UTF-8 codepoint support (Lua 5.3+)"]
]

# Fast shallow scan (up to 2 package levels) turning .lua/.so/.dll files into dotted module names.
def lua-scan-root [root: string, desc: string]: nothing -> list<record<value: string, description: string>> {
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

# Discover Lua modules from lua_modules/, src/, lib/, the current directory, and standard libraries.
def lua-modules []: nothing -> table<value: string, description: string> {
    let local_top = try {
        %ls --short-names . | where type == file and name =~ '\.lua$' | each {|e|
            {value: ($e.name | str replace --regex '\.lua$' ''), description: "Local Lua module"}
        }
    } catch { [] }
    let src_mods = (lua-scan-root "src" "Project Lua module (src/)")
    let lib_mods = (lua-scan-root "lib" "Project Lua module (lib/)")
    let rock_share = if ("lua_modules/share/lua" | path exists) {
        try {
            %ls --short-names "lua_modules/share/lua" | where type == dir | each {|v|
                lua-scan-root $"lua_modules/share/lua/($v.name)" "Installed LuaRocks module (lua_modules/)"
            } | flatten
        } catch { [] }
    } else { [] }
    let rock_lib = if ("lua_modules/lib/lua" | path exists) {
        try {
            %ls --short-names "lua_modules/lib/lua" | where type == dir | each {|v|
                lua-scan-root $"lua_modules/lib/lua/($v.name)" "Installed LuaRocks C module (lua_modules/)"
            } | flatten
        } catch { [] }
    } else { [] }
    $rock_share
    | append $rock_lib
    | append $src_mods
    | append $lib_mods
    | append $local_top
    | append $LUA_STDLIB_MODULES
    | uniq-by value
}

type lua-library-spec = [(global: string "=")? mod: oneof<string@lua-modules.value, string>]

# Stand-alone Lua interpreter (usage: lua [options] [script [args]]).
@options-first
@example "Execute a Lua script" "lua <path_to_script_lua> <--optional-argument>"
@example "Execute a Lua expression" "lua -e '<print_Hello_World>'"
@example "Execute a Lua script" "lua script_name.lua"
@example "Execute a Lua script, with arguments (IE: flags) given to the script itself" "lua script_name.lua [ARGS]"
@example "Execute a Lua expression(s), as though executed from within a script" r#'lua -e 'print("Hello World")''#
@example "All options are handled in order, except `-i`" "lua -e'a=1' -e 'print(a)' script.lua"
export extern lua [
    -e*: string  # Execute Lua statement string 'stat' before running script
    -i  # Enter interactive REPL mode after executing 'script'
    -l*: lua-library-spec  # Require library 'mod' into global 'mod', or 'g=mod' into global 'g' (Lua 5.4+)
    -v  # Show Lua version and copyright information
    -E  # Ignore environment variables (LUA_PATH, LUA_CPATH, LUA_INIT)
    -W  # Turn warnings on (Lua 5.4+)
    --help(-h)  # Display usage information and exit
    script?: path | string@["-"]  # Lua script to execute, or '-' to execute STDIN
    ...args: string  # Arguments passed to the Lua script in the global 'arg' table
]

export alias lua5.4 = lua
export alias lua5.3 = lua
export alias lua5.2 = lua
export alias lua5.1 = lua

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
