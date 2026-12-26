# Completions for lftp, written in the completion language.
#
# The site is typed: `sftp://`, `fish://`, `ftp://`… URLs complete the hosts ssh knows (its
# configuration, `known_hosts` and `/etc/hosts`, see `../ssh/ssh-hosts.nu`), and `bm:` the
# bookmarks of lftp, also by their name alone. `-u` reads `user[,password]`, and `-e` and `-c` start
# with one of lftp's commands.

use ../ssh/ssh-hosts.nu *

# The hosts ssh knows, with where each is known from.
@refresh --watch [~/.ssh/config ~/.ssh/known_hosts /etc/ssh/ssh_config /etc/hosts]
def lftp-hosts []: nothing -> table<host: string, description: string> {
    ssh-known-hosts
}

# The bookmarks of lftp, with their URL.
@refresh --watch [~/.local/share/lftp/bookmarks ~/.lftp/bookmarks]
export def lftp-bookmarks []: nothing -> table<value: string, description: string> {
    [~/.local/share/lftp/bookmarks ~/.lftp/bookmarks]
    | each { path expand }
    | where {|f| $f | path exists }
    | each {|f|
        try {
            open --raw $f | lines | where {|l| ($l | str trim) != '' and not ($l | str starts-with '#') }
            | split column --number 2 --regex '\s+' value description
        } catch { [] }
    }
    | flatten
}

# The commands of lftp.
const lftp_commands = {
    alias: "Define or list command aliases"
    anon: "Log in anonymously"
    at: "Execute command at specified time"
    attach: "Attach to backgrounded lftp process"
    bookmark: "Manage saved site bookmarks"
    bye: "Exit lftp"
    bzcat: "Stream remote bzip2 files to stdout"
    bzmore: "View remote bzip2 files through pager"
    cache: "Control local metadata/directory cache"
    cat: "Output remote files to stdout"
    cd: "Change remote working directory"
    chmod: "Change permissions of remote files"
    close: "Close idle server connections"
    cls: "Formatted remote file listing"
    connect: "Connect to server, URL, or bookmark"
    debug: "Set debug verbosity or log output"
    du: "Summarize remote directory disk usage"
    echo: "Print arguments"
    edit: "Download, edit locally, and re-upload file"
    eval: "Evaluate arguments as lftp command"
    exit: "Exit lftp or background active jobs"
    fg: "Wait for job in foreground"
    find: "Recursively list remote directory tree"
    get: "Download remote file"
    glob: "Expand remote wildcards for a command"
    help: "Show help for commands"
    history: "Read, write, clear, or list command history"
    jobs: "List running background jobs"
    kill: "Terminate background job or all jobs"
    lcd: "Change local working directory"
    ln: "Create remote link"
    local: "Execute command using local filesystem"
    login: "Authenticate with remote user credentials"
    lpwd: "Print local working directory"
    ls: "List remote files"
    mget: "Download files matching wildcards"
    mirror: "Mirror remote and local directory trees"
    mkdir: "Create remote directories"
    mmv: "Move wildcard-matched remote files"
    module: "Load dynamic shared module"
    more: "View remote files with pager"
    mput: "Upload local files matching wildcards"
    mrm: "Remove remote files matching wildcards"
    mv: "Rename or move remote file"
    nlist: "List remote file names"
    open: "Select remote server, URL, or bookmark"
    pget: "Download file using parallel connections"
    put: "Upload local file to server"
    pwd: "Print current remote URL"
    queue: "Add, move, or delete queued commands"
    quit: "Exit lftp"
    quote: "Send raw protocol command to server"
    recls: "Uncached formatted remote listing"
    reget: "Resume partial remote file download"
    rels: "Uncached remote directory listing"
    renlist: "Uncached remote file name listing"
    repeat: "Repeat command periodically"
    reput: "Resume partial file upload"
    rm: "Remove remote files"
    rmdir: "Remove remote directories"
    scache: "List or switch cached sessions"
    set: "Configure or list lftp settings"
    shell: "Run local shell or command"
    site: "Execute FTP SITE command"
    sleep: "Pause execution for duration"
    slot: "Select or list named connection slots"
    source: "Execute lftp commands from local file"
    suspend: "Suspend lftp process"
    torrent: "BitTorrent client transfer"
    user: "Set remote login user and password"
    version: "Display lftp version"
    wait: "Wait for background job termination"
    zcat: "Stream remote gzip files to stdout"
    zmore: "View remote gzip files through pager"
}

# The commands of lftp, as the first word of `-e` and `-c`: a command line goes on after it.
def lftp-command-names []: nothing -> table<value: string, description: string> {
    $lftp_commands | transpose value description
}

# A site: a protocol URL `proto://[user[:password]@]host[:port][/path]`, a bookmark (`bm:name`, or
# its name alone), or a host.
type lftp-site = [string@[sftp:// fish:// ftp:// ftps:// http:// https:// hftp:// torrent:// file://] (user: string@users (":" text)? "@")? host: string@lftp-hosts.host (":" port: int)? ("/" text)?]
               | [("bm:")? bookmark: string@lftp-bookmarks]
               | [host: string@lftp-hosts.host]

# A login: `user[,password]`.
type lftp-login = [user: string@users ("," text)?]

# Transfer files over FTP, SFTP, HTTP and more.
@example "Connect to an FTP server" "lftp -u <username> <ftp_example_com>"
export extern lftp [
    -e: string@lftp-command-names  # Run these commands after connecting
    -d                             # Switch on debugging
    -p: int                        # Port to connect to
    --user(-u): lftp-login         # User and password to log in with: user[,password]
    --password: string             # Password to log in with
    --env-password                 # Take the password from LFTP_PASSWORD
    --no-bookmark(-B)              # Do not look the site up among the bookmarks
    --slot(-s): string             # Assign the connection to this slot
    --norc                         # Do not run the rc files of the home directory
    --rcfile*: path                # Run the commands in this rc file
    site?: lftp-site               # Host, URL or bm:bookmark
]

# Run the commands of a script, or of the command line, and exit.
export extern lftp [
    (
        -c: string@lftp-command-names  # Run these commands and exit
        | -f: path                     # Run the commands in this file and exit
    )
    --norc                             # Do not run the rc files of the home directory
]

# Print help or the version.
export extern lftp [
    (
        --help(-h)       # Print help and exit
        | --version(-v)  # Print the version and exit
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
