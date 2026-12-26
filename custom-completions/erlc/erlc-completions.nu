# Completions for erlc, the Erlang/OTP compiler front-end.
#
# Modeled directly from OTP erts/etc/common/erlc.c, erts/doc/references/erlc_cmd.md,
# lib/stdlib/src/erl_compile.erl, and lib/compiler/src/compile.erl.

const ERLC_OUTPUT_TYPES = {
    beam: "BEAM bytecode object file (.beam)"
    S: "BEAM assembly listing (.S)"
    P: "Preprocessed Erlang source listing (.P)"
    E: "Expanded Erlang source listing (.E)"
    core: "Core Erlang intermediate representation (.core)"
    abstr: "Erlang Abstract Format terms (.abstr)"
    asm: "BEAM assembler output"
    erl: "Generated Erlang source (.erl, e.g. Yecc/ASN.1)"
    hrl: "Generated Erlang header (.hrl, e.g. SNMP MIB)"
    bin: "Compiled SNMP MIB binary (.bin)"
    boot: "OTP boot script (.boot, from .rel/.script)"
    jam: "Legacy JAM bytecode target"
    old: "Legacy BEAM bytecode format"
}

const ERL_FEATURES = {
    all: "All configurable OTP language features"
    maybe_expr: "EEP-49 value-based error handling (maybe ... end)"
    comprehension_term: "EEP-65 map and tuple comprehensions"
}

# Preprocessor macro definition NAME or NAME=VALUE.
type erlc-macro-def = [name: string ("=" val: text)?]

# Primary erlc command-line, dependency, code-path, and feature flags.
type erlc-dash-flags = (
    -I*: directory                                                          # Search directory for -include header files
    -o: directory | path                                                    # Output directory or target output filename
    -D*: erlc-macro-def                                                     # Define preprocessor macro (NAME or NAME=Term)
    -Wall                                                                   # Enable all compiler warnings (level 999)
    -Werror                                                                 # Treat all compiler warnings as fatal errors
    -W0                                                                     # Disable compiler warnings
    -W                                                                      # Enable standard warnings (same as -W1)
    "-W<level>"*: int                                                       # Set numeric compiler warning verbosity level
    -v                                                                      # Enable verbose compiler output
    -d*                                                                     # Enable debugging of erlc front-end itself
    -b: string@$ERLC_OUTPUT_TYPES | string                                  # Specify output file type without leading dot
    -O                                                                      # Enable default compiler optimizations
    "-O<level>": int                                                        # Set compiler optimization level
    -E                                                                      # Produce listing after source transformations (.E)
    -P                                                                      # Produce listing after preprocessing (.P)
    -S                                                                      # Produce BEAM assembly code listing (.S)
    -pa*: directory                                                         # Prepend directory to compiler Erlang code path
    -pa<dir>*: directory                                                    # Prepend directory to compiler Erlang code path
    -pz*: directory                                                         # Append directory to compiler Erlang code path
    -pz<dir>*: directory                                                    # Append directory to compiler Erlang code path
    -smp                                                                    # Run compiler emulator with SMP enabled
    (
        -server                                                             # Use persistent background erlc compile server
        | -no-server                                                        # Do not use the erlc compile server
    )?
    -M                                                                      # Write Makefile header dependency rule to stdout
    -MD                                                                     # Write Makefile dependencies to <File>.Pbeam
    -MMD                                                                    # Generate dependencies as a compilation side-effect
    -MF: path                                                               # Write Makefile header dependency rule to file
    -MF<file>: path                                                         # Write Makefile header dependency rule to file
    -MT: string                                                             # Override target rule name emitted by -M/-MF
    -MT<target>: string                                                     # Override target rule name emitted by -M/-MF
    -MQ: string                                                             # Like -MT, quoting characters special to make(1)
    -MQ<target>: string                                                     # Like -MT, quoting characters special to make(1)
    -MP                                                                     # Add a phony Makefile target for each dependency
    -MG                                                                     # Treat missing headers as generated dependencies
    -enable-feature*: string@$ERL_FEATURES | string                         # Enable an OTP feature during compilation
    -disable-feature*: string@$ERL_FEATURES | string                        # Disable a non-permanent OTP feature
)

