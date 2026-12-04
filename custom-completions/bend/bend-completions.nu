# Completions for Bend, a massively parallel programming language, in the completion language.
# Load with `use bend-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# Optimization passes for -O, each with its `no-` form.
const BEND_OPTIMIZATIONS = [[value description];
    [all "Enable all optimizations"] [no-all "Disable all optimizations"]
    [eta "Eta-reduce terms"] [no-eta "Do not eta-reduce terms"]
    [prune "Remove unused definitions"] [no-prune "Keep unused definitions"]
    [linearize-matches "Linearize match variables (aggressive)"]
    [linearize-matches-alt "Linearize match variables, only across alternatives"]
    [no-linearize-matches "Do not linearize match variables"]
    [float-combinators "Float combinators into separate definitions"] [no-float-combinators "Do not float combinators"]
    [merge "Merge identical definitions"] [no-merge "Do not merge identical definitions"]
    [inline "Inline small definitions"] [no-inline "Do not inline definitions"]
    [check-net-size "Check that nets fit the runtime's size limit"] [no-check-net-size "Skip the net size check"]
]

# Warnings for -W, -D and -A.
const BEND_WARNINGS = [[value description];
    [all "Every warning"]
    [irrefutable-match "A match that can't fail"]
    [redundant-match "A match arm that's never reached"]
    [unreachable-match "An unreachable match arm"]
    [unused-definition "A definition that's never used"]
    [repeated-bind "A name bound twice in a pattern"]
    [recursion-cycle "A recursion cycle that may not terminate"]
]

# --- bend -----------------------------------------------------------------------------------------

# Help or version instead of a subcommand.
export extern bend [
  (
      --help(-h)  # Print help
    | --version(-V)  # Print version
  )
]

# Bend: check, compile and run Bend programs.
export extern bend [
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
]

# Describe a subcommand.
export extern "bend help" [
    topic?: string@[check desugar gen-hvm gen-c gen-cu run run-c run-cu help]  # Subcommand to describe
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
]


# Check that the program is syntactically and semantically correct.
export extern "bend check" [
    file?: path  # Bend source file
    -O*: string@$BEND_OPTIMIZATIONS  # Enable or disable an optimization
    --warn(-W)*: string@$BEND_WARNINGS  # Show the given warning
    --deny(-D)*: string@$BEND_WARNINGS  # Deny the given warning
    --allow(-A)*: string@$BEND_WARNINGS  # Allow the given warning
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
    --help(-h)  # Print help
]

# Run the lambda-term level desugaring passes.
export extern "bend desugar" [
    file?: path  # Bend source file
    -p  # Debug and normalization pretty printing
    -O*: string@$BEND_OPTIMIZATIONS  # Enable or disable an optimization
    --io  # Run with IO enabled
    -l  # Linear readback (show explicit dups)
    --stats(-s)  # Show runtime stats and rewrite counts
    --warn(-W)*: string@$BEND_WARNINGS  # Show the given warning
    --deny(-D)*: string@$BEND_WARNINGS  # Deny the given warning
    --allow(-A)*: string@$BEND_WARNINGS  # Allow the given warning
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
    --help(-h)  # Print help
]

# Compile the program to HVM and print it to stdout.
export extern "bend gen-hvm" [
    file?: path  # Bend source file
    -p  # Debug and normalization pretty printing
    -O*: string@$BEND_OPTIMIZATIONS  # Enable or disable an optimization
    --io  # Run with IO enabled
    -l  # Linear readback (show explicit dups)
    --stats(-s)  # Show runtime stats and rewrite counts
    --warn(-W)*: string@$BEND_WARNINGS  # Show the given warning
    --deny(-D)*: string@$BEND_WARNINGS  # Deny the given warning
    --allow(-A)*: string@$BEND_WARNINGS  # Allow the given warning
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
    --help(-h)  # Print help
]

# Compile the program to standalone C and print it to stdout.
export extern "bend gen-c" [
    file?: path  # Bend source file
    -p  # Debug and normalization pretty printing
    -O*: string@$BEND_OPTIMIZATIONS  # Enable or disable an optimization
    --io  # Run with IO enabled
    -l  # Linear readback (show explicit dups)
    --stats(-s)  # Show runtime stats and rewrite counts
    --warn(-W)*: string@$BEND_WARNINGS  # Show the given warning
    --deny(-D)*: string@$BEND_WARNINGS  # Deny the given warning
    --allow(-A)*: string@$BEND_WARNINGS  # Allow the given warning
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
    --help(-h)  # Print help
]

# Compile the program to standalone CUDA and print it to stdout.
export extern "bend gen-cu" [
    file?: path  # Bend source file
    -p  # Debug and normalization pretty printing
    -O*: string@$BEND_OPTIMIZATIONS  # Enable or disable an optimization
    --io  # Run with IO enabled
    -l  # Linear readback (show explicit dups)
    --stats(-s)  # Show runtime stats and rewrite counts
    --warn(-W)*: string@$BEND_WARNINGS  # Show the given warning
    --deny(-D)*: string@$BEND_WARNINGS  # Deny the given warning
    --allow(-A)*: string@$BEND_WARNINGS  # Allow the given warning
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
    --help(-h)  # Print help
]

# Compile the program and run it with the Rust HVM implementation.
export extern "bend run" [
    file?: path  # Bend source file
    -p  # Debug and normalization pretty printing
    -O*: string@$BEND_OPTIMIZATIONS  # Enable or disable an optimization
    --io  # Run with IO enabled
    -l  # Linear readback (show explicit dups)
    --stats(-s)  # Show runtime stats and rewrite counts
    --warn(-W)*: string@$BEND_WARNINGS  # Show the given warning
    --deny(-D)*: string@$BEND_WARNINGS  # Deny the given warning
    --allow(-A)*: string@$BEND_WARNINGS  # Allow the given warning
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
    --help(-h)  # Print help
]

# Compile the program and run it with the C HVM implementation.
export extern "bend run-c" [
    file?: path  # Bend source file
    -p  # Debug and normalization pretty printing
    -O*: string@$BEND_OPTIMIZATIONS  # Enable or disable an optimization
    --io  # Run with IO enabled
    -l  # Linear readback (show explicit dups)
    --stats(-s)  # Show runtime stats and rewrite counts
    --warn(-W)*: string@$BEND_WARNINGS  # Show the given warning
    --deny(-D)*: string@$BEND_WARNINGS  # Deny the given warning
    --allow(-A)*: string@$BEND_WARNINGS  # Allow the given warning
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
    --help(-h)  # Print help
]

# Compile the program and run it with the CUDA HVM implementation.
export extern "bend run-cu" [
    file?: path  # Bend source file
    -p  # Debug and normalization pretty printing
    -O*: string@$BEND_OPTIMIZATIONS  # Enable or disable an optimization
    --io  # Run with IO enabled
    -l  # Linear readback (show explicit dups)
    --stats(-s)  # Show runtime stats and rewrite counts
    --warn(-W)*: string@$BEND_WARNINGS  # Show the given warning
    --deny(-D)*: string@$BEND_WARNINGS  # Deny the given warning
    --allow(-A)*: string@$BEND_WARNINGS  # Allow the given warning
    --entrypoint(-e): string@none  # Use another entrypoint rather than main or Main
    --verbose(-v)  # Be verbose
    --help(-h)  # Print help
]
