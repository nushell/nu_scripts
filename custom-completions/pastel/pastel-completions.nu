# Completions for `pastel`, a command-line tool to generate, analyze, convert, and manipulate colors.

const pastel_color_modes = {
    "24bit": "Truecolor 24-bit ANSI escape sequences"
    "8bit": "256-color 8-bit ANSI palette approximation"
    off: "Disable ANSI terminal colors"
    auto: "Detect terminal color capability automatically"
}

const pastel_color_pickers = {
    gpick: "Gpick GTK advanced color picker"
    xcolor: "Lightweight X11 color picker"
    wcolor: "Wayland color picker"
    grabc: "X11 window pixel hex grabber"
    colorpicker: "X11 one-shot screen colorpicker"
    chameleon: "Chameleon screen color picker"
    kcolorchooser: "KDE Plasma color chooser dialog"
    zenity: "GNOME Zenity color selection dialog"
    yad: "YAD GTK color dialog"
    hyprpicker: "Hyprland/wlroots Wayland color picker"
    gdbus: "GNOME Shell D-Bus screenshot PickColor method"
    osascript: "macOS native AppleScript color picker"
}

const pastel_colorspaces = {
    Lab: "CIE L*a*b* perceptual color space (default)"
    LCh: "CIE L*C*h cylindrical lightness-chroma-hue space"
    RGB: "Standard sRGB color space"
    HSL: "Cylindrical hue-saturation-lightness space"
    OkLab: "Oklab perceptual uniform color space"
}

const pastel_sort_orders = {
    brightness: "Perceived brightness level"
    luminance: "WCAG relative luminance"
    hue: "HSL hue angle (default)"
    chroma: "CIE LCh chromaticity intensity"
    random: "Uniformly shuffled order"
}

const pastel_random_strategies = {
    vivid: "Random hue with constrained vivid saturation and lightness (default)"
    rgb: "Uniform random sampling across sRGB space"
    gray: "Uniform random neutral gray tone"
    lch_hue: "Random LCh hue with fixed lightness and chroma"
}

const pastel_distance_metrics = {
    CIE76: "Fast Euclidean distance in CIE Lab space (default)"
    CIEDE2000: "Accurate perceptual Delta-E 2000 metric (slower)"
}

const pastel_colorblind_types = {
    prot: "Protanopia red-cone deficiency simulation"
    deuter: "Deuteranopia green-cone deficiency simulation"
    trit: "Tritanopia blue-cone deficiency simulation"
}

const pastel_set_properties = {
    lightness: "CIE Lab L* lightness channel (0..100)"
    hue: "CIE LCh hue angle in degrees (0..360)"
    chroma: "CIE LCh chroma intensity (0..128+)"
    "lab-a": "CIE Lab green-red a* axis"
    "lab-b": "CIE Lab blue-yellow b* axis"
    "oklab-l": "Oklab perceptual lightness L (0.0..1.0)"
    "oklab-a": "Oklab green-red a axis"
    "oklab-b": "Oklab blue-yellow b axis"
    red: "sRGB red channel (0..255)"
    green: "sRGB green channel (0..255)"
    blue: "sRGB blue channel (0..255)"
    "hsl-hue": "HSL hue angle in degrees (0..360)"
    "hsl-saturation": "HSL saturation fraction (0.0..1.0)"
    "hsl-lightness": "HSL lightness fraction (0.0..1.0)"
    alpha: "Alpha opacity fraction (0.0..1.0)"
}

