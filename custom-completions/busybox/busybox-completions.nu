# Completions for the BusyBox multi-call binary and its applets, in the completion language.

const busybox_applets = {
    "[": "Evaluate conditional expression"
    "[[": "Evaluate extended conditional expression"
    acpid: "Listen and dispatch ACPI kernel events"
    add-shell: "Add shells to /etc/shells"
    addgroup: "Add a group or add a user to a group"
    adduser: "Create a new user account"
    adjtimex: "Read and optionally set system kernel clock parameters"
    ar: "Create, modify, and extract from archives"
    arch: "Print machine hardware architecture"
    arp: "Manipulate the system ARP cache"
    arping: "Send ARP requests to a neighbor host"
    ascii: "Print ASCII character table"
    ash: "Almquist POSIX-compatible shell"
    awk: "Pattern scanning and text processing language"
    base32: "Base32 encode or decode data"
    base64: "Base64 encode or decode data"
    basename: "Strip directory and suffix from filenames"
    bc: "Arbitrary-precision calculator language"
    beep: "Beep the PC speaker"
    blkdiscard: "Discard sectors on a block device"
    blkid: "Print block device filesystem UUIDs and labels"
    blockdev: "Call block device ioctls"
    bootchartd: "Collect boot process timing and resource statistics"
    brctl: "Ethernet bridge administration"
    bunzip2: "Decompress .bz2 files"
    bzcat: "Decompress .bz2 files to standard output"
    bzip2: "Block-sorting file compressor"
    cal: "Display a calendar"
    cat: "Concatenate files to standard output"
    chat: "Automated conversational script with a modem"
    chattr: "Change ext2/ext3/ext4 file attributes"
    chgrp: "Change group ownership of files"
    chmod: "Change file mode permissions"
    chown: "Change file owner and group"
    chpasswd: "Update user passwords in batch from standard input"
    chpst: "Run a program with a changed process state"
    chroot: "Run command or interactive shell with special root directory"
    chrt: "Manipulate real-time attributes of a process"
    chvt: "Change foreground virtual terminal"
    cksum: "Calculate CRC32 checksum and byte counts"
    clear: "Clear the terminal screen"
    cmp: "Compare two files byte by byte"
    comm: "Compare two sorted files line by line"
    conspy: "Remote control of Linux virtual console"
    cp: "Copy files and directories"
    cpio: "Copy files to and from cpio archives"
    crc32: "Calculate CRC32 checksums"
    crond: "Periodic command scheduler daemon"
    crontab: "Maintain crontab files for individual users"
    cryptpw: "Encrypt passwords using crypt(3)"
    cttyhack: "Run program on controlling tty device"
    cut: "Print selected parts of lines from each file"
    date: "Display or set the system date and time"
    dc: "Reverse-Polish desk calculator"
    dd: "Convert and copy a file with configurable block I/O"
    deallocvt: "Deallocate unused virtual consoles"
    delgroup: "Delete a group or remove a user from a group"
    deluser: "Delete a user account from the system"
    depmod: "Generate modules.dep and map files"
    devmem: "Read or write physical memory addresses via /dev/mem"
    df: "Report filesystem disk space usage"
    dhcprelay: "Relay DHCP and BOOTP requests between subnets"
    diff: "Compare files line by line"
    dirname: "Strip last non-slash component from file name"
    dmesg: "Print or control the kernel ring buffer"
    dnsd: "Small static DNS server daemon"
    dnsdomainname: "Show the system DNS domain name"
    dos2unix: "Convert text files from DOS CR/LF to Unix LF format"
    dpkg: "Install, remove, and manage Debian packages"
    dpkg-deb: "Pack, unpack, and inspect Debian .deb archives"
    du: "Estimate file and directory disk space usage"
    dumpkmap: "Print binary keyboard translation table to stdout"
    dumpleases: "Display DHCP leases granted by udhcpd"
    echo: "Write arguments to standard output"
    ed: "Line-oriented text editor"
    egrep: "Search files for extended regular expressions"
    eject: "Eject removable media"
    env: "Run a program in a modified environment"
    envdir: "Run a program with environment modified according to directory"
    envuidgid: "Run a program with environment variables set to account UID/GID"
    ether-wake: "Send Wake-on-LAN magic packet"
    expand: "Convert tabs to spaces"
    expr: "Evaluate expressions"
    factor: "Print prime factors of numbers"
    fakeidentd: "Provide fake ident (auth) service"
    fallocate: "Preallocate or deallocate space to a file"
    false: "Return an unsuccessful exit status (1)"
    fatattr: "Display or change MSDOS/FAT file attributes"
    fbset: "Show and modify frame buffer settings"
    fbsplash: "Framebuffer boot splash screen utility"
    fdflush: "Force floppy disk drive to detect disk change"
    fdformat: "Low-level format a floppy disk"
    fdisk: "Manipulate disk partition table"
    fgconsole: "Print active virtual terminal number"
    fgrep: "Search files for fixed-string patterns"
    find: "Search for files in a directory hierarchy"
    findfs: "Find a filesystem device by LABEL or UUID"
    flash_eraseall: "Erase all blocks of an MTD flash device"
    flash_lock: "Lock sectors of an MTD flash device"
    flash_unlock: "Unlock sectors of an MTD flash device"
    flashcp: "Copy file data into an MTD flash device"
    flock: "Manage file locks from shell scripts"
    fold: "Wrap each input line to fit in specified width"
    free: "Display amount of free and used system memory"
    freeramdisk: "Free all memory used by a specified ramdisk"
    fsck: "Check and repair a Linux filesystem"
    "fsck.minix": "Perform consistency check on a Minix filesystem"
    fsfreeze: "Suspend or resume access to a mounted filesystem"
    fstrim: "Discard unused blocks on a mounted filesystem"
    fsync: "Synchronize a file's in-core state with storage"
    ftpd: "Anonymous/authenticated FTP server daemon"
    ftpget: "Retrieve a remote file via FTP"
    ftpput: "Store a local file on a remote server via FTP"
    fuser: "Identify processes using files or sockets"
    getopt: "Parse command options (enhanced)"
    getty: "Open a tty port, prompt for login name, and invoke login"
    grep: "Search files for lines matching a pattern"
    groups: "Print group memberships for a user"
    gunzip: "Decompress .gz archives"
    gzip: "Compress or decompress files using Lempel-Ziv (LZ77)"
    halt: "Halt the system"
    hd: "Display file contents in hexadecimal and ASCII"
    hdparm: "Get and set SATA/IDE hard drive parameters"
    head: "Output the first part of files"
    hexdump: "Display file contents in ASCII, decimal, hex, or octal"
    hexedit: "View and edit files in hexadecimal or ASCII"
    hostid: "Print the numeric identifier for the current host"
    hostname: "Show or set the system host name"
    httpd: "BusyBox HTTP server daemon"
    hush: "Compact Bourne-like shell for embedded systems"
    hwclock: "Query or set the hardware RTC clock"
    i2cdetect: "Detect I2C chips on an I2C bus"
    i2cdump: "Examine I2C registers on a device"
    i2cget: "Read from I2C/SMBus chip registers"
    i2cset: "Set I2C/SMBus chip registers"
    i2ctransfer: "Send user-defined I2C messages in one transfer"
    id: "Print real and effective user and group IDs"
    ifconfig: "Configure a network interface"
    ifdown: "Take a network interface down"
    ifenslave: "Attach and detach slave network devices to a bonding device"
    ifplugd: "Network interface link-detection daemon"
    ifup: "Bring a network interface up"
    inetd: "Internet super-server daemon"
    init: "System V / embedded init process (PID 1)"
    inotifyd: "Run a handler program on filesystem inotify events"
    insmod: "Insert a loadable module into the Linux kernel"
    install: "Copy files and set attributes"
    ionice: "Set or get process I/O scheduling class and priority"
    iostat: "Report CPU and device I/O statistics"
    ip: "Show and manipulate routing, network devices, interfaces, and tunnels"
    ipaddr: "Manage IPv4/IPv6 protocol addresses on interfaces"
    ipcalc: "Calculate IPv4 network broadcast, netmask, and host ranges"
    ipcrm: "Remove System V IPC message queues, semaphore sets, or shared memory"
    ipcs: "Show information on System V IPC facilities"
    iplink: "Manage network device configuration"
    ipneigh: "Manage ARP/NDISC neighbor cache tables"
    iproute: "Manage kernel routing tables"
    iprule: "Manage routing policy database rules"
    iptunnel: "Manage IP tunnels"
    kbd_mode: "Report or set the keyboard mode"
    kill: "Send a signal to processes"
    killall: "Kill processes by command name"
    killall5: "Send a signal to all processes except session/init processes"
    klogd: "Kernel log daemon"
    last: "Show listing of last logged-in users"
    less: "Interactive file pager"
    link: "Create a hard link to a file via link(2)"
    linux32: "Set 32-bit personality execution domain"
    linux64: "Set 64-bit personality execution domain"
    linuxrc: "Initrd startup init entry point"
    ln: "Make hard or symbolic links between files"
    loadfont: "Load a console font from standard input"
    loadkmap: "Load a binary keyboard translation table from standard input"
    logger: "Enter messages into the system log"
    login: "Begin a session on the system"
    logname: "Print user's login name"
    logread: "Read messages from syslogd circular shared-memory buffer"
    losetup: "Set up and control loop devices"
    lpd: "Line printer spooler daemon"
    lpq: "Examine print spool queue"
    lpr: "Queue files for printing"
    ls: "List directory contents"
    lsattr: "List file attributes on a Linux second extended file system"
    lsmod: "Show the status of loaded Linux kernel modules"
    lsof: "List open files and owning processes"
    lspci: "List all PCI devices"
    lsscsi: "List SCSI devices and attributes"
    lsusb: "List USB buses and connected devices"
    lzcat: "Decompress .lzma files to standard output"
    lzma: "Compress or decompress .lzma files"
    lzop: "Fast LZO file compressor"
    lzopcat: "Decompress .lzo files to standard output"
    makedevs: "Create ranges of device special files"
    makemime: "Create MIME-encoded email messages"
    man: "Format and display manual pages"
    md5sum: "Compute and check MD5 message digests"
    mdev: "Populate /dev from sysfs uevents (mini-udev)"
    mesg: "Control write access to your terminal"
    microcom: "Minimal serial terminal program"
    mim: "Run commands from a Makefile-like Mimfile"
    mkdir: "Create directories"
    mkdosfs: "Create an MS-DOS FAT filesystem"
    mke2fs: "Create an ext2/ext3 filesystem"
    mkfifo: "Create named pipes (FIFOs)"
    "mkfs.ext2": "Create an ext2 filesystem"
    "mkfs.minix": "Create a Minix filesystem"
    "mkfs.reiser": "Create a ReiserFS filesystem"
    "mkfs.vfat": "Create a FAT32/vfat filesystem"
    mknod: "Make block or character special files"
    mkpasswd: "Encrypt a password string with crypt(3)"
    mkswap: "Set up a Linux swap area on a device or file"
    mktemp: "Create a temporary file or directory safely"
    modinfo: "Show information about a Linux kernel module"
    modprobe: "Add and remove modules from the Linux kernel"
    more: "Filter for paging through text one screenful at a time"
    mount: "Mount a filesystem"
    mountpoint: "Check whether a directory or file is a mountpoint"
    mpstat: "Report processor-related statistics"
    mt: "Control magnetic tape drive operation"
    mv: "Move or rename files"
    nameif: "Name network interfaces based on MAC addresses"
    nanddump: "Dump the contents of raw NAND flash"
    nandwrite: "Write to raw NAND flash with OOB handling"
    nbd-client: "Connect to a remote Network Block Device server"
    nc: "Arbitrary TCP and UDP connections and listens (netcat)"
    netstat: "Print network connections, routing tables, and interface stats"
    nice: "Run a program with modified scheduling priority"
    nl: "Number lines of files"
    nmeter: "Monitor system statistics in real time"
    nohup: "Run a command immune to hangups"
    nologin: "Politely refuse a login"
    nproc: "Print the number of available processing units"
    nsenter: "Run program with namespaces of other processes"
    nslookup: "Query Internet name servers interactively or non-interactively"
    ntpd: "Network Time Protocol client and server daemon"
    nuke: "Erase directory contents in initramfs"
    od: "Dump files in octal and other formats"
    openvt: "Start a program on a new virtual terminal"
    partprobe: "Inform the OS kernel of partition table changes"
    passwd: "Change user password"
    paste: "Merge lines of files side-by-side"
    patch: "Apply a diff file to an original"
    pgrep: "Look up processes based on name and attributes"
    pidof: "Find the process ID of a running program"
    ping: "Send ICMP ECHO_REQUEST packets to network hosts"
    ping6: "Send ICMPv6 ECHO_REQUEST packets to network hosts"
    pipe_progress: "Display progress dots while piping data"
    pivot_root: "Change the root filesystem"
    pkill: "Signal processes based on name and attributes"
    pmap: "Report memory map of a process"
    popmaildir: "Fetch mail from a POP3 server into a Maildir"
    poweroff: "Halt and power off the system"
    powertop: "Analyze power consumption and wakeups"
    printenv: "Print all or part of environment"
    printf: "Format and print data"
    ps: "Report a snapshot of current processes"
    pscan: "Scan a host's TCP ports"
    pstree: "Display a tree of running processes"
    pwd: "Print name of current working directory"
    pwdx: "Report current working directory of a process"
    raidautorun: "Tell the kernel MD driver to auto-start RAID arrays"
    rdate: "Get and set time from a remote RFC 868 time host"
    rdev: "Print device node for root filesystem"
    readahead: "Preload files into the page cache"
    readlink: "Print resolved symbolic links or canonical file names"
    readprofile: "Read kernel profiling information"
    realpath: "Print the resolved absolute pathname"
    reboot: "Reboot the system"
    reformime: "Parse and extract MIME-encoded messages"
    remove-shell: "Remove shells from /etc/shells"
    renice: "Alter priority of running processes"
    reset: "Reset terminal modes and clear screen"
    resize: "Set TERMCAP/window size to match terminal dimensions"
    resume: "Resume system from software suspend image"
    rev: "Reverse lines characterwise"
    rm: "Remove files or directories"
    rmdir: "Remove empty directories"
    rmmod: "Remove a module from the Linux kernel"
    route: "Show or manipulate the IP routing table"
    rpm: "Query or install RPM packages"
    rpm2cpio: "Extract cpio archive from RPM Package Manager file"
    rtcwake: "Enter a system sleep state until specified RTC wakeup time"
    run-init: "Switch to a new root filesystem and start init"
    run-parts: "Run scripts or programs in a directory"
    runlevel: "Print previous and current SysV runlevel"
    runsv: "Start and monitor a runit service"
    runsvdir: "Start and monitor a collection of runsv directories"
    rx: "Receive files using the XMODEM protocol"
    script: "Make typescript of terminal session"
    scriptreplay: "Play back typescripts using timing information"
    sed: "Stream editor for filtering and transforming text"
    sendmail: "Send email via an SMTP server"
    seq: "Print a sequence of numbers"
    setarch: "Change reported architecture in new program environment"
    setconsole: "Redirect system console output to a device"
    setfattr: "Set extended attributes of filesystem objects"
    setfont: "Load EGA/VGA console screen font"
    setkeycodes: "Load kernel scancode-to-keycode mapping table entries"
    setlogcons: "Send kernel messages to console N"
    setpriv: "Run a program with different Linux privilege settings"
    setserial: "Get and set Linux serial port information"
    setsid: "Run a program in a new session"
    setuidgid: "Run a program under a specified account's UID and GID"
    sh: "POSIX command interpreter (ash or hush)"
    sha1sum: "Compute and check SHA1 message digests"
    sha256sum: "Compute and check SHA256 message digests"
    sha3sum: "Compute and check SHA3 message digests"
    sha512sum: "Compute and check SHA512 message digests"
    showkey: "Examine keycodes and scancodes sent by the keyboard"
    shred: "Overwrite a file to hide its contents, and optionally delete it"
    shuf: "Generate random permutations of input lines"
    slattach: "Attach a network interface to a serial line"
    sleep: "Delay for a specified amount of time"
    smemcap: "Capture memory usage data from /proc into a tar archive"
    softlimit: "Run a program with new resource limits"
    sort: "Sort lines of text files"
    split: "Split a file into pieces"
    ssl_client: "TLS helper pipe client for BusyBox wget/networking"
    start-stop-daemon: "Start and stop system daemon programs"
    stat: "Display file or filesystem status"
    strings: "Print sequences of printable characters in files"
    stty: "Change and print terminal line settings"
    su: "Run a command with substitute user and group ID"
    sulogin: "Single-user mode login"
    sum: "Checksum and count the blocks in a file"
    sv: "Control and manage services monitored by runsv"
    svc: "Control daemontools/runsv services"
    svlogd: "Runit service log daemon"
    svok: "Check whether runsv is running for a service directory"
    swapoff: "Disable devices and files for paging and swapping"
    swapon: "Enable devices and files for paging and swapping"
    switch_root: "Switch to another filesystem as the root of the mount tree"
    sync: "Synchronize cached writes to persistent storage"
    sysctl: "Configure kernel parameters at runtime"
    syslogd: "System logging daemon"
    tac: "Concatenate and print files in reverse line order"
    tail: "Output the last part of files"
    tar: "Create, extract, or list tar archives"
    taskset: "Set or retrieve a process's CPU affinity"
    tc: "Show and manipulate traffic control settings"
    tcpsvd: "TCP/IP service daemon"
    tee: "Read from standard input and write to standard output and files"
    telnet: "User interface to the TELNET protocol"
    telnetd: "DARPA TELNET protocol server daemon"
    test: "Check file types and compare values"
    tftp: "Trivial File Transfer Protocol client"
    tftpd: "Trivial File Transfer Protocol server"
    time: "Run programs and summarize system resource usage"
    timeout: "Run a command with a time limit"
    top: "Display Linux processes dynamically"
    touch: "Change file timestamps or create empty files"
    tr: "Translate, squeeze, or delete characters"
    traceroute: "Print the route packets take to a network host"
    traceroute6: "Print the IPv6 route packets take to a network host"
    true: "Return a successful exit status (0)"
    truncate: "Shrink or extend the size of a file to the specified size"
    ts: "Prepend timestamps to each line of standard input"
    tsort: "Perform topological sort"
    tty: "Print the file name of the terminal connected to standard input"
    ttysize: "Print dimensions of the controlling terminal"
    tunctl: "Create and manage persistent TUN/TAP interfaces"
    tune2fs: "Adjust tunable filesystem parameters on ext2/ext3/ext4"
    ubiattach: "Attach an MTD device to UBI"
    ubidetach: "Detach an MTD device from UBI"
    ubimkvol: "Create an UBI volume"
    ubirename: "Rename UBI volumes"
    ubirmvol: "Remove an UBI volume"
    ubirsvol: "Resize an UBI volume"
    ubiupdatevol: "Update an UBI volume"
    udhcpc: "Micro DHCPv4 client"
    udhcpc6: "Micro DHCPv6 client"
    udhcpd: "Micro DHCPv4 server daemon"
    udpsvd: "UDP/IP service daemon"
    uevent: "Listen for and dump kernel netlink uevents"
    umount: "Unmount filesystems"
    uname: "Print system information"
    uncompress: "Decompress .Z files"
    unexpand: "Convert spaces to tabs"
    uniq: "Report or omit repeated lines"
    unix2dos: "Convert text files from Unix LF to DOS CR/LF format"
    unlink: "Remove a single file via unlink(2)"
    unlzma: "Decompress .lzma files"
    unlzop: "Decompress .lzo files"
    unshare: "Run program with some namespaces unshared from parent"
    unxz: "Decompress .xz files"
    unzip: "List, test, and extract compressed files in a ZIP archive"
    uptime: "Tell how long the system has been running"
    users: "Print login names of users currently logged in"
    usleep: "Sleep a given number of microseconds"
    uudecode: "Decode a file created by uuencode"
    uuencode: "Encode a binary file into ASCII text"
    vconfig: "VLAN (802.1Q) configuration program"
    vi: "Screen-oriented visual text editor"
    vlock: "Lock a virtual console"
    volname: "Return volume name of an ISO-9660 filesystem"
    wall: "Write a message to all logged-in users"
    watch: "Execute a program periodically, showing output fullscreen"
    watchdog: "Keep writing to a hardware/software watchdog device"
    wc: "Print newline, word, and byte counts"
    wget: "Non-interactive network downloader"
    which: "Locate a command in PATH"
    who: "Show who is logged on"
    whoami: "Print effective username"
    whois: "Client for the WHOIS directory service"
    xargs: "Build and execute command lines from standard input"
    xxd: "Make a hexdump or do the reverse"
    xz: "Compress or decompress .xz files"
    xzcat: "Decompress .xz files to standard output"
    yes: "Output a string repeatedly until killed"
    zcat: "Decompress .gz files to standard output"
    zcip: "Manage IPv4 link-local (ZeroConf) addresses"
}

