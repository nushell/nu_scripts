# Completions for ros, the Roswell Common Lisp implementation manager and launcher.
#
# Modeled directly from roswell/src/register-commands.c, src/cmd-run.c,
# src/cmd-install.c, and roswell/lisp/*.ros.

const ROS_IMPLS = {
    sbcl-bin: "Precompiled Steel Bank Common Lisp binary (default)"
    sbcl: "Steel Bank Common Lisp built from source"
    sbcl32: "32-bit Steel Bank Common Lisp"
    sbcl-head: "Latest git HEAD of Steel Bank Common Lisp"
    ccl-bin: "Precompiled Clozure Common Lisp binary"
    ccl32: "32-bit Clozure Common Lisp"
    clasp-bin: "Precompiled Clasp Common Lisp binary"
    clasp: "Clasp Common Lisp built on LLVM"
    clisp: "GNU CLISP ANSI Common Lisp"
    clisp32: "32-bit GNU CLISP"
    clisp-head: "Latest development GNU CLISP"
    ecl: "Embeddable Common Lisp"
    abcl-bin: "Precompiled Armed Bear Common Lisp on JVM"
    abcl: "Armed Bear Common Lisp"
    cmu-bin: "Precompiled Carnegie Mellon Common Lisp"
    cmucl: "Carnegie Mellon University Common Lisp"
    allegro: "Franz Allegro Common Lisp"
    acl: "Alias for Franz Allegro Common Lisp"
    alisp: "ANSI mode Franz Allegro Common Lisp"
    lispworks: "LispWorks Common Lisp"
    mkcl: "ManKai Common Lisp"
    npt: "ANSI Common Lisp amalgamated C implementation"
    dotcl: "DotCL Common Lisp"
    dotcl-bin: "Precompiled DotCL binary"
    clamiga: "Amiga Common Lisp target"
}

const ROS_LIST_TYPES = {
    installed: "List installed Common Lisp implementations and versions"
    versions: "List installable upstream versions of an implementation"
    dump: "List saved Lisp core dump images"
    asdf: "List installed ASDF versions"
    env: "List named Roswell environments"
    git: "List git repositories cloned under local-projects"
}

const ROS_DELETE_TYPES = {
    dump: "Delete a saved Lisp core image"
    asdf: "Delete an installed ASDF version"
    env: "Delete a Roswell environment"
    git: "Delete a local-projects git checkout"
}

const ROS_DIST_SUBCMDS = {
    list: "List configured Quicklisp distributions"
    add: "Subscribe to an additional Quicklisp distribution URL"
    delete: "Remove an installed Quicklisp distribution"
    enable: "Enable a disabled Quicklisp distribution"
    disable: "Disable a Quicklisp distribution without removing"
    default: "Show or set default Quicklisp distribution"
    use: "Switch distribution version"
    versions: "List available versions of a Quicklisp distribution"
    clean: "Clean cached Quicklisp distribution archives"
    preference: "Set or display distribution priority order"
}

const ROS_TEMPLATE_SUBCMDS = {
    init: "Create a new Roswell project template"
    deinit: "Remove template metadata from directory"
    list: "List installed project templates"
    checkout: "Switch active template checkout"
    add: "Add file to template definition"
    cat: "Print template file contents"
    edit: "Open template definition in editor"
    path: "Print filesystem path to template"
    rm: "Remove file from template"
    delete: "Alias for rm in template"
    type: "Set template copy or djula rendering mode"
    chmod: "Set file permissions inside template"
    rewrite: "Configure path rewrite rule in template"
    export: "Export template definition archive"
    import: "Import template definition archive"
    help: "Show ros template usage help"
}

const ROS_HELP_TOPICS = {
    run: "Start REPL or run Lisp session"
    install: "Install Lisp implementation, Quicklisp system, or .ros script"
    update: "Update installed Quicklisp systems or git repos"
    build: "Build standalone executable from .ros script"
    use: "Set default Lisp implementation/version or environment"
    init: "Generate a new .ros script or template skeleton"
    list: "List installed implementations, dumps, envs, or versions"
    delete: "Remove installed implementations, dumps, or envs"
    config: "Inspect or modify Roswell configuration settings"
    dump: "Dump a Lisp core image or standalone executable"
    dist: "Manage Quicklisp distributions"
    template: "Author and manage Roswell project templates"
    setup: "Initialize Roswell core image and Quicklisp"
    emacs: "Launch Emacs preconfigured with SLIME"
    exec: "Execute external command in Roswell environment"
    serve: "Start Swank or RPC server"
    client: "Connect client to running Swank server"
    wait: "Run session and block indefinitely until signal"
    which: "Locate executable installed in ~/.roswell/bin"
    version: "Display Roswell version and build configuration"
}