const pastel_format_types = {
    hex: "6-digit CSS hexadecimal string (#rrggbb, default)"
    rgb: "CSS integer RGB function (rgb(R, G, B))"
    "rgb-float": "Normalized float RGB function (rgb(r, g, b))"
    "rgb-r": "sRGB red channel integer (0..255)"
    "rgb-g": "sRGB green channel integer (0..255)"
    "rgb-b": "sRGB blue channel integer (0..255)"
    hsl: "CSS HSL function (hsl(H, S%, L%))"
    "hsl-hue": "HSL hue angle in degrees"
    "hsl-saturation": "HSL saturation percentage"
    "hsl-lightness": "HSL lightness percentage"
    hsv: "HSV color representation (hsv(H, S%, V%))"
    "hsv-hue": "HSV hue angle in degrees"
    "hsv-saturation": "HSV saturation percentage"
    "hsv-value": "HSV value/brightness percentage"
    lch: "CIE LCh representation (LCh(L, C, h))"
    "lch-lightness": "CIE LCh lightness component"
    "lch-chroma": "CIE LCh chroma component"
    "lch-hue": "CIE LCh hue angle in degrees"
    oklch: "Oklch representation (oklch(L, C, h))"
    "oklch-lightness": "Oklch perceptual lightness component"
    "oklch-chroma": "Oklch chroma component"
    "oklch-hue": "Oklch hue angle in degrees"
    lab: "CIE L*a*b* representation (Lab(L, a, b))"
    "lab-a": "CIE Lab a* component"
    "lab-b": "CIE Lab b* component"
    oklab: "Oklab representation (oklab(L, a, b))"
    "oklab-l": "Oklab L lightness component"
    "oklab-a": "Oklab a component"
    "oklab-b": "Oklab b component"
    luminance: "WCAG relative luminance (0.0..1.0)"
    brightness: "Perceived brightness value"
    "ansi-8bit": "Colored 8-bit ANSI terminal preview sequence"
    "ansi-24bit": "Colored 24-bit truecolor ANSI preview sequence"
    "ansi-8bit-value": "256-color ANSI palette index code (0..255)"
    "ansi-8bit-escapecode": "Raw 8-bit ANSI foreground escape code"
    "ansi-24bit-escapecode": "Raw 24-bit ANSI foreground escape code"
    cmyk: "Device CMYK representation (cmyk(C%, M%, Y%, K%))"
    name: "Closest matching CSS named color"
}