const busybox_ash_options = {
    allexport: "Export all assigned variables (-a)"
    debug: "Enable internal shell debug output"
    emacs: "Enable Emacs line-editing mode (-E)"
    errexit: "Exit immediately on untested non-zero command status (-e)"
    ignoreeof: "Do not exit interactive shell on EOF (-I)"
    interactive: "Force interactive shell mode (-i)"
    monitor: "Enable job control (-m)"
    noclobber: "Disallow > redirection from overwriting existing files (-C)"
    noexec: "Read commands without executing them (-n)"
    noglob: "Disable pathname expansion (-f)"
    nolog: "Prevent saving function definitions in history"
    notify: "Report background job termination asynchronously (-b)"
    nounset: "Treat unset variables as errors during expansion (-u)"
    pipefail: "Return rightmost non-zero status in pipelines"
    standalone: "Prefer built-in BusyBox applets without PATH lookup"
    stdin: "Read commands from standard input (-s)"
    verbose: "Echo shell input lines as they are read (-v)"
    vi: "Enable vi line-editing mode (-V)"
    xtrace: "Trace expanded commands before execution (-x)"
}

const busybox_color_modes = {
    always: "Always emit ANSI color escapes"
    auto: "Emit ANSI colors only when standard output is a terminal"
    never: "Disable ANSI color output"
}

