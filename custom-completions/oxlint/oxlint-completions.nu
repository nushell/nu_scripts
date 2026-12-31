# Completions for oxlint, the Oxidation Compiler JavaScript and TypeScript linter.
# Load with `use oxlint-completions.nu *`.

# --- Constant value sets --------------------------------------------------------------------------

const OXLINT_CATEGORIES = {
    all: "All built-in rule categories except nursery"
    correctness: "Code that is outright wrong or useless (enabled by default)"
    suspicious: "Code that is most likely wrong or unintended"
    pedantic: "Strict lints that may have occasional false positives"
    perf: "Code that can be written to execute more performantly"
    style: "Idiomatic and consistent code style rules"
    restriction: "Lints restricting specific language or library features"
    nursery: "Experimental lints currently under active development"
}

const OXLINT_PLUGIN_SCOPES = {
    eslint: "Core ESLint rules"
    typescript: "TypeScript-ESLint rules"
    unicorn: "eslint-plugin-unicorn rules"
    oxc: "Oxc-specific lint rules"
    import: "eslint-plugin-import ESM/CJS module rules"
    react: "eslint-plugin-react and react-hooks rules"
    jsdoc: "eslint-plugin-jsdoc documentation rules"
    jest: "eslint-plugin-jest test rules"
    vitest: "eslint-plugin-vitest test rules"
    jsx-a11y: "eslint-plugin-jsx-a11y accessibility rules"
    nextjs: "@next/eslint-plugin-next rules"
    react-perf: "eslint-plugin-react-perf rendering performance rules"
    promise: "eslint-plugin-promise async/Promise rules"
    node: "eslint-plugin-n Node.js rules"
    vue: "eslint-plugin-vue rules"
}

const OXLINT_FORMATS = {
    default: "Human-readable graphical diagnostic output (default)"
    json: "Machine-readable JSON diagnostics report"
    unix: "Single-line file:line:col compiler-style output"
    checkstyle: "Checkstyle XML report"
    github: "GitHub Actions workflow check annotations"
    gitlab: "GitLab Code Quality JSON report"
    junit: "JUnit XML test report"
    stylish: "ESLint stylish per-file summary table"
    sarif: "SARIF v2.1.0 static analysis JSON output"
    sonar: "SonarQube generic issue data report"
    agent: "Compact diagnostic output optimized for coding agents"
}

const OXLINT_SEVERITIES = {
    off: "Do not report unused disable directives"
    allow: "Alias for off"
    warn: "Report unused disable directives as warnings"
    warning: "Alias for warn"
    error: "Report unused disable directives as errors"
    deny: "Alias for error"
}

const OXLINT_DEBUG_MODES = {
    files: "Print files selected for linting and exit"
    timings: "Print per-rule execution timing statistics"
}

# --- Dynamic provider reading `.oxlintrc.json` / `.oxlintrc.jsonc` --------------------------------

@refresh --watch [.oxlintrc.json .oxlintrc.jsonc]
def oxlint-config-rules []: nothing -> table<rule: string, description: string> {
    let p_json = ($env.PWD | path join ".oxlintrc.json")
    let p_jsonc = ($env.PWD | path join ".oxlintrc.jsonc")
    let cfg_path = if ($p_json | path exists) {
        $p_json
    } else if ($p_jsonc | path exists) {
        $p_jsonc
    } else {
        ""
    }
    if ($cfg_path | is-empty) { return [] }
    try {
        open --raw $cfg_path
        | lines
        | each {|line| $line | str replace -r '^\s*//.*$' '' }
        | str join "\n"
        | str replace -ra ',(\s*[}\]])' '$1'
        | from json
        | get -o rules
        | default {}
        | transpose rule setting
        | each {|r|
            let desc = ($r.setting | to json --raw | str substring 0..50)
            {rule: $r.rule, description: $"Configured in ($cfg_path): ($desc)"}
        }
    } catch { [] }
}

type oxlint-rule-selector = string@$OXLINT_CATEGORIES | string@oxlint-config-rules.rule | [plugin: string@$OXLINT_PLUGIN_SCOPES "/" rule: text] | string

# --- Main `oxlint` declaration --------------------------------------------------------------------