const pastel_named_colors = {
    "-": "Read a color specification from standard input"
    pick: "Interactively pick a color from the screen"
    aliceblue: "CSS named color (#f0f8ff, rgb(240, 248, 255))"
    antiquewhite: "CSS named color (#faebd7, rgb(250, 235, 215))"
    aqua: "CSS named color (#00ffff, rgb(0, 255, 255))"
    aquamarine: "CSS named color (#7fffd4, rgb(127, 255, 212))"
    azure: "CSS named color (#f0ffff, rgb(240, 255, 255))"
    beige: "CSS named color (#f5f5dc, rgb(245, 245, 220))"
    bisque: "CSS named color (#ffe4c4, rgb(255, 228, 196))"
    black: "CSS named color (#000000, rgb(0, 0, 0))"
    blanchedalmond: "CSS named color (#ffebcd, rgb(255, 235, 205))"
    blue: "CSS named color (#0000ff, rgb(0, 0, 255))"
    blueviolet: "CSS named color (#8a2be2, rgb(138, 43, 226))"
    brown: "CSS named color (#a52a2a, rgb(165, 42, 42))"
    burlywood: "CSS named color (#deb887, rgb(222, 184, 135))"
    cadetblue: "CSS named color (#5f9ea0, rgb(95, 158, 160))"
    chartreuse: "CSS named color (#7fff00, rgb(127, 255, 0))"
    chocolate: "CSS named color (#d2691e, rgb(210, 105, 30))"
    coral: "CSS named color (#ff7f50, rgb(255, 127, 80))"
    cornflowerblue: "CSS named color (#6495ed, rgb(100, 149, 237))"
    cornsilk: "CSS named color (#fff8dc, rgb(255, 248, 220))"
    crimson: "CSS named color (#dc143c, rgb(220, 20, 60))"
    cyan: "CSS named color (#00ffff, rgb(0, 255, 255))"
    darkblue: "CSS named color (#00008b, rgb(0, 0, 139))"
    darkcyan: "CSS named color (#008b8b, rgb(0, 139, 139))"
    darkgoldenrod: "CSS named color (#b8860b, rgb(184, 134, 11))"
    darkgray: "CSS named color (#a9a9a9, rgb(169, 169, 169))"
    darkgreen: "CSS named color (#006400, rgb(0, 100, 0))"
    darkgrey: "CSS named color (#a9a9a9, rgb(169, 169, 169))"
    darkkhaki: "CSS named color (#bdb76b, rgb(189, 183, 107))"
    darkmagenta: "CSS named color (#8b008b, rgb(139, 0, 139))"
    darkolivegreen: "CSS named color (#556b2f, rgb(85, 107, 47))"
    darkorange: "CSS named color (#ff8c00, rgb(255, 140, 0))"
    darkorchid: "CSS named color (#9932cc, rgb(153, 50, 204))"
    darkred: "CSS named color (#8b0000, rgb(139, 0, 0))"
    darksalmon: "CSS named color (#e9967a, rgb(233, 150, 122))"
    darkseagreen: "CSS named color (#8fbc8f, rgb(143, 188, 143))"
    darkslateblue: "CSS named color (#483d8b, rgb(72, 61, 139))"
    darkslategray: "CSS named color (#2f4f4f, rgb(47, 79, 79))"
    darkslategrey: "CSS named color (#2f4f4f, rgb(47, 79, 79))"
    darkturquoise: "CSS named color (#00ced1, rgb(0, 206, 209))"
    darkviolet: "CSS named color (#9400d3, rgb(148, 0, 211))"
    deeppink: "CSS named color (#ff1493, rgb(255, 20, 147))"
    deepskyblue: "CSS named color (#00bfff, rgb(0, 191, 255))"
    dimgray: "CSS named color (#696969, rgb(105, 105, 105))"
    dimgrey: "CSS named color (#696969, rgb(105, 105, 105))"
    dodgerblue: "CSS named color (#1e90ff, rgb(30, 144, 255))"
    firebrick: "CSS named color (#b22222, rgb(178, 34, 34))"
    floralwhite: "CSS named color (#fffaf0, rgb(255, 250, 240))"
    forestgreen: "CSS named color (#228b22, rgb(34, 139, 34))"
    fuchsia: "CSS named color (#ff00ff, rgb(255, 0, 255))"
    gainsboro: "CSS named color (#dcdcdc, rgb(220, 220, 220))"
    ghostwhite: "CSS named color (#f8f8ff, rgb(248, 248, 255))"
    gold: "CSS named color (#ffd700, rgb(255, 215, 0))"
    goldenrod: "CSS named color (#daa520, rgb(218, 165, 32))"
    gray: "CSS named color (#808080, rgb(128, 128, 128))"
    green: "CSS named color (#008000, rgb(0, 128, 0))"
    greenyellow: "CSS named color (#adff2f, rgb(173, 255, 47))"
    grey: "CSS named color (#808080, rgb(128, 128, 128))"
    honeydew: "CSS named color (#f0fff0, rgb(240, 255, 240))"
    hotpink: "CSS named color (#ff69b4, rgb(255, 105, 180))"
    indianred: "CSS named color (#cd5c5c, rgb(205, 92, 92))"
    indigo: "CSS named color (#4b0082, rgb(75, 0, 130))"
    ivory: "CSS named color (#fffff0, rgb(255, 255, 240))"
    khaki: "CSS named color (#f0e68c, rgb(240, 230, 140))"
    lavender: "CSS named color (#e6e6fa, rgb(230, 230, 250))"
    lavenderblush: "CSS named color (#fff0f5, rgb(255, 240, 245))"
    lawngreen: "CSS named color (#7cfc00, rgb(124, 252, 0))"
    lemonchiffon: "CSS named color (#fffacd, rgb(255, 250, 205))"
    lightblue: "CSS named color (#add8e6, rgb(173, 216, 230))"
    lightcoral: "CSS named color (#f08080, rgb(240, 128, 128))"
    lightcyan: "CSS named color (#e0ffff, rgb(224, 255, 255))"
    lightgoldenrodyellow: "CSS named color (#fafad2, rgb(250, 250, 210))"
    lightgray: "CSS named color (#d3d3d3, rgb(211, 211, 211))"
    lightgreen: "CSS named color (#90ee90, rgb(144, 238, 144))"
    lightgrey: "CSS named color (#d3d3d3, rgb(211, 211, 211))"
    lightpink: "CSS named color (#ffb6c1, rgb(255, 182, 193))"
    lightsalmon: "CSS named color (#ffa07a, rgb(255, 160, 122))"
    lightseagreen: "CSS named color (#20b2aa, rgb(32, 178, 170))"
    lightskyblue: "CSS named color (#87cefa, rgb(135, 206, 250))"
    lightslategray: "CSS named color (#778899, rgb(119, 136, 153))"
    lightslategrey: "CSS named color (#778899, rgb(119, 136, 153))"
    lightsteelblue: "CSS named color (#b0c4de, rgb(176, 196, 222))"
    lightyellow: "CSS named color (#ffffe0, rgb(255, 255, 224))"
    lime: "CSS named color (#00ff00, rgb(0, 255, 0))"
    limegreen: "CSS named color (#32cd32, rgb(50, 205, 50))"
    linen: "CSS named color (#faf0e6, rgb(250, 240, 230))"
    magenta: "CSS named color (#ff00ff, rgb(255, 0, 255))"
    maroon: "CSS named color (#800000, rgb(128, 0, 0))"
    mediumaquamarine: "CSS named color (#66cdaa, rgb(102, 205, 170))"
    mediumblue: "CSS named color (#0000cd, rgb(0, 0, 205))"
    mediumorchid: "CSS named color (#ba55d3, rgb(186, 85, 211))"
    mediumpurple: "CSS named color (#9370db, rgb(147, 112, 219))"
    mediumseagreen: "CSS named color (#3cb371, rgb(60, 179, 113))"
    mediumslateblue: "CSS named color (#7b68ee, rgb(123, 104, 238))"
    mediumspringgreen: "CSS named color (#00fa9a, rgb(0, 250, 154))"
    mediumturquoise: "CSS named color (#48d1cc, rgb(72, 209, 204))"
    mediumvioletred: "CSS named color (#c71585, rgb(199, 21, 133))"
    midnightblue: "CSS named color (#191970, rgb(25, 25, 112))"
    mintcream: "CSS named color (#f5fffa, rgb(245, 255, 250))"
    mistyrose: "CSS named color (#ffe4e1, rgb(255, 228, 225))"
    moccasin: "CSS named color (#ffe4b5, rgb(255, 228, 181))"
    navajowhite: "CSS named color (#ffdead, rgb(255, 222, 173))"
    navy: "CSS named color (#000080, rgb(0, 0, 128))"
    oldlace: "CSS named color (#fdf5e6, rgb(253, 245, 230))"
    olive: "CSS named color (#808000, rgb(128, 128, 0))"
    olivedrab: "CSS named color (#6b8e23, rgb(107, 142, 35))"
    orange: "CSS named color (#ffa500, rgb(255, 165, 0))"
    orangered: "CSS named color (#ff4500, rgb(255, 69, 0))"
    orchid: "CSS named color (#da70d6, rgb(218, 112, 214))"
    palegoldenrod: "CSS named color (#eee8aa, rgb(238, 232, 170))"
    palegreen: "CSS named color (#98fb98, rgb(152, 251, 152))"
    paleturquoise: "CSS named color (#afeeee, rgb(175, 238, 238))"
    palevioletred: "CSS named color (#db7093, rgb(219, 112, 147))"
    papayawhip: "CSS named color (#ffefd5, rgb(255, 239, 213))"
    peachpuff: "CSS named color (#ffdab9, rgb(255, 218, 185))"
    peru: "CSS named color (#cd853f, rgb(205, 133, 63))"
    pink: "CSS named color (#ffc0cb, rgb(255, 192, 203))"
    plum: "CSS named color (#dda0dd, rgb(221, 160, 221))"
    powderblue: "CSS named color (#b0e0e6, rgb(176, 224, 230))"
    purple: "CSS named color (#800080, rgb(128, 0, 128))"
    rebeccapurple: "CSS named color (#663399, rgb(102, 51, 153))"
    red: "CSS named color (#ff0000, rgb(255, 0, 0))"
    rosybrown: "CSS named color (#bc8f8f, rgb(188, 143, 143))"
    royalblue: "CSS named color (#4169e1, rgb(65, 105, 225))"
    saddlebrown: "CSS named color (#8b4513, rgb(139, 69, 19))"
    salmon: "CSS named color (#fa8072, rgb(250, 128, 114))"
    sandybrown: "CSS named color (#f4a460, rgb(244, 164, 96))"
    seagreen: "CSS named color (#2e8b57, rgb(46, 139, 87))"
    seashell: "CSS named color (#fff5ee, rgb(255, 245, 238))"
    sienna: "CSS named color (#a0522d, rgb(160, 82, 45))"
    silver: "CSS named color (#c0c0c0, rgb(192, 192, 192))"
    skyblue: "CSS named color (#87ceeb, rgb(135, 206, 235))"
    slateblue: "CSS named color (#6a5acd, rgb(106, 90, 205))"
    slategray: "CSS named color (#708090, rgb(112, 128, 144))"
    slategrey: "CSS named color (#708090, rgb(112, 128, 144))"
    snow: "CSS named color (#fffafa, rgb(255, 250, 250))"
    springgreen: "CSS named color (#00ff7f, rgb(0, 255, 127))"
    steelblue: "CSS named color (#4682b4, rgb(70, 130, 180))"
    tan: "CSS named color (#d2b48c, rgb(210, 180, 140))"
    teal: "CSS named color (#008080, rgb(0, 128, 128))"
    thistle: "CSS named color (#d8bfd8, rgb(216, 191, 216))"
    tomato: "CSS named color (#ff6347, rgb(255, 99, 71))"
    turquoise: "CSS named color (#40e0d0, rgb(64, 224, 208))"
    violet: "CSS named color (#ee82ee, rgb(238, 130, 238))"
    wheat: "CSS named color (#f5deb3, rgb(245, 222, 179))"
    white: "CSS named color (#ffffff, rgb(255, 255, 255))"
    whitesmoke: "CSS named color (#f5f5f5, rgb(245, 245, 245))"
    yellow: "CSS named color (#ffff00, rgb(255, 255, 0))"
    yellowgreen: "CSS named color (#9acd32, rgb(154, 205, 50))"
}