const busybox_find_types = {
    f: "Regular file"
    d: "Directory"
    l: "Symbolic link"
    b: "Block special device"
    c: "Character special device"
    p: "Named pipe (FIFO)"
    s: "Socket"
}

const busybox_dd_conv = {
    notrunc: "Do not truncate the output file"
    sync: "Pad every input block to ibs with NULs"
    noerror: "Continue after read errors"
    fsync: "Physically write output file data before finishing"
    fdatasync: "Physically write output file payload before finishing"
    swab: "Swap every pair of input bytes"
    lcase: "Change uppercase characters to lowercase"
    ucase: "Change lowercase characters to uppercase"
    excl: "Fail if the output file already exists"
    nocreat: "Do not create the output file"
    sparse: "Seek rather than write NUL output blocks"
}

const busybox_dd_flags = {
    append: "Write in append mode"
    direct: "Use direct I/O for data"
    directory: "Fail unless file is a directory"
    dsync: "Use synchronized I/O for data"
    sync: "Use synchronized I/O for data and metadata"
    fullblock: "Accumulate full blocks of input"
    nonblock: "Use non-blocking I/O"
    noatime: "Do not update access time"
    nocache: "Request to drop cache"
    nofollow: "Do not follow symlinks"
    skip_bytes: "Treat skip=N value as byte count"
    seek_bytes: "Treat seek=N value as byte count"
    count_bytes: "Treat count=N value as byte count"
}

const busybox_dd_status = {
    none: "Suppress all informational output"
    noxfer: "Suppress final transfer rate statistics"
    progress: "Show periodic transfer statistics"
}

const busybox_mount_opts = {
    ro: "Mount filesystem read-only"
    rw: "Mount filesystem read-write"
    remount: "Remount an already-mounted filesystem"
    bind: "Bind-mount a directory subtree elsewhere"
    rbind: "Recursively bind-mount subtree and submounts"
    move: "Atomically move a mountpoint"
    loop: "Mount image file via loop device"
    noatime: "Do not update inode access times"
    relatime: "Update inode access times relative to modify/change time"
    nodiratime: "Do not update directory inode access times"
    nodev: "Do not interpret character or block special devices"
    noexec: "Do not allow direct execution of binaries"
    nosuid: "Do not honor set-user-ID and set-group-ID bits"
    sync: "Perform all I/O to the filesystem synchronously"
    async: "Perform all I/O to the filesystem asynchronously"
    defaults: "Use default options (rw, suid, dev, exec, auto, nouser, async)"
}

const busybox_ip_families = {
    inet: "IPv4 protocol family"
    inet6: "IPv6 protocol family"
    link: "Link-layer hardware interface family"
    mpls: "Multiprotocol Label Switching family"
}

# --- Top-level busybox multi-call readings --------------------------------------------------------

# Run BusyBox banner, list applets, inspect scripted applets, or install links.
@example "Execute a BusyBox function" "busybox <ls_rm_mkdir_cat> <args>"
export extern busybox [
    (
        --list                              # List all compiled-in applet names
        | --list-full                       # List full target install paths for all applets
        | --help                            # Display usage help
        | --show: string@$busybox_applets   # Display script text of a scripted applet
        | --install                         # Create links for all compiled-in applets
    )?
]

# Optional applet argument for busybox --help.
export extern "busybox --help" [
    applet?: string@$busybox_applets        # Applet to show usage help for
]

# Options and target directory for busybox --install.
export extern "busybox --install" [
    -s                                      # Create symbolic links instead of hard links
    dir?: directory                         # Destination directory for applet links
]

# Invoke a BusyBox applet directly.
@options-first
export extern busybox [
    applet: string@$busybox_applets         # BusyBox applet to execute
    ...args: string                         # Arguments passed to the applet
]

# --- Shell applets: sh, ash, hush -----------------------------------------------------------------

type busybox_ash_flags = (
    -a                                      # Export all assigned variables
    +a                                      # Disable automatic variable export
    -b                                      # Notify of background job completion asynchronously
    +b                                      # Disable asynchronous job notification
    -C                                      # Prevent > redirection from overwriting existing files
    +C                                      # Allow > redirection to overwrite existing files
    -e                                      # Exit immediately on untested command failure
    +e                                      # Disable immediate exit on command failure
    -E                                      # Enable Emacs command-line editing
    +E                                      # Disable Emacs command-line editing
    -f                                      # Disable pathname expansion (globbing)
    +f                                      # Enable pathname expansion (globbing)
    -I                                      # Ignore EOF in interactive shells
    +I                                      # Exit on EOF in interactive shells
    -i                                      # Force interactive shell mode
    +i                                      # Disable forced interactive mode
    -l                                      # Act as a login shell
    +l                                      # Act as a login shell
    -m                                      # Enable job control
    +m                                      # Disable job control
    -n                                      # Read commands without executing them
    +n                                      # Execute commands normally
    -p                                      # Turn on privileged mode
    +p                                      # Turn off privileged mode
    +s                                      # Do not force reading from standard input
    -u                                      # Treat unset variables as errors during expansion
    +u                                      # Expand unset variables to empty string
    -v                                      # Echo shell input lines as read
    +v                                      # Disable echoing input lines
    -V                                      # Enable vi command-line editing
    +V                                      # Disable vi command-line editing
    -x                                      # Print commands before execution
    +x                                      # Disable command execution tracing
    -o*: string@$busybox_ash_options        # Enable a named shell option
    +o*: string@$busybox_ash_options        # Disable a named shell option
)

