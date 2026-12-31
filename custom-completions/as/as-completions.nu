# Completions for GNU as (binutils gas), the portable assembler, in the completion language.
# Load with `use as-completions.nu *`.
#
# as reads its long options with getopt_long_only, so `-version` is `--version`; they are declared
# as `as --help` spells them. The `-m` options and `--x32` are the x86 target's, and the options
# marked ELF or PE exist only for those object formats.

# --- Sources --------------------------------------------------------------------------------------

const AS_LISTING_FLAGS = {
    c: "Omit false conditionals"
    d: "Omit debugging directives"
    g: "Include general information"
    h: "Include high-level source"
    i: "Include ginsn and synthesized CFI information"
    l: "Include assembly"
    m: "Include macro expansions"
    n: "Omit forms processing"
    s: "Include symbols"
}

const AS_OPT_LEVELS = {
    "0": "No code optimizations"
    "1": "Optimize encodings"
    "2": "Optimize encodings further"
    s: "Optimize encodings for size"
}

const AS_COMPRESS_DEBUG = {
    none: "Do not compress (default)"
    zlib: "zlib, as SHF_COMPRESSED sections"
    zlib-gnu: "zlib, as legacy .zdebug sections"
    zlib-gabi: "zlib, as SHF_COMPRESSED sections"
    zstd: "Zstandard, as SHF_COMPRESSED sections"
}

# The processors of `-march`, as `as --help` lists them.
const AS_ARCH_CPUS = {
    default: "The default architecture"
    push: "Save the current architecture"
    pop: "Restore the saved architecture"
    generic32: "Generic 32-bit x86"
    generic64: "Generic x86-64"
    i386: "Intel 80386"
    i486: "Intel 80486"
    i586: "Intel Pentium"
    pentium: "Intel Pentium"
    i686: "Intel Pentium Pro"
    pentiumpro: "Intel Pentium Pro"
    pentiumii: "Intel Pentium II"
    pentiumiii: "Intel Pentium III"
    pentium4: "Intel Pentium 4"
    prescott: "Intel Pentium 4 Prescott"
    nocona: "Intel Xeon Nocona"
    core: "Intel Core"
    core2: "Intel Core 2"
    corei7: "Intel Core i7"
    iamcu: "Intel MCU"
    k6: "AMD K6"
    k6_2: "AMD K6-2"
    athlon: "AMD Athlon"
    opteron: "AMD Opteron"
    k8: "AMD K8"
    amdfam10: "AMD Family 10h"
    bdver1: "AMD Bulldozer"
    bdver2: "AMD Piledriver"
    bdver3: "AMD Steamroller"
    bdver4: "AMD Excavator"
    znver1: "AMD Zen"
    znver2: "AMD Zen 2"
    znver3: "AMD Zen 3"
    znver4: "AMD Zen 4"
    znver5: "AMD Zen 5"
    znver6: "AMD Zen 6"
    btver1: "AMD Bobcat"
    btver2: "AMD Jaguar"
}

# The processors of `-mtune`.
const AS_TUNE_CPUS = [
    generic32 generic64 i8086 i186 i286 i386 i486 i586 pentium i686 pentiumpro pentiumii
    pentiumiii pentium4 prescott nocona core core2 corei7 iamcu k6 k6_2 athlon opteron k8 amdfam10
    bdver1 bdver2 bdver3 bdver4 znver1 znver2 znver3 znver4 znver5 znver6 btver1 btver2
]

# The extensions of `-march`, each of which may be prefixed with `no`.
const AS_ARCH_EXTS = [
    "8087" "287" "387" "687" cmov fxsr mmx sse sse2 sse3 sse4a ssse3 "sse4.1" "sse4.2" sse4 avx
    avx2 avx512f avx512cd avx512er avx512pf avx512dq avx512bw avx512vl monitor vmx vmfunc smx xsave
    xsaveopt xsavec xsaves aes pclmul fsgsbase rdrnd f16c bmi2 fma fma4 xop lwp movbe cx16
    lahf_sahf ept lzcnt popcnt hle rtm tsx invpcid clflush nop syscall rdtscp "3dnow" "3dnowa"
    padlock svme abm bmi tbm adx rdseed prfchw smap mpx sha clflushopt prefetchwt1 se1 clwb
    avx512ifma avx512vbmi avx512_4fmaps avx512_4vnniw avx512_vpopcntdq avx512_vbmi2 avx512_vnni
    avx512_bitalg avx_vnni clzero mwaitx ospke rdpid ptwrite ibt shstk gfni vaes vpclmulqdq
    wbnoinvd pconfig waitpkg cldemote amx_int8 amx_bf16 amx_fp16 amx_complex amx_transpose amx_tf32
    amx_fp8 amx_movrs amx_avx512 amx_tile movdiri movdir64b avx512_bf16 avx512_vp2intersect
    avx512_bmm tdx enqcmd serialize rdpru mcommit sev_es tsxldtrk kl widekl uintr hreset
    avx512_fp16 prefetchi avx_ifma avx_vnni_int8 cmpccxadd wrmsrns msrlist avx_ne_convert rao_int
    rmpquery rmpread fred lkgs avx_vnni_int16 sha512 sm3 sm4 pbndkb "avx10.1" user_msr apx_f
    apx_nci apx_ndd apx_nf apx_nci_ndd_nf "avx10.2" gmism2 gmiccs msr_imm padlockrng2 padlockphe2
    padlockxmodx movrs no87
]

