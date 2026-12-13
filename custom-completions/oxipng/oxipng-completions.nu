# Completions for `oxipng`, a multithreaded lossless PNG and APNG compression optimizer.

const oxipng_opt_levels = {
    "0": "Fastest (--zc 5 -f 0,5 --fast)"
    "1": "Fast compression (--zc 10 -f 0,7 --fast)"
    "2": "Default balanced preset (--zc 11 -f 0,1,6,7 --fast)"
    "3": "Thorough preset (--zc 11 -f 0,1,6,7,8,9 --fast --brute-level 1 --brute-lines 3)"
    "4": "High compression (--zc 12 -f 0,1,6,7,8,9 --fast --brute-level 1 --brute-lines 4)"
    "5": "Slow high compression (--zc 12 -f 0,1,6,7,8,9 --brute-level 1 --brute-lines 8)"
    "6": "Exhaustive preset (--zc 12 -f 0-9 --brute-level 5 --brute-lines 8)"
    max: "Stable alias for the maximum optimization preset"
}

const oxipng_interlace_modes = {
    off: "Remove interlacing from all processed images (default)"
    on: "Apply Adam7 interlacing to all processed images"
    keep: "Keep the existing interlacing mode of each image"
    "0": "Alias for off (remove interlacing)"
    "1": "Alias for on (apply Adam7 interlacing)"
}

const oxipng_strip_modes = {
    safe: "Strip non-critical chunks except display-affecting chunks"
    all: "Strip all non-critical chunks (converts APNG to static PNG)"
}

const oxipng_keep_presets = {
    display: "Retain chunks that affect image display (same as --strip safe)"
}

const oxipng_png_chunks = {
    acTL: "APNG animation control chunk"
    bKGD: "Default background color chunk"
    cHRM: "Primary chromaticities and white point chunk"
    cICP: "Coding-independent code points (HDR/color space) chunk"
    caBX: "C2PA content credentials chunk"
    dSIG: "Digital signature chunk"
    eXIf: "Exif camera and image metadata chunk"
    fcTL: "APNG frame control chunk"
    fdAT: "APNG frame data chunk"
    gAMA: "Image gamma transfer chunk"
    hIST: "Palette histogram chunk"
    iCCP: "Embedded ICC color profile chunk"
    iDOT: "Apple parallel decoding division chunk"
    iTXt: "International UTF-8 text metadata chunk"
    pHYs: "Physical pixel dimensions and aspect ratio chunk"
    sBIT: "Significant bits per sample chunk"
    sPLT: "Suggested reduced palette chunk"
    sRGB: "Standard sRGB color space rendering intent chunk"
    sTER: "Stereoscopic image indicator chunk"
    tEXt: "ISO/IEC 8859-1 key-value text metadata chunk"
    tIME: "Image last-modification timestamp chunk"
    vpAg: "ImageMagick virtual page canvas chunk"
    zTXt: "Compressed Latin-1 text metadata chunk"
}

const oxipng_filters = {
    "0": "None delta filter (recommended in all trials)"
    "1": "Sub horizontal pixel delta filter"
    "2": "Up vertical scanline delta filter"
    "3": "Average horizontal/vertical delta filter"
    "4": "Paeth linear predictor delta filter"
    "5": "MinSum minimum sum of absolute differences heuristic"
    "6": "Entropy smallest Shannon entropy heuristic"
    "7": "Bigrams lowest distinct bigram count heuristic"
    "8": "BigEnt smallest bigram Shannon entropy heuristic"
    "9": "Brute smallest compressed size per line block (slow)"
}

const oxipng_zc_levels = {
    "0": "Uncompressed Deflate store mode"
    "1": "libdeflate level 1 (fastest compression)"
    "2": "libdeflate level 2"
    "3": "libdeflate level 3"
    "4": "libdeflate level 4"
    "5": "libdeflate level 5 (used by -o 0)"
    "6": "libdeflate level 6 (standard default)"
    "7": "libdeflate level 7"
    "8": "libdeflate level 8"
    "9": "libdeflate level 9"
    "10": "libdeflate level 10 (used by -o 1)"
    "11": "libdeflate level 11 (used by -o 2 and -o 3)"
    "12": "libdeflate level 12 (maximum libdeflate ratio)"
}

const oxipng_brute_levels = {
    "1": "libdeflate level 1 for Brute filter trials (sane default)"
    "2": "libdeflate level 2 for Brute filter trials"
    "3": "libdeflate level 3 for Brute filter trials"
    "4": "libdeflate level 4 for Brute filter trials"
    "5": "libdeflate level 5 for Brute filter trials (used by -o 6)"
    "6": "libdeflate level 6 for Brute filter trials"
    "7": "libdeflate level 7 for Brute filter trials"
    "8": "libdeflate level 8 for Brute filter trials"
    "9": "libdeflate level 9 for Brute filter trials"
    "10": "libdeflate level 10 for Brute filter trials"
    "11": "libdeflate level 11 for Brute filter trials"
    "12": "libdeflate level 12 for Brute filter trials"
}