# Run BusyBox sh interactively or on a script file.
@options-first
export extern "busybox sh" [
    ...busybox_ash_flags
    script?: path                           # Shell script file to execute
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run a command string with BusyBox sh (-c).
@options-first
export extern "busybox sh" [
    ...busybox_ash_flags
    (-c)                                    # Read and execute commands from command_string operand
    -s                                      # Accept -s alongside -c
]

# Operands when `busybox sh -c` executes a command string.
@options-first
export extern "busybox sh -c" [
    command_string: string@(script sh)      # Shell command string to execute
    command_name?: string                   # Value assigned to $0
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run BusyBox sh reading commands from standard input (-s).
@options-first
export extern "busybox sh" [
    ...busybox_ash_flags
    (-s)                                    # Read commands from standard input
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run BusyBox ash interactively or on a script file.
@options-first
export extern "busybox ash" [
    ...busybox_ash_flags
    script?: path                           # Shell script file to execute
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run a command string with BusyBox ash (-c).
@options-first
export extern "busybox ash" [
    ...busybox_ash_flags
    (-c)                                    # Read and execute commands from command_string operand
    -s                                      # Accept -s alongside -c
]

# Operands when `busybox ash -c` executes a command string.
@options-first
export extern "busybox ash -c" [
    command_string: string@(script sh)      # Shell command string to execute
    command_name?: string                   # Value assigned to $0
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run BusyBox ash reading commands from standard input (-s).
@options-first
export extern "busybox ash" [
    ...busybox_ash_flags
    (-s)                                    # Read commands from standard input
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run BusyBox hush interactively or on a script file.
@options-first
export extern "busybox hush" [
    ...busybox_ash_flags
    -d                                      # Enable hush debug logging
    script?: path                           # Shell script file to execute
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run a command string with BusyBox hush (-c).
@options-first
export extern "busybox hush" [
    ...busybox_ash_flags
    -d                                      # Enable hush debug logging
    (-c)                                    # Read and execute commands from command_string operand
    -s                                      # Accept -s alongside -c
]

# Operands when `busybox hush -c` executes a command string.
@options-first
export extern "busybox hush -c" [
    command_string: string@(script sh)      # Shell command string to execute
    command_name?: string                   # Value assigned to $0
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run BusyBox hush reading commands from standard input (-s).
@options-first
export extern "busybox hush" [
    ...busybox_ash_flags
    -d                                      # Enable hush debug logging
    (-s)                                    # Read commands from standard input
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# --- Text, stream & editor applets ----------------------------------------------------------------

# Stream editor for filtering and transforming text.
export extern "busybox sed" [
    --quiet(-n)                             # Suppress automatic printing of pattern space
    --silent                                # Suppress automatic printing of pattern space
    --expression(-e)*: string               # Add editing script commands
    --file(-f)*: path                       # Read editing commands from script file
    --in-place(-i)[=]: string               # Edit files in place (with optional backup suffix)
    --regexp-extended(-E)                   # Use extended regular expressions
    -r                                      # Use extended regular expressions
    --separate(-s)                          # Consider files as separate streams rather than single continuous
    --null-data(-z)                         # Separate lines by NUL characters
    script_or_file?: string                 # Inline sed script (when no -e/-f) or input file
    ...files: path                          # Input files
]

# Pattern scanning and processing language.
export extern "busybox awk" [
    -F: string                              # Input field separator regular expression
    -v*: [name: string "=" value: string]   # Assign value to awk variable before execution
    -f*: path                               # Read awk program source from file
    -e*: string                             # Awk program text to execute
    -W: string@[compat posix]               # Awk compatibility option
    program_or_file?: string                # Inline awk program (when no -f/-e) or input file
    ...files: path                          # Input data files
]

type busybox_grep_flags = (
    --extended-regexp(-E)                   # Interpret pattern as an extended regular expression
    --fixed-strings(-F)                     # Interpret pattern as fixed literal strings
    --basic-regexp(-G)                      # Interpret pattern as a basic regular expression
    --ignore-case(-i)                       # Ignore case distinctions
    --invert-match(-v)                      # Select non-matching lines
    --word-regexp(-w)                       # Match whole words only
    --line-regexp(-x)                       # Match whole lines only
    --count(-c)                             # Print only a count of matching lines per file
    --files-with-matches(-l)                # Print only names of files with selected lines
    --files-without-match(-L)               # Print only names of files with no selected lines
    --line-number(-n)                       # Prefix each output line with 1-based line number
    --no-filename(-h)                       # Suppress file name prefixes on output
    --with-filename(-H)                     # Print file name prefix for each match
    --no-messages(-s)                       # Suppress error messages about nonexistent/unreadable files
    --only-matching(-o)                     # Print only the non-empty matched parts of matching lines
    --quiet(-q)                             # Quiet mode: exit 0 immediately on first match
    --silent                                # Quiet mode: exit 0 immediately on first match
    --recursive(-r)                         # Read all files under each directory recursively
    -R                                      # Read all files recursively, following symlinks
    --text(-a)                              # Process a binary file as if it were text
    -I                                      # Ignore binary files
    --null-data(-z)                         # Treat input and output data as NUL-terminated lines
    --max-count(-m): int                    # Stop reading a file after N matching lines
    --after-context(-A): int                # Print N lines of trailing context
    --before-context(-B): int               # Print N lines of leading context
    --context(-C): int                      # Print N lines of leading and trailing context
    --regexp(-e)*: string                   # Pattern to search for
    --file(-f)*: path                       # Obtain patterns from file, one per line
    --color[=]: string@$busybox_color_modes # Highlight matched strings
    --exclude*: string                      # Skip files matching glob pattern
    --include*: string                      # Search only files matching glob pattern
    --exclude-dir*: string                  # Skip directories matching glob pattern
)

# Search files for lines matching a pattern.
export extern "busybox grep" [
    ...busybox_grep_flags
    pattern_or_file?: string                # Search pattern (or first file when -e/-f is given)
    ...files: path                          # Files or directories to search
]

# Search files for extended regular expressions.
export extern "busybox egrep" [
    ...busybox_grep_flags
    pattern_or_file?: string                # Extended regex pattern (or file when -e/-f is given)
    ...files: path                          # Files or directories to search
]

# Search files for fixed-string patterns.
export extern "busybox fgrep" [
    ...busybox_grep_flags
    pattern_or_file?: string                # Fixed string (or file when -e/-f is given)
    ...files: path                          # Files or directories to search
]

# Screen-oriented visual text editor.
export extern "busybox vi" [
    -c: string                              # Initial ex command to run after loading file
    -R                                      # Read-only mode
    -H                                      # List available vi features and keybindings
    ...files: path                          # Files to edit
]

# Interactive file pager.
export extern "busybox less" [
    -E                                      # Quit once end-of-file is reached
    -F                                      # Quit immediately if entire file fits on first screen
    -I                                      # Ignore case in all searches
    -M                                      # Show verbose status prompt with line numbers and percentage
    -N                                      # Show line numbers at start of each line
    -S                                      # Chop long lines rather than wrapping
    -X                                      # Do not send termcap init/deinit strings
    -i                                      # Ignore case in searches lacking uppercase letters
    -m                                      # Show percentage in status prompt
    -n                                      # Suppress line number tracking
    -q                                      # Quiet bell
    -R                                      # Output ANSI color escape sequences in raw form
    -r                                      # Output all control characters in raw form
    -s                                      # Squeeze consecutive blank lines into one
    -w                                      # Highlight first unread line after page movement
    "-<lines>": int                         # Window height in lines
    ...files: path                          # Files to view
]

# Concatenate files to standard output.
export extern "busybox cat" [
    -n                                      # Number all output lines
    -b                                      # Number nonempty output lines
    -v                                      # Show nonprinting characters with ^ and M- notation
    -t                                      # Display TAB characters as ^I (implies -v)
    -e                                      # Display $ at end of each line (implies -v)
    -A                                      # Equivalent to -vte
    -u                                      # Ignored for POSIX compatibility
    ...files: path                          # Input files
]

# Output the first part of files.
export extern "busybox head" [
    -n: string                              # Print first N lines (or all but last N with -N)
    -c: string                              # Print first N bytes (b/k/m suffixes supported)
    -q                                      # Never print file name headers
    -v                                      # Always print file name headers
    "-<lines>": int                         # Print first N lines
    ...files: path                          # Input files
]

# Output the last part of files.
export extern "busybox tail" [
    -n: string                              # Output last N lines (or starting at line +N)
    -c: string                              # Output last N bytes (or starting at byte +N)
    -f                                      # Output appended data as the file grows
    -F                                      # Follow by filename, retrying on rotation/recreation
    -q                                      # Never output file name headers
    -s: int                                 # Sleep N seconds between -f polling iterations
    -v                                      # Always output file name headers
    "-<lines>": int                         # Output last N lines
    ...files: path                          # Input files
]

# Sort lines of text files.
export extern "busybox sort" [
    -b                                      # Ignore leading blanks
    -c                                      # Check whether input is sorted without sorting
    -d                                      # Consider only blanks and alphanumeric characters
    -f                                      # Fold lowercase to uppercase characters
    -g                                      # Compare according to general floating-point value
    -h                                      # Compare human-readable numbers (e.g., 2K, 1G)
    -i                                      # Consider only printable characters
    -M                                      # Compare month names (JAN < ... < DEC)
    -n                                      # Compare according to string numerical value
    -r                                      # Reverse the result of comparisons
    -s                                      # Stabilize sort by disabling last-resort comparison
    -u                                      # Output only unique keys/lines
    -V                                      # Natural sort of version numbers within text
    -z                                      # Line delimiter is NUL, not newline
    -k*: string                             # Sort via a key definition KEYDEF
    -o: path                                # Write result to output file instead of stdout
    -t: string                              # Use specified field-separator character
    -T: directory                           # Temporary directory for merge files
    -S: string                              # Buffer size for main-memory sort
    ...files: path                          # Input files to sort
]

# Report or omit repeated lines.
export extern "busybox uniq" [
    -c                                      # Prefix lines by the number of occurrences
    -d                                      # Only print duplicate lines, one for each group
    -D                                      # Print all duplicate lines
    -u                                      # Only print unique lines
    -i                                      # Ignore differences in case when comparing
    -f: int                                 # Avoid comparing the first N fields
    -s: int                                 # Avoid comparing the first N characters
    -w: int                                 # Compare no more than N characters in lines
    -z                                      # Line delimiter is NUL, not newline
    input?: path                            # Sorted input file (default stdin)
    output?: path                           # Output file (default stdout)
]

# Print newline, word, and byte counts.
export extern "busybox wc" [
    --bytes(-c)                             # Print the byte counts
    --chars(-m)                             # Print the character counts
    --lines(-l)                             # Print the newline counts
    --max-line-length(-L)                   # Print the maximum display width
    --words(-w)                             # Print the word counts
    ...files: path                          # Input files
]

# Print selected parts of lines from each file.
export extern "busybox cut" [
    --bytes(-b): string                     # Select only these byte positions
    --characters(-c): string                # Select only these character positions
    --fields(-f): string                    # Select only these delimited fields
    -F: string                              # Select fields separated by regex (BusyBox extension)
    --delimiter(-d): string                 # Use custom field delimiter instead of TAB
    --only-delimited(-s)                    # Do not print lines not containing delimiters
    -O: string                              # Output delimiter string
    -D                                      # Do not sort or deduplicate selected ranges
    -n                                      # Ignored for POSIX compatibility
    ...files: path                          # Input files
]

# Translate, squeeze, or delete characters from standard input.
export extern "busybox tr" [
    -c                                      # Use the complement of SET1
    -C                                      # Use the complement of SET1
    -d                                      # Delete characters in SET1 without translating
    -s                                      # Squeeze repeated output characters listed in last SET
    -t                                      # Truncate SET1 to length of SET2
    set1: string                            # First character set
    set2?: string                           # Replacement or squeeze character set
]

# Copy standard input to each file and also to standard output.
export extern "busybox tee" [
    --append(-a)                            # Append to given files rather than overwriting
    --ignore-interrupts(-i)                 # Ignore SIGINT signals
    ...files: path                          # Output files
]

# Base64 encode or decode data.
export extern "busybox base64" [
    --decode(-d)                            # Decode base64 data
    --wrap(-w): int                         # Wrap encoded lines after N columns (0 disables)
    file?: path                             # Input file (default stdin)
]

type busybox_checksum_flags = (
    --check(-c)                             # Read checksums from files and verify them
    --status(-s)                            # Output nothing; status code shows verification success
    --warn(-w)                              # Warn about improperly formatted checksum lines
    --binary(-b)                            # Read in binary mode
    --text(-t)                              # Read in text mode
)

# Compute and verify SHA256 message digests.
export extern "busybox sha256sum" [
    ...busybox_checksum_flags
    ...files: path                          # Files to hash or checksum list files (-c)
]

# Compute and verify SHA1 message digests.
export extern "busybox sha1sum" [
    ...busybox_checksum_flags
    ...files: path                          # Files to hash or checksum list files (-c)
]

# Compute and verify SHA512 message digests.
export extern "busybox sha512sum" [
    ...busybox_checksum_flags
    ...files: path                          # Files to hash or checksum list files (-c)
]

# Compute and verify MD5 message digests.
export extern "busybox md5sum" [
    ...busybox_checksum_flags
    ...files: path                          # Files to hash or checksum list files (-c)
]

# --- Find & execution delegation applets ----------------------------------------------------------

# Search for files in a directory hierarchy.
export extern "busybox find" [
    -P                                      # Never follow symbolic links
    -L                                      # Follow all symbolic links
    -H                                      # Follow symlinks only on command-line arguments
    -follow                                 # Follow symbolic links
    -xdev                                   # Do not descend directories on other filesystems
    -depth                                  # Process directory contents before directory itself
    -maxdepth: int                          # Descend at most N levels of directories
    -mindepth: int                          # Do not apply tests or actions at levels less than N
    -name*: string                          # Base of file name matches shell glob pattern
    -iname*: string                         # Case-insensitive -name glob match
    -path*: string                          # Full file path matches shell glob pattern
    -ipath*: string                         # Case-insensitive -path glob match
    -regex*: string                         # Full file path matches regular expression
    -type*: string@$busybox_find_types      # Match file type
    -perm*: string                          # Match permission bits (mode, -mode, /mode, +mode)
    -mtime*: string                         # Modification time in 24-hour periods (N, +N, -N)
    -mmin*: string                          # Modification time in minutes (N, +N, -N)
    -ctime*: string                         # Status change time in 24-hour periods
    -cmin*: string                          # Status change time in minutes
    -atime*: string                         # Access time in 24-hour periods
    -amin*: string                          # Access time in minutes
    -newer*: path                           # Modified more recently than reference file
    -inum*: int                             # Match inode number
    -links*: string                         # Match hard link count
    -user*: string@users                    # File belongs to user name or UID
    -group*: string@groups                  # File belongs to group name or GID
    -nouser                                 # File UID corresponds to no known user
    -nogroup                                # File GID corresponds to no known group
    -size*: string                          # File size in 512b blocks or c/w/k/M/G units
    -empty                                  # File is empty and is either a regular file or directory
    -executable                             # File is executable by current user
    -prune                                  # Do not descend into current directory
    -print                                  # Print full file name followed by newline
    -print0                                 # Print full file name followed by NUL byte
    -delete                                 # Delete matched files
    -exec*: string@(command --until [";" "+"]) # Execute command up to ; or +
    -a*                                     # Logical AND operator
    -o*                                     # Logical OR operator
    ...paths: path                          # Starting directories or expression operands
]

# Build and execute command lines from standard input.
export extern "busybox xargs" [
    -0                                      # Input items are terminated by NUL instead of whitespace
    -a: path                                # Read items from file instead of standard input
    -d: string                              # Input items are terminated by specified character
    -E: string                              # Logical end-of-file marker string
    -e[=]: string                           # Logical end-of-file marker string
    -I: string                              # Replace occurrences of string in initial arguments
    -L: int                                 # Use at most N non-blank input lines per command
    -n: int                                 # Use at most N arguments per command line
    -P: int                                 # Run up to N processes in parallel
    -p                                      # Prompt the user before running each command line
    -r                                      # Do not run command if input contains no nonblanks
    -s: int                                 # Use at most N characters per command line
    -t                                      # Print command line on stderr before executing it
    -x                                      # Exit if size (-s) is exceeded
    ...command: string@command              # Command and initial arguments to execute
]

# Run a program in a modified environment.
export extern "busybox env" [
    ("-")?                                  # Start with an empty environment
    ...vars: [name: string "=" text]        # Environment variables to assign (NAME=VALUE)
    --ignore-environment(-i)                # Start with an empty environment
    --null(-0)                              # End each output line with NUL, not newline
    --unset(-u)*: string@env                # Remove variable from the environment
    ...command: string@command              # Command to execute
]

# Run a program with modified scheduling priority.
export extern "busybox nice" [
    -n: int                                 # Scheduling niceness adjustment
    ...command: string@command              # Command to execute
]

# Run a command immune to hangups.
export extern "busybox nohup" [
    ...command: string@command              # Command to execute
]

# Run a command with a time limit.
export extern "busybox timeout" [
    -s: string@signals                      # Signal to send upon timeout
    -k: string                              # Send KILL if still running after this extra duration
    --foreground                            # Do not create separate process group
    --preserve-status                       # Exit with the same status as the timed-out command
    -v                                      # Diagnose to stderr any signal sent upon timeout
    duration: string                        # Maximum duration before signaling command
    ...command: string@command              # Command to execute
]

# Execute a program periodically, showing output fullscreen.
export extern "busybox watch" [
    -n: string                              # Seconds to wait between updates
    -d                                      # Highlight differences between updates
    -t                                      # Turn off header showing interval, command, and time
    ...command: string@command              # Command to execute repeatedly
]

# Run command or interactive shell with special root directory.
export extern "busybox chroot" [
    newroot: directory                      # Directory to use as new filesystem root
    ...command: string@command              # Command to execute inside chroot
]

# Run program with some namespaces unshared from parent.
export extern "busybox unshare" [
    --mount(-m)[=]: path                    # Unshare mounts namespace
    --uts(-u)[=]: path                      # Unshare UTS hostname namespace
    --ipc(-i)[=]: path                      # Unshare System V IPC namespace
    --net(-n)[=]: path                      # Unshare network namespace
    --pid(-p)[=]: path                      # Unshare PID namespace
    --user(-U)[=]: path                     # Unshare user namespace
    --fork(-f)                              # Fork before launching program
    --mount-proc[=]: directory              # Mount proc filesystem first (implies --mount)
    --map-root-user(-r)                     # Map current user to root UID/GID in user namespace
    --propagation: string@[slave shared private unchanged] # Modify mount propagation in mount namespace
    --setgroups: string@[allow deny]        # Control setgroups syscall in user namespace
    ...command: string@command              # Command to execute
]

# Run program with namespaces of other processes.
export extern "busybox nsenter" [
    --target(-t): int@processes             # Target PID to enter namespaces of
    --mount(-m)[=]: path                    # Enter mount namespace
    --uts(-u)[=]: path                      # Enter UTS namespace
    --ipc(-i)[=]: path                      # Enter IPC namespace
    --net(-n)[=]: path                      # Enter network namespace
    --pid(-p)[=]: path                      # Enter PID namespace
    --user(-U)[=]: path                     # Enter user namespace
    --setuid(-S): int                       # Set uid in entered namespace
    --setgid(-G): int                       # Set gid in entered namespace
    --preserve-credentials                  # Do not touch UIDs or GIDs
    --root(-r)[=]: directory                # Set the root directory
    --wd(-w)[=]: directory                  # Set the working directory
    --no-fork(-F)                           # Do not fork before execing command
    ...command: string@command              # Command to execute
]

# Manage file locks from shell scripts.
export extern "busybox flock" [
    --shared(-s)                            # Obtain a shared lock
    --exclusive(-x)                         # Obtain an exclusive lock
    --unlock(-u)                            # Drop a lock (with fd reading)
    --nonblock(-n)                          # Fail rather than wait if lock cannot be acquired
    -w: string                              # Wait at most N seconds for lock
    -E: int                                 # Exit code on lock conflict or timeout
    -c: string@(script sh)                  # Run single command string via sh -c
    target: path                            # Lock file or directory path
    ...command: string@command              # Command to run while holding lock
]

# --- Archival & compression applets ---------------------------------------------------------------

# Create, extract, or list tar archives.
@bundle
export extern "busybox tar" [
    (
        --create(-c)                        # Create a new archive
        | --extract(-x)                     # Extract files from an archive
        | --list(-t)                        # List the contents of an archive
    )
    --file(-f): path                        # Archive file path (or - for stdin/stdout)
    --directory(-C): directory@cwd          # Change to directory before processing files
    --gzip(-z)                              # Filter archive through gzip
    --bzip2(-j)                             # Filter archive through bzip2
    --xz(-J)                                # Filter archive through xz
    --lzma(-a)                              # Filter archive through lzma / auto-compress
    --verbose(-v)                           # Verbose listing of processed files
    --to-stdout(-O)                         # Extract files to standard output
    --preserve-permissions(-p)              # Extract information about file permissions
    --same-permissions                      # Extract information about file permissions
    --same-owner                            # Try extracting files with the same ownership
    --no-same-owner                         # Extract files owned by current user
    --numeric-owner                         # Always use numbers for user/group names
    --keep-old-files(-k)                    # Do not replace existing files when extracting
    --overwrite                             # Overwrite existing files when extracting
    --unlink-first(-U)                      # Remove each file prior to extracting over it
    --dereference(-h)                       # Follow symlinks; archive the files they point to
    --touch(-m)                             # Do not extract file modified time
    --no-recursion                          # Avoid descending automatically in directories
    --strip-components: int                 # Strip N leading components from file names on extraction
    --exclude*: string                      # Exclude files matching glob pattern
    --exclude-from(-X)*: path               # Exclude patterns listed in file
    --files-from(-T)*: path                 # Get names to extract or create from file
    ...files: path                          # Files or archive members
]

type busybox_level_flags = (
    -1                                      # Fastest compression
    -2                                      # Fast compression (level 2)
    -3                                      # Fast compression (level 3)
    -4                                      # Medium compression (level 4)
    -5                                      # Medium compression (level 5)
    -6                                      # Default compression (level 6)
    -7                                      # High compression (level 7)
    -8                                      # High compression (level 8)
    -9                                      # Best compression
)

# Compress or decompress files using Lempel-Ziv (gzip).
export extern "busybox gzip" [
    ...busybox_level_flags
    --stdout(-c)                            # Write on standard output, keep original files
    --decompress(-d)                        # Decompress input files
    --force(-f)                             # Force overwrite of output file and compress links
    --keep(-k)                              # Keep (do not delete) input files
    --list(-l)                              # List compressed file stats
    --no-name(-n)                           # Do not save or restore original name and timestamp
    --name(-N)                              # Save or restore original name and timestamp
    --quiet(-q)                             # Suppress all warnings
    --recursive(-r)                         # Operate recursively on directories
    --test(-t)                              # Test compressed file integrity
    --verbose(-v)                           # Verbose mode
    ...files: path                          # Files to compress or decompress
]

# Decompress .gz files.
export extern "busybox gunzip" [
    --stdout(-c)                            # Write on standard output, keep original files
    --force(-f)                             # Force overwrite of output files
    --keep(-k)                              # Keep (do not delete) input files
    --list(-l)                              # List compressed file stats
    --no-name(-n)                           # Do not restore original name and timestamp
    --quiet(-q)                             # Suppress all warnings
    --recursive(-r)                         # Operate recursively on directories
    --test(-t)                              # Test compressed file integrity
    --verbose(-v)                           # Verbose mode
    ...files: path                          # Compressed .gz files
]

# Decompress .gz files to standard output.
export extern "busybox zcat" [
    --force(-f)                             # Pass uncompressed data through unchanged
    ...files: path                          # Compressed .gz files
]

# Block-sorting file compressor.
export extern "busybox bzip2" [
    ...busybox_level_flags
    --stdout(-c)                            # Compress or decompress to standard output
    --decompress(-d)                        # Force decompression
    --compress(-z)                          # Force compression
    --force(-f)                             # Overwrite existing output files
    --keep(-k)                              # Keep (do not delete) input files
    --quiet(-q)                             # Suppress nonessential warning messages
    --small(-s)                             # Reduce memory usage during operation
    --test(-t)                              # Check integrity of specified files
    --verbose(-v)                           # Verbose compression ratios
    ...files: path                          # Files to compress or decompress
]

# Decompress .bz2 files.
export extern "busybox bunzip2" [
    --stdout(-c)                            # Decompress to standard output
    --force(-f)                             # Overwrite existing output files
    --keep(-k)                              # Keep (do not delete) input files
    --quiet(-q)                             # Suppress nonessential warning messages
    --small(-s)                             # Reduce memory usage
    --test(-t)                              # Check integrity of compressed files
    --verbose(-v)                           # Verbose mode
    ...files: path                          # Compressed .bz2 files
]

# Compress or decompress .xz files.
export extern "busybox xz" [
    -0                                      # Preset level 0 (fastest)
    ...busybox_level_flags
    --stdout(-c)                            # Write to standard output and do not delete inputs
    --decompress(-d)                        # Decompress files
    --compress(-z)                          # Compress files
    --force(-f)                             # Force overwrite of output file
    --keep(-k)                              # Keep (do not delete) input files
    --quiet(-q)                             # Suppress warnings
    --test(-t)                              # Test compressed file integrity
    --verbose(-v)                           # Be verbose
    ...files: path                          # Files to compress or decompress
]

# List, test, and extract compressed files in a ZIP archive.
export extern "busybox unzip" [
    -l                                      # List archive files (short format)
    -c                                      # Extract files to stdout with filenames
    -p                                      # Extract files to pipe/stdout with no messages
    -t                                      # Test compressed archive data
    -n                                      # Never overwrite existing files
    -o                                      # Overwrite files WITHOUT prompting
    -q*                                     # Quiet mode (-qq even quieter)
    -j                                      # Junk paths (do not make directories)
    -K                                      # Retain setuid/setgid/tacky permissions
    -d: directory                           # Extract files into specified directory
    -x*: string                             # Exclude archive members matching pattern
    archive: path                           # ZIP archive to inspect or extract
    ...members: string                      # Specific archive members to extract
]

# --- Coreutils & filesystem applets ---------------------------------------------------------------

# Convert and copy a file with configurable block sizes and conversions.
export extern "busybox dd" [
    ...operands: ["if=" if: path | "of=" of: path | "bs=" bs: string | "ibs=" ibs: string | "obs=" obs: string | "count=" count: int | "skip=" skip: int | "seek=" seek: int | "conv=" conv: list<string@$busybox_dd_conv> | "iflag=" iflag: list<string@$busybox_dd_flags> | "oflag=" oflag: list<string@$busybox_dd_flags> | "status=" status: string@$busybox_dd_status] # dd key=value operands
]

# Report filesystem disk space usage.
export extern "busybox df" [
    --all(-a)                               # Include pseudo, duplicate, and inaccessible filesystems
    --human-readable(-h)                    # Print sizes in powers of 1024 (e.g., 1023M)
    -k                                      # Use 1024-byte blocks
    -m                                      # Use 1048576-byte (1M) blocks
    --inodes(-i)                            # List inode information instead of block usage
    --portability(-P)                       # Use the POSIX single-line output format
    --print-type(-T)                        # Print filesystem type column
    --block-size(-B): string                # Scale sizes by SIZE before printing
    --type(-t)*: string                     # Limit listing to filesystems of type TYPE
    --exclude-type(-x)*: string             # Limit listing to filesystems not of type TYPE
    ...files: path                          # Files or mountpoints to query
]

# Estimate file and directory disk space usage.
export extern "busybox du" [
    --all(-a)                               # Write counts for all files, not just directories
    --total(-c)                             # Produce a grand total
    --max-depth(-d): int                    # Print total for directory only if N or fewer levels deep
    -H                                      # Follow symlinks specified on the command line
    --human-readable(-h)                    # Print sizes in human-readable format (e.g., 1K 234M 2G)
    -k                                      # Use 1024-byte blocks
    --dereference(-L)                       # Dereference all symbolic links
    --count-links(-l)                       # Count sizes many times if hard linked
    -m                                      # Use 1M-byte blocks
    --summarize(-s)                         # Display only a total for each argument
    --one-file-system(-x)                   # Skip directories on different filesystems
    ...files: path                          # Files or directories to measure
]

# Change file mode permissions.
export extern "busybox chmod" [
    --recursive(-R)                         # Change files and directories recursively
    --changes(-c)                           # Like verbose but report only when a change is made
    --silent(-f)                            # Suppress most error messages
    --quiet                                 # Suppress most error messages
    --verbose(-v)                           # Output a diagnostic for every file processed
    mode: string                            # Octal or symbolic permission mode (e.g., 755, u+x)
    ...files: path                          # Target files or directories
]

type busybox_owner_spec = [user: string@users (":" (group: string@groups)?)? | ":" group: string@groups]

# Change file owner and group.
export extern "busybox chown" [
    --recursive(-R)                         # Operate on files and directories recursively
    --no-dereference(-h)                    # Affect symbolic links instead of referenced files
    -H                                      # Traverse command-line symlinks to directories
    -L                                      # Traverse every symbolic link to a directory
    -P                                      # Do not traverse any symbolic links
    --changes(-c)                           # Report only when an ownership change is made
    --silent(-f)                            # Suppress most error messages
    --verbose(-v)                           # Output a diagnostic for every file processed
    owner: busybox_owner_spec               # Owner and optional :group specification
    ...files: path                          # Target files or directories
]

# Change group ownership of files.
export extern "busybox chgrp" [
    --recursive(-R)                         # Operate on files and directories recursively
    --no-dereference(-h)                    # Affect symbolic links instead of referenced files
    -H                                      # Traverse command-line symlinks to directories
    -L                                      # Traverse every symbolic link to a directory
    -P                                      # Do not traverse any symbolic links
    --changes(-c)                           # Report only when a change is made
    --silent(-f)                            # Suppress most error messages
    --verbose(-v)                           # Output a diagnostic for every file processed
    group: string@groups                    # Target group name or GID
    ...files: path                          # Target files or directories
]

# Copy files and directories.
export extern "busybox cp" [
    --archive(-a)                           # Same as -dpR (preserve all, recursive)
    --recursive(-R)                         # Copy directories recursively
    -r                                      # Copy directories recursively
    -d                                      # Preserve symlinks and hard-link relationships
    --force(-f)                             # Unlink and retry if destination cannot be opened
    -H                                      # Follow command-line symbolic links in source
    --interactive(-i)                       # Prompt before overwrite
    --dereference(-L)                       # Always follow symbolic links in source
    --link(-l)                              # Hard link files instead of copying
    --no-clobber(-n)                        # Do not overwrite an existing file
    --no-dereference(-P)                    # Never follow symbolic links in source
    -p                                      # Preserve mode, ownership, and timestamps
    --symbolic-link(-s)                     # Make symbolic links instead of copying
    --update(-u)                            # Copy only when source is newer than destination
    --verbose(-v)                           # Explain what is being done
    --target-directory(-t): directory       # Copy all source arguments into DIRECTORY
    --no-target-directory(-T)               # Treat DEST as a normal file
    ...paths: path                          # Source file(s) and destination path
]

# Move or rename files.
export extern "busybox mv" [
    --force(-f)                             # Do not prompt before overwriting
    --interactive(-i)                       # Prompt before overwrite
    --no-clobber(-n)                        # Do not overwrite an existing file
    --update(-u)                            # Move only when source is newer than destination
    --verbose(-v)                           # Explain what is being done
    --target-directory(-t): directory       # Move all source arguments into DIRECTORY
    --no-target-directory(-T)               # Treat DEST as a normal file
    ...paths: path                          # Source file(s) and destination path
]

# Remove files or directories.
export extern "busybox rm" [
    --force(-f)                             # Ignore nonexistent files and never prompt
    --interactive(-i)                       # Prompt before every removal
    --recursive(-R)                         # Remove directories and their contents recursively
    -r                                      # Remove directories and their contents recursively
    --dir(-d)                               # Remove empty directories
    --verbose(-v)                           # Explain what is being done
    ...files: path                          # Files or directories to remove
]

# Remove empty directories.
export extern "busybox rmdir" [
    --parents(-p)                           # Remove directory and its empty ancestors
    --verbose(-v)                           # Output a diagnostic for every directory processed
    --ignore-fail-on-non-empty              # Ignore failures caused solely by non-empty directories
    ...dirs: directory                      # Directories to remove
]

# Make hard or symbolic links between files.
export extern "busybox ln" [
    --symbolic(-s)                          # Make symbolic links instead of hard links
    --force(-f)                             # Remove existing destination files
    --no-dereference(-n)                    # Treat destination symlink to directory as normal file
    -b                                      # Make a backup of each existing destination file
    -S: string                              # Override the usual backup suffix
    -T                                      # Treat LINK_NAME as a normal file always
    --verbose(-v)                           # Print name of each linked file
    target: path                            # Target path to link to
    link_name?: path                        # Link name or destination directory
]

# Create directories.
export extern "busybox mkdir" [
    --mode(-m): string                      # Set file permission mode (as in chmod)
    --parents(-p)                           # Make parent directories as needed without error if existing
    --verbose(-v)                           # Print a message for each created directory
    ...dirs: path                           # Directories to create
]

# Create a temporary file or directory safely.
export extern "busybox mktemp" [
    --directory(-d)                         # Create a directory, not a file
    --quiet(-q)                             # Suppress diagnostics on file/dir-creation failure
    -t                                      # Interpret TEMPLATE relative to temp directory
    --dry-run(-u)                           # Do not create anything; merely print a name
    -p: directory                           # Use DIR as prefix for temporary path
    template?: string                       # Filename template containing trailing XXXXXX
]

# Change file timestamps or create empty files.
export extern "busybox touch" [
    -a                                      # Change only the access time
    --no-create(-c)                         # Do not create any files
    --date(-d): string                      # Parse date/time string and use it instead of current time
    --no-dereference(-h)                    # Affect symbolic link itself rather than referenced file
    -m                                      # Change only the modification time
    --reference(-r): path                   # Use this file's times instead of current time
    -t: string                              # Use [[CC]YY]MMDDhhmm[.ss] timestamp
    ...files: path                          # Files to touch
]

# List directory contents.
export extern "busybox ls" [
    -1                                      # List one file per line
    --almost-all(-A)                        # Do not list implied . and ..
    --all(-a)                               # Do not ignore entries starting with .
    -C                                      # List entries by columns
    -c                                      # Use ctime for sorting (-t) or printing (-l)
    --directory(-d)                         # List directories themselves, not their contents
    --classify(-F)                          # Append indicator (one of */=>@|) to entries
    -f                                      # Do not sort; enable -a
    -g                                      # Like -l, but do not list owner
    -H                                      # Follow symbolic links listed on the command line
    --human-readable(-h)                    # With -l/-s, print sizes like 1K 234M 2G
    --inode(-i)                             # Print the index number of each file
    -k                                      # Default to 1024-byte blocks
    --dereference(-L)                       # Show information for file referenced by symlink
    -l                                      # Use a long listing format
    --numeric-uid-gid(-n)                   # Like -l, but list numeric user and group IDs
    -p                                      # Append / indicator to directories
    --quote-name(-Q)                        # Enclose entry names in double quotes
    --recursive(-R)                         # List subdirectories recursively
    --reverse(-r)                           # Reverse order while sorting
    -S                                      # Sort by file size, largest first
    --size(-s)                              # Print the allocated size of each file, in blocks
    -T: int                                 # Assume tab stops at each COLS instead of 8
    -t                                      # Sort by modification time, newest first
    -u                                      # Use access time for sorting (-t) or printing (-l)
    -v                                      # Natural sort of version numbers within text
    -w: int                                 # Set output width to COLS
    -X                                      # Sort alphabetically by entry extension
    -x                                      # List entries by lines instead of by columns
    --color[=]: string@$busybox_color_modes # Colorize file names
    --full-time                             # List full ISO timestamps in long format
    --group-directories-first               # Group directories before files
    ...paths: path                          # Files or directories to list
]

# Display file or filesystem status.
export extern "busybox stat" [
    --format(-c): string                    # Use specified format string instead of default
    --file-system(-f)                       # Display filesystem status instead of file status
    --dereference(-L)                       # Follow symbolic links
    --terse(-t)                             # Print the information in terse form
    ...files: path                          # Files or filesystems to inspect
]

# Print resolved symbolic links or canonical file names.
export extern "busybox readlink" [
    --canonicalize(-f)                      # Canonicalize by following every symlink recursively
    --no-newline(-n)                        # Do not output the trailing delimiter
    --verbose(-v)                           # Report error messages
    file: path                              # Symbolic link or path to resolve
]

# Print the resolved absolute pathname.
export extern "busybox realpath" [
    --no-symlinks(-s)                       # Do not expand symlinks
    --canonicalize-missing(-m)              # No path components need exist or be a directory
    --canonicalize-existing(-e)             # All components of the path must exist
    ...paths: path                          # Paths to canonicalize
]

# Display or set the system date and time.
export extern "busybox date" [
    --rfc-email(-R)                         # Output date and time in RFC 5322 format
    --utc(-u)                               # Print or set Coordinated Universal Time (UTC)
    --iso-8601(-I)[=]: string@[date hours minutes seconds ns] # Output ISO 8601 date/time
    --date(-d): string                      # Display time described by STRING, not 'now'
    -D: string                              # Use STRPTIME_FMT for parsing -d/-s input
    --reference(-r): path                   # Display the last modification time of FILE
    --set(-s): string                       # Set system time described by STRING
    format_or_time?: string                 # +FORMAT output specification or MMDDhhmm[[CC]YY][.ss]
]

# Delay for a specified amount of time.
export extern "busybox sleep" [
    ...durations: string                    # Duration(s) with optional s/m/h/d suffix
]

# Print real and effective user and group IDs.
export extern "busybox id" [
    --context(-Z)                           # Print only the security context of the process
    --group(-g)                             # Print only the effective group ID
    --groups(-G)                            # Print all group IDs
    --name(-n)                              # Print a name instead of a number, for -ugG
    --real(-r)                              # Print the real ID instead of the effective ID
    --user(-u)                              # Print only the effective user ID
    user?: string@users                     # User to query (default current user)
]

# Print system information.
export extern "busybox uname" [
    --all(-a)                               # Print all system information
    --kernel-name(-s)                       # Print the kernel name
    --nodename(-n)                          # Print the network node hostname
    --kernel-release(-r)                    # Print the kernel release
    --kernel-version(-v)                    # Print the kernel version
    --machine(-m)                           # Print the machine hardware name
    --processor(-p)                         # Print the processor type
    --hardware-platform(-i)                 # Print the hardware platform
    --operating-system(-o)                  # Print the operating system
]

# --- Procps & signal applets ----------------------------------------------------------------------

# Display amount of free and used system memory.
export extern "busybox free" [
    -b                                      # Display memory quantities in bytes
    -k                                      # Display memory quantities in kibibytes
    -m                                      # Display memory quantities in mebibytes
    -g                                      # Display memory quantities in gibibytes
    --human(-h)                             # Show human-readable output with unit suffixes
    -t                                      # Show a line containing RAM + swap totals
]

# Report a snapshot of current processes.
export extern "busybox ps" [
    -o*: string                             # User-defined comma-separated output columns
    -l                                      # Long format
    -T                                      # Show threads
    -w*                                     # Wide output (may be repeated for unlimited width)
    -Z                                      # Show SELinux security context
    -A                                      # Select all processes
    -e                                      # Select all processes
    -f                                      # Full-format listing
    -a                                      # Select all processes with a tty except session leaders
    -d                                      # Select all processes except session leaders
]

# Display Linux processes dynamically.
export extern "busybox top" [
    -b                                      # Batch-mode operation (non-interactive output)
    -n: int                                 # Exit after N display iterations
    -d: int                                 # Delay N seconds between screen updates
    -m                                      # Show process memory map stats instead of CPU stats
    -H                                      # Show individual threads
]

# Send a signal to processes.
export extern "busybox kill" [
    -l                                      # List signal names or translate signal number
    -s: string@signals                      # Specify signal name or number to send
    -q: int                                 # Use sigqueue(2) with integer value
    ...pids: int@processes                  # Process IDs (or signal number with -l)
]

# Kill processes by command name.
export extern "busybox killall" [
    -l                                      # List all known signal names
    -q                                      # Do not complain if no processes were killed
    -i                                      # Ask for confirmation before killing each process
    -v                                      # Report if the signal was successfully sent
    -w                                      # Wait for all killed processes to die
    -s: string@signals                      # Send this signal instead of SIGTERM
    ...names: string                        # Process command names to signal
]

# Configure kernel parameters at runtime.
export extern "busybox sysctl" [
    --values(-n)                            # Print only values without key names
    --ignore(-e)                            # Ignore errors about unknown keys
    --quiet(-q)                             # Do not display values set to stdout
    --write(-w)                             # Enable writing key=value settings
    --load(-p)?: path                       # Load sysctl settings from file (default /etc/sysctl.conf)
    --all(-a)                               # Display all values currently available
    ...keys: string                         # Kernel parameter keys or key=value pairs
]

# --- Networking applets ---------------------------------------------------------------------------

# Non-interactive network downloader.
export extern "busybox wget" [
    --continue(-c)                          # Resume getting a partially-downloaded file
    --quiet(-q)                             # Quiet mode (no output)
    --server-response(-S)                   # Print HTTP/FTP server response headers
    --output-document(-O): path             # Write documents to FILE (- for stdout)
    --directory-prefix(-P): directory       # Save files to DIRECTORY
    -Y: string@[on off]                     # Explicitly turn proxy on or off
    --user-agent(-U): string                # Identify as AGENT instead of Wget/BusyBox
    --timeout(-T): int                      # Set network read timeout in seconds
    --spider                                # Do not download anything, only check existence
    --no-check-certificate                  # Do not validate the server's TLS certificate
    --header*: string                       # Include custom HTTP header line in request
    --post-data: string                     # Use POST method and send STRING as the payload
    --post-file: path                       # Use POST method and send contents of FILE
    ...urls: string                         # URLs to download
]

# BusyBox HTTP server daemon.
export extern "busybox httpd" [
    -i                                      # Inetd mode (handle single request on stdin/stdout)
    -f                                      # Do not daemonize (stay in foreground)
    -v*                                     # Verbose logging (repeat -vv for full access/error debug)
    -p: string                              # Bind to [IP:]PORT (default 80)
    -u: string@users                        # Drop privileges to USER[:GRP]
    -c: path                                # Configuration file path (default httpd.conf)
    -d: string                              # Decode URL-escaped %XX string and exit
    -e: string                              # HTML-encode string and exit
    -h: directory                           # Server home / document root directory
    -m: string                              # Print MD5 crypt hash of password string for httpd.conf
    -r: string                              # HTTP Basic authentication realm name
]

# Arbitrary TCP and UDP connections and listens (netcat).
export extern "busybox nc" [
    -l                                      # Listen mode, for inbound connects
    -k                                      # Keep listening after client disconnects (with -l)
    -n                                      # Do not perform DNS resolution on addresses
    -p: int                                 # Local source/listen port number
    -s: string                              # Local source IP address
    -u                                      # UDP mode instead of TCP
    -v*                                     # Verbose connection reporting
    -w: int                                 # Timeout in seconds for connects and final net reads
    -i: int                                 # Delay interval in seconds for lines sent
    -z                                      # Zero-I/O mode (used for scanning)
    -f: path                                # Use file/character device instead of network socket
    -e: string@command                      # Execute program after connecting ( redirect stdin/stdout)
    host?: string@hosts                     # Destination host or bind address
    port?: int                              # Destination or listen port
]

type busybox_ip_flags = (
    -4                                      # Shortcut for -family inet (IPv4)
    -6                                      # Shortcut for -family inet6 (IPv6)
    -0                                      # Shortcut for -family link
    -f: string@$busybox_ip_families         # Protocol family
    -family: string@$busybox_ip_families    # Protocol family
    -o                                      # Output each record on a single line
    -oneline                                # Output each record on a single line
    -r                                      # Use system resolver to print DNS names
    -resolve                                # Use system resolver to print DNS names
    -s*                                     # Output more statistics
    -stats*                                 # Output more statistics
    -d                                      # Output more detailed information
    -details                                # Output more detailed information
)

const busybox_ip_objects = {
    addr: "Protocol (IPv4/IPv6) address on a device"
    address: "Protocol (IPv4/IPv6) address on a device"
    link: "Network device configuration"
    route: "Routing table entry"
    rule: "Rule in routing policy database"
    neigh: "ARP or NDISC neighbor cache entry"
    neighbour: "ARP or NDISC neighbor cache entry"
    tunnel: "Tunnel over IP"
    netns: "Manage network namespaces"
}

# Show and manipulate routing, network devices, interfaces, and tunnels.
@global [-4 -6 -0 -f -family -o -oneline -r -resolve -s -stats -d -details]
export extern "busybox ip" [
    ...busybox_ip_flags
    object?: string@$busybox_ip_objects     # Networking object to manage
    ...args: string                         # Subcommand arguments
]

# Manage IPv4/IPv6 addresses on network interfaces.
export extern "busybox ip addr" [
    action?: string@[add change replace del show list flush] # Address action
    ...args: string                         # Address, dev IFACE, scope, label, or flags
]

# Manage network device link state and attributes.
export extern "busybox ip link" [
    action?: string@[add delete set show list] # Link action
    ...args: string                         # Interface name and link parameters (up, down, mtu, address, master)
]

# Manage kernel IP routing tables.
export extern "busybox ip route" [
    action?: string@[list show flush get add del change append replace] # Route action
    ...args: string                         # Prefix, via GW, dev IFACE, table, metric, or src
]

# Manage ARP and NDISC neighbor cache entries.
export extern "busybox ip neigh" [
    action?: string@[add change replace del show flush] # Neighbor table action
    ...args: string                         # Neighbor IP, lladdr MAC, dev IFACE, or nud state
]

# Manage routing policy database rules.
export extern "busybox ip rule" [
    action?: string@[list show add del flush] # Policy routing rule action
    ...args: string                         # Rule selector (from, to, fwmark, iif, oif, lookup, prio)
]

# Manage IP-in-IP, GRE, and SIT tunnels.
export extern "busybox ip tunnel" [
    action?: string@[add change del show]   # Tunnel action
    ...args: string                         # Tunnel name, mode (gre, ipip, sit), remote, local, ttl
]

# Manage named network namespaces.
export extern "busybox ip netns" [
    action?: string@[list add delete set identify pids exec monitor] # Network namespace action
    name?: string                           # Network namespace name or PID
    ...args: string                         # Command or arguments
]

# Configure a network interface.
export extern "busybox ifconfig" [
    -a                                      # Display all interfaces, even those that are down
    interface?: string                      # Network interface name (e.g., eth0, lo)
    ...args: string                         # Address, netmask, broadcast, mtu, hw, up, down
]

# Show or manipulate the IP routing table.
export extern "busybox route" [
    -n                                      # Show numerical addresses instead of resolving hosts
    -e                                      # Use netstat-format display
    -A: string@[inet inet6]                 # Select address family
    action?: string@[add del]               # Modify routing table
    ...args: string                         # Target (-net/-host), netmask, gw, metric, dev
]

# Print network connections, routing tables, and interface statistics.
export extern "busybox netstat" [
    -l                                      # Display only listening sockets
    -a                                      # Display all sockets (listening and non-listening)
    -t                                      # Display TCP sockets
    -u                                      # Display UDP sockets
    -w                                      # Display RAW sockets
    -x                                      # Display Unix domain sockets
    -n                                      # Show numerical addresses, ports, and users
    -r                                      # Display the kernel routing tables
    -e                                      # Display extended socket/interface information
    -p                                      # Show the PID and name of the program owning each socket
]

# Send ICMP ECHO_REQUEST packets to network hosts.
export extern "busybox ping" [
    -4                                      # Use IPv4 only
    -6                                      # Use IPv6 only
    -A                                      # Adaptive ping as fast as replies arrive
    -q                                      # Quiet output (summary lines only)
    -v                                      # Verbose output
    -c: int                                 # Stop after sending N ECHO_REQUEST packets
    -s: int                                 # Number of data bytes to be sent (default 56)
    -t: int                                 # Set the IP Time to Live (TTL)
    -W: int                                 # Seconds to wait for a response per packet
    -w: int                                 # Deadline in seconds before ping exits
    -i: number                              # Wait N seconds between sending each packet
    -I: string                              # Source interface name or IP address
    host: string@hosts                      # Target host name or IP address
]

# Print the route packets take to a network host.
export extern "busybox traceroute" [
    -4                                      # Use IPv4
    -6                                      # Use IPv6
    -F                                      # Set the Don't Fragment bit
    -I                                      # Use ICMP ECHO instead of UDP datagrams
    -l                                      # Display the TTL value of the returned packet
    -n                                      # Print hop addresses numerically
    -r                                      # Bypass normal routing tables and send directly
    -v                                      # Verbose packet output
    -f: int                                 # Start from first_ttl hop instead of 1
    -i: string                              # Interface through which traceroute sends packets
    -m: int                                 # Max number of hops (max time-to-live)
    -p: int                                 # Base UDP destination port or ICMP sequence
    -q: int                                 # Number of probe packets per hop
    -s: string                              # Source IP address for outgoing packets
    -t: int                                 # Type-of-service (TOS) byte in outgoing packets
    -w: int                                 # Seconds to wait for a response to a probe
    host: string@hosts                      # Destination host name or IP address
    packetlen?: int                         # Total probe packet length in bytes
]

# Query Internet name servers.
export extern "busybox nslookup" [
    -type=: string@[a aaaa cname mx ns ptr soa srv txt any] # DNS record query type
    -port=: int                     # DNS server port
    -retry=: int                   # Number of retries
    -timeout=: int                   # Initial query timeout in seconds
    host: string@hosts                      # Hostname or IP address to look up
    server?: string@hosts                   # Optional DNS server to query
]

# --- Mount, storage, cron, syslog & kernel module applets -----------------------------------------

# Mount a filesystem.
export extern "busybox mount" [
    -a                                      # Mount all filesystems mentioned in fstab
    -f                                      # Dry run: fake mounting without mount(2) syscall
    -i                                      # Do not call /sbin/mount.<fs> helper
    -n                                      # Mount without writing in /etc/mtab
    -r                                      # Mount the filesystem read-only
    -w                                      # Mount the filesystem read/write
    -v                                      # Verbose mode
    -B                                      # Bind-mount a subtree (--bind)
    --bind                                  # Bind-mount a subtree
    -R                                      # Recursively bind-mount a subtree (--rbind)
    --rbind                                 # Recursively bind-mount a subtree
    -M                                      # Move a subtree to some other place (--move)
    --move                                  # Move a subtree to some other place
    -t: string                              # Filesystem type (e.g., ext4, tmpfs, proc, sysfs, nfs)
    -o*: list<string@$busybox_mount_opts>   # Comma-separated mount options
    -O: string                              # Limit -a set of filesystems by mount option filter
    source?: path                           # Block device, image file, or pseudo-fs name
    target?: directory                      # Mountpoint directory
]

# Unmount filesystems.
export extern "busybox umount" [
    -a                                      # Unmount all filesystems in /proc/mounts
    -d                                      # Free loop device if mount used one
    -f                                      # Force unmount (in case of unreachable NFS system)
    -l                                      # Lazy unmount: detach filesystem now, clean up later
    -n                                      # Unmount without writing in /etc/mtab
    -r                                      # If unmounting fails, try to remount read-only
    -v                                      # Verbose mode
    -t: string                              # Limit unmounted filesystems to type(s)
    ...targets: path                        # Mountpoints or block devices to unmount
]

# Periodic command scheduler daemon.
export extern "busybox crond" [
    -f                                      # Stay in foreground
    -b                                      # Run in background (default)
    -L: path                                # Log to specified file instead of syslog
    -l: int                                 # Set log level threshold (0 is most verbose, default 8)
    -d: int                                 # Set log level and log to stderr (implies -f)
    -S                                      # Log to syslog (default)
    -c: directory                           # Crontab spool directory (default /var/spool/cron/crontabs)
]

# Maintain crontab files for individual users.
export extern "busybox crontab" [
    -c: directory                           # Crontab spool directory
    -u: string@users                        # User whose crontab is to be viewed or modified
    (
        -l                                  # List user's current crontab
        | -e                                # Edit user's crontab in $VISUAL/$EDITOR
        | -r                                # Remove user's current crontab
        | file: path                        # Replace crontab from specified file (- for stdin)
    )?
]

# System logging daemon.
export extern "busybox syslogd" [
    -n                                      # Run in foreground without daemonizing
    -O: path                                # Log to given file path (default /var/log/messages)
    -l: int                                 # Local log level threshold (1-8)
    -S                                      # Smaller logging output format
    -s: int                                 # Max size in KiB before rotating log file (0 disables)
    -b: int                                 # Number of rotated log backups to keep
    -R: string                              # Send log messages to remote HOST[:PORT]
    -L                                      # Log locally as well as to remote -R host
    -C[=]: int                              # Log to shared-memory circular buffer of optional KiB size
    -D                                      # Drop consecutive duplicate lines
    -f: path                                # Use alternate syslog.conf file
    -m: int                                 # Interval in minutes between MARK lines (0 disables)
    -K                                      # Log to kernel printk buffer (/dev/kmsg)
]

# Kernel log daemon.
export extern "busybox klogd" [
    -c: int                                 # Default console log level threshold (1-8)
    -n                                      # Run in foreground
]

# Enter messages into the system log.
export extern "busybox logger" [
    -s                                      # Log the message to standard error as well as syslog
    -t: string                              # Mark every line with the specified tag
    -p: string                              # Specify priority as facility.level (e.g., daemon.notice)
    ...message: string                      # Message text (reads stdin if omitted)
]

# Print or control the kernel ring buffer.
export extern "busybox dmesg" [
    -c                                      # Clear the ring buffer after printing
    -n: int                                 # Set console kernel message logging level (1-8)
    -s: int                                 # Buffer size in bytes to query kernel ring buffer
    -r                                      # Print raw message buffer retaining <level> prefixes
]

# Add and remove modules from the Linux kernel.
export extern "busybox modprobe" [
    -a                                      # Load multiple module arguments
    -b                                      # Apply blacklist to module names too
    -D                                      # Show module dependencies (insmod commands) and exit
    -d: directory                           # Look for modules under DIR/lib/modules/`uname -r`
    -l                                      # List matching modules
    -q                                      # Quiet: do not complain about nonexistent modules
    -r                                      # Remove module (stacks) instead of inserting
    -s                                      # Report errors via syslog instead of stderr
    -v                                      # Verbose module loading output
    ...modules: string                      # Module name(s) and symbol=value parameters
]

# Insert a loadable module into the Linux kernel.
export extern "busybox insmod" [
    module: path                            # Path to .ko kernel module file
    ...params: [name: string "=" value: string] # Module parameter key=value assignments
]

# Remove a module from the Linux kernel.
export extern "busybox rmmod" [
    -w                                      # Wait until module is no longer used
    -f                                      # Force module unload
    -s                                      # Send errors to syslog instead of stderr
    -v                                      # Print verbose messages
    ...modules: string                      # Loaded kernel module names
]

# Show the status of loaded Linux kernel modules.
export extern "busybox lsmod" []

# Set up and control loop devices.
export extern "busybox losetup" [
    -a                                      # Show status of all loop devices
    -d: path                                # Disassociate loop device(s)
    -f                                      # Find first unused loop device
    -P                                      # Scan partition table on newly created loop device
    -r                                      # Set up read-only loop device
    -o: int                                 # Data start is offset N bytes into file
    loopdev?: path                          # Loop device path (e.g., /dev/loop0)
    file?: path                             # Backing image file
]

# Print block device filesystem UUIDs and labels.
export extern "busybox blkid" [
    ...devices: path                        # Optional block devices to probe (default all)
]

# Manipulate disk partition table.
export extern "busybox fdisk" [
    -l                                      # List partition tables for specified devices (or all)
    -u                                      # Give Start and End in sector units instead of cylinders
    -b: int                                 # Sector size (512, 1024, 2048, or 4096)
    -C: int                                 # Specify number of cylinders
    -H: int                                 # Specify number of heads
    -S: int                                 # Specify number of sectors per track
    ...devices: path                        # Disk block devices (e.g., /dev/sda)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