# Discover local *.asd ASDF system names in the workspace.
def ros-asd-systems []: nothing -> table<value: string, description: string> {
    try {
        glob "**/*.asd" --depth 3
        | each {|f| {value: ($f | path parse | get stem), description: "Workspace ASDF system (.asd)"} }
        | uniq-by value
    } catch { [] }
}

# A Lisp implementation, optionally with its version: `sbcl-bin` or `sbcl-bin/2.4.0`.
type ros-lisp-spec = [impl: oneof<string@$ROS_IMPLS, string> ("/" version: text)?]

# Global Roswell runtime and evaluation flags registered in register-commands.c.
type ros-runtime-flags = (
    --version(-V)                                                           # Print Roswell version information
    --wrap(-w): string@command                                              # Wrap Lisp process with command (e.g. rlwrap)
    --image(-m): string                                                     # Resume from named dumped Lisp image
    --lisp(-L): ros-lisp-spec                                               # Select Lisp implementation (IMPL or IMPL/VERSION)
    --roswellenv(-N): string                                                # Activate named Roswell project environment
    --load(-l)*: path                                                       # Load Common Lisp file during startup
    --source-registry(-S)*: directory | string                              # Prepend ASDF source-registry directory/spec
    --system(-s)*: string@ros-asd-systems | string                          # Load ASDF/Quicklisp system via ql:quickload
    --load-system*: string@ros-asd-systems | string                         # Load ASDF system directly via asdf:load-system
    --package(-p)*: string                                                  # Switch *package* after loading
    --system-package(-sp)*: string@ros-asd-systems | string                 # Load system and switch into matching package
    --eval(-e)*: string                                                     # Evaluate Common Lisp form during startup
    --require*: string                                                      # Require implementation module via cl:require
    --quit(-q)                                                              # Quit Lisp session after processing startup forms
    --hook                                                                  # Run Roswell internal startup hook
    --restart(-r)*: string                                                  # Restart execution by calling named function
    --entry(-E)*: string                                                    # Call function passing remaining argv list
    --init(-i)*: string                                                     # Evaluate expression during restart phase
    --print(-ip)*: string                                                   # Evaluate and print expression during restart
    --write(-iw)*: string                                                   # Evaluate and write expression during restart
    --final(-F)*: string                                                    # Evaluate form right before image dump/shutdown
    (
        --rc(-R)                                                            # Load ~/.roswell/init.lisp rc file (default)
        | --no-rc                                                           # Do not load ~/.roswell/init.lisp
        | +R                                                                # Do not load ~/.roswell/init.lisp (+R)
    )?
    (
        --quicklisp(-Q)                                                     # Load Quicklisp during startup (default)
        | --no-quicklisp                                                    # Do not load Quicklisp during startup
        | +Q                                                                # Do not load Quicklisp during startup (+Q)
    )?
    (
        --asdf(-A)                                                          # Load Roswell-managed ASDF (default)
        | --no-asdf                                                         # Do not load Roswell-managed ASDF
        | +A                                                                # Do not load Roswell-managed ASDF (+A)
    )?
    --verbose(-v)*                                                          # Increase Roswell diagnostic verbosity
    --quiet                                                                 # Decrease Roswell diagnostic verbosity
    --test*                                                                 # Increment Roswell testing mode counter
    --stdin: string                                                         # Evaluate string from standard input spec
    --help(-h -?)                                                           # Display Roswell usage help
)

# Common Lisp implementation installer, launcher, and scripting environment.
@global [--lisp --image --roswellenv --verbose --quiet]
export extern ros [
    ...ros-runtime-flags
    script?: path                                                           # Roswell (.ros) or Lisp script to execute
    ...args: string                                                         # Arguments forwarded to executed script
]

# Start an interactive Common Lisp REPL or pass implementation-specific options.
export extern "ros run" [
    ...ros-runtime-flags
    ...impl_args: string                                                    # Implementation-native options after --
]

# Install a Common Lisp implementation, Quicklisp system, or GitHub repo/script.
export extern "ros install" [
    (...targets: ros-lisp-spec | string@ros-asd-systems | path | string)+   # Implementation[/ver], system, user/repo, or .asd
]

# Update Quicklisp dists, git checkouts, or installed implementations.
export extern "ros update" [
    ...targets: string@[git hg quicklisp] | string@$ROS_IMPLS | string      # Update method or target package/repo
]

