# Completions for GNU as, the portable assembler, in the completion language.
# Load with `use as-completions.nu *`.

# Help or version instead of assembling.
export extern as [
  (
      --help  # Show the help message and exit
    | --target-help  # Show target-specific options
    | --version  # Print the assembler version and exit
  )
]

# Assemble source files into an object file.
export extern as [
    ...sources: path  # Assembly source files
    --alternate  # Initially turn on alternate macro syntax
    --nocompress-debug-sections  # Do not compress DWARF debug sections
    (
        --execstack  # Require an executable stack for this object
        | --noexecstack  # Do not require an executable stack
    )*
    --elf-stt-common: string@[yes no]  # Generate ELF common symbols with STT_COMMON type
    --sectname-subst  # Enable section name substitution sequences
    (
        --gen-debug(-g)  # Generate debugging information
        | --gstabs  # Generate STABS debugging information
        | --gstabs+  # Generate STABS debugging information with GNU extensions
        | --gdwarf-2  # Generate DWARF2 debugging information
        | --gdwarf-3  # Generate DWARF3 debugging information
        | --gdwarf-4  # Generate DWARF4 debugging information
        | --gdwarf-5  # Generate DWARF5 debugging information
    )?
    --gdwarf-sections  # Generate per-function DWARF line names
    --mri(-M)  # Assemble in MRI compatibility mode
    --reduce-memory-overheads  # Prefer smaller memory use
    --statistics  # Print measured statistics
    --strip-local-absolute  # Strip local absolute symbols
    --traditional-format  # Use the same format as the native assembler
    (
        --no-warn(-W)  # Suppress warnings
        | --warn  # Do not suppress warnings
    )*
    --fatal-warnings  # Treat warnings as errors
    --listing-lhs-width: int@none  # Maximum width of the left-hand side
    --listing-lhs-width2: int@none  # Maximum width of continuation lines
    --listing-rhs-width: int@none  # Maximum width of the source line
    --listing-cont-lines: int@none  # Maximum number of continuation lines
    (
        --32  # Generate 32-bit code
        | --64  # Generate 64-bit code
        | --x32  # Generate x32 code
    )?
    --output(-o): path  # Write the object file here
    -f  # Skip whitespace and comment preprocessing
    -I*: directory  # Add a directory to the `.include` search path
    --defsym*: [name: string@none "=" value: string@none]  # Define a symbol: name=value
    --MD: path  # Write make-style dependency information to this file
    -a[=]: path  # Turn on listings (write them to this file)
    --compress-debug-sections[=]: string@[none zlib zlib-gnu zlib-gabi zstd]  # Compress DWARF debug sections
]
