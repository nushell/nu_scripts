# Completions for kitty and kitten, the fast, feature-rich, GPU-based terminal emulator.

const kitty_start_modes = {
    normal: "Regular OS window (default)"
    fullscreen: "Fullscreen OS window"
    maximized: "Maximized OS window"
    minimized: "Minimized OS window"
    hidden: "Hidden headless OS window"
}

const kitty_config_presets = {
    NONE: "Ignore all config files and config-dir extras"
    none: "Do not load any kitty.conf file"
    "-": "Read configuration from standard input"
}

const kitty_session_presets = {
    none: "Ignore configured startup_session"
    "-": "Read startup session from standard input"
}

const kitty_use_password_modes = {
    if-available: "Send password when configured (default)"
    never: "Never send a remote control password"
    always: "Always use password (blank if unset)"
}

const kitty_ligature_strategies = {
    never: "Always render ligatures"
    always: "Disable ligatures everywhere in matched windows"
    cursor: "Disable ligatures when cursor is over them"
}

const kitty_complete_modes = {
    setup: "Output shell completion initialization snippet"
    zsh: "Run Zsh completion protocol"
    fish2: "Run legacy Fish completion protocol"
    bash: "Run Bash completion protocol"
}

const kitty_desktop_color_schemes = {
    light: "Prefer light appearance"
    dark: "Prefer dark appearance"
    no-preference: "No color scheme preference"
    toggle: "Toggle between light and dark"
}

const kitty_desktop_contrasts = {
    normal: "Normal UI contrast"
    high: "High UI contrast"
}

const kitty_kitten_ask_type = {
    line: "line option"
    yesno: "yesno option"
    choices: "choices option"
    password: "password option"
    file: "file option"
}

const kitty_kitten_choose_app_action = {
    open: "open option"
    print: "print option"
    list: "list option"
    forget: "forget option"
    clear-cache: "clear-cache option"
}

const kitty_kitten_choose_app_ask_in = {
    auto: "auto option"
    terminal: "terminal option"
    panel: "panel option"
}

const kitty_kitten_choose_app_output_format = {
    text: "text option"
    json: "json option"
}

const kitty_kitten_choose_app_wait_exit_code = {
    xdg-open: "xdg-open option"
    program: "program option"
}

const kitty_kitten_choose_files_mode = {
    file: "file option"
    files: "files option"
    all: "all option"
    save-file: "save-file option"
    dir: "dir option"
    save-dir: "save-dir option"
    dirs: "dirs option"
    save-files: "save-files option"
}

const kitty_kitten_choose_files_output_format = {
    text: "text option"
    json: "json option"
    shell: "shell option"
    shell-relative: "shell-relative option"
}

const kitty_kitten_choose_fonts_reload_in = {
    parent: "parent option"
    all: "all option"
    none: "none option"
}

const kitty_kitten_dnd_copy_mode = {
    auto: "auto option"
    independent: "independent option"
}

const kitty_kitten_dnd_drop_anywhere = {
    disallowed: "disallowed option"
    copy: "copy option"
    move: "move option"
}

const kitty_kitten_hints_add_trailing_space = {
    auto: "auto option"
    always: "always option"
    never: "never option"
}

const kitty_kitten_hints_linenum_action = {
    self: "self option"
    window: "window option"
    tab: "tab option"
    os_window: "os_window option"
    background: "background option"
    remote-control: "remote-control option"
}

const kitty_kitten_hints_type = {
    url: "url option"
    regex: "regex option"
    path: "path option"
    line: "line option"
    hash: "hash option"
    word: "word option"
    linenum: "linenum option"
    hyperlink: "hyperlink option"
    ip: "ip option"
}

const kitty_kitten_icat_align = {
    center: "center option"
    left: "left option"
    right: "right option"
}

const kitty_kitten_icat_engine = {
    auto: "auto option"
    builtin: "builtin option"
    magick: "magick option"
}

const kitty_kitten_icat_fit = {
    width: "width option"
    height: "height option"
    both: "both option"
    none: "none option"
}

const kitty_kitten_icat_mirror = {
    none: "none option"
    horizontal: "horizontal option"
    vertical: "vertical option"
    both: "both option"
}

const kitty_kitten_icat_passthrough = {
    detect: "detect option"
    tmux: "tmux option"
    none: "none option"
}

const kitty_kitten_icat_stdin = {
    detect: "detect option"
    yes: "yes option"
    no: "no option"
}

const kitty_kitten_icat_transfer_mode = {
    detect: "detect option"
    file: "file option"
    stream: "stream option"
    memory: "memory option"
}

const kitty_kitten_notify_urgency = {
    normal: "normal option"
    low: "low option"
    critical: "critical option"
}

const kitty_kitten_pager_role = {
    pager: "pager option"
    scrollback: "scrollback option"
}

const kitty_kitten_panel_edge = {
    top: "top option"
    bottom: "bottom option"
    left: "left option"
    right: "right option"
    background: "background option"
    center: "center option"
    center-sized: "center-sized option"
    none: "none option"
}

const kitty_kitten_panel_focus_policy = {
    not-allowed: "not-allowed option"
    exclusive: "exclusive option"
    on-demand: "on-demand option"
}

const kitty_kitten_panel_if_running = {
    ignore: "ignore option"
    new-tab: "new-tab option"
    new-window: "new-window option"
}

const kitty_kitten_panel_layer = {
    background: "background option"
    bottom: "bottom option"
    top: "top option"
    overlay: "overlay option"
}

const kitty_kitten_quick_access_terminal_if_running = {
    ignore: "ignore option"
    new-tab: "new-tab option"
    new-window: "new-window option"
}

const kitty_kitten_remote_file_mode = {
    ask: "ask option"
    edit: "edit option"
}

const kitty_kitten_resize_window_strategy = {
    window: "window option"
    edge: "edge option"
}

const kitty_kitten_run_shell_inject_self_onto_path = {
    always: "always option"
    never: "never option"
    unless-root: "unless-root option"
}

const kitty_kitten_show_key_key_mode = {
    normal: "normal option"
    application: "application option"
    kitty: "kitty option"
    unchanged: "unchanged option"
}

const kitty_kitten_ssh_symlink_strategy = {
    preserve: "preserve option"
    resolve: "resolve option"
    keep-path: "keep-path option"
}

const kitty_kitten_themes_reload_in = {
    none: "none option"
    parent: "parent option"
    all: "all option"
}

const kitty_kitten_transfer_compress = {
    auto: "auto option"
    never: "never option"
    always: "always option"
}

const kitty_kitten_transfer_direction = {
    upload: "upload option"
    download: "download option"
    send: "send option"
    receive: "receive option"
}

const kitty_kitten_transfer_mode = {
    normal: "normal option"
    mirror: "mirror option"
}

const kitty_kitten_unicode_input_emoji_variation = {
    none: "none option"
    graphic: "graphic option"
    text: "text option"
}

const kitty_kitten_unicode_input_tab = {
    previous: "previous option"
    code: "code option"
    name: "name option"
    emoticons: "emoticons option"
    favorites: "favorites option"
}

const kitty_rc_detach_window_location = {
    first: "first option"
    after: "after option"
    before: "before option"
    neighbor: "neighbor option"
    last: "last option"
    by-title: "by-title option"
    default: "default option"
}

const kitty_rc_get_text_extent = {
    screen: "screen option"
    all: "all option"
    selection: "selection option"
    first_cmd_output_on_screen: "first_cmd_output_on_screen option"
    last_cmd_output: "last_cmd_output option"
    last_visited_cmd_output: "last_visited_cmd_output option"
    last_non_empty_output: "last_non_empty_output option"
    alternate: "alternate option"
    alternate_scrollback: "alternate_scrollback option"
}

const kitty_rc_launch_dock_edge = {
    left: "left option"
    top: "top option"
    right: "right option"
    bottom: "bottom option"
}

const kitty_rc_launch_location = {
    first: "first option"
    after: "after option"
    before: "before option"
    neighbor: "neighbor option"
    last: "last option"
    vsplit: "vsplit option"
    hsplit: "hsplit option"
    split: "split option"
    by-title: "by-title option"
    default: "default option"
}

const kitty_rc_launch_os_window_state = {
    normal: "normal option"
    fullscreen: "fullscreen option"
    maximized: "maximized option"
    minimized: "minimized option"
}

const kitty_rc_launch_type = {
    window: "window option"
    window-dock: "window-dock option"
    float-window: "float-window option"
    tab: "tab option"
    tab-dock: "tab-dock option"
    float-tab: "float-tab option"
    os-window-dock: "os-window-dock option"
    float-os-window: "float-os-window option"
    os-window: "os-window option"
    os-panel: "os-panel option"
    overlay: "overlay option"
    overlay-main: "overlay-main option"
    background: "background option"
    clipboard: "clipboard option"
    primary: "primary option"
}

const kitty_rc_ls_output_format = {
    json: "json option"
    session: "session option"
}

const kitty_rc_new_window_window_type = {
    kitty: "kitty option"
    os: "os option"
}

const kitty_rc_resize_os_window_action = {
    resize: "resize option"
    toggle-fullscreen: "toggle-fullscreen option"
    toggle-maximized: "toggle-maximized option"
    toggle-visibility: "toggle-visibility option"
    hide: "hide option"
    show: "show option"
    os-panel: "os-panel option"
}

const kitty_rc_resize_os_window_unit = {
    cells: "cells option"
    pixels: "pixels option"
}

const kitty_rc_resize_window_axis = {
    horizontal: "horizontal option"
    vertical: "vertical option"
    reset: "reset option"
}

const kitty_rc_resize_window_edge_edge = {
    none: "none option"
    left: "left option"
    right: "right option"
    top: "top option"
    bottom: "bottom option"
}

const kitty_rc_resize_window_edge_operation = {
    start: "start option"
    state: "state option"
    select: "select option"
    move: "move option"
    reset: "reset option"
}

const kitty_rc_send_text_bracketed_paste = {
    disable: "disable option"
    auto: "auto option"
    enable: "enable option"
}

const kitty_rc_set_background_image_layout = {
    tiled: "tiled option"
    scaled: "scaled option"
    mirror-tiled: "mirror-tiled option"
    clamped: "clamped option"
    centered: "centered option"
    cscaled: "cscaled option"
    configured: "configured option"
}