# CSS named color, 'pick', '-', or any hex/rgb()/hsl()/lab()/oklch() color spec.
type pastel-color = string@$pastel_named_colors | string

# Generate, analyze, convert, and manipulate colors in the terminal.
export extern pastel [
    --color-mode(-m): string@$pastel_color_modes    # Terminal ANSI color mode
    --force-color(-f)                               # Alias for --color-mode=24bit
    --color-picker: string@$pastel_color_pickers    # External screen color picker tool to invoke
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
]

# Display detailed information about one or more colors.
@example "Show and analyze colors on the terminal" 'pastel color "<rgb_255_50_127>"'
export extern "pastel color(colour take show display)" [
    --help(-h)                                      # Print help for color
    ...color: pastel-color                          # Colors to inspect (reads stdin if omitted)
]

# Show a list of all available CSS color names.
export extern "pastel list" [
    --sort(-s): string@$pastel_sort_orders          # Property to sort named colors by (default: hue)
    --help(-h)                                      # Print help for list
]

# Generate a list of random colors.
export extern "pastel random" [
    --strategy(-s): string@$pastel_random_strategies # Random color sampling strategy (default: vivid)
    --number(-n): int                               # Number of colors to generate (default: 10)
    --help(-h)                                      # Print help for random
]

# Generate a set of visually distinct colors by maximizing perceptual distance.
@example "Generate a set of `n` visually distinct colors" "pastel distinct <n>"
export extern "pastel distinct" [
    --metric(-m): string@$pastel_distance_metrics   # Perceptual color distance metric (default: CIE76)
    --print-minimal-distance                        # Only print the optimized minimal pairwise distance
    --verbose(-v)                                   # Print simulated annealing progress to stderr
    --help(-h)                                      # Print help for distinct
    number?: int                                    # Number of distinct colors in the set (default: 10)
    ...color: pastel-color                          # Fixed seed colors to include in the set
]

