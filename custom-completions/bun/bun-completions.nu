def "nu-complete bun scripts" [token] {
    if ($token.text | str contains '/') or ($token.text | str contains '\') {
        return null
    }

    let scripts = try { open --raw package.json | from json | get scripts }
    if ($scripts | describe --detailed).type != 'record' {
        return null
    }

    let candidates = $scripts
        | transpose value description
        | where ($it.description | describe) == 'string'

    if ($candidates | is-empty) { return null }
    { completions: $candidates, fallback: ($token.text | is-not-empty) }
}

# Run JavaScript, manage packages, and build projects with Bun.
export extern bun [
    command?: string@[
        test check lint fmt x repl exec
        install add remove update audit dedupe prune outdated
        link unlink publish patch pm info why
        build compile init create upgrade
    ]
    --version(-v) # Print the Bun version
    --revision    # Print the Bun revision
]

# Run a package.json script or a file.
export extern "bun run" [
    script?: path@"nu-complete bun scripts"
    --silent       # Hide the script command
    --if-present   # Succeed if the script is missing
    --bun(-b)      # Use Bun instead of Node.js
    --watch        # Restart when files change
    --hot          # Reload when files change
    --filter(-F): string # Select workspace packages by pattern
    --shell: string@[bun system] # Select the shell for package scripts
]
