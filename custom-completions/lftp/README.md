# LFTP completions

[`LFTP`](https://lftp.yar.ru/) is a file transfer program supporting many protocols (FTP, HTTP, SFTP, FISH, TORRENT). It is shell-like, reliable and can transfer several files in parallel.

## Install completion script

### Method 1: Use from Git repo

- `git clone https://github.com/nushell/nu_scripts.git`

- Add this to `$nu.config-path` file.

  ```nu
  source repo/custom-completions/lftp/lftp-completions.nu
  ```

### Method 2: Selectively copy


- Copy the _lftp-completions.nu_ to Nu standard place, with the _ssh/ssh-hosts.nu_ it reads hosts from.

  ```nu
  let dir = $nu.data-dir | path join 'completions'
  mkdir ($dir | path join lftp) ($dir | path join ssh)
  cp custom-completions/lftp/lftp-completions.nu ($dir | path join lftp)
  cp custom-completions/ssh/ssh-hosts.nu ($dir | path join ssh)
  ```

- Open `$nu.config-path` file and add this:

  ```nu
  use lftp/lftp-completions.nu *
  ```

