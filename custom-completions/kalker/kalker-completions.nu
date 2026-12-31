# Completions for kalker, written in the completion language.
#
# kalker (https://github.com/PaddiM8/kalker) is a command-line calculator supporting user-defined
# variables, functions, differentiation, integration, and complex numbers. Flags match the exact
# `seahorse` CLI definition in `cli/src/main.rs`.

const KALKER_ANGLE_UNITS = {
    rad: "Radians (default unless ANGLE_UNIT=deg)"
    deg: "Degrees"
}

# Print help or version information and exit.
export extern kalker [
    (
        --help(-h)      # Show help information
        | --version(-v) # Show version information
    )
]

# Launch the kalker interactive REPL or evaluate mathematical expressions directly.
export extern kalker [
    --input-file(-i): path                      # Load a file with predefined variables and functions
    --precision(-p): int                        # Specify floating-point bit precision (default 1024)
    --eng                                       # Format scientific notation using engineering exponents
    --angle-unit(-a): string@$KALKER_ANGLE_UNITS # Angle unit for trigonometric functions (`rad` or `deg`)
    --max-recursion-depth: int                  # Maximum allowed function recursion depth
    --no-leading-eq                             # Omit leading `=` or `≈` before results
    --raw(-r)                                   # Print only the raw numeric result
    ...expressions: string                      # Mathematical expressions to evaluate
]