# The kitty.conf option keys.
@refresh once
def kitty-conf-options [] {
    [
        {value: "font_family", description: "kitty.conf font_family setting"}
        {value: "bold_font", description: "kitty.conf bold_font setting"}
        {value: "italic_font", description: "kitty.conf italic_font setting"}
        {value: "bold_italic_font", description: "kitty.conf bold_italic_font setting"}
        {value: "font_size", description: "kitty.conf font_size setting"}
        {value: "force_ltr", description: "kitty.conf force_ltr setting"}
        {value: "disable_ligatures", description: "kitty.conf disable_ligatures setting"}
        {value: "box_drawing_scale", description: "kitty.conf box_drawing_scale setting"}
        {value: "undercurl_style", description: "kitty.conf undercurl_style setting"}
        {value: "underline_exclusion", description: "kitty.conf underline_exclusion setting"}
        {value: "text_composition_strategy", description: "kitty.conf text_composition_strategy setting"}
        {value: "text_fg_override_threshold", description: "kitty.conf text_fg_override_threshold setting"}
        {value: "cursor", description: "kitty.conf cursor setting"}
        {value: "cursor_text_color", description: "kitty.conf cursor_text_color setting"}
        {value: "cursor_shape", description: "kitty.conf cursor_shape setting"}
        {value: "cursor_shape_unfocused", description: "kitty.conf cursor_shape_unfocused setting"}
        {value: "cursor_beam_thickness", description: "kitty.conf cursor_beam_thickness setting"}
        {value: "cursor_underline_thickness", description: "kitty.conf cursor_underline_thickness setting"}
        {value: "cursor_blink_interval", description: "kitty.conf cursor_blink_interval setting"}
        {value: "cursor_stop_blinking_after", description: "kitty.conf cursor_stop_blinking_after setting"}
        {value: "cursor_trail", description: "kitty.conf cursor_trail setting"}
        {value: "cursor_trail_decay", description: "kitty.conf cursor_trail_decay setting"}
        {value: "cursor_trail_start_threshold", description: "kitty.conf cursor_trail_start_threshold setting"}
        {value: "cursor_trail_color", description: "kitty.conf cursor_trail_color setting"}
        {value: "scrollback_lines", description: "kitty.conf scrollback_lines setting"}
        {value: "scrollbar", description: "kitty.conf scrollbar setting"}
        {value: "scrollbar_interactive", description: "kitty.conf scrollbar_interactive setting"}
        {value: "scrollbar_jump_on_click", description: "kitty.conf scrollbar_jump_on_click setting"}
        {value: "scrollbar_width", description: "kitty.conf scrollbar_width setting"}
        {value: "scrollbar_hover_width", description: "kitty.conf scrollbar_hover_width setting"}
        {value: "scrollbar_handle_opacity", description: "kitty.conf scrollbar_handle_opacity setting"}
        {value: "scrollbar_radius", description: "kitty.conf scrollbar_radius setting"}
        {value: "scrollbar_gap", description: "kitty.conf scrollbar_gap setting"}
        {value: "scrollbar_min_handle_height", description: "kitty.conf scrollbar_min_handle_height setting"}
        {value: "scrollbar_hitbox_expansion", description: "kitty.conf scrollbar_hitbox_expansion setting"}
        {value: "scrollbar_track_opacity", description: "kitty.conf scrollbar_track_opacity setting"}
        {value: "scrollbar_track_hover_opacity", description: "kitty.conf scrollbar_track_hover_opacity setting"}
        {value: "scrollbar_handle_color", description: "kitty.conf scrollbar_handle_color setting"}
        {value: "scrollbar_track_color", description: "kitty.conf scrollbar_track_color setting"}
        {value: "progress_bar", description: "kitty.conf progress_bar setting"}
        {value: "scrollback_pager", description: "kitty.conf scrollback_pager setting"}
        {value: "scrollback_pager_history_size", description: "kitty.conf scrollback_pager_history_size setting"}
        {value: "scrollback_fill_enlarged_window", description: "kitty.conf scrollback_fill_enlarged_window setting"}
        {value: "wheel_scroll_multiplier", description: "kitty.conf wheel_scroll_multiplier setting"}
        {value: "wheel_scroll_min_lines", description: "kitty.conf wheel_scroll_min_lines setting"}
        {value: "touch_scroll_multiplier", description: "kitty.conf touch_scroll_multiplier setting"}
        {value: "pixel_scroll", description: "kitty.conf pixel_scroll setting"}
        {value: "momentum_scroll", description: "kitty.conf momentum_scroll setting"}
        {value: "mouse_hide_wait", description: "kitty.conf mouse_hide_wait setting"}
        {value: "url_color", description: "kitty.conf url_color setting"}
        {value: "url_style", description: "kitty.conf url_style setting"}
        {value: "open_url_with", description: "kitty.conf open_url_with setting"}
        {value: "url_prefixes", description: "kitty.conf url_prefixes setting"}
        {value: "detect_urls", description: "kitty.conf detect_urls setting"}
        {value: "url_excluded_characters", description: "kitty.conf url_excluded_characters setting"}
        {value: "show_hyperlink_targets", description: "kitty.conf show_hyperlink_targets setting"}
        {value: "hyperlink_target_position", description: "kitty.conf hyperlink_target_position setting"}
        {value: "underline_hyperlinks", description: "kitty.conf underline_hyperlinks setting"}
        {value: "copy_on_select", description: "kitty.conf copy_on_select setting"}
        {value: "clear_selection_on_clipboard_loss", description: "kitty.conf clear_selection_on_clipboard_loss setting"}
        {value: "paste_actions", description: "kitty.conf paste_actions setting"}
        {value: "strip_trailing_spaces", description: "kitty.conf strip_trailing_spaces setting"}
        {value: "select_by_word_characters", description: "kitty.conf select_by_word_characters setting"}
        {value: "select_by_word_characters_forward", description: "kitty.conf select_by_word_characters_forward setting"}
        {value: "click_interval", description: "kitty.conf click_interval setting"}
        {value: "focus_follows_mouse", description: "kitty.conf focus_follows_mouse setting"}
        {value: "pointer_shape_when_grabbed", description: "kitty.conf pointer_shape_when_grabbed setting"}
        {value: "default_pointer_shape", description: "kitty.conf default_pointer_shape setting"}
        {value: "pointer_shape_when_dragging", description: "kitty.conf pointer_shape_when_dragging setting"}
        {value: "drag_threshold", description: "kitty.conf drag_threshold setting"}
        {value: "clear_all_mouse_actions", description: "kitty.conf clear_all_mouse_actions setting"}
        {value: "render_interval", description: "kitty.conf render_interval setting"}
        {value: "gpu_driver", description: "kitty.conf gpu_driver setting"}
        {value: "enable_audio_bell", description: "kitty.conf enable_audio_bell setting"}
        {value: "visual_bell_duration", description: "kitty.conf visual_bell_duration setting"}
        {value: "visual_bell_color", description: "kitty.conf visual_bell_color setting"}
        {value: "window_alert_on_bell", description: "kitty.conf window_alert_on_bell setting"}
        {value: "bell_on_tab", description: "kitty.conf bell_on_tab setting"}
        {value: "command_on_bell", description: "kitty.conf command_on_bell setting"}
        {value: "macos_dock_badge_on_bell", description: "kitty.conf macos_dock_badge_on_bell setting"}
        {value: "bell_path", description: "kitty.conf bell_path setting"}
        {value: "linux_bell_theme", description: "kitty.conf linux_bell_theme setting"}
        {value: "remember_window_size", description: "kitty.conf remember_window_size setting"}
        {value: "initial_window_width", description: "kitty.conf initial_window_width setting"}
        {value: "initial_window_height", description: "kitty.conf initial_window_height setting"}
        {value: "remember_window_position", description: "kitty.conf remember_window_position setting"}
        {value: "enabled_layouts", description: "kitty.conf enabled_layouts setting"}
        {value: "window_resize_step_cells", description: "kitty.conf window_resize_step_cells setting"}
        {value: "window_resize_step_lines", description: "kitty.conf window_resize_step_lines setting"}
        {value: "window_border_width", description: "kitty.conf window_border_width setting"}
        {value: "draw_minimal_borders", description: "kitty.conf draw_minimal_borders setting"}
        {value: "window_border_radius", description: "kitty.conf window_border_radius setting"}
        {value: "draw_window_borders_for_single_window", description: "kitty.conf draw_window_borders_for_single_window setting"}
        {value: "window_margin_width", description: "kitty.conf window_margin_width setting"}
        {value: "single_window_margin_width", description: "kitty.conf single_window_margin_width setting"}
        {value: "collapse_window_margins", description: "kitty.conf collapse_window_margins setting"}
        {value: "window_padding_width", description: "kitty.conf window_padding_width setting"}
        {value: "single_window_padding_width", description: "kitty.conf single_window_padding_width setting"}
        {value: "placement_strategy", description: "kitty.conf placement_strategy setting"}
        {value: "padding_fill_strategy", description: "kitty.conf padding_fill_strategy setting"}
        {value: "active_border_color", description: "kitty.conf active_border_color setting"}
        {value: "inactive_border_color", description: "kitty.conf inactive_border_color setting"}
        {value: "bell_border_color", description: "kitty.conf bell_border_color setting"}
        {value: "inactive_text_alpha", description: "kitty.conf inactive_text_alpha setting"}
        {value: "hide_window_decorations", description: "kitty.conf hide_window_decorations setting"}
        {value: "window_logo_path", description: "kitty.conf window_logo_path setting"}
        {value: "window_logo_position", description: "kitty.conf window_logo_position setting"}
        {value: "window_logo_alpha", description: "kitty.conf window_logo_alpha setting"}
        {value: "window_logo_scale", description: "kitty.conf window_logo_scale setting"}
        {value: "resize_debounce_time", description: "kitty.conf resize_debounce_time setting"}
        {value: "resize_in_steps", description: "kitty.conf resize_in_steps setting"}
        {value: "visual_window_select_characters", description: "kitty.conf visual_window_select_characters setting"}
        {value: "confirm_os_window_close", description: "kitty.conf confirm_os_window_close setting"}
        {value: "confirm_quit_on_logout", description: "kitty.conf confirm_quit_on_logout setting"}
        {value: "window_drag_tolerance", description: "kitty.conf window_drag_tolerance setting"}
        {value: "window_title_bar", description: "kitty.conf window_title_bar setting"}
        {value: "window_title_bar_min_windows", description: "kitty.conf window_title_bar_min_windows setting"}
        {value: "window_title_template", description: "kitty.conf window_title_template setting"}
        {value: "active_window_title_template", description: "kitty.conf active_window_title_template setting"}
        {value: "window_title_bar_active_foreground", description: "kitty.conf window_title_bar_active_foreground setting"}
        {value: "window_title_bar_active_background", description: "kitty.conf window_title_bar_active_background setting"}
        {value: "window_title_bar_inactive_foreground", description: "kitty.conf window_title_bar_inactive_foreground setting"}
        {value: "window_title_bar_inactive_background", description: "kitty.conf window_title_bar_inactive_background setting"}
        {value: "window_title_bar_align", description: "kitty.conf window_title_bar_align setting"}
        {value: "tab_bar_edge", description: "kitty.conf tab_bar_edge setting"}
        {value: "tab_bar_margin_width", description: "kitty.conf tab_bar_margin_width setting"}
        {value: "tab_bar_margin_height", description: "kitty.conf tab_bar_margin_height setting"}
        {value: "tab_bar_style", description: "kitty.conf tab_bar_style setting"}
        {value: "tab_bar_filter", description: "kitty.conf tab_bar_filter setting"}
        {value: "tab_bar_align", description: "kitty.conf tab_bar_align setting"}
        {value: "tab_bar_show_new_tab_button", description: "kitty.conf tab_bar_show_new_tab_button setting"}
        {value: "tab_bar_min_tabs", description: "kitty.conf tab_bar_min_tabs setting"}
        {value: "tab_switch_strategy", description: "kitty.conf tab_switch_strategy setting"}
        {value: "tab_fade", description: "kitty.conf tab_fade setting"}
        {value: "tab_separator", description: "kitty.conf tab_separator setting"}
        {value: "tab_powerline_style", description: "kitty.conf tab_powerline_style setting"}
        {value: "tab_activity_symbol", description: "kitty.conf tab_activity_symbol setting"}
        {value: "tab_title_max_length", description: "kitty.conf tab_title_max_length setting"}
        {value: "tab_title_max_lines", description: "kitty.conf tab_title_max_lines setting"}
        {value: "tab_title_wrap", description: "kitty.conf tab_title_wrap setting"}
        {value: "tab_title_template", description: "kitty.conf tab_title_template setting"}
        {value: "active_tab_title_template", description: "kitty.conf active_tab_title_template setting"}
        {value: "active_tab_foreground", description: "kitty.conf active_tab_foreground setting"}
        {value: "active_tab_background", description: "kitty.conf active_tab_background setting"}
        {value: "active_tab_font_style", description: "kitty.conf active_tab_font_style setting"}
        {value: "inactive_tab_foreground", description: "kitty.conf inactive_tab_foreground setting"}
        {value: "inactive_tab_background", description: "kitty.conf inactive_tab_background setting"}
        {value: "inactive_tab_font_style", description: "kitty.conf inactive_tab_font_style setting"}
        {value: "tab_bar_background", description: "kitty.conf tab_bar_background setting"}
        {value: "tab_bar_margin_color", description: "kitty.conf tab_bar_margin_color setting"}
        {value: "foreground", description: "kitty.conf foreground setting"}
        {value: "background", description: "kitty.conf background setting"}
        {value: "background_opacity", description: "kitty.conf background_opacity setting"}
        {value: "background_blur", description: "kitty.conf background_blur setting"}
        {value: "transparent_background_colors", description: "kitty.conf transparent_background_colors setting"}
        {value: "dynamic_background_opacity", description: "kitty.conf dynamic_background_opacity setting"}
        {value: "background_image", description: "kitty.conf background_image setting"}
        {value: "background_image_layout", description: "kitty.conf background_image_layout setting"}
        {value: "background_image_linear", description: "kitty.conf background_image_linear setting"}
        {value: "background_tint", description: "kitty.conf background_tint setting"}
        {value: "background_tint_gaps", description: "kitty.conf background_tint_gaps setting"}
        {value: "dim_opacity", description: "kitty.conf dim_opacity setting"}
        {value: "selection_foreground", description: "kitty.conf selection_foreground setting"}
        {value: "selection_background", description: "kitty.conf selection_background setting"}
        {value: "palette_generate", description: "kitty.conf palette_generate setting"}
        {value: "color0", description: "kitty.conf color0 setting"}
        {value: "color8", description: "kitty.conf color8 setting"}
        {value: "color1", description: "kitty.conf color1 setting"}
        {value: "color9", description: "kitty.conf color9 setting"}
        {value: "color2", description: "kitty.conf color2 setting"}
        {value: "color10", description: "kitty.conf color10 setting"}
        {value: "color3", description: "kitty.conf color3 setting"}
        {value: "color11", description: "kitty.conf color11 setting"}
        {value: "color4", description: "kitty.conf color4 setting"}
        {value: "color12", description: "kitty.conf color12 setting"}
        {value: "color5", description: "kitty.conf color5 setting"}
        {value: "color13", description: "kitty.conf color13 setting"}
        {value: "color6", description: "kitty.conf color6 setting"}
        {value: "color14", description: "kitty.conf color14 setting"}
        {value: "color7", description: "kitty.conf color7 setting"}
        {value: "color15", description: "kitty.conf color15 setting"}
        {value: "mark1_foreground", description: "kitty.conf mark1_foreground setting"}
        {value: "mark1_background", description: "kitty.conf mark1_background setting"}
        {value: "mark2_foreground", description: "kitty.conf mark2_foreground setting"}
        {value: "mark2_background", description: "kitty.conf mark2_background setting"}
        {value: "mark3_foreground", description: "kitty.conf mark3_foreground setting"}
        {value: "mark3_background", description: "kitty.conf mark3_background setting"}
        {value: "shell", description: "kitty.conf shell setting"}
        {value: "editor", description: "kitty.conf editor setting"}
        {value: "close_on_child_death", description: "kitty.conf close_on_child_death setting"}
        {value: "allow_remote_control", description: "kitty.conf allow_remote_control setting"}
        {value: "listen_on", description: "kitty.conf listen_on setting"}
        {value: "custom_shaders", description: "kitty.conf custom_shaders setting"}
        {value: "update_check_interval", description: "kitty.conf update_check_interval setting"}
        {value: "auto_reload_config", description: "kitty.conf auto_reload_config setting"}
        {value: "startup_session", description: "kitty.conf startup_session setting"}
        {value: "restore_session_after_logout", description: "kitty.conf restore_session_after_logout setting"}
        {value: "clipboard_control", description: "kitty.conf clipboard_control setting"}
        {value: "clipboard_max_size", description: "kitty.conf clipboard_max_size setting"}
        {value: "file_transfer_confirmation_bypass", description: "kitty.conf file_transfer_confirmation_bypass setting"}
        {value: "allow_hyperlinks", description: "kitty.conf allow_hyperlinks setting"}
        {value: "shell_integration", description: "kitty.conf shell_integration setting"}
        {value: "allow_cloning", description: "kitty.conf allow_cloning setting"}
        {value: "clone_source_strategies", description: "kitty.conf clone_source_strategies setting"}
        {value: "notify_on_cmd_finish", description: "kitty.conf notify_on_cmd_finish setting"}
        {value: "term", description: "kitty.conf term setting"}
        {value: "terminfo_type", description: "kitty.conf terminfo_type setting"}
        {value: "forward_stdio", description: "kitty.conf forward_stdio setting"}
        {value: "wayland_titlebar_color", description: "kitty.conf wayland_titlebar_color setting"}
        {value: "macos_titlebar_color", description: "kitty.conf macos_titlebar_color setting"}
        {value: "macos_option_as_alt", description: "kitty.conf macos_option_as_alt setting"}
        {value: "macos_hide_from_tasks", description: "kitty.conf macos_hide_from_tasks setting"}
        {value: "macos_quit_when_last_window_closed", description: "kitty.conf macos_quit_when_last_window_closed setting"}
        {value: "macos_window_resizable", description: "kitty.conf macos_window_resizable setting"}
        {value: "macos_thicken_font", description: "kitty.conf macos_thicken_font setting"}
        {value: "macos_traditional_fullscreen", description: "kitty.conf macos_traditional_fullscreen setting"}
        {value: "macos_fullscreen_ignore_safe_area_insets", description: "kitty.conf macos_fullscreen_ignore_safe_area_insets setting"}
        {value: "macos_use_physical_screen_frame", description: "kitty.conf macos_use_physical_screen_frame setting"}
        {value: "macos_ns_window_layer", description: "kitty.conf macos_ns_window_layer setting"}
        {value: "macos_show_window_title_in", description: "kitty.conf macos_show_window_title_in setting"}
        {value: "macos_menubar_title_max_length", description: "kitty.conf macos_menubar_title_max_length setting"}
        {value: "macos_custom_beam_cursor", description: "kitty.conf macos_custom_beam_cursor setting"}
        {value: "macos_colorspace", description: "kitty.conf macos_colorspace setting"}
        {value: "linux_display_server", description: "kitty.conf linux_display_server setting"}
        {value: "ime_preedit_style", description: "kitty.conf ime_preedit_style setting"}
        {value: "wayland_enable_ime", description: "kitty.conf wayland_enable_ime setting"}
        {value: "kitty_mod", description: "kitty.conf kitty_mod setting"}
        {value: "remap_modifiers", description: "kitty.conf remap_modifiers setting"}
        {value: "clear_all_shortcuts", description: "kitty.conf clear_all_shortcuts setting"}
        {value: "map_timeout", description: "kitty.conf map_timeout setting"}
    ]
}