# Compile a .ros script or .asd system into a standalone native executable.
export extern "ros build" [
    target: path                                                            # .ros script or .asd file to build
    -o: path                                                                # Output executable path
]

# Switch the default Common Lisp implementation, version, or environment.
export extern "ros use" [
    target: ros-lisp-spec | string@[asdf env]                               # Implementation[/version], asdf, or env
    arg?: string                                                            # Version or environment name when using asdf/env
]

# Create a new .ros script file or initialize a project from a template.
export extern "ros init" [
    template?: string@[default env dist] | string                           # Script name or template identifier
    ...args: string                                                         # Project name or template parameters
]

# List installed Lisp implementations, available versions, dumps, or environments.
export extern "ros list" [
    kind?: string@$ROS_LIST_TYPES                                           # Category to list
    target?: string@$ROS_IMPLS | string                                     # Implementation name (e.g. for `ros list versions`)
]

# Delete installed Lisp implementations, core dumps, or environments.
export extern "ros delete" [
    (...targets: string@$ROS_DELETE_TYPES | ros-lisp-spec | string)+        # Category or impl[/version]
]

# Show or set Roswell configuration keys globally, locally, or per environment.
export extern "ros config" [
    (
        --env                                                               # Target active Roswell environment config
        | --local                                                           # Target local .roswellenv file
        | --user                                                            # Target user ~/.roswell/config file
    )?
    action?: string@[set show] | string                                     # 'set'/'show' subcommand or config key
    key?: string                                                            # Key name or value to assign
    value?: string                                                          # Value when using `ros config set KEY VAL`
]

# Dump a Lisp memory image for fast startup or build a standalone executable.
export extern "ros dump" [
    mode: string@[output executable]                                        # 'output' (core image) or 'executable' (binary)
    -f                                                                      # Overwrite existing dump or output file
    -o: path                                                                # Explicit output file path
    target: path | string                                                   # Image name or .ros script path
]

# Manage subscribed Quicklisp distributions.
export extern "ros dist" [
    subcommand?: string@$ROS_DIST_SUBCMDS                                   # Distribution management action
    ...args: string                                                         # Distribution name, URL, or version
]

# Create, edit, import, and export Roswell project templates.
export extern "ros template" [
    subcommand: string@$ROS_TEMPLATE_SUBCMDS                                # Template management action
    ...args: path | string                                                  # Template name or file paths
]

# Initialize Roswell's default Lisp implementation, Quicklisp, and core image.
export extern "ros setup" [
    target?: string                                                         # Optional core target name
]

# Launch GNU Emacs preconfigured with Roswell's SLIME helper.
export extern "ros emacs" [
    ...emacs_args: path | string                                            # Arguments forwarded to Emacs
]

# Execute a command inside the Roswell PATH and Quicklisp environment.
export extern "ros exec" [
    ...command: string@command                                              # External command and arguments to execute
]

# Start an interactive Lisp shell wrapper.
export extern "ros shell" [
    ...args: string                                                         # Shell session arguments
]

# Start a Swank or Roswell background server.
export extern "ros serve" [
    protocol?: string@[swank default]                                       # Server protocol to launch
    --port: int                                                             # Listening TCP port
    ...args: string                                                         # Additional server options
]

# Connect to a running Swank or Roswell server.
export extern "ros client" [
    protocol?: string@[swank]                                               # Client protocol
    ...args: string                                                         # Connection parameters
]

# Compile Common Lisp source files into FASL bytecode files.
export extern "ros compile-file" [
    (...files: path)+                                                       # Common Lisp source files (.lisp)
]

# Format Common Lisp source files.
export extern "ros fmt" [
    ...files: path                                                          # Common Lisp files to format
]

# Clone Quicklisp/ASDF dependencies into local-projects.
export extern "ros checkout" [
    (...repos: string)+                                                     # Repository coordinates to check out
]

# Wait indefinitely after evaluating startup forms until interrupted.
export extern "ros wait" [
]

# Print full filesystem path to a Roswell-installed script executable.
export extern "ros which" [
    command: string                                                         # Installed Roswell script name
]

# Print Roswell version, Lisp directory, or build metadata keys.
export extern "ros version" [
    key?: string@[confdir lispdir patchdir homedir package]                 # Optional internal path/version query key
]

# Display help on Roswell options, subcommands, or installed scripts.
export extern "ros help" [
    topic?: string@$ROS_HELP_TOPICS | string                                # Subcommand or option topic
]