# Erlang compiler +term switches for debug info, optimizations, and outputs.
type erlc-plus-flags = (
    +debug_info*                                                            # Include Erlang Abstract Format in Dbgi chunk
    +beam_debug_info*                                                       # Emit unoptimized BEAM debug info for debugger
    +encrypt_debug_info*                                                    # Encrypt debug_info using ~/.erlang.crypt key
    +deterministic*                                                         # Omit build paths and options for reproducible BEAM
    +absolute_source*                                                       # Record absolute source file path in compile_info
    +export_all*                                                            # Export all functions defined in the module
    +compressed*                                                            # Gzip-compress generated BEAM bytecode file
    +slim*                                                                  # Omit source path from compile_info chunk
    +no_docs*                                                               # Omit EEP-48 Docs chunk from compiled BEAM file
    +brief*                                                                 # Restrict diagnostics to a single output line
    +basic_validation*                                                      # Fast syntax/lint validation without codegen
    +strong_validation*                                                     # Full optimization-pass validation without codegen
    +binary*                                                                # Keep compiled object in memory without writing
    +bin_opt_info*                                                          # Emit binary matching optimization diagnostics
    +recv_opt_info*                                                         # Emit selective receive optimization diagnostics
    +inline*                                                                # Enable intra-module function inlining
    +inline_list_funcs*                                                     # Inline standard lists:* higher-order functions
    +no_inline*                                                             # Disable function inlining
    +line_coverage*                                                         # Instrument compiled code with executable_line ops
    +force_line_counters*                                                   # Force line_counters mode when loading module
    +strip_types*                                                           # Strip Type chunk from generated BEAM file
    +diffable*                                                              # Emit diff-friendly BEAM assembly labels
    +time*                                                                  # Print execution time and memory of compiler passes
    +report*                                                                # Print both errors and warnings as they occur
    +report_errors*                                                         # Print compilation errors as they occur
    +report_warnings*                                                       # Print compilation warnings as they occur
    +return*                                                                # Return errors and warnings tuples
    +return_errors*                                                         # Return error list tuple on failure
    +return_warnings*                                                       # Include warning list in return tuple
    +warnings_as_errors*                                                    # Treat all compiler warnings as errors
    +verbose*                                                               # Verbose compiler pass output
    +makedep*                                                               # Emit Makefile dependency rule only
    +makedep_side_effect*                                                   # Emit Makefile dependencies alongside BEAM output
    +makedep_quote_target*                                                  # Quote make(1) special characters in target name
    +makedep_add_missing*                                                   # Include missing headers in dependency output
    +makedep_phony*                                                         # Add phony targets for included headers
    +noobj*                                                                 # Generate ASN.1 .erl/.hrl without compiling BEAM
    "+{<term>"*: [body: text "}"]                                           # Pass structured Erlang tuple option +{Key,Val}
    "+<term: string>"*                                                      # Pass any other compiler option as an Erlang term
)

# Erlang compiler pass-selection and optimization-disabling +term switches.
type erlc-pass-flags = (
    +to_pp*                                                                 # Stop after preprocessing and dump .P terms
    +to_abstr*                                                              # Stop after lint and dump .abstr abstract forms
    +to_exp*                                                                # Dump abstract forms after record/source expansion
    +to_core0*                                                              # Dump initial unoptimized Core Erlang (.core)
    +to_core*                                                               # Stop after Core Erlang passes and write .core
    +to_asm*                                                                # Stop before beam_asm and write .S assembly
    +to_dis*                                                                # Load and disassemble compiled BEAM into .dis
    +from_abstr*                                                            # Compile from Erlang Abstract Format (.abstr)
    +from_core*                                                             # Compile from Core Erlang source (.core)
    +from_asm*                                                              # Compile from BEAM assembly source (.S)
    +no_copt*                                                               # Disable Core Erlang optimization passes
    +no_fold*                                                               # Skip sys_core_fold constant/expression folding
    +no_alias*                                                              # Skip sys_core_alias pass
    +no_bsm_opt*                                                            # Disable binary syntax matching SSA optimizations
    +no_bool_opt*                                                           # Skip beam_ssa_bool optimization pass
    +no_share_opt*                                                          # Skip beam_ssa_share block-sharing pass
    +no_recv_opt*                                                           # Skip beam_ssa_recv selective-receive pass
    +no_ssa_opt*                                                            # Disable BEAM SSA optimization pass
    +no_throw_opt*                                                          # Skip beam_ssa_throw optimization pass
    +no_type_opt*                                                           # Disable SSA type-based optimizations
    +no_module_opt*                                                         # Disable module-level optimizations
    +no_postopt*                                                            # Skip all BEAM assembly post-optimizations
    +no_jopt*                                                               # Skip beam_jump assembly jump optimizations
    +no_stack_trimming*                                                     # Skip beam_trim stack frame trimming pass
    +no_auto_import*                                                        # Do not auto-import BIFs from erlang module
    +no_line_info*                                                          # Omit source line table from BEAM file
    +no_lint*                                                               # Skip erl_lint pass (only valid with +from_abstr)
    +no_strict_record_tests*                                                # Omit record tag/size verification checks
    +no_error_module_mismatch*                                              # Allow module name to differ from output filename
    +no_spawn_compiler_process*                                             # Run compilation in caller process directly
    +r27*                                                                   # Target Erlang/OTP 27 BEAM bytecode compatibility
    +r28*                                                                   # Target Erlang/OTP 28 BEAM bytecode compatibility
    +r29*                                                                   # Target Erlang/OTP 29 BEAM bytecode compatibility
)