# Built-in kitty window layout names.
@refresh once
def kitty-layout-names [] {
    [
        {value: "splits", description: "Arbitrary horizontal and vertical splits"}
        {value: "tall", description: "One or more full-height main windows on the left"}
        {value: "fat", description: "One or more full-width main windows on the top"}
        {value: "grid", description: "Windows arranged in an automatic grid"}
        {value: "horizontal", description: "Windows arranged side-by-side horizontally"}
        {value: "vertical", description: "Windows arranged stacked vertically"}
        {value: "stack", description: "Single maximized window filling the tab"}
    ]
}

# Built-in kitten names for `kitty @ kitten`.
@refresh once
def kitty-kitten-names [] {
    [
        {value: "icat", description: "Display images in the terminal"}
        {value: "diff", description: "Side-by-side terminal diff viewer"}
        {value: "ssh", description: "SSH wrapper with automatic shell integration and terminfo"}
        {value: "themes", description: "Preview and apply kitty color themes"}
        {value: "unicode-input", description: "Interactive Unicode character picker"}
        {value: "clipboard", description: "Read and write the system clipboard via OSC 52"}
        {value: "panel", description: "Draw a GPU-accelerated desktop dock/wallpaper panel"}
        {value: "quick-access-terminal", description: "Toggle a quake-style quick-access terminal panel"}
        {value: "resize-window", description: "Interactively resize the active kitty window"}
        {value: "notify", description: "Send desktop notifications from terminal programs"}
        {value: "transfer", description: "Transfer files over the TTY across SSH sessions"}
        {value: "hyperlinked-grep", description: "Run ripgrep with clickable kitty OSC 8 file hyperlinks"}
        {value: "query-terminal", description: "Query terminal capabilities, version, and font metrics"}
        {value: "broadcast", description: "Broadcast typed text to multiple kitty windows"}
        {value: "remote-file", description: "Edit, view, or download files over SSH inside kitty"}
        {value: "dnd", description: "Drag and drop files to or from terminal programs"}
        {value: "hints", description: "Select and act on text fragments on screen by keyboard hints"}
        {value: "choose-files", description: "Fast TUI file and directory picker"}
        {value: "choose-fonts", description: "Interactive font family and feature selector"}
        {value: "choose-app", description: "Fast desktop application launcher"}
        {value: "command-palette", description: "Interactive fuzzy command palette for kitty actions"}
        {value: "show-key", description: "Show key codes generated by the terminal as keys are pressed"}
        {value: "mouse-demo", description: "Demonstrate kitty SGR-pixel and multibutton mouse reporting"}
        {value: "ask", description: "Prompt the user for text, passwords, or choices"}
        {value: "run-shell", description: "Run the user's shell with kitty shell integration enabled"}
        {value: "update-self", description: "Update the standalone kitten binary in place"}
        {value: "edit-in-kitty", description: "Edit a local or remote file in a kitty overlay window"}
        {value: "pager", description: "Internal scrollback pager kitten"}
    ]
}

# Common scroll amount presets for `kitty @ scroll-window`.
@refresh once
def kitty-scroll-amounts [] {
    [
        {value: "1", description: "Scroll down one line"}
        {value: "-1", description: "Scroll up one line"}
        {value: "1p", description: "Scroll down one page"}
        {value: "-1p", description: "Scroll up one page"}
        {value: "0.5p", description: "Scroll down half a page"}
        {value: "-0.5p", description: "Scroll up half a page"}
        {value: "start", description: "Scroll to top of scrollback"}
        {value: "end", description: "Scroll to bottom of screen"}
        {value: "prev-cmd-output", description: "Scroll to previous shell prompt output"}
        {value: "next-cmd-output", description: "Scroll to next shell prompt output"}
    ]
}

# Control socket address (`unix:/path`, `unix:@abstract`, or `tcp:host:port`).
type kitty-listen-on = [
    "unix:@" abstract: string
    | "unix:" socket: path
    | "tcp:" host: string@hosts ":" port: int
]

# Configuration file path or `NONE` / `-`.
type kitty-config-target = [preset: string@$kitty_config_presets | file: path]

# Startup session path or `none` / `-`.
type kitty-session-target = [preset: string@$kitty_session_presets | file: path]

# `key=value` configuration override for `kitty -o` / `--override`.
type kitty-override-kv = [key: string@kitty-conf-options "=" value: text]

# `KEY=VALUE` (or `KEY=`) environment/user variable assignment.
type kitty-env-kv = [name: string@env "=" (value: text)?]

# Screen pixel position `XxY` (e.g. `10x20`).
type kitty-screen-pos = [x: int "x" y: int]

# Remote SSH target `[user@]host[:port]`.
type kitty-ssh-target = [(user: string@users "@")? host: string@hosts (":" port: int)?]

# Global remote-control flags shared by `kitty @` and `kitten @`.
type kitty-rc-global-opts = (
    --to: kitty-listen-on                               # Address of kitty instance (unix: or tcp:host:port)
    --password: string                                  # Remote control password
    --password-file: path                               # File containing remote control password
    --password-env: string@env                          # Environment variable holding remote control password
    --use-password: string@$kitty_use_password_modes    # Password usage policy (if-available, never, always)
)

# Launch the kitty GPU terminal emulator.
@example "Run a command in a new terminal window" "kitty <command>"
@example "Open a terminal with a fixed operating system window title" 'kitty -T "<title>"'
@example "Open a terminal using the built-in defaults" "kitty -c NONE"
export extern kitty [
    --class(--app-id): string                           # Set Wayland app_id or X11 WM_CLASS class part
    --name(--os-window-tag): string                     # Set Wayland window tag or X11 WM_CLASS name part
    --title(-T): string                                 # Permanently fix the OS window title
    --config(-c)*: kitty-config-target                  # Configuration file path(s), NONE, or -
    --override(-o)*: kitty-override-kv                  # Override individual kitty.conf option (key=value)
    --directory(-d --working-directory): directory      # Working directory when launching
    --detach                                            # Detach from controlling terminal
    --detached-log: path                                # Log file for stdout/stderr when --detach is used
    --session: kitty-session-target                     # Startup session file, none, or -
    --hold                                              # Remain open at shell prompt after child exits
    --exit-code-from-first-window                       # Exit with the exit status of the first window
    --single-instance(-1)                               # Open window in existing kitty instance if running
    --instance-group: string                            # Group identifier for --single-instance
    --wait-for-single-instance-window-close             # Wait until the single-instance window closes
    --listen-on: kitty-listen-on                        # Listen on unix:<path>, unix:@<name>, or tcp:<host>:<port>
    --start-as: string@$kitty_start_modes               # Initial OS window state
    --position: kitty-screen-pos                        # Initial OS window screen position (e.g. 10x20)
    --grab-keyboard                                     # Inhibit OS global shortcuts while focused
    --dump-commands                                     # Dump commands received from child process to stdout
    --replay-commands: path                             # Replay previously dumped commands from file
    --dump-bytes: path                                  # Store raw bytes received from child process in file
    --debug-rendering(--debug-gl)                       # Check all OpenGL/rendering calls for errors
    --debug-input(--debug-keyboard)                     # Log key and mouse input events as received
    --debug-font-fallback                               # Log fallback font selection diagnostics
    --debug-startup                                     # Print startup phase timing breakdown
    --watcher: path                                     # Deprecated window event watcher Python script
    --execute(-e)                                       # Compatibility marker preceding program arguments
    --version(-v)                                       # Print kitty version and exit
    --help(-h)                                          # Show help for kitty CLI options
    ...program: string@command                          # Program and arguments to run inside kitty
]