# Sort colors by brightness, luminance, hue, chroma, or randomly.
export extern "pastel sort-by(sort)" [
    --reverse(-r)                                   # Reverse the sort order
    --unique(-u)                                    # Drop duplicate colors with identical RGB values
    --help(-h)                                      # Print help for sort-by
    sort_order?: string@$pastel_sort_orders         # Property to sort colors by (default: hue)
    ...color: pastel-color                          # Colors to sort (reads stdin if omitted)
]

# Interactively pick colors from the screen using an external color picker.
export extern "pastel pick" [
    --help(-h)                                      # Print help for pick
    count?: int                                     # Number of colors to pick (default: 1)
]

# Convert colors to a target string or numeric format.
@example "Convert colors from one format to another" "pastel format <hsl> <ff8000>"
export extern "pastel format" [
    --help(-h)                                      # Print help for format
    type?: string@$pastel_format_types              # Target output format (default: hex)
    ...color: pastel-color                          # Colors to format (reads stdin if omitted)
]

# Print colored and styled text using ANSI escape sequences.
export extern "pastel paint" [
    --on(-o): pastel-color                          # Background color specification
    --bold(-b)                                      # Print text in bold weight
    --italic(-i)                                    # Print text in italic style
    --underline(-u)                                 # Draw an underline below the text
    --no-newline(-n)                                # Do not append a trailing newline
    --help(-h)                                      # Print help for paint
    color: pastel-color                             # Foreground text color ('-' for stdin)
    ...text: string                                 # Text words to print (reads stdin if omitted)
]

