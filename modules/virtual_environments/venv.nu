export def --env activate [venv_dir] {
    let venv_abs_dir = ($venv_dir | path expand)
    let venv_name = ($venv_abs_dir | path basename)
    # Re-activation replaces the current venv. Keep the original PATH
    # so deactivation does not leave a previous interpreter on it.
    let old_path = ($env.VENV_OLD_PATH? | default $env.PATH)
    let env_path = [$venv_abs_dir ($venv_abs_dir | path join bin)]
    load-env {
        VENV_OLD_PATH: $old_path
        VIRTUAL_ENV: $venv_name
        PATH: ($old_path | prepend $env_path)
    }
}

export def --env deactivate [] {
    $env.PATH = $env.VENV_OLD_PATH
    hide-env VIRTUAL_ENV
    hide-env VENV_OLD_PATH

}