# Invoke a kitty `+entrypoint` helper tool.
export extern kitty [
    (
        +open                                           # Open URLs or files according to open-actions.conf
        | +launch                                       # Run a Python script with full kitty module access
        | +runpy                                        # Execute inline Python code inside kitty's interpreter
        | +shebang                                      # Run a script via kitty shebang confirmation handler
        | +hold                                         # Execute a command and wait for Enter before exiting
        | +complete                                     # Run shell completion setup or query engine
        | +kitten                                       # Run a built-in or custom kitten tool
        | +icat                                         # Display images in the terminal (alias of kitten icat)
        | +list-fonts                                   # List available monospace fonts on the system
    )
]

# Open files or URLs in kitty using open-actions rules.
export extern "kitty +open" [
    ...args: string@(argv-of kitty)                     # Kitty options and URLs/file paths to open
]

# Run a Python script or package directory inside kitty's embedded Python runtime.
export extern "kitty +launch" [
    script: path                                        # Python script path (or :name on PATH)
    ...args: string                                     # Arguments passed to the Python script
]

# Execute a Python statement string inside kitty's embedded Python runtime.
export extern "kitty +runpy" [
    code: string                                        # Python code string to execute
    ...args: string                                     # Extra sys.argv arguments
]

# Confirm and execute an executable/script via kitty's shebang runner.
export extern "kitty +shebang" [
    script: path                                        # Script path to execute
    ...args: string                                     # Script arguments
]

# Run a command and hold the terminal open until Enter is pressed.
export extern "kitty +hold" [
    ...command: string@command                          # Command and arguments to run
]

# Generate or answer shell completions for kitty.
export extern "kitty +complete" [
    mode: string@$kitty_complete_modes                  # Completion mode
    ...args: string                                     # Shell name or completion words
]

# Run a kitty kitten tool (`kitty +kitten <tool>`).
@example "Choose and apply a color theme interactively (updates `kitty.conf`)" "kitty +kitten themes"
@example "Display an image in a terminal that supports the kitty graphics protocol" 'kitty +kitten icat "<path_to_image>"'
export extern "kitty +kitten" [
    ...args: string@(argv-of kitten)                    # Kitten name and arguments
]

# Display images in the terminal (`kitty +icat`).
export extern "kitty +icat" [
    ...args: string@(argv-of "kitten icat")             # Arguments forwarded to kitten icat
]

# List all system fonts usable by kitty.
export extern "kitty +list-fonts" [
    --psnames                                           # Show PostScript names for each font face
    --help(-h)                                          # Show help for +list-fonts
]

# Control a running kitty instance remotely (`kitty @`).
@global [--to --password --password-file --password-env --use-password]
export extern "kitty @" [
    ...kitty-rc-global-opts
    --help(-h)                                          # Show remote control help
]

# Standalone kitty kitten runner and remote control client.
export extern kitten [
    --version                                           # Print kitten version and exit
    --help(-h)                                          # Show available kittens and help
]

# Control a running kitty instance remotely (`kitten @`).
@global [--to --password --password-file --password-env --use-password]
export extern "kitten @" [
    ...kitty-rc-global-opts
    --help(-h)                                          # Show remote control help
]

# Shared flags for `action` remote control command.
type kitty-rc-action-flags = (
    --match(-m): string                        # The window to match.
    --self                                     # Run the action on the window this command is run in instead of the active w
    --no-response                              # Don't wait for a response indicating the success of the action. Note that u
    --help(-h)                                 # Show help for action
)

# Run the specified mappable action.
export extern "kitty @ action" [
    ...kitty-rc-action-flags
    arg: string                                # Required argument
    ...args: string                            # Additional arguments
]

# Run the specified mappable action.
export extern "kitten @ action" [
    ...kitty-rc-action-flags
    arg: string                                # Required argument
    ...args: string                            # Additional arguments
]

# Shared flags for `close-tab` remote control command.
type kitty-rc-close-tab-flags = (
    --match(-m): string                        # The tab to match.
    --no-response                              # Don't wait for a response indicating the success of the action. Note that u
    --self                                     # Close the tab of the window this command is run in, rather than the active
    --ignore-no-match                          # Do not return an error if no tabs are matched to be closed.
    --help(-h)                                 # Show help for close-tab
)

# Close the specified tabs.
export extern "kitty @ close-tab" [
    ...kitty-rc-close-tab-flags
]

# Close the specified tabs.
export extern "kitten @ close-tab" [
    ...kitty-rc-close-tab-flags
]

# Shared flags for `close-window` remote control command.
type kitty-rc-close-window-flags = (
    --match(-m): string                        # The window to match.
    --no-response                              # Don't wait for a response indicating the success of the action. Note that u
    --self                                     # Close the window this command is run in, rather than the active window.
    --ignore-no-match                          # Do not return an error if no windows are matched to be closed.
    --help(-h)                                 # Show help for close-window
)

# Close the specified windows.
export extern "kitty @ close-window" [
    ...kitty-rc-close-window-flags
]

# Close the specified windows.
export extern "kitten @ close-window" [
    ...kitty-rc-close-window-flags
]

# Shared flags for `create-marker` remote control command.
type kitty-rc-create-marker-flags = (
    --match(-m): string                        # The window to match.
    --self                                     # Apply marker to the window this command is run in, rather than the active w
    --help(-h)                                 # Show help for create-marker
)

# Create a marker that highlights specified text.
export extern "kitty @ create-marker" [
    ...kitty-rc-create-marker-flags
    ...args: string                            # Command arguments
]

# Create a marker that highlights specified text.
export extern "kitten @ create-marker" [
    ...kitty-rc-create-marker-flags
    ...args: string                            # Command arguments
]

# Shared flags for `detach-tab` remote control command.
type kitty-rc-detach-tab-flags = (
    --target-tab(-t): string                   # The tab to match.
    --self                                     # Detach the tab this command is run in, rather than the active tab.
    --help(-h)                                 # Show help for detach-tab
)

# Detach the specified tabs and place them in a different/new OS window.
export extern "kitty @ detach-tab" [
    ...kitty-rc-detach-tab-flags
]

# Detach the specified tabs and place them in a different/new OS window.
export extern "kitten @ detach-tab" [
    ...kitty-rc-detach-tab-flags
]

# Shared flags for `detach-window` remote control command.
type kitty-rc-detach-window-flags = (
    --match(-m): string                        # The window to match.
    --target-tab(-t): string                   # The tab to match.
    --self                                     # Detach the window this command is run in, rather than the active window.
    --stay-in-tab                              # Keep the focus on a window in the currently focused tab after moving the sp
    --tab-title: string                        # The title for the tab, when moving to a newly created tab.
    --location: string@$kitty_rc_detach_window_location # Where to place the newly created tab, when moving to a new tab. after and b
    --create-if-missing                        # If no tab matches kitten @ detach-window --target-tab, create a new tab and
    --help(-h)                                 # Show help for detach-window
)

# Detach the specified windows and place them in a different/new tab.
export extern "kitty @ detach-window" [
    ...kitty-rc-detach-window-flags
]

# Detach the specified windows and place them in a different/new tab.
export extern "kitten @ detach-window" [
    ...kitty-rc-detach-window-flags
]

# Shared flags for `disable-ligatures` remote control command.
type kitty-rc-disable-ligatures-flags = (
    --match(-m): string                        # The window to match.
    --match-tab(-t): string                    # The tab to match.
    --all(-a)                                  # By default, ligatures are only affected in the active window. This option w
    --help(-h)                                 # Show help for disable-ligatures
)

# Control ligature rendering.
export extern "kitty @ disable-ligatures" [
    ...kitty-rc-disable-ligatures-flags
    strategy: string@$kitty_ligature_strategies # Ligature rendering strategy
]

# Control ligature rendering.
export extern "kitten @ disable-ligatures" [
    ...kitty-rc-disable-ligatures-flags
    strategy: string@$kitty_ligature_strategies # Ligature rendering strategy
]

# Shared flags for `env` remote control command.
type kitty-rc-env-flags = (
    --help(-h)                                 # Show help for env
)

# Change environment variables seen by future children.
export extern "kitty @ env" [
    ...kitty-rc-env-flags
    var: kitty-env-kv                          # Environment variable KEY=VALUE or KEY=
    ...vars: kitty-env-kv                      # Additional KEY=VALUE assignments
]

# Change environment variables seen by future children.
export extern "kitten @ env" [
    ...kitty-rc-env-flags
    var: kitty-env-kv                          # Environment variable KEY=VALUE or KEY=
    ...vars: kitty-env-kv                      # Additional KEY=VALUE assignments
]

# Shared flags for `focus-tab` remote control command.
type kitty-rc-focus-tab-flags = (
    --match(-m): string                        # The tab to match.
    --no-response                              # Don't wait for a response indicating the success of the action. Note that u
    --help(-h)                                 # Show help for focus-tab
)

# Focus the specified tab.
export extern "kitty @ focus-tab" [
    ...kitty-rc-focus-tab-flags
]

# Focus the specified tab.
export extern "kitten @ focus-tab" [
    ...kitty-rc-focus-tab-flags
]

# Shared flags for `focus-window` remote control command.
type kitty-rc-focus-window-flags = (
    --match(-m): string                        # The window to match.
    --no-response                              # Don't wait for a response from kitty. This means that even if no matching w
    --help(-h)                                 # Show help for focus-window
)

# Focus the specified window.
export extern "kitty @ focus-window" [
    ...kitty-rc-focus-window-flags
]

# Focus the specified window.
export extern "kitten @ focus-window" [
    ...kitty-rc-focus-window-flags
]

# Shared flags for `get-colors` remote control command.
type kitty-rc-get-colors-flags = (
    --match(-m): string                        # The window to match.
    --configured(-c)                           # Instead of outputting the colors for the specified window, output the curre
    --help(-h)                                 # Show help for get-colors
)

# Get terminal colors.
export extern "kitty @ get-colors" [
    ...kitty-rc-get-colors-flags
]

# Get terminal colors.
export extern "kitten @ get-colors" [
    ...kitty-rc-get-colors-flags
]

# Shared flags for `get-text` remote control command.
type kitty-rc-get-text-flags = (
    --match(-m): string                        # The window to match.
    --extent: string@$kitty_rc_get_text_extent # What text to get. The default of screen means all text currently on the scr
    --ansi                                     # By default, only plain text is returned. With this flag, the text will incl
    --add-cursor                               # Add ANSI escape codes specifying the cursor position and style to the end o
    --add-wrap-markers                         # Add carriage returns at every line wrap location (where long lines are wrap
    --clear-selection                          # Clear the selection in the matched window, if any.
    --self                                     # Get text from the window this command is run in, rather than the active win
    --help(-h)                                 # Show help for get-text
)

# Get text from the specified window.
export extern "kitty @ get-text" [
    ...kitty-rc-get-text-flags
]

# Get text from the specified window.
export extern "kitten @ get-text" [
    ...kitty-rc-get-text-flags
]

# Shared flags for `goto-layout` remote control command.
type kitty-rc-goto-layout-flags = (
    --match(-m): string                        # The tab to match.
    --help(-h)                                 # Show help for goto-layout
)

# Set the window layout.
export extern "kitty @ goto-layout" [
    ...kitty-rc-goto-layout-flags
    layout: string@kitty-layout-names          # Target layout name (e.g. splits, tall, stack)
]

# Set the window layout.
export extern "kitten @ goto-layout" [
    ...kitty-rc-goto-layout-flags
    layout: string@kitty-layout-names          # Target layout name (e.g. splits, tall, stack)
]

# Shared flags for `kitten` remote control command.
type kitty-rc-kitten-flags = (
    --match(-m): string                        # The window to match.
    --help(-h)                                 # Show help for kitten
)

# Run a kitten.
export extern "kitty @ kitten" [
    ...kitty-rc-kitten-flags
    kitten_name: string@kitty-kitten-names     # Name of kitten to execute
    ...args: string                            # Arguments forwarded to the kitten
]

# Run a kitten.
export extern "kitten @ kitten" [
    ...kitty-rc-kitten-flags
    kitten_name: string@kitty-kitten-names     # Name of kitten to execute
    ...args: string                            # Arguments forwarded to the kitten
]

# Shared flags for `last-used-layout` remote control command.
type kitty-rc-last-used-layout-flags = (
    --match(-m): string                        # The tab to match.
    --all(-a)                                  # Change the layout in all tabs.
    --no-response                              # Don't wait for a response from kitty. This means that even if no matching t
    --help(-h)                                 # Show help for last-used-layout
)