# Fast JavaScript and TypeScript linter powered by the Oxc compiler toolchain.
export extern oxlint [
    --config(-c): path                                  # Oxlint configuration file (.oxlintrc.json, .oxlintrc.jsonc, oxlint.config.ts)
    --tsconfig: path                                    # TypeScript tsconfig.json path for module import resolution
    --init                                              # Initialize a default .oxlintrc.json configuration file
    --allow(-A)*: oxlint-rule-selector                  # Allow (turn off) a lint rule or category
    --warn(-W)*: oxlint-rule-selector                   # Emit warnings for a lint rule or category
    --deny(-D)*: oxlint-rule-selector                   # Emit errors for a lint rule or category
    --disable-unicorn-plugin                            # Disable unicorn plugin (enabled by default)
    --disable-oxc-plugin                                # Disable oxc built-in plugin (enabled by default)
    --disable-typescript-plugin                         # Disable TypeScript plugin (enabled by default)
    --[no-]unicorn-plugin                               # Enable or disable unicorn plugin rules
    --[no-]oxc-plugin                                   # Enable or disable oxc plugin rules
    --[no-]typescript-plugin                            # Enable or disable TypeScript plugin rules
    --[no-]import-plugin                                # Enable or disable import plugin ESM/CJS rules
    --[no-]react-plugin                                 # Enable or disable React and React Hooks plugin rules
    --[no-]jsdoc-plugin                                 # Enable or disable JSDoc plugin rules
    --[no-]jest-plugin                                  # Enable or disable Jest test plugin rules
    --[no-]vitest-plugin                                # Enable or disable Vitest test plugin rules
    --[no-]jsx-a11y-plugin                              # Enable or disable JSX accessibility plugin rules
    --[no-]nextjs-plugin                                # Enable or disable Next.js plugin rules
    --[no-]react-perf-plugin                            # Enable or disable React performance plugin rules
    --[no-]promise-plugin                               # Enable or disable Promise plugin rules
    --[no-]node-plugin                                  # Enable or disable Node.js plugin rules
    --[no-]vue-plugin                                   # Enable or disable Vue plugin rules
    --fix                                               # Automatically fix safe lint issues in place
    --fix-suggestions                                   # Automatically apply suggestion fixes that may alter behavior
    --fix-dangerously                                   # Apply dangerous fixes and suggestions
    --ignore-path: path                                 # Custom ignore file to use instead of .eslintignore
    --ignore-pattern*: string                           # Glob pattern of files to ignore (repeatable)
    --no-ignore                                         # Disable file exclusion from ignore files and --ignore-pattern
    --quiet                                             # Report errors only and hide warning diagnostics
    --deny-warnings                                     # Exit with non-zero code if any warnings are emitted
    --max-warnings: int                                 # Exit with non-zero code if warning count exceeds threshold
    --format(-f): string@$OXLINT_FORMATS                # Output diagnostic formatter
    --debug: string@$OXLINT_DEBUG_MODES                 # Print debug file list or per-rule timings
    --rules                                             # List all registered lint rules and exit
    --lsp                                               # Start the Oxlint Language Server over stdio
    --silent                                            # Suppress all diagnostic output
    --threads: int                                      # Number of worker threads to use
    --no-error-on-unmatched-pattern                     # Exit 0 when no files match after ignore rules
    --print-config                                      # Print resolved effective configuration and exit
    --disable-nested-config                             # Disable automatic discovery of nested subdirectory configs
    --type-aware                                        # Run rules requiring TypeScript type information
    --type-check                                        # Report TypeScript compiler type diagnostics too
    --type-check-only                                   # Report TypeScript compiler diagnostics without regular lints
    (
        --report-unused-disable-directives              # Warn on unused oxlint-disable / eslint-disable comments
        | --report-unused-disable-directives-severity: string@$OXLINT_SEVERITIES # Report unused disable directives with explicit severity
    )?
    --suppress-all                                      # Record current violations into oxlint-suppressions.json
    --prune-suppressions                                # Prune stale entries from oxlint-suppressions.json
    --help(-h)                                          # Print help information
    --version(-V)                                       # Print oxlint version
    ...paths: path                                      # Files or directories to lint
]