const AS_BRANCH_TYPES = {
    jcc: "Conditional jumps"
    fused: "Fused conditional jumps"
    jmp: "Unconditional jumps"
    call: "Calls"
    ret: "Returns"
    indirect: "Indirect jumps and calls"
}

# `-a[cdghilmns][=file]`: listing sub-options, then the file to list to.
type as-listing = [(flag: string@$AS_LISTING_FLAGS)+ ("=" file: path)?]

# `-march=cpu[+ext…]` or `-march=+ext[+ext…]`; `+noext` turns an extension off.
type as-arch = [
    cpu: string@$AS_ARCH_CPUS
    ("+" ("no")? ext: string@$AS_ARCH_EXTS)*
] | [("+" ("no")? ext: string@$AS_ARCH_EXTS)+]

# `-malign-branch=type[+type…]`
type as-align-branch = [type: string@$AS_BRANCH_TYPES ("+" type: string@$AS_BRANCH_TYPES)*]

# --- as -------------------------------------------------------------------------------------------

# Help or version instead of assembling.
@example "Assemble a file, writing the output to `a.out`" "as <path_to_file_s>"
@example "Assemble the output to a given file" "as <path_to_file_s> -o <path_to_output_file_o>"
@example "Generate output faster by skipping whitespace and comment preprocessing. (Should only be used for trusted compilers)" "as -f <path_to_file_s>"
@example "Include a given path to the list of directories to search for files specified in `.include` directives" "as -I <path_to_directory> <path_to_file_s>"
export extern as [
    (
        --help  # Show the help message and exit
        | --target-help  # Show target-specific options
        | --version  # Print the assembler version and exit
        | --dump-config  # Show how the assembler is configured and exit
    )
]