# Switch to the last used layout.
export extern "kitty @ last-used-layout" [
    ...kitty-rc-last-used-layout-flags
]

# Switch to the last used layout.
export extern "kitten @ last-used-layout" [
    ...kitty-rc-last-used-layout-flags
]

# Shared flags for `launch` remote control command.
type kitty-rc-launch-flags = (
    --match(-m): string                        # The tab to match.
    --wait-for-child-to-exit                   # Wait until the launched program exits and print out its exit code. The exit
    --response-timeout: number                 # The time in seconds to wait for the started process to exit, when using the
    --no-response                              # Do not print out the id of the newly created window.
    --self                                     # If specified the tab containing the window this command is run in is used i
    --source-window: string                    # A match expression to select the window from which data such as title, colo
    --window-title: string                     # The title to set for the new window. By default, title is controlled by the
    --title: string                           # The title to set for the new window (alias of --window-title)
    --tab-title: string                        # The title for the new tab if launching in a new tab. By default, the title
    --type: string@$kitty_rc_launch_type       # Where to launch the child process:
    --dock-spec*: string                       # The placement of a window-dock, tab-dock or os-window-dock window, as setti
    --dock-edge: string@$kitty_rc_launch_dock_edge # Edge of the window/tab/OS window at which to dock
    --dock-size: string                        # Set dock-size
    --dock-skip-focus                          # Set dock-skip-focus
    --float-spec*: string                      # The placement and appearance of a float-window, float-tab or float-os-windo
    --keep-focus                               # Keep the focus on the currently active window instead of switching to the n
    --dont-take-focus                                   # Keep the focus on the currently active window instead (alias of --keep-focus)
    --focus-existing: string                   # A match expression to select an existing window or tab. If a match is found
    --cwd: directory                           # The working directory for the newly launched child. Use the special value c
    --add-to-session: string                   # Add the newly created window/tab to the specified session. Use . to add to
    --env*: kitty-env-kv                       # Environment variable KEY=VALUE for the launched child
    --var*: string                             # User variables to set in the created window. Can be specified multiple time
    --hold                                     # Keep the window open even after the command being executed exits, at a shel
    --copy-colors                              # Set the colors of the newly created window to be the same as the colors in
    --copy-cmdline                             # Ignore any specified command line and instead use the command line from the
    --copy-env                                 # Copy the environment variables from the source window into the newly launch
    --location: string@$kitty_rc_launch_location # Where to place the newly created window when it is added to a tab which alr
    --next-to: string                          # A match expression to select the window next to which the new window is cre
    --bias: number                             # The bias used to alter the size of the window. It controls what fraction of
    --allow-remote-control                     # Programs running in this window can control kitty (even if remote control i
    --remote-control-password*: string         # Scoped remote control password allowed for this window
    --stdin-add-formatting                     # When using --stdin-source add formatting escape codes, without this only pl
    --stdin-add-line-wrap-markers              # When using --stdin-source add a carriage return at every line wrap location
    --marker: string                           # Create a marker that highlights text in the newly created window. The synta
    --os-window-class: string                  # Set the WM_CLASS property on X11 and the application id property on Wayland
    --os-window-name: string                   # Set the WM_NAME property on X11 for the newly created OS Window when using
    --os-window-title: string                  # Set the title for the newly created OS window. This title will override any
    --os-window-state: string@$kitty_rc_launch_os_window_state # The initial state for the newly created OS Window.
    --os-window-position: string               # The position, for example 10x20, on screen at which to place the newly crea
    --logo: path                               # Path to a PNG image to use as the logo for the newly created window. See wi
    --logo-position: path                      # The position for the window logo. Only takes effect if --logo is specified
    --logo-alpha: number                       # The amount the window logo should be faded into the background. Only takes
    --color*: string                           # Change colors in the newly launched window. You can either specify a path t
    --spacing*: string                         # Set the margin and padding for the newly created window. val Can be specifi
    --watcher(-w)*: path                       # Path to a Python file. Appropriately named functions in this file will be c
    --os-panel*: string                        # Options to control the creation of desktop panels. Takes the same settings
    --hold-after-ssh                           # When using --cwd=current or similar from a window that is running the ssh k
    --help(-h)                                 # Show help for launch
)

# Run an arbitrary process in a new window/tab.
export extern "kitty @ launch" [
    ...kitty-rc-launch-flags
    ...args: string@command                    # Program and arguments to launch
]

# Run an arbitrary process in a new window/tab.
export extern "kitten @ launch" [
    ...kitty-rc-launch-flags
    ...args: string@command                    # Program and arguments to launch
]

# Shared flags for `load-config` remote control command.
type kitty-rc-load-config-flags = (
    --ignore-overrides                         # By default, any config overrides previously specified at the kitty invocati
    --override(-o)*: kitty-override-kv         # Override individual configuration options, can be specified multiple times
    --no-response                              # Don't wait for a response indicating the success of the action. Note that u
    --help(-h)                                 # Show help for load-config
)

# (Re)load a config file.
export extern "kitty @ load-config" [
    ...kitty-rc-load-config-flags
    ...files_or_settings: path                 # Config files or color assignments
]

# (Re)load a config file.
export extern "kitten @ load-config" [
    ...kitty-rc-load-config-flags
    ...files_or_settings: path                 # Config files or color assignments
]

# Shared flags for `ls` remote control command.
type kitty-rc-ls-flags = (
    --match(-m): string                        # The window to match.
    --match-tab(-t): string                    # The tab to match.
    --all-env-vars                             # Show all environment variables in output, not just differing ones.
    --self                                     # Only list the window this command is run in.
    --output-format: string@$kitty_rc_ls_output_format # Output in JSON or kitty session format
    --help(-h)                                 # Show help for ls
)

# List tabs/windows.
export extern "kitty @ ls" [
    ...kitty-rc-ls-flags
]

# List tabs/windows.
export extern "kitten @ ls" [
    ...kitty-rc-ls-flags
]

# Shared flags for `new-window` remote control command.
type kitty-rc-new-window-flags = (
    --match(-m): string                        # The tab to match.
    --title: string                            # The title for the new window. By default it will use the title set by the p
    --cwd: directory                           # The initial working directory for the new window. Defaults to whatever the
    --keep-focus                               # Keep the current window focused instead of switching to the newly opened wi
    --dont-take-focus                                   # Keep the current window focused instead of switching to (alias of --keep-focus)
    --window-type: string@$kitty_rc_new_window_window_type # What kind of window to open. A kitty window or a top-level OS window.
    --new-tab                                  # Open a new tab.
    --tab-title: string                        # Set the title of the tab, when open a new tab.
    --no-response                              # Don't wait for a response giving the id of the newly opened window. Note th
    --help(-h)                                 # Show help for new-window
)

# Open new window.
export extern "kitty @ new-window" [
    ...kitty-rc-new-window-flags
    ...args: string@command                    # Program and arguments to launch
]

# Open new window.
export extern "kitten @ new-window" [
    ...kitty-rc-new-window-flags
    ...args: string@command                    # Program and arguments to launch
]

# Shared flags for `remove-marker` remote control command.
type kitty-rc-remove-marker-flags = (
    --match(-m): string                        # The window to match.
    --self                                     # Apply marker to the window this command is run in, rather than the active w
    --help(-h)                                 # Show help for remove-marker
)

# Remove the currently set marker, if any..
export extern "kitty @ remove-marker" [
    ...kitty-rc-remove-marker-flags
]

# Remove the currently set marker, if any..
export extern "kitten @ remove-marker" [
    ...kitty-rc-remove-marker-flags
]

# Shared flags for `resize-os-window` remote control command.
type kitty-rc-resize-os-window-flags = (
    --match(-m): string                        # The window to match.
    --action: string@$kitty_rc_resize_os_window_action # The action to perform.
    --unit: string@$kitty_rc_resize_os_window_unit # The unit in which to interpret specified sizes.
    --width: int                               # Change the width of the window. Zero leaves the width unchanged.
    --height: int                              # Change the height of the window. Zero leaves the height unchanged.
    --incremental                              # Treat the specified sizes as increments on the existing window size instead
    --self                                     # Resize the window this command is run in, rather than the active window.
    --no-response                              # Don't wait for a response indicating the success of the action. Note that u
    --help(-h)                                 # Show help for resize-os-window
)

# Resize/show/hide/etc. the specified OS Windows.
export extern "kitty @ resize-os-window" [
    ...kitty-rc-resize-os-window-flags
    ...args: string                            # Command arguments
]

# Resize/show/hide/etc. the specified OS Windows.
export extern "kitten @ resize-os-window" [
    ...kitty-rc-resize-os-window-flags
    ...args: string                            # Command arguments
]

# Shared flags for `resize-window` remote control command.
type kitty-rc-resize-window-flags = (
    --match(-m): string                        # The window to match.
    --increment(-i): int                       # The number of cells to change the size by, can be negative to decrease the
    --fraction: number                         # Take this fraction of the remaining resize steps, rounding up. Must be betw
    --axis(-a): string@$kitty_rc_resize_window_axis # The axis along which to resize. If horizontal, it will make the window wide
    --restore-entry-layout                     # With --axis=reset, restore the proportions saved by the interactive resize
    --self                                     # Resize the window this command is run in, rather than the active window.
    --help(-h)                                 # Show help for resize-window
)

# Resize the specified windows.
export extern "kitty @ resize-window" [
    ...kitty-rc-resize-window-flags
]

# Resize the specified windows.
export extern "kitten @ resize-window" [
    ...kitty-rc-resize-window-flags
]

# Shared flags for `resize-window-edge` remote control command.
type kitty-rc-resize-window-edge-flags = (
    --match(-m): string                        # The window to match.
    --operation: string@$kitty_rc_resize_window_edge_operation # Select a session operation. Start creates a session if needed, preserving a
    --edge: string@$kitty_rc_resize_window_edge_edge # The pane edge. Outside edges cannot be selected or moved.
    --increment(-i): int                       # Number of cells to move the divider. Can be negative.
    --fraction: number                         # Take this fraction of the remaining resize steps, rounding up. Zero uses an
    --divider: string                          # default= Only move the divider with this identity, as returned by select.
    --self                                     # Use the window this command is run in, rather than the active window.
    --help(-h)                                 # Show help for resize-window-edge
)

# Select and move an internal pane edge in the Splits layout.
export extern "kitty @ resize-window-edge" [
    ...kitty-rc-resize-window-edge-flags
]

# Select and move an internal pane edge in the Splits layout.
export extern "kitten @ resize-window-edge" [
    ...kitty-rc-resize-window-edge-flags
]

# Shared flags for `run` remote control command.
type kitty-rc-run-flags = (
    --env*: kitty-env-kv                       # Environment variable KEY=VALUE for the launched child
    --allow-remote-control                     # The executed program will have privileges to run remote control commands in
    --remote-control-password*: string         # Scoped remote control password allowed for this window
    --help(-h)                                 # Show help for run
)

# Run a program on the computer in which kitty is running and get the output.
export extern "kitty @ run" [
    ...kitty-rc-run-flags
    command: string@command                    # Program to run on the kitty host
    ...args: string@command                    # Arguments for the program
]

# Run a program on the computer in which kitty is running and get the output.
export extern "kitten @ run" [
    ...kitty-rc-run-flags
    command: string@command                    # Program to run on the kitty host
    ...args: string@command                    # Arguments for the program
]

# Shared flags for `screenshot` remote control command.
type kitty-rc-screenshot-flags = (
    --match(-m): string                        # The window to match.
    --match-tab(-t): string                    # The tab to match.
    --help(-h)                                 # Show help for screenshot
)

# Take a screenshot of a kitty OS window, tab or window.
export extern "kitty @ screenshot" [
    ...kitty-rc-screenshot-flags
    output_file?: path                         # Output PNG path
]

# Take a screenshot of a kitty OS window, tab or window.
export extern "kitten @ screenshot" [
    ...kitty-rc-screenshot-flags
    output_file?: path                         # Output PNG path
]

# Shared flags for `scroll-window` remote control command.
type kitty-rc-scroll-window-flags = (
    --match(-m): string                        # The window to match.
    --no-response                              # Don't wait for a response indicating the success of the action. Note that u
    --help(-h)                                 # Show help for scroll-window
)

# Scroll the specified windows.
export extern "kitty @ scroll-window" [
    ...kitty-rc-scroll-window-flags
    amount: string@kitty-scroll-amounts        # Scroll amount
]

