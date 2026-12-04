# Completions for lftp, written in the completion language.
#
# The site is typed: `sftp://`, `fish://`, `ftp://`… URLs complete the hosts ssh knows (its
# configuration, `known_hosts` and `/etc/hosts`, see `../ssh/ssh-hosts.nu`), and `bm:` the
# bookmarks of lftp. `-u` reads `user[,password]`.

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
    | each {|f| try { open --raw $f | lines | where $it != '' | split column --number 2 --regex '\s+' value description } catch { [] } }
    | flatten
}

# A site: a protocol URL `proto://[user@]host[:port][/path]`, a bookmark `bm:name`, or a host.
type lftp-site = [string@[sftp:// fish:// ftp:// ftps:// http:// https:// hftp:// torrent://] (user: string@users "@")? host: string@lftp-hosts.host (":" port: int)? ("/" text)?]
               | ["bm:" string@lftp-bookmarks]
               | [host: string@lftp-hosts.host]

# A login: `user[,password]`.
type lftp-login = [user: string@users ("," text)?]

# Transfer files over FTP, SFTP, HTTP and more.
export extern lftp [
    (
        -c: string@none     # Run these commands and exit
        | -f: path          # Run the commands in this file and exit
    )?
    -e: string@none         # Run these commands after connecting
    -d                      # Switch on debugging
    -p: int                 # Port to connect to
    --user(-u): lftp-login  # User and password to log in with: user[,password]
    --env-password          # Take the password from LFTP_PASSWORD
    --norc                  # Do not run the rc files of the home directory
    --rcfile*: path         # Run the commands in this rc file
    site?: lftp-site        # Host, URL or bm:bookmark
]

# Print help or the version.
export extern lftp [
    (
        --help(-h)       # Print help and exit
        | --version(-v)  # Print the version and exit
    )
]