const oxipng_stdin = {
    "-": "Read PNG data from standard input"
}

type oxipng-filter-spec = [start: string@$oxipng_filters "-" end: string@$oxipng_filters] | list<string@$oxipng_filters>

# Multithreaded lossless PNG and APNG compression optimizer.
@example "Compress a PNG file (overwrites the file by default)" "oxipng <path_to_file_png>"
@example "Compress a PNG file and save the output to a new file" "oxipng --out <path_to_output_png> <path_to_file_png>"
@example "Compress all PNG files in the current directory using multiple threads" 'oxipng "*.png"'
@example "Compress a file with a set optimization level (default is 2)" "oxipng -o <0_1_2_3_4_5_6_max> <path_to_file_png>"
@example "Set the PNG interlacing type (`off` removes interlacing, `on` applies Adam7 interlacing, `keep` preserves existing interlacing; default is `off`)" "oxipng -i <off_on_keep> <path_to_file_png>"
@example "Perform additional optimization on images with an alpha channel" "oxipng -a <path_to_file_png>"
@example "Use the much slower but stronger Zopfli compressor with max optimization" "oxipng -z -o max <path_to_file_png>"
@example "Strip all non-critical metadata chunks" "oxipng --strip all <path_to_file_png>"
export extern oxipng [
    (
        --version(-V)                               # Print version information and exit
        | --help(-h)                                # Print help information and exit
    )
]

# Multithreaded lossless PNG and APNG compression optimizer.
@at-most-one [--verbose --quiet]
@at-most-one [--json --stdout]
@at-most-one [--zc --zopfli -Z]
@requires [--zi --ziwi] [--zopfli -Z]
export extern oxipng [
    --opt(-o): string@$oxipng_opt_levels            # Optimization level preset (0-6 or max)
    --recursive(-r)                                 # Traverse input directories for .png/.apng files
    (
        --dir: directory                            # Write optimized output files into directory
        | --out: path                               # Write optimized output to a specific file path
        | --stdout                                  # Write optimized PNG bytes to standard output
    )?
    --preserve(-p)                                  # Preserve file permissions and timestamps
    --dry-run(-d)                                   # Do not write files, only report savings
    (
        -s                                          # Strip safely-removable chunks (same as --strip safe)
        | --strip: string@$oxipng_strip_modes | list<string@$oxipng_png_chunks | string>  # Strip metadata preset (safe, all) or chunk list
        | --keep: list<string@$oxipng_keep_presets | string@$oxipng_png_chunks | string>  # Strip all metadata except listed chunks or display
    )?
    --alpha(-a)                                     # Optimize color values of fully transparent pixels
    --interlace(-i): string@$oxipng_interlace_modes # Set PNG Adam7 interlacing mode (off, on, keep)
    --scale16                                       # Forcibly scale 16-bit channels down to 8-bit (lossy)
    --verbose(-v)*                                  # Show per-file details (repeat for debug/trace)
    --quiet(-q)                                     # Suppress all output messages
    --json(-j)                                      # Format optimization summary results as JSON
    --filters(-f): oxipng-filter-spec               # Comma list or range of PNG filter trials (0-9)
    --fast                                          # Use fast filter evaluation before main trial
    --zc: string@$oxipng_zc_levels                  # libdeflate compression level for main trials (0-12)
    --nb                                            # Do not perform bit depth reduction
    --nc                                            # Do not perform color type reduction
    --np                                            # Do not perform palette reduction
    --ng                                            # Do not change to or from grayscale
    --nx                                            # Disable all reductions and default deinterlacing
    --nz                                            # Do not recompress IDAT unless reductions occur
    --fix                                           # Ignore PNG chunk CRC checksum errors on input
    --force                                         # Write output even when larger than the input
    (
        --zopfli(-z)                                # Use slower, stronger Zopfli Deflate compressor
        | -Z                                        # Legacy alias for --zopfli
    )?
    --zi: int                                       # Number of Zopfli iterations (default: 15)
    --ziwi: int                                     # Stop Zopfli after N non-improving iterations
    --brute-level: string@$oxipng_brute_levels      # libdeflate level for Brute filter strategy (1-12)
    --brute-lines: int                              # Scanlines compressed together in Brute filter
    --timeout: int                                  # Maximum optimization time per file in seconds
    --max-raw-size: string                          # Skip images exceeding decompressed byte limit
    --threads(-t): int                              # Number of worker threads to use
    --sequential                                    # Process multiple input files sequentially
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
    png_file: string@$oxipng_stdin | path           # PNG file or directory to optimize ('-' for stdin)
    ...png_files: path                              # Additional PNG files or directories to optimize
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