# Scroll the specified windows.
export extern "kitten @ scroll-window" [
    ...kitty-rc-scroll-window-flags
    amount: string@kitty-scroll-amounts        # Scroll amount
]

# Shared flags for `select-window` remote control command.
type kitty-rc-select-window-flags = (
    --match(-m): string                        # The tab to match.
    --response-timeout: number                 # The time in seconds to wait for the user to select a window.
    --self                                     # Select window from the tab containing the window this command is run in, in
    --title: string                            # A title that will be displayed to the user to describe what this selection
    --exclude-active                           # Exclude the currently active window from the list of windows to pick.
    --reactivate-prev-tab                      # When the selection is finished, the tab in the same OS window that was acti
    --help(-h)                                 # Show help for select-window
)

# Visually select a window in the specified tab.
export extern "kitty @ select-window" [
    ...kitty-rc-select-window-flags
]

# Visually select a window in the specified tab.
export extern "kitten @ select-window" [
    ...kitty-rc-select-window-flags
]

# Shared flags for `send-key` remote control command.
type kitty-rc-send-key-flags = (
    --match(-m): string                        # The window to match.
    --match-tab(-t): string                    # The tab to match.
    --all                                      # Match all windows.
    --exclude-active                           # Do not send text to the active window, even if it is one of the matched win
    --help(-h)                                 # Show help for send-key
)

# Send arbitrary key presses to the specified windows.
export extern "kitty @ send-key" [
    ...kitty-rc-send-key-flags
    ...args: string                            # Command arguments
]

# Send arbitrary key presses to the specified windows.
export extern "kitten @ send-key" [
    ...kitty-rc-send-key-flags
    ...args: string                            # Command arguments
]

# Shared flags for `send-text` remote control command.
type kitty-rc-send-text-flags = (
    --match(-m): string                        # The window to match.
    --match-tab(-t): string                    # The tab to match.
    --all                                      # Match all windows.
    --exclude-active                           # Do not send text to the active window, even if it is one of the matched win
    --stdin                                    # Read the text to be sent from stdin. Note that in this case the text is sen
    --from-file: path                          # Path to a file whose contents you wish to send. Note that in this case the
    --bracketed-paste: string@$kitty_rc_send_text_bracketed_paste # When sending text to a window, wrap the text in bracketed paste escape code
    --help(-h)                                 # Show help for send-text
)

# Send arbitrary text to specified windows.
export extern "kitty @ send-text" [
    ...kitty-rc-send-text-flags
    ...args: string                            # Command arguments
]

# Send arbitrary text to specified windows.
export extern "kitten @ send-text" [
    ...kitty-rc-send-text-flags
    ...args: string                            # Command arguments
]

# Shared flags for `set-background-image` remote control command.
type kitty-rc-set-background-image-flags = (
    --match(-m): string                        # The window to match.
    --all(-a)                                  # By default, background image is only changed for the currently active OS wi
    --configured(-c)                           # Change the configured background image which is used for new OS windows. No
    --layout: string@$kitty_rc_set_background_image_layout # How the image should be displayed. A value of configured will use the confi
    --no-response                              # Don't wait for a response from kitty. This means that even if setting the b
    --help(-h)                                 # Show help for set-background-image
)

# Set the background image.
export extern "kitty @ set-background-image" [
    ...kitty-rc-set-background-image-flags
    image: path                                # Path to image file (or none)
]

# Set the background image.
export extern "kitten @ set-background-image" [
    ...kitty-rc-set-background-image-flags
    image: path                                # Path to image file (or none)
]

# Shared flags for `set-background-opacity` remote control command.
type kitty-rc-set-background-opacity-flags = (
    --match(-m): string                        # The window to match.
    --match-tab(-t): string                    # The tab to match.
    --all(-a)                                  # By default, background opacity are only changed for the currently active OS
    --toggle                                   # When specified, the background opacity for the matching OS windows will be
    --help(-h)                                 # Show help for set-background-opacity
)

# Set the background opacity.
export extern "kitty @ set-background-opacity" [
    ...kitty-rc-set-background-opacity-flags
    opacity: number                            # Opacity between 0.0 and 1.0
]

# Set the background opacity.
export extern "kitten @ set-background-opacity" [
    ...kitty-rc-set-background-opacity-flags
    opacity: number                            # Opacity between 0.0 and 1.0
]

# Shared flags for `set-colors` remote control command.
type kitty-rc-set-colors-flags = (
    --match(-m): string                        # The window to match.
    --match-tab(-t): string                    # The tab to match.
    --all(-a)                                  # By default, colors are only changed for the currently active window. This o
    --configured(-c)                           # Also change the configured colors (i.e. the colors kitty will use for new w
    --reset                                    # Restore all colors to the values they had at kitty startup. Note that if yo
    --help(-h)                                 # Show help for set-colors
)

# Set terminal colors.
export extern "kitty @ set-colors" [
    ...kitty-rc-set-colors-flags
    ...files_or_settings: path                 # Config files or color assignments
]

# Set terminal colors.
export extern "kitten @ set-colors" [
    ...kitty-rc-set-colors-flags
    ...files_or_settings: path                 # Config files or color assignments
]

# Shared flags for `set-enabled-layouts` remote control command.
type kitty-rc-set-enabled-layouts-flags = (
    --match(-m): string                        # The tab to match.
    --configured                               # Change the default enabled layout value so that the new value takes effect
    --help(-h)                                 # Show help for set-enabled-layouts
)

# Set the enabled layouts in tabs.
export extern "kitty @ set-enabled-layouts" [
    ...kitty-rc-set-enabled-layouts-flags
    layout: string@kitty-layout-names          # First enabled layout
    ...layouts: string@kitty-layout-names      # Additional enabled layouts
]

# Set the enabled layouts in tabs.
export extern "kitten @ set-enabled-layouts" [
    ...kitty-rc-set-enabled-layouts-flags
    layout: string@kitty-layout-names          # First enabled layout
    ...layouts: string@kitty-layout-names      # Additional enabled layouts
]

# Shared flags for `set-float-spec` remote control command.
type kitty-rc-set-float-spec-flags = (
    --match(-m): string                        # The window to match.
    --help(-h)                                 # Show help for set-float-spec
)

# Move, resize, hide or show floating windows.
export extern "kitty @ set-float-spec" [
    ...kitty-rc-set-float-spec-flags
    arg: string                                # Required argument
    ...args: string                            # Additional arguments
]

# Move, resize, hide or show floating windows.
export extern "kitten @ set-float-spec" [
    ...kitty-rc-set-float-spec-flags
    arg: string                                # Required argument
    ...args: string                            # Additional arguments
]

# Shared flags for `set-font-size` remote control command.
type kitty-rc-set-font-size-flags = (
    --all(-a)                                  # By default, the font size is only changed in the active OS window, this opt
    --help(-h)                                 # Show help for set-font-size
)

# Set the font size in the active top-level OS window.
export extern "kitty @ set-font-size" [
    ...kitty-rc-set-font-size-flags
    font_size: string                          # Font size (e.g. 12, +2, -2, 0 to reset)
]

# Set the font size in the active top-level OS window.
export extern "kitten @ set-font-size" [
    ...kitty-rc-set-font-size-flags
    font_size: string                          # Font size (e.g. 12, +2, -2, 0 to reset)
]

# Shared flags for `set-os-window-title` remote control command.
type kitty-rc-set-os-window-title-flags = (
    --match(-m): string                        # The window to match.
    --help(-h)                                 # Show help for set-os-window-title
)

# Set the OS window title.
export extern "kitty @ set-os-window-title" [
    ...kitty-rc-set-os-window-title-flags
    ...args: string                            # Command arguments
]

# Set the OS window title.
export extern "kitten @ set-os-window-title" [
    ...kitty-rc-set-os-window-title-flags
    ...args: string                            # Command arguments
]

# Shared flags for `set-session` remote control command.
type kitty-rc-set-session-flags = (
    --match(-m): string                        # The window to match.
    --match-tab(-t): string                    # The tab to match.
    --self                                     # Change the session of the window this command is run in, rather than the ac
    --help(-h)                                 # Show help for set-session
)

# Change the session of existing windows and tabs.
export extern "kitty @ set-session" [
    ...kitty-rc-set-session-flags
    arg: string                                # Required argument
]

# Change the session of existing windows and tabs.
export extern "kitten @ set-session" [
    ...kitty-rc-set-session-flags
    arg: string                                # Required argument
]

# Shared flags for `set-spacing` remote control command.
type kitty-rc-set-spacing-flags = (
    --match(-m): string                        # The window to match.
    --match-tab(-t): string                    # The tab to match.
    --all(-a)                                  # By default, settings are only changed for the currently active window. This
    --configured(-c)                           # Also change the configured paddings and margins (i.e. the settings kitty wi
    --help(-h)                                 # Show help for set-spacing
)

# Set window paddings and margins.
export extern "kitty @ set-spacing" [
    ...kitty-rc-set-spacing-flags
    arg: string                                # Required argument
    ...args: string                            # Additional arguments
]

# Set window paddings and margins.
export extern "kitten @ set-spacing" [
    ...kitty-rc-set-spacing-flags
    arg: string                                # Required argument
    ...args: string                            # Additional arguments
]

# Shared flags for `set-tab-color` remote control command.
type kitty-rc-set-tab-color-flags = (
    --match(-m): string                        # The tab to match.
    --self                                     # Close the tab this command is run in, rather than the active tab.
    --help(-h)                                 # Show help for set-tab-color
)

# Change the color of the specified tabs in the tab bar.
export extern "kitty @ set-tab-color" [
    ...kitty-rc-set-tab-color-flags
    arg: string                                # Required argument
    ...args: string                            # Additional arguments
]

# Change the color of the specified tabs in the tab bar.
export extern "kitten @ set-tab-color" [
    ...kitty-rc-set-tab-color-flags
    arg: string                                # Required argument
    ...args: string                            # Additional arguments
]

# Shared flags for `set-tab-title` remote control command.
type kitty-rc-set-tab-title-flags = (
    --match(-m): string                        # The tab to match.
    --help(-h)                                 # Show help for set-tab-title
)

# Set the tab title.
export extern "kitty @ set-tab-title" [
    ...kitty-rc-set-tab-title-flags
    ...args: string                            # Command arguments
]

# Set the tab title.
export extern "kitten @ set-tab-title" [
    ...kitty-rc-set-tab-title-flags
    ...args: string                            # Command arguments
]

# Shared flags for `set-user-vars` remote control command.
type kitty-rc-set-user-vars-flags = (
    --match(-m): string                        # The window to match.
    --help(-h)                                 # Show help for set-user-vars
)

# Set user variables on a window.
export extern "kitty @ set-user-vars" [
    ...kitty-rc-set-user-vars-flags
    ...vars: kitty-env-kv                      # User variable NAME=VALUE assignments
]

# Set user variables on a window.
export extern "kitten @ set-user-vars" [
    ...kitty-rc-set-user-vars-flags
    ...vars: kitty-env-kv                      # User variable NAME=VALUE assignments
]

# Shared flags for `set-window-logo` remote control command.
type kitty-rc-set-window-logo-flags = (
    --match(-m): string                        # The window to match.
    --self                                     # Act on the window this command is run in, rather than the active window.
    --position: string                         # The position for the window logo. See window_logo_position.
    --alpha: number                            # The amount the window logo should be faded into the background. See window_
    --no-response                              # Don't wait for a response from kitty. This means that even if setting the i
    --help(-h)                                 # Show help for set-window-logo
)

# Set the window logo.
export extern "kitty @ set-window-logo" [
    ...kitty-rc-set-window-logo-flags
    image: path                                # Path to image file (or none)
]

# Set the window logo.
export extern "kitten @ set-window-logo" [
    ...kitty-rc-set-window-logo-flags
    image: path                                # Path to image file (or none)
]

# Shared flags for `set-window-title` remote control command.
type kitty-rc-set-window-title-flags = (
    --match(-m): string                        # The window to match.
    --temporary                                # By default, the title will be permanently changed and programs running in t
    --help(-h)                                 # Show help for set-window-title
)

# Set the window title.
export extern "kitty @ set-window-title" [
    ...kitty-rc-set-window-title-flags
    ...args: string                            # Command arguments
]

# Set the window title.
export extern "kitten @ set-window-title" [
    ...kitty-rc-set-window-title-flags
    ...args: string                            # Command arguments
]

# Shared flags for `signal-child` remote control command.
type kitty-rc-signal-child-flags = (
    --match(-m): string                        # The window to match.
    --no-response                              # Don't wait for a response indicating the success of the action. Note that u
    --help(-h)                                 # Show help for signal-child
)