# Generate an interpolated color gradient across two or more color stops.
export extern "pastel gradient" [
    --number(-n): int                               # Number of gradient steps to generate (default: 10)
    --colorspace(-s): string@$pastel_colorspaces    # Interpolation color space (default: Lab)
    --help(-h)                                      # Print help for gradient
    color: pastel-color                             # First gradient color stop
    ...colors: pastel-color                         # Remaining gradient color stops
]

# Mix colors with a base color in a chosen perceptual or RGB colorspace.
export extern "pastel mix" [
    --colorspace(-s): string@$pastel_colorspaces    # Mixing color space (default: Lab)
    --fraction(-f): number                          # Fraction of base color to mix in (0.0..1.0)
    --help(-h)                                      # Print help for mix
    base: pastel-color                              # Base color to mix against
    ...color: pastel-color                          # Target colors to mix (reads stdin if omitted)
]

# Simulate how colors appear under protanopia, deuteranopia, or tritanopia.
export extern "pastel colorblind" [
    --help(-h)                                      # Print help for colorblind
    type: string@$pastel_colorblind_types           # Colorblindness profile (prot, deuter, trit)
    ...color: pastel-color                          # Colors to simulate (reads stdin if omitted)
]

# Set a specific channel or perceptual property of a color to a numeric value.
export extern "pastel set" [
    --help(-h)                                      # Print help for set
    property: string@$pastel_set_properties         # Color channel or perceptual property to modify
    new_value: number                               # New numerical value for the property
    ...color: pastel-color                          # Colors to modify (reads stdin if omitted)
]

# Increase HSL color saturation by a specified amount.
export extern "pastel saturate" [
    --help(-h)                                      # Print help for saturate
    amount: number                                  # Saturation delta to add (0.0..1.0)
    ...color: pastel-color                          # Colors to saturate (reads stdin if omitted)
]

# Decrease HSL color saturation by a specified amount.
export extern "pastel desaturate" [
    --help(-h)                                      # Print help for desaturate
    amount: number                                  # Saturation delta to subtract (0.0..1.0)
    ...color: pastel-color                          # Colors to desaturate (reads stdin if omitted)
]

# Lighten colors by adding to the HSL lightness channel.
export extern "pastel lighten" [
    --help(-h)                                      # Print help for lighten
    amount: number                                  # Lightness delta to add (0.0..1.0)
    ...color: pastel-color                          # Colors to lighten (reads stdin if omitted)
]

# Darken colors by subtracting from the HSL lightness channel.
export extern "pastel darken" [
    --help(-h)                                      # Print help for darken
    amount: number                                  # Lightness delta to subtract (0.0..1.0)
    ...color: pastel-color                          # Colors to darken (reads stdin if omitted)
]

# Rotate the HSL hue channel of colors by a degree angle.
export extern "pastel rotate" [
    --help(-h)                                      # Print help for rotate
    degrees: number                                 # Hue rotation angle in degrees (can be negative)
    ...color: pastel-color                          # Colors to rotate (reads stdin if omitted)
]

# Compute the complementary color (180-degree hue rotation).
export extern "pastel complement" [
    --help(-h)                                      # Print help for complement
    ...color: pastel-color                          # Colors to complement (reads stdin if omitted)
]

# Create a neutral gray color from a lightness value.
export extern "pastel gray" [
    --help(-h)                                      # Print help for gray
    lightness: number                               # Gray lightness fraction (0.0..1.0)
]

# Completely desaturate colors while preserving WCAG relative luminance.
export extern "pastel to-gray" [
    --help(-h)                                      # Print help for to-gray
    ...color: pastel-color                          # Colors to convert to gray (reads stdin if omitted)
]

# Pick a readable black or white foreground text color for a background color.
export extern "pastel textcolor" [
    --help(-h)                                      # Print help for textcolor
    ...color: pastel-color                          # Background colors to evaluate (reads stdin if omitted)
]

# Check whether your terminal emulator supports 24-bit truecolor output.
export extern "pastel colorcheck" [
    --help(-h)                                      # Print help for colorcheck
]

# Print help information for pastel or a subcommand.
export extern "pastel help" [
    ...subcommand: string                           # Subcommand name to inspect
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
