# Composer completions

Completions for [Composer](https://getcomposer.org), the standard package manager for PHP, written in
Nushell's completion language. They target Composer 2.9 and complete, from the project's
composer.json and composer.lock (in `--working-dir` if given): installed packages (update, show,
depends, ...), requirements (remove, bump), packages the installed ones suggest (require), scripts
(run-script, and scripts run as commands), vendor binaries (exec), platform requirements
(`--ignore-platform-req`) and repositories.

```nushell
use composer-completions.nu *
```