# Send a signal to the foreground process in the specified windows.
export extern "kitty @ signal-child" [
    ...kitty-rc-signal-child-flags
    ...signals: string@signals                 # Signal names (e.g. SIGTERM, SIGKILL, SIGHUP)
]

# Send a signal to the foreground process in the specified windows.
export extern "kitten @ signal-child" [
    ...kitty-rc-signal-child-flags
    ...signals: string@signals                 # Signal names (e.g. SIGTERM, SIGKILL, SIGHUP)
]

# Display images in the terminal.
export extern "kitten icat" [
    --align: string@$kitty_kitten_icat_align   # Horizontal alignment for the displayed image.
    --place: string                            # Choose where on the screen to display the image. The image will be scaled t
    --scale-up                                 # Cause images that are smaller than the specified area to be scaled up to us
    --fit: string@$kitty_kitten_icat_fit       # When not using --place, control how the image is scaled relative to the scr
    --background: string                       # Specify a background color, this will cause transparent images to be compos
    --mirror: string@$kitty_kitten_icat_mirror # Mirror the image about a horizontal or vertical axis or both.
    --clear                                    # Remove all images currently displayed on the screen. Note that this cannot
    --clear-all                                # Remove all images from screen and scrollback. Note that with terminal multi
    --transfer-mode: string@$kitty_kitten_icat_transfer_mode # Which mechanism to use to transfer images to the terminal. The default is t
    --detect-support                           # Detect support for image display in the terminal. If not supported, will ex
    --detection-timeout: number                # The amount of time (in seconds) to wait for a response from the terminal, w
    --use-window-size: string                  # Instead of querying the terminal for the window size, use the specified siz
    --print-window-size                        # Print out the window size as <width>x<height> (in pixels) and quit. This is
    --stdin: string@$kitty_kitten_icat_stdin   # Read image data from STDIN. The default is to do it automatically, when STD
    --silent                                   # Not used, present for legacy compatibility.
    --engine: string@$kitty_kitten_icat_engine # The engine used for decoding and processing of images. The default is to us
    --z-index(-z): string                      # Z-index of the image. When negative, text will be displayed on top of the i
    --loop(-l): int                            # Number of times to loop animations. Negative values loop forever. Zero mean
    --hold                                     # Wait for a key press before exiting after displaying the images.
    --unicode-placeholder                      # Use the Unicode placeholder method to display the images. Useful to display
    --passthrough: string@$kitty_kitten_icat_passthrough # Whether to surround graphics commands with escape sequences that allow them
    --image-id: int                            # The graphics protocol id to use for the created image. Normally, a random i
    --no-trailing-newline(-n)                  # By default, the cursor is moved to the next line after displaying an image
    --help(-h)                                 # Show help for kitten icat
    ...images: path                            # Image files or directories to display
]

# Side-by-side terminal diff viewer.
export extern "kitten diff" [
    --context: int                             # Number of lines of context to show between changes. Negative values use the
    --config*: path                            # Configuration file path(s) to load
    --override(-o)*: kitty-override-kv         # Override individual configuration options, can be specified multiple times
    --help(-h)                                 # Show help for kitten diff
    left: path                                 # Left file or directory
    right: path                                # Right file or directory
]

# SSH wrapper with automatic shell integration and terminfo.
export extern "kitten ssh" [
    --glob                                     # Interpret file arguments as glob patterns. Globbing is based on standard wi
    --dest: string                             # The destination on the remote host to copy to. Relative paths are resolved
    --exclude*: string                         # A glob pattern. Files with names matching this pattern are excluded from be
    --symlink-strategy: string@$kitty_kitten_ssh_symlink_strategy # Control what happens if the specified path is a symlink. The default is to
    --help(-h)                                 # Show help for kitten ssh
    destination?: kitty-ssh-target             # Remote [user@]host[:port]
    ...ssh_args: string                        # Arguments forwarded to ssh
]

# Preview and apply kitty color themes.
export extern "kitten themes" [
    --cache-age: number                        # Check for new themes only after the specified number of days. A value of ze
    --reload-in: string@$kitty_kitten_themes_reload_in # By default, this kitten will signal only the parent kitty instance it is ru
    --dump-theme                               # When running non-interactively, dump the specified theme to STDOUT instead
    --config-file-name: path                   # The name or path to the config file to edit. Relative paths are interpreted
    --help(-h)                                 # Show help for kitten themes
    theme?: string                             # Theme name to apply directly
]

# Interactive Unicode character picker.
export extern "kitten unicode-input(unicode_input)" [
    --emoji-variation: string@$kitty_kitten_unicode_input_emoji_variation # Whether to use the textual or the graphical form for emoji. By default the
    --tab: string@$kitty_kitten_unicode_input_tab # The initial tab to display. Defaults to using the tab from the previous kit
    --help(-h)                                 # Show help for kitten unicode-input
]

# Read and write the system clipboard via OSC 52.
export extern "kitten clipboard" [
    --get-clipboard(-g)                        # Output the current contents of the clipboard to STDOUT. Note that by defaul
    --use-primary(-p)                          # Use the primary selection rather than the clipboard on systems that support
    --mime(-m)*: string                        # The mimetype of the specified file. Useful when the auto-detected mimetype
    --alias(-a)*: string                       # Specify aliases for MIME types. Aliased MIME types are considered equivalen
    --wait-for-completion                      # Wait till the copy to clipboard is complete before exiting. Useful if runni
    --password: string                         # A password to use when accessing the clipboard. If the user chooses to acce
    --human-name: string                       # A human friendly name to show the user when asking for permission to access
    --help(-h)                                 # Show help for kitten clipboard
    ...files: path                             # Files to copy or write
]

# Draw a GPU-accelerated desktop dock/wallpaper panel.
export extern "kitten panel" [
    --lines: string                            # The number of lines shown in the panel. Ignored for background, centered, a
    --columns: string                          # The number of columns shown in the panel. Ignored for background, centered,
    --margin-top: int                          # Set the top margin for the panel, in pixels. Has no effect for bottom edge
    --margin-left: int                         # Set the left margin for the panel, in pixels. Has no effect for right edge
    --margin-bottom: int                       # Set the bottom margin for the panel, in pixels. Has no effect for top edge
    --margin-right: int                        # Set the right margin for the panel, in pixels. Has no effect for left edge
    --edge: string@$kitty_kitten_panel_edge    # Which edge of the screen to place the panel on. Note that some window manag
    --layer: string@$kitty_kitten_panel_layer  # On a Wayland compositor that supports the wlr layer shell protocol, specifi
    --config(-c)*: path                        # Path to config file to use for kitty when drawing the panel.
    --override(-o)*: kitty-override-kv         # default= Override individual kitty configuration options, can be specified
    --output-name: string                      # The panel can only be displayed on a single monitor (output) at a time. Thi
    --class: string                            # On Wayland set the namespace of the layer shell surface. On X11 set the cla
    --app-id: string                           # On Wayland set the namespace of the layer shell surface (alias of --class)
    --name: string                             # On X11 sets the name part of the WM_CLASS property on X11, when unspecified
    --os-window-tag: string                           # On X11 sets the name part of the WM_CLASS property on (alias of --name)
    --focus-policy: string@$kitty_kitten_panel_focus_policy # On a Wayland compositor that supports the wlr layer shell protocol, specify
    --hide-on-focus-loss                       # Automatically hide the panel window when it loses focus. Using this option
    --grab-keyboard                            # Grab the keyboard. This means global shortcuts defined in the OS will be pa
    --exclusive-zone: int                      # On a Wayland compositor that supports the wlr layer shell protocol, request
    --override-exclusive-zone                  # On a Wayland compositor that supports the wlr layer shell protocol, overrid
    --single-instance(-1)                      # If specified only a single instance of the panel will run. New invocations
    --instance-group: string                   # default= Used in combination with the --single-instance option. All panel i
    --wait-for-single-instance-window-close    # Normally, when using kitty --single-instance, kitty will open a new window
    --listen-on: kitty-listen-on               # Listen on the specified socket address for control messages. For example, k
    --toggle-visibility                        # When set and using --single-instance will toggle the visibility of the exis
    --if-running: string@$kitty_kitten_panel_if_running # When using --toggle-visibility and a program to run is specified on the com
    --hold                                     # Remain open, at a shell prompt, after the program run in the panel exits.
    --move-to-active-monitor                   # When set and using --toggle-visibility to show an existing panel, the panel
    --start-as-hidden                          # Start in hidden mode, useful with --toggle-visibility.
    --detach                                   # Detach from the controlling terminal, if any, running in an independent chi
    --detached-log: path                       # default= Path to a log file to store STDOUT/STDERR when using --detach
    --debug-rendering                          # For internal debugging use.
    --debug-input                              # For internal debugging use.
    --help(-h)                                 # Show help for kitten panel
    ...command: string@command                 # Program and arguments to run in the panel
]

# Toggle a quake-style quick-access terminal panel.
export extern "kitten quick-access-terminal(quick_access_terminal)" [
    --override(-o)*: kitty-override-kv         # Override individual configuration options, can be specified multiple times
    --detach                                   # Detach from the controlling terminal, if any, running in an independent chi
    --detached-log: path                       # Path to a log file to store STDOUT/STDERR when using --detach
    --instance-group: string                   # The unique name of this quick access terminal Use a different name if you w
    --if-running: string@$kitty_kitten_quick_access_terminal_if_running # What to do when a program to run is specified on the command line and the q
    --hold                                     # Remain open, at a shell prompt, after the program run in the quick access t
    --listen-on: kitty-listen-on               # Listen on the specified socket address for remote control messages. For exa
    --debug-rendering                          # For debugging interactions with the compositor/window manager.
    --debug-input                              # For debugging interactions with the compositor/window manager.
    --help(-h)                                 # Show help for kitten quick-access-terminal
    ...command: string@command                 # Program and arguments to run
]

# Interactively resize the active kitty window.
export extern "kitten resize-window(resize_window)" [
    --horizontal-increment: int                # The base horizontal increment.
    --vertical-increment: int                  # The base vertical increment.
    --fraction: string                         # The fraction of the remaining resize steps to take with the chosen modifier
    --strategy: string@$kitty_kitten_resize_window_strategy # Choose the initial resize strategy. Window changes pane width or height; ed
    --help(-h)                                 # Show help for kitten resize-window
]

# Send desktop notifications from terminal programs.
export extern "kitten notify" [
    --icon-path(-p): path                      # Path to an image file in PNG/JPEG/GIF formats to use as the icon. If both n
    --app-name(-a): string                     # The application name for the notification.
    --button(-b)*: string                      # Add a button with the specified text to the notification. Can be specified
    --urgency(-u): string@$kitty_kitten_notify_urgency # The urgency of the notification.
    --expire-after(-e): string                 # The duration, for the notification to appear on screen. The default is to u
    --sound-name(-s): string                   # The name of the sound to play with the notification. system means let the n
    --type(-t): string                         # The notification type. Can be any string, it is used by users to create fil
    --identifier(-i): string                   # The identifier of this notification. If a notification with the same identi
    --print-identifier(-P)                     # Print the identifier for the notification to STDOUT. Useful when not specif
    --wait-till-closed(-w)                     # Wait until the notification is closed. If the user activates the notificati
    --wait-for-completion                                   # Wait until the notification is closed (alias of --wait-till-closed)
    --only-print-escape-code                   # Only print the escape code to STDOUT. Useful if using this kitten as part o
    --icon-cache-id(-g): string                # Identifier to use when caching icons in the terminal emulator. Using an ide
    --help(-h)                                 # Show help for kitten notify
    title?: string                             # Notification title
    ...body: string                            # Notification body text
]

# Transfer files over the TTY across SSH sessions.
export extern "kitten transfer" [
    --direction(-d): string@$kitty_kitten_transfer_direction # Whether to send or receive files. send or download copy files from the comp
    --mode(-m): string@$kitty_kitten_transfer_mode # How to interpret command line arguments. In mirror mode all arguments are a
    --compress: string@$kitty_kitten_transfer_compress # Whether to compress data being sent. By default compression is enabled base
    --permissions-bypass(-p): string           # The password to use to skip the transfer confirmation popup in kitty. Must
    --confirm-paths(-c)                        # Before actually transferring files, show a mapping of local file names to r
    --transmit-deltas(-x)                      # If a file on the receiving side already exists, use the rsync algorithm to
    --help(-h)                                 # Show help for kitten transfer
    ...paths: path                             # Source and destination paths
]