# Assemble source files into an object file.
export extern as [
    ...sources: path  # Assembly source files (standard input when none)
    -a[=]: path  # Turn on listings (write them to this file)
    -a<flags>: as-listing  # Turn on these listings
    --alternate  # Initially turn on alternate macro syntax
    (
        --compress-debug-sections[=]: string@$AS_COMPRESS_DEBUG  # Compress DWARF debug sections
        | --nocompress-debug-sections  # Do not compress DWARF debug sections
    )*
    -D  # Produce assembler debugging messages
    --debug-prefix-map*: [old: path "=" new: path]  # Map a path prefix in debug information
    --defsym*: [name: string "=" value: string]  # Define a symbol: name=value
    --emulation: string  # Emulate this target configuration
    (
        --execstack  # Require an executable stack for this object (ELF)
        | --noexecstack  # Do not require an executable stack (ELF)
    )*
    --size-check: string@[error warning]  # How to report a bad .size directive (ELF)
    --elf-stt-common: string@[yes no]  # Generate ELF common symbols with STT_COMMON type
    --sectname-subst  # Enable section name substitution sequences (ELF)
    --generate-missing-build-notes: string@[yes no]  # Generate GNU build notes if none are present (ELF)
    --gsframe[=]: string@[yes no]  # Generate SFrame stack trace information (ELF)
    --scfi: string@[experimental]  # Synthesize CFI for hand-written assembly (x86-64 ELF)
    -f  # Skip whitespace and comment preprocessing
    (
        --gen-debug(-g)  # Generate debugging information
        | --gstabs  # Generate STABS debugging information
        | --gstabs+  # Generate STABS debugging information with GNU extensions
        | --gdwarf-2  # Generate DWARF2 debugging information
        | --gdwarf-3  # Generate DWARF3 debugging information
        | --gdwarf-4  # Generate DWARF4 debugging information
        | --gdwarf-5  # Generate DWARF5 debugging information
        | --gcodeview  # Generate CodeView debugging information (PE)
    )?
    --gdwarf-cie-version: int@[1 3 4]  # Version of the DWARF CIEs to generate
    --gdwarf-sections  # Generate per-function section names for DWARF line information
    --hash-size: int  # Ignored
    -I*: directory  # Add a directory to the `.include` search path
    -J  # Do not warn about signed overflow
    -K  # Warn when differences are altered for long displacements
    --keep-locals(-L)  # Keep local symbols (starting with L)
    --mri(-M)  # Assemble in MRI compatibility mode
    --MD: path  # Write make-style dependency information to this file
    --multibyte-handling: string@[allow warn warn-sym-only]  # What to do with multibyte characters
    -nocpp  # Ignored
    -no-pad-sections  # Do not pad the end of sections to their alignment
    --output(-o): path  # Write the object file here (default a.out)
    -R  # Fold the data section into the text section
    --reduce-memory-overheads  # Ignored
    --statistics  # Print measured statistics
    (
        --strip-local-absolute  # Strip local absolute symbols
        | --emit-local-absolute  # Keep local absolute symbols
    )?
    --traditional-format  # Use the same format as the native assembler
    --verbose(-v)  # Print the assembler version and go on
    -V  # Print the assembler version number (ELF)
    (
        --no-warn(-W)  # Suppress warnings
        | --warn  # Do not suppress warnings
    )*
    --fatal-warnings  # Treat warnings as errors
    (
        --no-info  # Suppress information messages
        | --info  # Do not suppress information messages
    )*
    -w  # Ignored
    -X  # Ignored
    -Z  # Generate an object file even after errors
    --listing-lhs-width: int  # Width in words of the listing's data column
    --listing-lhs-width2: int  # Width in words of its continuation lines
    --listing-rhs-width: int  # Width in characters of the listed source lines
    --listing-cont-lines: int  # Maximum continuation lines of the data column
    -Qy  # Ignored (ELF)
    -Qn  # Ignored (ELF)
    -k  # Ignored (ELF)
    -s  # Ignored (ELF)
    -n  # Do not optimize code alignment
    -O  # Optimize code
    -O<level>: string@$AS_OPT_LEVELS  # Optimize code at this level
    -q  # Quieten some warnings
    (
        --32  # Generate 32-bit code
        | --64  # Generate 64-bit code
        | --x32  # Generate x32 code (ELF)
    )?
    --divide  # Ignored
    -march: as-arch  # Generate code for this processor and these extensions
    -mtune: string@$AS_TUNE_CPUS  # Optimize for this processor
    -msse2avx  # Encode SSE instructions with a VEX prefix
    -muse-unaligned-vector-move  # Encode aligned vector moves as unaligned ones
    -msse-check: string@[none error warning]  # Check SSE instructions
    -moperand-check: string@[none error warning]  # Check operand combinations for validity
    -mavxscalar: int@[128 256]  # Vector length of scalar AVX instructions
    -mvexwig: int@[0 1]  # VEX.W of instructions that ignore it
    -mevexlig: int@[128 256 512]  # Vector length of scalar EVEX instructions
    -mevexwig: int@[0 1]  # EVEX.W of instructions that ignore it
    -mevexrcig: string@[rne rd ru rz]  # EVEX.RC of SAE-only instructions
    -mmnemonic: string@[att intel]  # Mnemonics, in AT&T syntax
    -msyntax: string@[att intel]  # Assembly syntax
    -mindex-reg  # Support pseudo index registers
    -mnaked-reg  # Do not require `%` before register names
    -madd-bnd-prefix  # Add a BND prefix to all valid branches
    -mbig-obj  # Generate big object files (PE)
    -mshared  # Disable branch optimization for shared code (ELF)
    -mx86-used-note: string@[no yes]  # Generate x86 used ISA and feature properties (ELF)
    -momit-lock-prefix: string@[no yes]  # Strip all lock prefixes
    -mfence-as-lock-add: string@[no yes]  # Encode lfence, mfence and sfence as lock addl
    -mrelax-relocations: string@[no yes]  # Generate relax relocations
    -mtls-check: string@[no yes]  # Check TLS relocations
    -malign-branch-boundary: int  # Align branches within this byte boundary
    -malign-branch: as-align-branch  # Types of branches to align
    -malign-branch-prefix-size: int  # Prefixes per instruction to align branches with
    -mbranches-within-32B-boundaries  # Align branches within 32-byte boundaries
    -mlfence-after-load: string@[no yes]  # Generate lfence after loads
    -mlfence-before-indirect-branch: string@[none all register memory]  # Generate lfence before indirect near branches
    -mlfence-before-ret: string@[none or not shl yes]  # Generate lfence before ret
    (
        -mamd64  # Accept only the AMD64 ISA (default)
        | -mintel64  # Accept only the Intel64 ISA
    )?
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
