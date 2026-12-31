# Completions for carbonyl (fathyb/carbonyl: src/cli/cli.rs & usage.txt).
# Note: carbonyl's custom parser splits on `=`, so -f/--fps and -z/--zoom only accept `=`-attached floats.

# Chromium-based web browser rendered in the terminal
@example "Open a webpage" "carbonyl <https_example_com>"
@example "Display help" "carbonyl -h"
export extern carbonyl [
    --fps=: float       # Maximum frames per second (default: 60)
    -f=: float          # Maximum frames per second (short attached form)
    --zoom=: float  # Page zoom level in percent (default: 100)
    -z=: float      # Page zoom level in percent (short attached form)
    --bitmap(-b)               # Render text glyphs as bitmaps
    --debug(-d)                # Enable debug logging (CARBONYL_ENV_DEBUG)
    --help(-h)                 # Display help message
    --version(-v)              # Output version number
    ...urls: string            # Target URL or Chromium passthrough arguments
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
