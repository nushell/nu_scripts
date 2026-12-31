# Completions for Windows tools, written in the completion language.
#
# `procdump` (Sysinternals ProcDump) completes its single-dash options and running processes, and
# `sigcheck` (Sysinternals Sigcheck) its options and its four forms.
# The `win` module adds commands: `win open in visual-studio`, `win read version` and
# `win disk free`.

# Dump processes on CPU spikes, unhandled exceptions or hung windows (Sysinternals ProcDump).
# https://learn.microsoft.com/en-us/sysinternals/downloads/procdump#using-procdump
export extern procdump [
    (
        -ma                                     # Full dump (all process memory)
        | -mp                                   # MiniPlus dump
        | -mm                                   # Mini dump (the default)
        | -mt                                   # Triage dump
        | -mc: string                      # Custom dump with this MINIDUMP_TYPE mask
    )?
    -mk                                         # Also write a kernel dump
    -64                                         # Write a 64-bit dump of a 32-bit process
    -md: path                                   # Callback DLL for MiniDumpCallbackRoutine
    -a                                          # Avoid suspension (clone the process)
    -at: int                                    # Avoid outage: cancel the trigger after this many seconds
    -b                                          # Treat debug breakpoints as exceptions
    -c: int                                     # CPU threshold percentage
    -cl: int                                    # CPU lower threshold percentage
    -e                                          # Dump on unhandled exceptions (-e 1 for first-chance ones too)
    -f*: string                            # Include filter on exception or debug-log content
    -fx*: string                           # Exclude filter on exception or debug-log content
    -g                                          # Run as a native debugger in a managed process
    -h                                          # Dump on a hung window
    (
        -i: directory                           # Install as the AeDebug postmortem debugger, writing dumps here
        | -u                                    # Uninstall as the postmortem debugger
    )?
    -k                                          # Kill the process after cloning or at the end of collection
    -l                                          # Show the debug logging of the process
    -m: int                                     # Commit memory threshold in MB
    -ml: int                                    # Commit memory lower threshold in MB
    -n: int                                     # Number of dumps to write before exiting
    -o                                          # Overwrite an existing dump file
    -p: (counter: string, threshold: int)  # Performance counter and its threshold
    -pl: (counter: string, threshold: int) # Performance counter and its lower threshold
    -r                                          # Reflect (clone) the process for the dump
    -s: int                                     # Consecutive seconds before a dump (default 10)
    -t                                          # Dump on process termination
    -w                                          # Wait for the process to launch
    -wer                                        # Queue the dump to Windows Error Reporting
    -x: directory                               # Launch an image and dump into this folder
    -accepteula                                 # Accept the Sysinternals license
    target?: string@processes                   # Process name or PID
    dump?: path                                 # Dump file or folder
]

# Print ProcDump's help.
export extern procdump [
    -?  # Print help
]


# Show the version, signature and hashes of files (Sysinternals Sigcheck).
# https://learn.microsoft.com/en-us/sysinternals/downloads/sigcheck
export extern sigcheck [
    -a                       # Show extended version information and entropy
    (-c | -ct)?              # Write CSV, separated by commas (-c) or tabs (-ct)
    -e                       # Scan executable images only, whatever their extension
    -f: path                 # Look for the signature in this catalog file
    -h                       # Show file hashes
    -i                       # Show the catalog name and signing chain
    -l                       # Follow symbolic links and directory junctions
    -m                       # Dump the manifest
    -n                       # Show only the file version number
    -p: string               # Verify signatures against this policy GUID or policy file
    -r                       # Do not check certificate revocation
    -s                       # Recurse into subdirectories
    -u                       # Show only unsigned files (with -v: files VirusTotal flags or doesn't know)
    (-v | -vr | -vs | -vrs)? # Look the files up on VirusTotal; r opens reports, s uploads unknown files
    -vt                      # Accept VirusTotal's terms of service
    -w: path                 # Write the output to this file
    -nobanner                # Do not print the banner
    -accepteula              # Accept the Sysinternals license
    target: path             # File or directory to check
]

# Dump the contents of a catalog file.
export extern sigcheck [-d, (-c | -ct)?, -w: path, -nobanner, -accepteula, catalog: path]

# Look up the hashes of a CSV that `sigcheck -h -c` wrote on VirusTotal, for offline systems.
export extern sigcheck [-o, (-v | -vr)?, -vt, -w: path, -nobanner, -accepteula, csv: path]

# Dump a certificate store: -tu for the user's, -tv or -tuv for certificates not rooted in Microsoft's list.
export extern sigcheck [
    (-t | -tu | -tv | -tuv)
    -i
    (-c | -ct)?
    -w: path
    -nobanner
    -accepteula
    store: string@[Root CA My AuthRoot TrustedPublisher TrustedPeople Disallowed]  # Store name, or * for all
]

export module win {

    # Open a file in the latest Visual Studio.
    @example "Open a solution in Visual Studio" { win open in visual-studio C:/src/app/app.sln }
    @example "Open a project in Visual Studio" { win open in visual-studio C:/src/app/myproject.csproj }
    export def "open in visual-studio" [file: path] {
        let vswhere = $'($env."ProgramFiles(x86)")\Microsoft Visual Studio\Installer\vswhere.exe'
        if not ($vswhere | path exists) { error make {msg: $"($vswhere) not found" } }

        # https://github.com/microsoft/vswhere/wiki/Find-VC
        let latest = ^$vswhere -latest | parse "{property}: {value}"
        let installation_path = $latest | transpose --header-row | get installationPath.0
        let vs = $'($installation_path)\Common7\IDE\devenv.exe'
        if not ($vs | path exists) { error make {msg: $"($vs) not found" } }

        run-external $vs /Edit ($file | path expand)
    }

    # Show the version and signature of a file (Sysinternals sigcheck).
    @example "Show the version and signature of an executable" { win read version C:/Windows/System32/notepad.exe }
    @example "Show the version and signature of a DLL" { win read version C:/Windows/System32/kernel32.dll }
    export def "read version" [file: path] {
        ^sigcheck -nobanner $file | lines | skip 1 | parse --regex '\s*(?<name>.+?):(?<value>.+)'
    }

    # List the logical disks and how full they are, like Unix's df.
    @example "List the logical disks with their free space" { win disk free }
    @example "Disks that are more than 90% full" { win disk free | where Use% > 90 }
    export def "disk free" [] {
        (wmic logicaldisk get deviceid,size,freespace,volumename,description | str trim
            | detect columns
            | insert Use% { ($in.freespace|into int) / ($in.size|into int) * 100 }
        )
    }

}