# Erlang compiler +warn_* and +nowarn_* diagnostic switches from compile.erl.
type erlc-warn-flags = (
    +warn_export_all*                                                       # Warn when export_all is enabled
    +nowarn_export_all*                                                     # Suppress warning for export_all option
    +warn_export_vars*                                                      # Warn on implicitly exported variables
    +nowarn_export_vars*                                                    # Suppress implicitly exported variable warnings
    +warn_shadow_vars*                                                      # Warn on shadowed variables in funs/comprehensions
    +nowarn_shadow_vars*                                                    # Suppress shadowed variable warnings
    +warn_keywords*                                                         # Warn on atoms reserved as future OTP keywords
    +nowarn_keywords*                                                       # Suppress future feature keyword warnings
    +warn_unused_function*                                                  # Warn on unused local functions
    +nowarn_unused_function*                                                # Suppress unused local function warnings
    +warn_deprecated_function*                                              # Warn on calls to deprecated OTP functions
    +nowarn_deprecated_function*                                            # Suppress deprecated function call warnings
    +warn_deprecated_type*                                                  # Warn on uses of deprecated types
    +nowarn_deprecated_type*                                                # Suppress deprecated type warnings
    +warn_deprecated_callback*                                              # Warn on uses of deprecated behaviour callbacks
    +nowarn_deprecated_callback*                                            # Suppress deprecated callback warnings
    +warn_deprecated_catch*                                                 # Warn on legacy catch Expr syntax
    +nowarn_deprecated_catch*                                               # Suppress legacy catch Expr warnings
    +warn_obsolete_bool_op*                                                 # Warn on non-short-circuit and/or operators
    +nowarn_obsolete_bool_op*                                               # Suppress obsolete and/or operator warnings
    +warn_obsolete_guard*                                                   # Warn on legacy type-testing guard BIFs
    +nowarn_obsolete_guard*                                                 # Suppress legacy guard BIF warnings
    +warn_unused_import*                                                    # Warn on unused imported functions
    +nowarn_unused_import*                                                  # Suppress unused imported function warnings
    +warn_underscore_match*                                                 # Warn when matching bound _Var variables
    +nowarn_underscore_match*                                               # Suppress bound _Var match warnings
    +warn_unused_vars*                                                      # Warn on unused variables
    +nowarn_unused_vars*                                                    # Suppress unused variable warnings
    +warn_unused_record*                                                    # Warn on unused local record definitions
    +nowarn_unused_record*                                                  # Suppress unused record warnings
    +warn_unused_type*                                                      # Warn on unused local type declarations
    +nowarn_unused_type*                                                    # Suppress unused local type warnings
    +warn_nif_inline*                                                       # Warn when inlining in a module loading NIFs
    +nowarn_nif_inline*                                                     # Suppress NIF fallback inlining warnings
    +warn_missing_doc*                                                      # Warn on undocumented exported items
    +nowarn_missing_doc*                                                    # Suppress all missing -doc warnings
    +warn_missing_doc_functions*                                            # Warn on exported functions missing -doc
    +nowarn_missing_doc_functions*                                          # Suppress missing function -doc warnings
    +warn_missing_doc_types*                                                # Warn on exported types missing -doc
    +nowarn_missing_doc_types*                                              # Suppress missing type -doc warnings
    +warn_missing_doc_callbacks*                                            # Warn on callbacks missing -doc
    +nowarn_missing_doc_callbacks*                                          # Suppress missing callback -doc warnings
    +warn_hidden_doc*                                                       # Warn on -doc false on referenced types/callbacks
    +nowarn_hidden_doc*                                                     # Suppress hidden -doc warnings
    +warn_missing_spec*                                                     # Warn on exported functions missing -spec
    +nowarn_missing_spec*                                                   # Suppress missing -spec warnings on exports
    +warn_missing_spec_documented*                                          # Warn on documented functions missing -spec
    +nowarn_missing_spec_documented*                                        # Suppress missing -spec warnings on documented funs
    +warn_missing_spec_all*                                                 # Warn on any function missing -spec
    +nowarn_missing_spec_all*                                               # Suppress missing -spec warnings on all functions
    +warn_redefined_builtin_type*                                           # Warn when locally redefining a built-in type
    +nowarn_redefined_builtin_type*                                         # Suppress redefined built-in type warnings
    +warn_behaviours*                                                       # Enable all behaviour callback diagnostics
    +nowarn_behaviours*                                                     # Suppress all behaviour diagnostics
    +warn_conflicting_behaviours*                                           # Warn on overlapping callbacks across behaviours
    +nowarn_conflicting_behaviours*                                         # Suppress conflicting behaviour warnings
    +warn_undefined_behaviour_func*                                         # Warn on missing required behaviour callbacks
    +nowarn_undefined_behaviour_func*                                       # Suppress missing behaviour callback warnings
    +warn_undefined_behaviour*                                              # Warn when referencing an unknown behaviour module
    +nowarn_undefined_behaviour*                                            # Suppress unknown behaviour module warnings
    +warn_undefined_behaviour_callbacks*                                    # Warn when behaviour defines no callbacks list
    +nowarn_undefined_behaviour_callbacks*                                  # Suppress undefined behaviour_info callbacks warning
    +warn_ill_defined_behaviour_callbacks*                                  # Warn on malformed behaviour callbacks list
    +nowarn_ill_defined_behaviour_callbacks*                                # Suppress malformed behaviour callbacks warnings
    +warn_ill_defined_optional_callbacks*                                   # Warn on malformed optional_callbacks list
    +nowarn_ill_defined_optional_callbacks*                                 # Suppress malformed optional_callbacks warnings
    +warn_novalue*                                                          # Warn on omitted fields in native record creation
    +nowarn_novalue*                                                        # Suppress native record omitted-field warnings
    +warn_undefined_field*                                                  # Warn on unknown fields in native record operations
    +nowarn_undefined_field*                                                # Suppress native record unknown-field warnings
    +warn_native_record_header*                                             # Warn on native records defined in .hrl headers
    +nowarn_native_record_header*                                           # Suppress native record in header warnings
    +warn_invalid_include_lib*                                              # Warn on malformed -include_lib paths
    +nowarn_invalid_include_lib*                                            # Suppress malformed -include_lib path warnings
    +warn_unsafe_function*                                                  # Warn on calls to known unsafe OTP functions
    +nowarn_unsafe_function*                                                # Suppress unsafe OTP function call warnings
    +warn_possibly_unsafe_function*                                         # Warn on calls to contextually unsafe functions
    +nowarn_possibly_unsafe_function*                                       # Suppress contextually unsafe function warnings
    +warn_format*                                                           # Warn on malformed io:format strings
    +nowarn_format*                                                         # Suppress io:format string warnings
    +warn_opportunistic*                                                    # Enable opportunistic optimization warnings
    +nowarn_opportunistic*                                                  # Suppress all opportunistic compiler warnings
    +warn_failed*                                                           # Warn on expressions guaranteed to fail at runtime
    +nowarn_failed*                                                         # Suppress guaranteed-failure expression warnings
    +warn_ignored*                                                          # Warn on useless expressions whose value is ignored
    +nowarn_ignored*                                                        # Suppress ignored-expression warnings
    +warn_nomatch*                                                          # Warn on clauses/patterns that can never match
    +nowarn_nomatch*                                                        # Suppress non-matching pattern/guard warnings
    +warn_match_alias_pats*                                                 # Warn on constructor-unifying alias patterns
    +nowarn_match_alias_pats*                                               # Suppress constructor alias pattern warnings
    +warn_latin1_binary*                                                    # Warn on non-UTF-8 Latin-1 binary string literals
    +nowarn_latin1_binary*                                                  # Suppress Latin-1 binary string warnings
    +warn_truncated_character*                                              # Warn on truncated Unicode codepoints in binaries
    +nowarn_truncated_character*                                            # Suppress truncated character binary warnings
    +warn_truncated_integer*                                                # Warn on out-of-range integer binary segments
    +nowarn_truncated_integer*                                              # Suppress truncated integer segment warnings
    +warn_export_var_subexpr*                                               # Warn on variables exported from subexpressions
    +nowarn_export_var_subexpr*                                             # Suppress subexpression variable export warnings
    +warn_removed*                                                          # Warn on calls to functions removed from OTP
    +nowarn_removed*                                                        # Suppress removed OTP function warnings
)

# Compile Erlang, Core Erlang, BEAM assembly, Yecc, Leex, ASN.1, SNMP, or rel files.
export extern erlc [
    ...erlc-dash-flags
    ...erlc-plus-flags
    ...erlc-pass-flags
    ...erlc-warn-flags
    --
    ...files: path                                                          # Source files to compile (.erl, .yrl, .xrl, .asn1, .S, .core)
]

# Query OTP compiler features or print erlc usage without compiling files.
export extern erlc [
    (
        -list-features                                                      # List short descriptions of configurable OTP features
        | -describe-feature*: string@$ERL_FEATURES | string                 # Show detailed description and history of a feature
        | -help                                                             # Print erlc usage and option summary
    )
    -pa*: directory                                                         # Prepend directory to compiler Erlang code path
    -pz*: directory                                                         # Append directory to compiler Erlang code path
    (
        -server                                                             # Query via the erlc compile server
        | -no-server                                                        # Bypass the erlc compile server
    )?
]