# Run ripgrep with clickable kitty OSC 8 file hyperlinks.
export extern "kitten hyperlinked-grep(hyperlinked_grep)" [
    --kitten*: string                          # Configure hyperlinked-grep behavior (e.g. matching_lines=yes)
    --help(-h)                                 # Show help for kitten hyperlinked-grep
    ...rg_args: string                         # Pattern, flags, and paths forwarded to rg
]

# Query terminal capabilities, version, and font metrics.
export extern "kitten query-terminal(query_terminal)" [
    --wait-for: number                         # The amount of time (in seconds) to wait for a response from the terminal, a
    --help(-h)                                 # Show help for kitten query-terminal
    ...queries: string                         # Specific capability names to query
]

# Broadcast typed text to multiple kitty windows.
export extern "kitten broadcast" [
    --hide-input-toggle: string                # Key to press that will toggle hiding of the input in the broadcast window i
    --end-session: string                      # Key to press to end the broadcast session.
    --help(-h)                                 # Show help for kitten broadcast
]

# Edit, view, or download files over SSH inside kitty.
export extern "kitten remote-file(remote_file)" [
    --mode(-m): string@$kitty_kitten_remote_file_mode # Which mode to operate in.
    --path(-p): path                           # Path to the remote file.
    --hostname: string                         # Hostname of the remote host.
    --ssh-connection-data: string              # The data used to connect over ssh.
    --help(-h)                                 # Show help for kitten remote-file
    ...args: string                            # Remote file arguments
]

# Drag and drop files to or from terminal programs.
export extern "kitten dnd" [
    --drag*: string                            # When starting a drag, use the specified file as the data source for the spe
    --drop*: string                            # When receiving a drop, use the specified file as the data destination for t
    --drop-dest: string                        # Path to the directory in which dropped data is saved. Defaults to the curre
    --copy-mode: string@$kitty_kitten_dnd_copy_mode # Control how local files are handled for Copy drops. The default, auto, uses
    --confirm-drop-overwrite                   # Ask for confirmation when dropping text/uri-list data if the drop will caus
    --drop-anywhere: string@$kitty_kitten_dnd_drop_anywhere # Allow dropping anywhere, not just on the Copy or Move drop regions. Droppin
    --drag-thumbnail: string                   # Path to an image to use as the drag icon when starting a drag. Must be in P
    --drag-thumbnail-size: int                 # The thumbnail size for the image used as the drag icon. Images larger than
    --exit-on: string                          # A comma separated list of events to exit on. Possible events are drag-finis
    --help(-h)                                 # Show help for kitten dnd
    ...files: path                             # Files for drag-and-drop
]

# Select and act on text fragments on screen by keyboard hints.
export extern "kitten hints" [
    --program*: string                         # What program to use to open matched text. Defaults to the default open prog
    --type: string@$kitty_kitten_hints_type    # The type of text to search for. A value of linenum is special, it looks for
    --regex: string                            # The regular expression to use when option --type is set to regex, in Perl 5
    --linenum-action: string@$kitty_kitten_hints_linenum_action # Where to perform the action on matched errors. self means the current windo
    --url-prefixes: string                     # Comma separated list of recognized URL prefixes. Defaults to the list of pr
    --url-excluded-characters: string          # Characters to exclude when matching URLs. Defaults to the list of character
    --word-characters: string                  # Characters to consider as part of a word. In addition, all characters marke
    --minimum-match-length: int                # The minimum number of characters to consider a match.
    --multiple                                 # Select multiple matches and perform the action on all of them together at t
    --multiple-joiner: string                  # String for joining multiple selections when copying to the clipboard or ins
    --add-trailing-space: string@$kitty_kitten_hints_add_trailing_space # Add trailing space after matched text. Defaults to auto, which adds the spa
    --hints-offset: int                        # The offset (from zero) at which to start hint numbering. Note that only num
    --prefix-free                              # Generate hints such that no hint is a prefix of another. For example, with
    --alphabet: string                         # The list of characters to use for hints. The default is to use numbers and
    --ascending                                # Make the hints increase from top to bottom, instead of decreasing from top
    --hints-foreground-color: string           # The foreground color for hints. You can use color names or hex values. For
    --hints-background-color: string           # The background color for hints. You can use color names or hex values. For
    --hints-text-color: string                 # The foreground color for text pointed to by the hints (excluding the hint l
    --hints-text-background-color: string      # The background color for text pointed to by the hints (excluding the hint l
    --customize-processing: string             # Name of a python file in the kitty config directory which will be imported
    --window-title: string                     # The title for the hints window, default title is based on the type of text
    --help(-h)                                 # Show help for kitten hints
]

# Fast TUI file and directory picker.
export extern "kitten choose-files(choose_files)" [
    --mode: string@$kitty_kitten_choose_files_mode # The type of object(s) to select
    --file-filter*: path                       # A list of filters to restrict the displayed files. Can be either mimetypes,
    --suggested-save-file-name: path           # A suggested name when picking a save file.
    --suggested-save-file-path: path           # Path to an existing file to use as the save file.
    --title: string                            # Window title to use for this chooser
    --display-title                            # Show the window title at the top, useful when this kitten is used in an OS
    --override(-o)*: kitty-override-kv         # Override individual configuration options, can be specified multiple times
    --config*: path                            # Configuration file path(s) to load
    --write-output-to: string                  # Path to a file to which the output is written in addition to STDOUT.
    --output-format: string@$kitty_kitten_choose_files_output_format # The format in which to write the output. The text format is absolute paths
    --write-pid-to: string                     # Path to a file to which to write the process ID (PID) of this process to.
    --clear-cache                              # Clear the caches used by this kitten.
    --help(-h)                                 # Show help for kitten choose-files
    directory?: directory                      # Starting directory
]

# Interactive font family and feature selector.
export extern "kitten choose-fonts(choose_fonts)" [
    --reload-in: string@$kitty_kitten_choose_fonts_reload_in # Set reload-in
    --config-file-name: path                   # Set config-file-name
    --help(-h)                                 # Show help for kitten choose-fonts
]

# Fast desktop application launcher.
export extern "kitten choose-app(choose_app)" [
    --action: string@$kitty_kitten_choose_app_action # The action to perform:
    --ask                                      # When opening files, always ask which application to use, even if one is known.
    --wait                                     # When opening files, wait for the programs used to open the files to exit, b
    --wait-exit-code: string@$kitty_kitten_choose_app_wait_exit_code # The exit code to use when waiting for the opened programs with --wait. xdg-
    --ask-in: string@$kitty_kitten_choose_app_ask_in # Where to show the chooser when opening files or printing the chosen applica
    --title: string                            # Window title to use for the chooser.
    --override(-o)*: kitty-override-kv         # Override individual configuration options, can be specified multiple times
    --config*: path                            # Configuration file path(s) to load
    --output-format: string@$kitty_kitten_choose_app_output_format # The format in which to write the output. The text format is desktop: follow
    --write-output-to: string                  # Path to a file to which the output is written in addition to STDOUT.
    --write-pid-to: string                     # Path to a file to which to write the process ID (PID) of this process to.
    --content-type: string                     # The MIME type to choose an application for. Useful when no files are specif
    --display-name: string                     # The name of the file or URL to display, instead of the names of the specifi
    --recommend*: string                       # The id of an application to recommend, can be specified multiple times. The
    --preselect: string                        # The id of the application to select initially.
    --for-opening                              # Set for-opening
    --commands-as-desktop-files                # When the user chooses to open with a command, rather than an installed appl
    --help(-h)                                 # Show help for kitten choose-app
    ...targets: string                         # Files or URLs to open with the chosen app
]

# Interactive fuzzy command palette for kitty actions.
export extern "kitten command-palette(command_palette)" [
    --help(-h)                                 # Show help for kitten command-palette
]

# Show key codes generated by the terminal as keys are pressed.
export extern "kitten show-key(show_key)" [
    --key-mode(-m): string@$kitty_kitten_show_key_key_mode # The keyboard mode to use when showing keys. normal mode is with DECCKM rese
    --help(-h)                                 # Show help for kitten show-key
]

# Demonstrate kitty SGR-pixel and multibutton mouse reporting.
export extern "kitten mouse-demo" [
    --help(-h)                                 # Show help for kitten mouse-demo
]

# Prompt the user for text, passwords, or choices.
export extern "kitten ask" [
    --type(-t): string@$kitty_kitten_ask_type  # Type of input. Defaults to asking for a line of text.
    --message(-m): string                      # The message to display to the user. If not specified a default message is s
    --name(-n): string                         # The name for this question. Used to store history of previous answers which
    --title: string                            # The title for the window in which the question is displayed. Only implement
    --window-title: string                           # The title for the window in which the question is (alias of --title)
    --choice(-c)*: string                      # A choice for the choices type. Can be specified multiple times. Every choic
    --default(-d): string                      # A default choice or text. If unspecified, it is y for the type yesno, the f
    --prompt(-p): string                       # The prompt to use when inputting a line of text or a password.
    --unhide-key: string                       # The key to be pressed to unhide hidden text
    --hidden-text-placeholder: string          # The text in the message to be replaced by hidden text. The hidden text is r
    --help(-h)                                 # Show help for kitten ask
]

# Run the user's shell with kitty shell integration enabled.
export extern "kitten run-shell" [
    --shell-integration: string                # Specify a value for the shell_integration option, overriding the one from k
    --shell: string                            # Specify the shell command to run. The default value of . will use the paren
    --env*: kitty-env-kv                       # Specify an env var to set before running the shell. Of the form KEY=VAL. Ca
    --cwd: directory                           # The working directory to use when executing the shell.
    --inject-self-onto-path: string@$kitty_kitten_run_shell_inject_self_onto_path # Add the directory containing this kitten binary to PATH. Directory is added
    --help(-h)                                 # Show help for kitten run-shell
    ...command: string@command                 # Optional command before starting shell
]

# Update the standalone kitten binary in place.
export extern "kitten update-self" [
    --fetch-version: string                    # Set fetch-version
    --help(-h)                                 # Show help for kitten update-self
]

# Edit a local or remote file in a kitty overlay window.
export extern "kitten edit-in-kitty" [
    --max-file-size: int                       # The maximum allowed size (in MB) of files to edit. Since the file data has
    --help(-h)                                 # Show help for kitten edit-in-kitty
    ...file_args: path                         # Optional +line and file to edit
]

# Internal scrollback pager kitten.
export extern "kitten pager" [
    --role: string@$kitty_kitten_pager_role    # The role the pager is used for. The default is a standard less like pager.
    --follow                                   # Follow changes in the specified file, automatically scrolling if currently
    --help(-h)                                 # Show help for kitten pager
    ...files: path                             # Input files
]

# Provide XDG Desktop Portal UI services using kitty windows.
export extern "kitten desktop-ui(desktop_ui)" [
    --help(-h)                                          # Show help for kitten desktop-ui
]

# Run the XDG Desktop Portal D-Bus server.
export extern "kitten desktop-ui run-server" [
    --replace                                           # Replace an existing portal service instance
    --help(-h)                                          # Show help
]

# Configure system portals to route through kitten desktop-ui.
export extern "kitten desktop-ui enable-portal" [
    --help(-h)                                          # Show help
]

# Change the desktop color-scheme preference reported by the portal.
export extern "kitten desktop-ui set-color-scheme" [
    --quiet(-q)                                         # Suppress error outside desktop-ui portal
    --help(-h)                                          # Show help
    scheme: string@$kitty_desktop_color_schemes         # Target color scheme
]

# Change the desktop accent color reported by the portal.
export extern "kitten desktop-ui set-accent-color" [
    --quiet(-q)                                         # Suppress error outside desktop-ui portal
    --help(-h)                                          # Show help
    color: string                                       # Accent color name or #RRGGBB hex value
]

# Change the desktop contrast level reported by the portal.
export extern "kitten desktop-ui set-contrast" [
    --quiet(-q)                                         # Suppress error outside desktop-ui portal
    --help(-h)                                          # Show help
    contrast: string@$kitty_desktop_contrasts           # Target contrast (normal or high)
]

# Set an arbitrary desktop portal namespace/key setting.
export extern "kitten desktop-ui set-setting" [
    --quiet(-q)                                         # Suppress error outside desktop-ui portal
    --json                                              # Parse value as raw JSON
    --help(-h)                                          # Show help
    namespace: string                                   # Portal settings namespace
    key: string                                         # Portal setting key
    value: string                                       # Portal setting value
]

# Display current desktop portal settings.
export extern "kitten desktop-ui show-settings" [
    --json                                              # Format settings as JSON
    --help(-h)                                          # Show help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
