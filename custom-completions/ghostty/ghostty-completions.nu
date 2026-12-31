# Completions for Ghostty, a fast, native, GPU-accelerated terminal emulator.

const ghostty_alpha_blending = {
    native: "AlphaBlending native option"
    linear: "AlphaBlending linear option"
    linear-corrected: "AlphaBlending linear-corrected option"
}

const ghostty_async_backend = {
    auto: "AsyncBackend auto option"
    epoll: "AsyncBackend epoll option"
    io_uring: "AsyncBackend io_uring option"
}

const ghostty_auto_update = {
    off: "AutoUpdate off option"
    check: "AutoUpdate check option"
    download: "AutoUpdate download option"
}

const ghostty_background_image_fit = {
    contain: "BackgroundImageFit contain option"
    cover: "BackgroundImageFit cover option"
    stretch: "BackgroundImageFit stretch option"
    none: "BackgroundImageFit none option"
}

const ghostty_background_image_position = {
    top-left: "BackgroundImagePosition top-left option"
    top-center: "BackgroundImagePosition top-center option"
    top-right: "BackgroundImagePosition top-right option"
    center-left: "BackgroundImagePosition center-left option"
    center-center: "BackgroundImagePosition center-center option"
    center-right: "BackgroundImagePosition center-right option"
    bottom-left: "BackgroundImagePosition bottom-left option"
    bottom-center: "BackgroundImagePosition bottom-center option"
    bottom-right: "BackgroundImagePosition bottom-right option"
    center: "BackgroundImagePosition center option"
}

const ghostty_clipboard_access = {
    allow: "ClipboardAccess allow option"
    deny: "ClipboardAccess deny option"
    ask: "ClipboardAccess ask option"
}

const ghostty_confirm_close_surface = {
    "false": "ConfirmCloseSurface false option"
    "true": "ConfirmCloseSurface true option"
    always: "ConfirmCloseSurface always option"
}

const ghostty_copy_on_select = {
    none: "CopyOnSelect none option"
    primary: "CopyOnSelect primary option"
    clipboard: "CopyOnSelect clipboard option"
    both: "CopyOnSelect both option"
}

const ghostty_cursor_style = {
    block: "CursorStyle block option"
    bar: "CursorStyle bar option"
    underline: "CursorStyle underline option"
    block_hollow: "CursorStyle block_hollow option"
}

const ghostty_custom_shader_animation = {
    "false": "CustomShaderAnimation false option"
    "true": "CustomShaderAnimation true option"
    always: "CustomShaderAnimation always option"
}

const ghostty_drag_handle = {
    always: "DragHandle always option"
    auto: "DragHandle auto option"
    never: "DragHandle never option"
}

const ghostty_face_presentation = {
    text: "FacePresentation text option"
    emoji: "FacePresentation emoji option"
}

const ghostty_face_style = {
    regular: "FaceStyle regular option"
    bold: "FaceStyle bold option"
    italic: "FaceStyle italic option"
    bold_italic: "FaceStyle bold_italic option"
}

const ghostty_fullscreen = {
    "false": "Fullscreen false option"
    "true": "Fullscreen true option"
    non-native: "Fullscreen non-native option"
    non-native-visible-menu: "Fullscreen non-native-visible-menu option"
    non-native-padded-notch: "Fullscreen non-native-padded-notch option"
}

const ghostty_grapheme_width_method = {
    legacy: "GraphemeWidthMethod legacy option"
    unicode: "GraphemeWidthMethod unicode option"
}

const ghostty_gtk_single_instance = {
    "false": "GtkSingleInstance false option"
    "true": "GtkSingleInstance true option"
    detect: "GtkSingleInstance detect option"
}

const ghostty_gtk_tabs_location = {
    top: "GtkTabsLocation top option"
    bottom: "GtkTabsLocation bottom option"
}

const ghostty_gtk_titlebar_style = {
    native: "GtkTitlebarStyle native option"
    tabs: "GtkTitlebarStyle tabs option"
}

const ghostty_gtk_toolbar_style = {
    flat: "GtkToolbarStyle flat option"
    raised: "GtkToolbarStyle raised option"
    raised-border: "GtkToolbarStyle raised-border option"
}

const ghostty_link_previews = {
    "false": "LinkPreviews false option"
    "true": "LinkPreviews true option"
    osc8: "LinkPreviews osc8 option"
}

const ghostty_linux_cgroup = {
    never: "LinuxCgroup never option"
    always: "LinuxCgroup always option"
    single-instance: "LinuxCgroup single-instance option"
}

const ghostty_mac_app_icon = {
    official: "MacAppIcon official option"
    blueprint: "MacAppIcon blueprint option"
    chalkboard: "MacAppIcon chalkboard option"
    microchip: "MacAppIcon microchip option"
    glass: "MacAppIcon glass option"
    holographic: "MacAppIcon holographic option"
    paper: "MacAppIcon paper option"
    retro: "MacAppIcon retro option"
    xray: "MacAppIcon xray option"
    custom: "MacAppIcon custom option"
    custom-style: "MacAppIcon custom-style option"
}

const ghostty_mac_app_icon_frame = {
    aluminum: "MacAppIconFrame aluminum option"
    beige: "MacAppIconFrame beige option"
    plastic: "MacAppIconFrame plastic option"
    chrome: "MacAppIconFrame chrome option"
}

const ghostty_mac_hidden = {
    never: "MacHidden never option"
    always: "MacHidden always option"
}

const ghostty_mac_o_s_dock_drop_behavior = {
    new-tab: "MacOSDockDropBehavior new-tab option"
    new-window: "MacOSDockDropBehavior new-window option"
}

const ghostty_mac_shortcuts = {
    allow: "MacShortcuts allow option"
    deny: "MacShortcuts deny option"
    ask: "MacShortcuts ask option"
}

const ghostty_mac_titlebar_proxy_icon = {
    visible: "MacTitlebarProxyIcon visible option"
    hidden: "MacTitlebarProxyIcon hidden option"
}

const ghostty_mac_titlebar_style = {
    native: "MacTitlebarStyle native option"
    transparent: "MacTitlebarStyle transparent option"
    tabs: "MacTitlebarStyle tabs option"
    hidden: "MacTitlebarStyle hidden option"
}

const ghostty_mac_window_buttons = {
    visible: "MacWindowButtons visible option"
    hidden: "MacWindowButtons hidden option"
}

const ghostty_middle_click_action = {
    primary-paste: "MiddleClickAction primary-paste option"
    clipboard-paste: "MiddleClickAction clipboard-paste option"
    ignore: "MiddleClickAction ignore option"
}

const ghostty_mouse_shift_capture = {
    "false": "MouseShiftCapture false option"
    "true": "MouseShiftCapture true option"
    always: "MouseShiftCapture always option"
    never: "MouseShiftCapture never option"
}

const ghostty_non_native_fullscreen = {
    "false": "NonNativeFullscreen false option"
    "true": "NonNativeFullscreen true option"
    visible-menu: "NonNativeFullscreen visible-menu option"
    padded-notch: "NonNativeFullscreen padded-notch option"
}

const ghostty_notify_on_command_finish = {
    never: "NotifyOnCommandFinish never option"
    unfocused: "NotifyOnCommandFinish unfocused option"
    always: "NotifyOnCommandFinish always option"
}

const ghostty_osc_color_report_format = {
    none: "OSCColorReportFormat none option"
    "8-bit": "OSCColorReportFormat 8-bit option"
    "16-bit": "OSCColorReportFormat 16-bit option"
}

const ghostty_option_as_alt = {
    "true": "OptionAsAlt true option"
    "false": "OptionAsAlt false option"
    left: "OptionAsAlt left option"
    right: "OptionAsAlt right option"
}

const ghostty_quick_terminal_keyboard_interactivity = {
    none: "QuickTerminalKeyboardInteractivity none option"
    on-demand: "QuickTerminalKeyboardInteractivity on-demand option"
    exclusive: "QuickTerminalKeyboardInteractivity exclusive option"
}

const ghostty_quick_terminal_layer = {
    overlay: "QuickTerminalLayer overlay option"
    top: "QuickTerminalLayer top option"
    bottom: "QuickTerminalLayer bottom option"
    background: "QuickTerminalLayer background option"
}

const ghostty_quick_terminal_position = {
    top: "QuickTerminalPosition top option"
    bottom: "QuickTerminalPosition bottom option"
    left: "QuickTerminalPosition left option"
    right: "QuickTerminalPosition right option"
    center: "QuickTerminalPosition center option"
}

const ghostty_quick_terminal_screen = {
    main: "QuickTerminalScreen main option"
    mouse: "QuickTerminalScreen mouse option"
    macos-menu-bar: "QuickTerminalScreen macos-menu-bar option"
}

const ghostty_quick_terminal_space_behavior = {
    remain: "QuickTerminalSpaceBehavior remain option"
    move: "QuickTerminalSpaceBehavior move option"
}

const ghostty_release_channel = {
    tip: "ReleaseChannel tip option"
    stable: "ReleaseChannel stable option"
}

const ghostty_resize_overlay = {
    always: "ResizeOverlay always option"
    never: "ResizeOverlay never option"
    after-first: "ResizeOverlay after-first option"
}

const ghostty_resize_overlay_position = {
    center: "ResizeOverlayPosition center option"
    top-left: "ResizeOverlayPosition top-left option"
    top-center: "ResizeOverlayPosition top-center option"
    top-right: "ResizeOverlayPosition top-right option"
    bottom-left: "ResizeOverlayPosition bottom-left option"
    bottom-center: "ResizeOverlayPosition bottom-center option"
    bottom-right: "ResizeOverlayPosition bottom-right option"
}

const ghostty_right_click_action = {
    ignore: "RightClickAction ignore option"
    paste: "RightClickAction paste option"
    copy: "RightClickAction copy option"
    copy-or-paste: "RightClickAction copy-or-paste option"
    context-menu: "RightClickAction context-menu option"
}

const ghostty_scrollbar = {
    system: "Scrollbar system option"
    never: "Scrollbar never option"
}

const ghostty_shell_integration = {
    none: "ShellIntegration none option"
    detect: "ShellIntegration detect option"
    bash: "ShellIntegration bash option"
    elvish: "ShellIntegration elvish option"
    fish: "ShellIntegration fish option"
    nushell: "ShellIntegration nushell option"
    zsh: "ShellIntegration zsh option"
}

const ghostty_theme_color_scheme = {
    all: "ThemeColorScheme all option"
    dark: "ThemeColorScheme dark option"
    light: "ThemeColorScheme light option"
}

const ghostty_window_close_tab_focus = {
    right: "WindowCloseTabFocus right option"
    left: "WindowCloseTabFocus left option"
}

const ghostty_window_colorspace = {
    srgb: "WindowColorspace srgb option"
    display-p3: "WindowColorspace display-p3 option"
}

const ghostty_window_decoration = {
    auto: "WindowDecoration auto option"
    client: "WindowDecoration client option"
    server: "WindowDecoration server option"
    none: "WindowDecoration none option"
}

const ghostty_window_new_tab_position = {
    current: "WindowNewTabPosition current option"
    end: "WindowNewTabPosition end option"
}

const ghostty_window_padding_balance = {
    "true": "WindowPaddingBalance true option"
    "false": "WindowPaddingBalance false option"
}

const ghostty_window_padding_color = {
    background: "WindowPaddingColor background option"
    extend: "WindowPaddingColor extend option"
    extend-always: "WindowPaddingColor extend-always option"
}

const ghostty_window_save_state = {
    default: "WindowSaveState default option"
    never: "WindowSaveState never option"
    always: "WindowSaveState always option"
}

const ghostty_window_show_tab_bar = {
    always: "WindowShowTabBar always option"
    auto: "WindowShowTabBar auto option"
    never: "WindowShowTabBar never option"
}

const ghostty_window_subtitle = {
    "false": "WindowSubtitle false option"
    working-directory: "WindowSubtitle working-directory option"
}

const ghostty_window_theme = {
    auto: "WindowTheme auto option"
    system: "WindowTheme system option"
    light: "WindowTheme light option"
    dark: "WindowTheme dark option"
    ghostty: "WindowTheme ghostty option"
}

const ghostty_flags_app_notifications = {
    "true": "Enable all features"
    "false": "Disable all features"
    clipboard-copy: "Enable clipboard-copy"
    no-clipboard-copy: "Disable clipboard-copy"
    config-reload: "Enable config-reload"
    no-config-reload: "Disable config-reload"
}

const ghostty_flags_bell_features = {
    "true": "Enable all features"
    "false": "Disable all features"
    system: "Enable system"
    no-system: "Disable system"
    audio: "Enable audio"
    no-audio: "Disable audio"
    attention: "Enable attention"
    no-attention: "Disable attention"
    title: "Enable title"
    no-title: "Disable title"
    border: "Enable border"
    no-border: "Disable border"
}

const ghostty_flags_font_shaping_break = {
    "true": "Enable all features"
    "false": "Disable all features"
    cursor: "Enable cursor"
    no-cursor: "Disable cursor"
}

const ghostty_flags_font_synthetic_style = {
    "true": "Enable all features"
    "false": "Disable all features"
    bold: "Enable bold"
    no-bold: "Disable bold"
    italic: "Enable italic"
    no-italic: "Disable italic"
    bold-italic: "Enable bold-italic"
    no-bold-italic: "Disable bold-italic"
}

const ghostty_flags_freetype_load_flags = {
    "true": "Enable all features"
    "false": "Disable all features"
    hinting: "Enable hinting"
    no-hinting: "Disable hinting"
    force-autohint: "Enable force-autohint"
    no-force-autohint: "Disable force-autohint"
    monochrome: "Enable monochrome"
    no-monochrome: "Disable monochrome"
    autohint: "Enable autohint"
    no-autohint: "Disable autohint"
    light: "Enable light"
    no-light: "Disable light"
}

const ghostty_flags_notify_on_command_finish_action = {
    "true": "Enable all features"
    "false": "Disable all features"
    bell: "Enable bell"
    no-bell: "Disable bell"
    notify: "Enable notify"
    no-notify: "Disable notify"
}

const ghostty_flags_scroll_to_bottom = {
    "true": "Enable all features"
    "false": "Disable all features"
    keystroke: "Enable keystroke"
    no-keystroke: "Disable keystroke"
    output: "Enable output"
    no-output: "Disable output"
}

const ghostty_flags_shell_integration_features = {
    "true": "Enable all features"
    "false": "Disable all features"
    cursor: "Enable cursor"
    no-cursor: "Disable cursor"
    sudo: "Enable sudo"
    no-sudo: "Disable sudo"
    title: "Enable title"
    no-title: "Disable title"
    ssh-env: "Enable ssh-env"
    no-ssh-env: "Disable ssh-env"
    ssh-terminfo: "Enable ssh-terminfo"
    no-ssh-terminfo: "Disable ssh-terminfo"
    path: "Enable path"
    no-path: "Disable path"
}

const ghostty_flags_split_preserve_zoom = {
    "true": "Enable all features"
    "false": "Disable all features"
    navigation: "Enable navigation"
    no-navigation: "Disable navigation"
}

const ghostty_flags_xt_checksum_extension = {
    "true": "Enable all features"
    "false": "Disable all features"
    negate: "Enable negate"
    no-negate: "Disable negate"
    attributes: "Enable attributes"
    no-attributes: "Disable attributes"
    trim: "Enable trim"
    no-trim: "Disable trim"
    undrawn: "Enable undrawn"
    no-undrawn: "Disable undrawn"
    full: "Enable full"
    no-full: "Disable full"
}

const ghostty_bg_blur_presets = {
    "true": "Enable background blur with default radius"
    "false": "Disable background blur"
    macos-glass-regular: "macOS regular Liquid Glass blur"
    macos-glass-clear: "macOS clear Liquid Glass blur"
}

const ghostty_working_dir_presets = {
    home: "User home directory"
    inherit: "Inherit working directory from focused surface"
}

const ghostty_duration_units = {
    y: "Years"
    w: "Weeks"
    d: "Days"
    h: "Hours"
    m: "Minutes"
    s: "Seconds"
    ms: "Milliseconds"
    us: "Microseconds"
    ns: "Nanoseconds"
}

# Ghostty configuration option names for `ghostty +explain-config`.
@refresh once
def ghostty-config-keys [] {
    [
        {value: "language", description: "Set Ghostty's graphical user interface language to a language other than the"}
        {value: "font-family", description: "The font families to use."}
        {value: "font-family-bold", description: "Ghostty font-family-bold (RepeatableString)"}
        {value: "font-family-italic", description: "Ghostty font-family-italic (RepeatableString)"}
        {value: "font-family-bold-italic", description: "Ghostty font-family-bold-italic (RepeatableString)"}
        {value: "font-style", description: "The named font style to use for each of the requested terminal font styles."}
        {value: "font-style-bold", description: "Ghostty font-style-bold (FontStyle)"}
        {value: "font-style-italic", description: "Ghostty font-style-italic (FontStyle)"}
        {value: "font-style-bold-italic", description: "Ghostty font-style-bold-italic (FontStyle)"}
        {value: "font-synthetic-style", description: "Control whether Ghostty should synthesize a style if the requested style is"}
        {value: "font-feature", description: "Apply a font feature. To enable multiple font features you can repeat"}
        {value: "font-size", description: "Font size in points. This value can be a non-integer and the nearest integer"}
        {value: "font-variation", description: "A repeatable configuration to set one or more font variations values for"}
        {value: "font-variation-bold", description: "Ghostty font-variation-bold (RepeatableFontVariation)"}
        {value: "font-variation-italic", description: "Ghostty font-variation-italic (RepeatableFontVariation)"}
        {value: "font-variation-bold-italic", description: "Ghostty font-variation-bold-italic (RepeatableFontVariation)"}
        {value: "font-codepoint-map", description: "Force one or a range of Unicode codepoints to map to a specific named font."}
        {value: "clipboard-codepoint-map", description: "Map specific Unicode codepoints to replacement values when copying text"}
        {value: "font-thicken", description: "Draw fonts with a thicker stroke, if supported."}
        {value: "font-thicken-strength", description: "Strength of thickening when `font-thicken` is enabled."}
        {value: "font-shaping-break", description: "Locations to break font shaping into multiple runs."}
        {value: "adjust-cell-width", description: "All of the configurations behavior adjust various metrics determined by the"}
        {value: "adjust-cell-height", description: "Ghostty adjust-cell-height (?MetricModifier)"}
        {value: "adjust-font-baseline", description: "Distance in pixels or percentage adjustment from the bottom of the cell t..."}
        {value: "adjust-underline-position", description: "Distance in pixels or percentage adjustment from the top of the cell to t..."}
        {value: "adjust-underline-thickness", description: "Thickness in pixels of the underline."}
        {value: "adjust-strikethrough-position", description: "Distance in pixels or percentage adjustment from the top of the cell to t..."}
        {value: "adjust-strikethrough-thickness", description: "Thickness in pixels or percentage adjustment of the strikethrough."}
        {value: "adjust-overline-position", description: "Distance in pixels or percentage adjustment from the top of the cell to t..."}
        {value: "adjust-overline-thickness", description: "Thickness in pixels or percentage adjustment of the overline."}
        {value: "adjust-cursor-thickness", description: "Thickness in pixels or percentage adjustment of the bar cursor and outlin..."}
        {value: "adjust-cursor-height", description: "Height in pixels or percentage adjustment of the cursor. Currently applie..."}
        {value: "adjust-box-thickness", description: "Thickness in pixels or percentage adjustment of box drawing characters."}
        {value: "adjust-icon-height", description: "Height in pixels or percentage adjustment of maximum height for nerd font..."}
        {value: "grapheme-width-method", description: "The method to use for calculating the cell width of a grapheme cluster."}
        {value: "freetype-load-flags", description: "FreeType load flags to enable. The format of this is a list of flags to"}
        {value: "theme", description: "A theme to use. This can be a built-in theme name, a custom theme"}
        {value: "background", description: "Background color for the window."}
        {value: "foreground", description: "Foreground color for the window."}
        {value: "background-image", description: "Background image for the terminal."}
        {value: "background-image-opacity", description: "Background image opacity."}
        {value: "background-image-position", description: "Background image position."}
        {value: "background-image-fit", description: "Background image fit."}
        {value: "background-image-repeat", description: "Whether to repeat the background image or not."}
        {value: "selection-foreground", description: "The foreground and background color for selection. If this is not set, then"}
        {value: "selection-background", description: "Ghostty selection-background (?TerminalColor)"}
        {value: "selection-clear-on-typing", description: "Whether to clear selected text when typing. This defaults to `true`."}
        {value: "selection-clear-on-copy", description: "Whether to clear selected text after copying. This defaults to `false`."}
        {value: "selection-word-chars", description: "Characters that mark word boundaries during text selection operations such"}
        {value: "minimum-contrast", description: "The minimum contrast ratio between the foreground and background colors."}
        {value: "palette", description: "Color palette for the 256 color form that many terminal applications use."}
        {value: "palette-generate", description: "Whether to automatically generate the extended 256 color palette"}
        {value: "palette-harmonious", description: "Invert the palette colors generated when `palette-generate` is enabled,"}
        {value: "cursor-color", description: "The color of the cursor. If this is not set, a default will be chosen."}
        {value: "cursor-opacity", description: "The opacity level (opposite of transparency) of the cursor. A value of 1"}
        {value: "cursor-style", description: "The style of the cursor. This sets the default style. A running program can"}
        {value: "cursor-style-blink", description: "Sets the default blinking state of the cursor. This is just the default"}
        {value: "cursor-text", description: "The color of the text under the cursor. If this is not set, a default will"}
        {value: "cursor-click-to-move", description: "Enables the ability to move the cursor at prompts by clicking on a"}
        {value: "mouse-hide-while-typing", description: "Hide the mouse immediately when typing. The mouse becomes visible again"}
        {value: "scroll-to-bottom", description: "When to scroll the surface to the bottom. The format of this is a list of"}
        {value: "mouse-shift-capture", description: "Determines whether running programs can detect the shift key pressed with a"}
        {value: "mouse-reporting", description: "Enable or disable mouse reporting. When set to `false`, mouse events will"}
        {value: "mouse-scroll-multiplier", description: "Multiplier for scrolling distance with the mouse wheel."}
        {value: "background-opacity", description: "The opacity level (opposite of transparency) of the background. A value of"}
        {value: "background-opacity-cells", description: "Applies background opacity to cells with an explicit background color"}
        {value: "background-blur", description: "Whether to blur the background when `background-opacity` is less than 1."}
        {value: "unfocused-split-opacity", description: "The opacity level (opposite of transparency) of an unfocused split."}
        {value: "unfocused-split-fill", description: "The color to dim the unfocused split. Unfocused splits are dimmed by"}
        {value: "split-divider-color", description: "The color of the split divider. If this is not set, a default will be cho..."}
        {value: "split-preserve-zoom", description: "Control when Ghostty preserves a zoomed split. Under normal circumstances,"}
        {value: "search-foreground", description: "The foreground and background color for search matches. This only applies"}
        {value: "search-background", description: "Ghostty search-background (TerminalColor)"}
        {value: "search-selected-foreground", description: "The foreground and background color for the currently selected search match."}
        {value: "search-selected-background", description: "Ghostty search-selected-background (TerminalColor)"}
        {value: "command", description: "The command to run, usually a shell. If this is not an absolute path, it'll"}
        {value: "initial-command", description: "This is the same as \"command\", but only applies to the first terminal"}
        {value: "notify-on-command-finish", description: "Controls when command finished notifications are sent. There are"}
        {value: "notify-on-command-finish-action", description: "If command finished notifications are enabled, this controls how the user is"}
        {value: "notify-on-command-finish-after", description: "If command finished notifications are enabled, this controls how long a"}
        {value: "env", description: "Extra environment variables to pass to commands launched in a terminal"}
        {value: "input", description: "Data to send as input to the command on startup."}
        {value: "wait-after-command", description: "If true, keep the terminal open after the command exits. Normally, the"}
        {value: "abnormal-command-exit-runtime", description: "The number of milliseconds of runtime below which we consider a process exit"}
        {value: "scrollback-limit-bytes", description: "The size of the scrollback buffer in bytes. This also includes the active"}
        {value: "scrollback-limit-lines", description: "The maximum number of lines of scrollback to retain. This excludes"}
        {value: "scrollback-compression", description: "Whether to compress scrollback pages while the terminal is idle."}
        {value: "scrollbar", description: "Control when the scrollbar is shown to scroll the scrollback buffer."}
        {value: "link", description: "Match a regular expression against the terminal text and associate clicking"}
        {value: "link-url", description: "Enable URL matching. URLs are matched on hover with control (Linux) or"}
        {value: "link-osc8", description: "Enable hyperlinks created with the OSC 8 escape sequence. When disabled,"}
        {value: "link-previews", description: "Show link previews for a matched URL."}
        {value: "maximize", description: "Whether to start the window in a maximized state. This setting applies"}
        {value: "fullscreen", description: "Start new windows in fullscreen. This setting applies to new windows and"}
        {value: "title", description: "The title Ghostty will use for the window. This will force the title of the"}
        {value: "class", description: "The setting that will change the application class value."}
        {value: "x11-instance-name", description: "This controls the instance name field of the `WM_CLASS` X11 property when"}
        {value: "working-directory", description: "The directory to change to after starting the command."}
        {value: "keybind", description: "Key bindings. The format is `trigger=action`. Duplicate triggers will"}
        {value: "key-remap", description: "Remap modifier keys within Ghostty. This allows you to swap or reassign"}
        {value: "window-padding-x", description: "Horizontal window padding. This applies padding between the terminal cells"}
        {value: "window-padding-y", description: "Vertical window padding. This applies padding between the terminal cells and"}
        {value: "window-padding-balance", description: "The viewport dimensions are usually not perfectly divisible by the cell"}
        {value: "window-padding-color", description: "The color of the padding area of the window. Valid values are:"}
        {value: "window-vsync", description: "Synchronize rendering with the screen refresh rate. If true, this will"}
        {value: "window-inherit-working-directory", description: "If true, new windows will inherit the working directory of the"}
        {value: "tab-inherit-working-directory", description: "If true, new tabs will inherit the working directory of the"}
        {value: "split-inherit-working-directory", description: "If true, new split panes will inherit the working directory of the"}
        {value: "window-inherit-font-size", description: "If true, new windows and tabs will inherit the font size of the previously"}
        {value: "window-decoration", description: "Configure a preference for window decorations. This setting specifies"}
        {value: "window-title-font-family", description: "The font that will be used for the application's window and tab titles."}
        {value: "window-subtitle", description: "The text that will be displayed in the subtitle of the window. Valid values:"}
        {value: "window-theme", description: "The theme to use for the windows. Valid values:"}
        {value: "window-colorspace", description: "The color space to use when interpreting terminal colors. \"Terminal colo..."}
        {value: "window-height", description: "The initial window size. This size is in terminal grid cells by default."}
        {value: "window-width", description: "Ghostty window-width (u32)"}
        {value: "window-position-x", description: "The starting window position. This position is in pixels and is relative"}
        {value: "window-position-y", description: "Ghostty window-position-y (?i16)"}
        {value: "window-save-state", description: "Whether to enable saving and restoring window state. Window state includes"}
        {value: "window-step-resize", description: "Resize the window in discrete increments of the focused surface's cell size."}
        {value: "window-new-tab-position", description: "The position where new tabs are created. Valid values:"}
        {value: "window-close-tab-focus", description: "Which tab to focus after the currently focused tab is closed."}
        {value: "window-show-tab-bar", description: "Whether to show the tab bar."}
        {value: "window-titlebar-background", description: "Background color for the window titlebar. This only takes effect if"}
        {value: "window-titlebar-foreground", description: "Foreground color for the window titlebar. This only takes effect if"}
        {value: "drag-handle", description: "Controls when drag handles are shown over splits,"}
        {value: "resize-overlay", description: "This controls when resize overlays are shown. Resize overlays are a"}
        {value: "resize-overlay-position", description: "If resize overlays are enabled, this controls the position of the overlay."}
        {value: "resize-overlay-duration", description: "If resize overlays are enabled, this controls how long the overlay is"}
        {value: "focus-follows-mouse", description: "If true, when there are multiple split panes, the mouse selects the pane"}
        {value: "clipboard-read", description: "Whether to allow programs running in the terminal to read/write to the"}
        {value: "clipboard-write", description: "Ghostty clipboard-write (ClipboardAccess)"}
        {value: "clipboard-write-limit-bytes", description: "The maximum size in bytes of a single clipboard write by a program"}
        {value: "clipboard-trim-trailing-spaces", description: "Trims trailing whitespace on data that is copied to the clipboard. This does"}
        {value: "clipboard-paste-protection", description: "Require confirmation before pasting text that appears unsafe. This helps"}
        {value: "clipboard-paste-bracketed-safe", description: "If true, bracketed pastes will be considered safe. By default, bracketed"}
        {value: "title-report", description: "Enables or disabled title reporting (CSI 21 t). This escape sequence"}
        {value: "image-storage-limit", description: "The total amount of bytes that can be used for image data (e.g. the Kitty"}
        {value: "copy-on-select", description: "Whether to automatically copy selected text to the clipboard."}
        {value: "right-click-action", description: "The action to take when the user right-clicks on the terminal surface."}
        {value: "middle-click-action", description: "The action to take when the user middle-clicks on the terminal surface."}
        {value: "click-repeat-interval", description: "The time in milliseconds between clicks to consider a click a repeat"}
        {value: "config-file", description: "Additional configuration files to read. This configuration can be repeated"}
        {value: "config-default-files", description: "When this is true, the default configuration file paths will be loaded."}
        {value: "confirm-close-surface", description: "Confirms that a surface should be closed before closing it."}
        {value: "quit-after-last-window-closed", description: "Whether or not to quit after the last surface is closed."}
        {value: "quit-after-last-window-closed-delay", description: "Controls how long Ghostty will stay running after the last open surface has"}
        {value: "initial-window", description: "This controls whether an initial window is created when Ghostty"}
        {value: "undo-timeout", description: "The duration that undo operations remain available. After this"}
        {value: "quick-terminal-position", description: "The position of the \"quick\" terminal window. To learn more about the"}
        {value: "quick-terminal-size", description: "The size of the quick terminal."}
        {value: "gtk-quick-terminal-layer", description: "The layer of the quick terminal window. The higher the layer,"}
        {value: "gtk-quick-terminal-namespace", description: "The namespace for the quick terminal window."}
        {value: "quick-terminal-screen", description: "The screen where the quick terminal should show up."}
        {value: "quick-terminal-animation-duration", description: "Duration (in seconds) of the quick terminal enter and exit animation."}
        {value: "quick-terminal-autohide", description: "Automatically hide the quick terminal when focus shifts to another window."}
        {value: "quick-terminal-space-behavior", description: "This configuration option determines the behavior of the quick terminal"}
        {value: "quick-terminal-keyboard-interactivity", description: "Determines under which circumstances that the quick terminal should receive"}
        {value: "shell-integration", description: "Whether to enable shell integration auto-injection or not. Shell integration"}
        {value: "shell-integration-features", description: "Shell integration features to enable. These require our shell integration"}
        {value: "command-palette-entry", description: "Custom entries into the command palette."}
        {value: "osc-color-report-format", description: "Sets the reporting format for OSC sequences that request color information."}
        {value: "vt-kam-allowed", description: "If true, allows the \"KAM\" mode (ANSI mode 2) to be used within"}
        {value: "vt-window-resize-allowed", description: "If true, allows the running program to resize the window using the"}
        {value: "vt-xt-checksum-report", description: "Enables or disables checksum reporting (DECRQCRA, `CSI Pi ; Pg ; Pt ;"}
        {value: "vt-xt-checksum-extension", description: "How the checksum reported for DECRQCRA (see `vt-xt-checksum-report`) is"}
        {value: "custom-shader", description: "Custom shaders to run after the default shaders. This is a file path"}
        {value: "custom-shader-animation", description: "If `true` (default), the focused terminal surface will run an animation"}
        {value: "bell-features", description: "Bell features to enable if bell support is available in your runtime. Not"}
        {value: "bell-audio-path", description: "If `audio` is an enabled bell feature, this is a path to an audio file. If"}
        {value: "bell-audio-volume", description: "If `audio` is an enabled bell feature, this is the volume to play the audio"}
        {value: "app-notifications", description: "Control the in-app notifications that Ghostty shows."}
        {value: "macos-non-native-fullscreen", description: "If anything other than false, fullscreen mode on macOS will not use the"}
        {value: "macos-window-buttons", description: "Whether the window buttons in the macOS titlebar are visible. The window"}
        {value: "macos-titlebar-style", description: "The style of the macOS titlebar. Available values are: \"native\","}
        {value: "macos-titlebar-proxy-icon", description: "Whether the proxy icon in the macOS titlebar is visible. The proxy icon"}
        {value: "macos-dock-drop-behavior", description: "Controls the windowing behavior when dropping a file or folder"}
        {value: "macos-option-as-alt", description: "macOS doesn't have a distinct \"alt\" key and instead has the \"option\""}
        {value: "macos-window-shadow", description: "Whether to enable the macOS window shadow. The default value is true."}
        {value: "macos-hidden", description: "If true, the macOS icon in the dock and app switcher will be hidden. This is"}
        {value: "macos-auto-secure-input", description: "If true, Ghostty on macOS will automatically enable the \"Secure Input\""}
        {value: "macos-secure-input-indication", description: "If true, Ghostty will show a graphical indication when secure input is"}
        {value: "macos-applescript", description: "If true, Ghostty exposes and handles the built-in AppleScript dictionary"}
        {value: "macos-icon", description: "Customize the macOS app icon."}
        {value: "macos-custom-icon", description: "The absolute path to the custom icon file."}
        {value: "macos-icon-frame", description: "The material to use for the frame of the macOS app icon."}
        {value: "macos-icon-ghost-color", description: "The color of the ghost in the macOS app icon."}
        {value: "macos-icon-screen-color", description: "The color of the screen in the macOS app icon."}
        {value: "macos-shortcuts", description: "Whether macOS Shortcuts are allowed to control Ghostty."}
        {value: "linux-cgroup", description: "Put every surface (tab, split, window) into a transient `systemd` scope."}
        {value: "linux-cgroup-memory-limit", description: "Memory limit for any individual terminal process (tab, split, window,"}
        {value: "linux-cgroup-processes-limit", description: "Number of processes limit for any individual terminal process (tab, split,"}
        {value: "linux-cgroup-hard-fail", description: "If this is false, then creating a transient `systemd` scope (for"}
        {value: "gtk-opengl-debug", description: "Enable or disable GTK's OpenGL debugging logs. The default is `true` for"}
        {value: "gtk-single-instance", description: "If `true`, the Ghostty GTK application will run in single-instance mode:"}
        {value: "gtk-titlebar", description: "When enabled, the full GTK titlebar is displayed instead of your window"}
        {value: "gtk-tabs-location", description: "Determines the side of the screen that the GTK tab bar will stick to."}
        {value: "gtk-tabs-inverted", description: "If true, the close button of each tab is shown at the start of the tab"}
        {value: "gtk-titlebar-hide-when-maximized", description: "If this is `true`, the titlebar will be hidden when the window is maximized,"}
        {value: "gtk-toolbar-style", description: "Determines the appearance of the top and bottom bars tab bar."}
        {value: "gtk-titlebar-style", description: "The style of the GTK titlebar. Available values are `native` and `tabs`."}
        {value: "gtk-wide-tabs", description: "If `true` (default), then the Ghostty GTK tabs will be \"wide.\" Wide tabs"}
        {value: "gtk-horizontal-tab-scroll", description: "If `true` (default), then two-finger horizontal scrolling on a touchpad"}
        {value: "gtk-custom-css", description: "Custom CSS files to be loaded."}
        {value: "desktop-notifications", description: "If `true` (default), applications running in the terminal can show desktop"}
        {value: "progress-style", description: "If `true` (default), applications running in the terminal can show"}
        {value: "bold-color", description: "Modifies the color used for bold text in the terminal."}
        {value: "faint-opacity", description: "The opacity level (opposite of transparency) of the faint text. A value of"}
        {value: "term", description: "This will be used to set the `TERM` environment variable."}
        {value: "enquiry-response", description: "String to send when we receive `ENQ` (`0x05`) from the command that we are"}
        {value: "async-backend", description: "Configures the low-level API to use for async IO, eventing, etc."}
        {value: "auto-update", description: "Control the auto-update functionality of Ghostty. This is only supported"}
        {value: "auto-update-channel", description: "The release channel to use for auto-updates."}
    ]
}

# Font style presets (`default`, `false`, or any style string).
@refresh once
def ghostty-font-styles [] {
    [
        {value: "default", description: "Use default style for this font slot"}
        {value: "false", description: "Disable this font style slot"}
        {value: "Regular", description: "Regular font face"}
        {value: "Bold", description: "Bold font face"}
        {value: "Italic", description: "Italic font face"}
        {value: "Bold Italic", description: "Bold Italic font face"}
    ]
}

# Remote SSH destination `[user@]host[:port]` for `ghostty +ssh-cache`.
type ghostty-ssh-target = [(user: string@users "@")? host: string@hosts (":" port: int)?]

# Duration literal `<amount><unit>` (e.g. `30d`, `750ms`, `5s`).
type ghostty-duration = [amount: int unit: string@$ghostty_duration_units]

# Working directory (`home`, `inherit`, or directory path).
type ghostty-working-dir = [preset: string@$ghostty_working_dir_presets | dir: directory]

# Background blur (`true`, `false`, `macos-glass-*`, or integer blur radius).
type ghostty-bg-blur = [preset: string@$ghostty_bg_blur_presets | radius: int]

# Environment variable assignment `KEY=VALUE` for `--env`.
type ghostty-env-kv = [name: string@env "=" value: text]

# ANSI 256-color palette override `N=#RRGGBB` for `--palette`.
type ghostty-palette-kv = [index: int "=" color: text | ("'" text "'" | '"' text '"')]

# Launch the Ghostty GPU-accelerated terminal emulator.
@example "Run a specific command in a new Ghostty window (not supported on macOS)" "ghostty -e <command>"
export extern ghostty [
    -e: ...string@command                  # Execute the remaining arguments inside Ghostty
    --language=: string  # Override GUI interface language code
    --font-family*=: string  # Primary font family name (repeatable for fallback)
    --font-family-bold*=: string  # Font family for bold text
    --font-family-italic*=: string  # Font family for italic text
    --font-family-bold-italic*=: string  # Font family for bold-italic text
    --font-style=: string@ghostty-font-styles  # Named font style for regular text
    --font-style-bold=: string@ghostty-font-styles  # Named font style for bold text
    --font-style-italic=: string@ghostty-font-styles  # Named font style for italic text
    --font-style-bold-italic=: string@ghostty-font-styles  # Named font style for bold-italic text
    --font-synthetic-style=: list<string@$ghostty_flags_font_synthetic_style>  # Control synthetic bold/italic generation when missing
    --font-feature*=: string  # OpenType/TrueType font feature setting (repeatable)
    --font-size=: number  # Font size in points
    --font-variation*=: string  # Variable font axis setting for regular text
    --font-variation-bold*=: string  # Variable font axis setting for bold text
    --font-variation-italic*=: string  # Variable font axis setting for italic text
    --font-variation-bold-italic*=: string  # Variable font axis setting for bold-italic text
    --font-codepoint-map*=: string  # Map Unicode codepoint ranges to a specific font family
    --clipboard-codepoint-map*=: string  # Map specific Unicode codepoints to replacement values when copying text
    --font-thicken[=]: bool  # Draw fonts with a thicker stroke on macOS
    --font-thicken-strength=: int  # Stroke thickening strength (0-255) when font-thicken is enabled
    --font-shaping-break=: list<string@$ghostty_flags_font_shaping_break>  # Locations where font shaping runs break across cells
    --adjust-cell-width=: string  # Cell width adjustment in pixels or percentage
    --adjust-cell-height=: string  # Cell height adjustment in pixels or percentage
    --adjust-font-baseline=: string  # Font baseline offset from cell bottom in pixels or percentage
    --adjust-underline-position=: string  # Underline offset from cell top in pixels or percentage
    --adjust-underline-thickness=: string  # Underline thickness in pixels or percentage
    --adjust-strikethrough-position=: string  # Strikethrough offset from cell top in pixels or percentage
    --adjust-strikethrough-thickness=: string  # Strikethrough thickness in pixels or percentage
    --adjust-overline-position=: string  # Overline offset from cell top in pixels or percentage
    --adjust-overline-thickness=: string  # Overline thickness in pixels or percentage
    --adjust-cursor-thickness=: string  # Bar and outline cursor thickness in pixels or percentage
    --adjust-cursor-height=: string  # Cursor height adjustment in pixels or percentage
    --adjust-box-thickness=: string  # Box-drawing glyph line thickness in pixels or percentage
    --adjust-icon-height=: string  # Maximum Nerd Font icon height in pixels or percentage
    --grapheme-width-method=: string@$ghostty_grapheme_width_method  # Method for calculating grapheme cluster cell widths
    --freetype-load-flags=: list<string@$ghostty_flags_freetype_load_flags>  # FreeType glyph loading and hinting flags
    --theme=: string  # Color theme name or light:<theme>,dark:<theme> pair
    --background=: string  # Default terminal background color
    --foreground=: string  # Default terminal foreground text color
    --background-image=: path  # Background image file path
    --background-image-opacity=: number  # Background image opacity relative to background-opacity
    --background-image-position=: string@$ghostty_background_image_position  # Placement position of the background image
    --background-image-fit=: string@$ghostty_background_image_fit  # Scaling mode for fitting the background image
    --background-image-repeat[=]: bool  # Tile background image instead of clamping to edges
    --selection-foreground=: string  # Foreground text color for active selections
    --selection-background=: string  # Background highlight color for active selections
    --selection-clear-on-typing[=]: bool  # Clear active text selection when typing
    --selection-clear-on-copy[=]: bool  # Clear active text selection after copying
    --selection-word-chars=: string  # Characters treated as word boundaries during selection
    --minimum-contrast=: number  # Minimum WCAG contrast ratio (1-21) between text and background
    --palette*=: ghostty-palette-kv  # Override 256-color palette entry as N=COLOR
    --palette-generate[=]: bool  # Generate 256-color palette from base 16 ANSI colors
    --palette-harmonious[=]: bool  # Invert bright/dim luminance direction in generated palette
    --cursor-color=: string  # Terminal cursor color
    --cursor-opacity=: number  # Terminal cursor opacity (0.0 to 1.0)
    --cursor-style=: string@$ghostty_cursor_style  # Default terminal cursor shape
    --cursor-style-blink[=]: bool  # Enable cursor blinking by default
    --cursor-text=: string  # Text color rendered beneath the block cursor
    --cursor-click-to-move[=]: bool  # Move prompt cursor by clicking with Alt/Option
    --mouse-hide-while-typing[=]: bool  # Hide mouse pointer immediately when typing
    --scroll-to-bottom=: list<string@$ghostty_flags_scroll_to_bottom>  # Events that automatically scroll viewport to bottom
    --mouse-shift-capture=: string@$ghostty_mouse_shift_capture  # Control whether Shift+mouse bypasses or reaches apps
    --mouse-reporting[=]: bool  # Allow terminal applications to capture mouse events
    --mouse-scroll-multiplier=: string  # Multiplier applied to mouse wheel scrolling distance
    --background-opacity=: number  # Window background opacity (0.0 to 1.0)
    --background-opacity-cells[=]: bool  # Apply background-opacity to explicit cell backgrounds too
    --background-blur=: ghostty-bg-blur  # Background blur radius or macOS glass preset
    --unfocused-split-opacity=: number  # Opacity of unfocused split panes (0.15 to 1.0)
    --unfocused-split-fill=: string  # Dimming tint color for unfocused split panes
    --split-divider-color=: string  # Border color between split panes
    --split-preserve-zoom=: list<string@$ghostty_flags_split_preserve_zoom>  # Actions that keep a zoomed split pane zoomed
    --search-foreground=: string  # Foreground color for scrollback search matches
    --search-background=: string  # Background color for scrollback search matches
    --search-selected-foreground=: string  # Foreground color for the active search match
    --search-selected-background=: string  # Background color for the active search match
    --command=: string  # Default shell or command string to launch in new surfaces
    --initial-command=: string  # Command run only in the first terminal surface at startup
    --notify-on-command-finish=: string@$ghostty_notify_on_command_finish  # When to emit notifications for finished commands
    --notify-on-command-finish-action=: list<string@$ghostty_flags_notify_on_command_finish_action>  # Notification delivery actions when a command finishes
    --notify-on-command-finish-after=: ghostty-duration  # Minimum runtime before finished-command notifications fire
    --env*=: ghostty-env-kv  # Extra environment variable as KEY=VALUE (repeatable)
    --input*=: string  # Initial stdin content (`raw:<str>` or `path:<file>`)
    --wait-after-command[=]: bool  # Keep terminal surface open after command exits
    --abnormal-command-exit-runtime=: int  # Runtime threshold (ms) below which non-zero exit holds surface
    --scrollback-limit-bytes=: int  # Maximum scrollback buffer size in bytes per surface
    --scrollback-limit-lines=: int  # Maximum scrollback line count retained per surface
    --scrollback-compression[=]: bool  # Whether to compress scrollback pages while the terminal is idle.
    --scrollbar=: string@$ghostty_scrollbar  # When to display the terminal scrollbar
    --link*=: string  # Custom regex URL matching rule (repeatable)
    --link-url[=]: bool  # Enable automatic hover URL detection
    --link-osc8[=]: bool  # Enable OSC 8 explicit terminal hyperlinks
    --link-previews=: string@$ghostty_link_previews  # Show URL preview popup for hovered hyperlinks
    --maximize[=]: bool  # Start new Ghostty windows maximized
    --fullscreen=: string@$ghostty_fullscreen  # Start new Ghostty windows in fullscreen mode
    --title=: string  # Fixed window title override
    --class=: string  # Application class / Wayland app_id / GTK application ID
    --x11-instance-name=: string  # X11 WM_CLASS instance name override
    --working-directory=: ghostty-working-dir  # Initial working directory (`home`, `inherit`, or directory)
    --keybind*=: string  # Keybinding definition as trigger=action (repeatable)
    --key-remap*=: string  # Modifier key remapping rule within Ghostty
    --window-padding-x=: string  # Horizontal window padding in points (`N` or `left,right`)
    --window-padding-y=: string  # Vertical window padding in points (`N` or `top,bottom`)
    --window-padding-balance=: string@$ghostty_window_padding_balance  # Distribute extra grid cell remainder evenly into padding
    --window-padding-color=: string@$ghostty_window_padding_color  # Fill mode for the window padding area
    --window-vsync[=]: bool  # Synchronize rendering with display refresh rate
    --window-inherit-working-directory[=]: bool  # Inherit active working directory in new windows
    --tab-inherit-working-directory[=]: bool  # Inherit active working directory in new tabs
    --split-inherit-working-directory[=]: bool  # Inherit active working directory in new split panes
    --window-inherit-font-size[=]: bool  # Inherit current font size in new windows, tabs, and splits
    --window-decoration=: string@$ghostty_window_decoration  # Window titlebar and border decoration mode
    --window-title-font-family=: string  # Font family for window and tab titles
    --window-subtitle=: string@$ghostty_window_subtitle  # Information shown in the window subtitle
    --window-theme=: string@$ghostty_window_theme  # Window chrome theme mode
    --window-colorspace=: string@$ghostty_window_colorspace  # Color space used for terminal colors (`srgb` or `display-p3`)
    --window-height=: int  # Initial window height in terminal grid rows
    --window-width=: int  # Initial window width in terminal grid columns
    --window-position-x=: int  # Initial horizontal window position in pixels
    --window-position-y=: int  # Initial vertical window position in pixels
    --window-save-state=: string@$ghostty_window_save_state  # Save and restore window session state across restarts
    --window-step-resize[=]: bool  # Snap window resizing to whole terminal cell increments
    --window-new-tab-position=: string@$ghostty_window_new_tab_position  # Placement of newly opened tabs (`current` or `end`)
    --window-close-tab-focus=: string@$ghostty_window_close_tab_focus  # Which tab to focus after the currently focused tab is closed.
    --window-show-tab-bar=: string@$ghostty_window_show_tab_bar  # When to display the window tab bar
    --window-titlebar-background=: string  # Window titlebar background color
    --window-titlebar-foreground=: string  # Window titlebar foreground text color
    --drag-handle=: string@$ghostty_drag_handle  # Controls when drag handles are shown over splits,
    --resize-overlay=: string@$ghostty_resize_overlay  # When to show the terminal dimensions resize overlay
    --resize-overlay-position=: string@$ghostty_resize_overlay_position  # Screen corner or center position for resize overlay
    --resize-overlay-duration=: ghostty-duration  # Duration before hiding the resize overlay
    --focus-follows-mouse[=]: bool  # Focus split panes automatically on mouse hover
    --clipboard-read=: string@$ghostty_clipboard_access  # Permission policy for OSC 52 clipboard reads
    --clipboard-write=: string@$ghostty_clipboard_access  # Permission policy for OSC 52 clipboard writes
    --clipboard-write-limit-bytes=: int  # The maximum size in bytes of a single clipboard write by a program
    --clipboard-trim-trailing-spaces[=]: bool  # Strip trailing whitespace from copied text
    --clipboard-paste-protection[=]: bool  # Prompt before pasting potentially unsafe multi-line commands
    --clipboard-paste-bracketed-safe[=]: bool  # Treat bracketed-paste mode targets as safe to paste
    --title-report[=]: bool  # Allow applications to query window title via CSI 21 t
    --image-storage-limit=: int  # Maximum memory in bytes per surface for Kitty image graphics
    --copy-on-select=: string@$ghostty_copy_on_select  # Automatically copy selected text to clipboard
    --right-click-action=: string@$ghostty_right_click_action  # Action performed on mouse right-click
    --middle-click-action=: string@$ghostty_middle_click_action  # The action to take when the user middle-clicks on the terminal surface.
    --click-repeat-interval=: int  # Multi-click detection interval in milliseconds
    --config-file*=: path  # Additional configuration file to load (repeatable)
    --config-default-files[=]: bool  # Load default Ghostty configuration files
    --confirm-close-surface=: string@$ghostty_confirm_close_surface  # Confirm before closing a surface with a running process
    --quit-after-last-window-closed[=]: bool  # Exit Ghostty process after the last window closes
    --quit-after-last-window-closed-delay=: ghostty-duration  # Delay before exiting after last window closes
    --initial-window[=]: bool  # Create an initial terminal window on startup
    --undo-timeout=: ghostty-duration  # Duration closed windows/tabs remain restorable via undo
    --quick-terminal-position=: string@$ghostty_quick_terminal_position  # Screen edge or center position of the quick terminal
    --quick-terminal-size=: string  # Quick terminal primary and secondary dimensions
    --gtk-quick-terminal-layer=: string@$ghostty_quick_terminal_layer  # Wayland layer-shell layer for the quick terminal
    --gtk-quick-terminal-namespace=: string  # Wayland layer-shell namespace for the quick terminal
    --quick-terminal-screen=: string@$ghostty_quick_terminal_screen  # Target monitor for the quick terminal
    --quick-terminal-animation-duration=: number  # Slide-in animation duration in seconds for quick terminal
    --quick-terminal-autohide[=]: bool  # Hide quick terminal automatically when it loses focus
    --quick-terminal-space-behavior=: string@$ghostty_quick_terminal_space_behavior  # macOS Spaces behavior for the quick terminal
    --quick-terminal-keyboard-interactivity=: string@$ghostty_quick_terminal_keyboard_interactivity  # Wayland keyboard focus mode for the quick terminal
    --shell-integration=: string@$ghostty_shell_integration  # Shell integration auto-injection mode
    --shell-integration-features=: list<string@$ghostty_flags_shell_integration_features>  # Shell integration features
    --command-palette-entry*=: string  # Custom entry in the Ghostty command palette (repeatable)
    --osc-color-report-format=: string@$ghostty_osc_color_report_format  # Bit depth format for OSC 10/11 color queries
    --vt-kam-allowed[=]: bool  # Permit VT KAM mode 2 (keyboard locking)
    --vt-window-resize-allowed[=]: bool  # Permit escape sequences to resize the window
    --vt-xt-checksum-report[=]: bool  # Enable DECRQCRA rectangular area checksum reporting
    --vt-xt-checksum-extension=: list<string@$ghostty_flags_xt_checksum_extension>  # DECRQCRA checksum calculation extension flags
    --custom-shader*=: path  # GLSL/Metal post-processing shader file (repeatable)
    --custom-shader-animation=: string@$ghostty_custom_shader_animation  # When to animate custom shaders continuously
    --bell-features=: list<string@$ghostty_flags_bell_features>  # Terminal bell notification actions
    --bell-audio-path=: path  # Custom audio file played on terminal bell
    --bell-audio-volume=: number  # Playback volume (0.0 to 1.0) for custom bell audio
    --app-notifications=: list<string@$ghostty_flags_app_notifications>  # In-app toast notifications to enable (`clipboard-copy`, `config-reload`)
    --macos-non-native-fullscreen=: string@$ghostty_non_native_fullscreen  # Use fast non-native fullscreen mode on macOS
    --macos-window-buttons=: string@$ghostty_mac_window_buttons  # Visibility of macOS traffic-light window buttons
    --macos-titlebar-style=: string@$ghostty_mac_titlebar_style  # macOS window titlebar style
    --macos-titlebar-proxy-icon=: string@$ghostty_mac_titlebar_proxy_icon  # Visibility of working-directory proxy icon in macOS titlebar
    --macos-dock-drop-behavior=: string@$ghostty_mac_o_s_dock_drop_behavior  # Action when files are dropped onto the macOS Dock icon
    --macos-option-as-alt=: string@$ghostty_option_as_alt  # Treat macOS Option key(s) as Alt modifier
    --macos-window-shadow[=]: bool  # Render macOS window drop shadow
    --macos-hidden=: string@$ghostty_mac_hidden  # Hide Ghostty from the macOS Dock and Cmd+Tab switcher
    --macos-auto-secure-input[=]: bool  # Automatically enable macOS Secure Input at password prompts
    --macos-secure-input-indication[=]: bool  # Show visual indicator when macOS Secure Input is active
    --macos-applescript[=]: bool  # Expose Ghostty's AppleScript automation dictionary on macOS
    --macos-icon=: string@$ghostty_mac_app_icon  # macOS application icon variant
    --macos-custom-icon=: path  # Path to custom macOS application icon image
    --macos-icon-frame=: string@$ghostty_mac_app_icon_frame  # Frame material for customized macOS icon
    --macos-icon-ghost-color=: string  # Ghost color in customized macOS icon
    --macos-icon-screen-color=: string  # Screen background color(s) in customized macOS icon
    --macos-shortcuts=: string@$ghostty_mac_shortcuts  # Permission policy for macOS Shortcuts automation
    --linux-cgroup=: string@$ghostty_linux_cgroup  # Place each terminal surface into a transient systemd cgroup
    --linux-cgroup-memory-limit=: int  # Per-surface cgroup memory limit in bytes
    --linux-cgroup-processes-limit=: int  # Per-surface cgroup process count limit
    --linux-cgroup-hard-fail[=]: bool  # Fail startup if systemd cgroup creation fails
    --gtk-opengl-debug[=]: bool  # Enable GTK OpenGL debug logging
    --gtk-single-instance=: string@$ghostty_gtk_single_instance  # Run GTK Ghostty in D-Bus single-instance mode
    --gtk-titlebar[=]: bool  # Display GTK client-side titlebar
    --gtk-tabs-location=: string@$ghostty_gtk_tabs_location  # GTK tab bar placement (`top` or `bottom`)
    --gtk-tabs-inverted[=]: bool  # Place tab close button at the leading edge in GTK
    --gtk-titlebar-hide-when-maximized[=]: bool  # Hide GTK titlebar while window is maximized
    --gtk-toolbar-style=: string@$ghostty_gtk_toolbar_style  # Appearance style for GTK top and bottom bars
    --gtk-titlebar-style=: string@$ghostty_gtk_titlebar_style  # GTK titlebar mode (`native` or `tabs`)
    --gtk-wide-tabs[=]: bool  # Expand GTK tabs to fill available tab bar width
    --gtk-horizontal-tab-scroll[=]: bool  # Switch GTK tabs with two-finger horizontal touchpad scroll
    --gtk-custom-css*=: path  # Custom GTK CSS stylesheet file (repeatable)
    --desktop-notifications[=]: bool  # Allow terminal applications to send desktop notifications
    --progress-style[=]: bool  # Display OSC 9;4 progress bars from terminal applications
    --bold-color=: string  # Override color or `bright` mode for bold text
    --faint-opacity=: number  # Opacity multiplier (0.0 to 1.0) for faint/dim SGR 2 text
    --term=: string  # Value set for the TERM environment variable
    --enquiry-response=: string  # Response string sent on receiving ENQ (0x05)
    --async-backend=: string@$ghostty_async_backend  # Low-level async I/O backend (`auto`, `epoll`, `io_uring`)
    --auto-update=: string@$ghostty_auto_update  # Automatic update check/download policy on macOS
    --auto-update-channel=: string@$ghostty_release_channel  # Release channel for automatic updates (`tip` or `stable`)
    --help(-h)                          # Show CLI help
    --version                           # Output the Ghostty version and exit
]


# Run a Ghostty `+action` helper CLI command.
export extern ghostty [
    (
        +version                        # Output Ghostty version and build configuration
        | +help                         # Output general CLI help information
        | +list-fonts                   # List available fonts discovered by Ghostty
        | +list-keybinds                # List configured or default keybindings
        | +list-themes                  # Preview or list available color themes
        | +list-colors                  # List named X11/RGB colors known to Ghostty
        | +list-actions                 # List available keybinding actions
        | +ssh                          # Wrap ssh with Ghostty env forwarding and terminfo setup
        | +ssh-cache                    # Inspect or manage the remote SSH terminfo cache
        | +edit-config                  # Open Ghostty configuration in $VISUAL or $EDITOR
        | +show-config                  # Dump effective or default configuration to stdout
        | +explain-config               # Print documentation for a config option or keybind action
        | +validate-config              # Validate a Ghostty configuration file
        | +show-face                    # Show which font face renders a codepoint or string
        | +crash-report                 # List Ghostty crash reports
        | +boo                          # Display the Ghostty animation in the terminal
        | +new-window                   # Open a new window in a running Ghostty instance via IPC
        | +new-tab                      # Open a new tab in a running Ghostty instance via IPC
        | +toggle-quick-terminal        # Toggle the quick terminal in a running Ghostty instance
    )
]

# Output Ghostty version and build details.
export extern "ghostty +version" [
    --help(-h)                          # Show help for +version
]

# Output general Ghostty CLI usage.
export extern "ghostty +help" [
    --help(-h)                          # Show help for +help
]

# List available fonts discovered by Ghostty.
export extern "ghostty +list-fonts" [
    --family=: string           # Filter results to a specific font family
    --style=: string             # Prioritize results matching a font style string
    --bold[=]: bool                     # Prioritize bold font styles
    --italic[=]: bool                   # Prioritize italic font styles
    --help(-h)                          # Show help for +list-fonts
]

# List configured or default Ghostty keybindings.
export extern "ghostty +list-keybinds" [
    --default[=]: bool                  # List default keybinds instead of user configuration
    --docs[=]: bool                     # Include action documentation comments
    --plain[=]: bool                    # Disable TUI formatting even when stdout is a TTY
    --help(-h)                          # Show help for +list-keybinds
]

# Preview or list available Ghostty color themes.
export extern "ghostty +list-themes" [
    --path[=]: bool                                     # Print the filesystem path to each theme
    --plain[=]: bool                                    # Force a plain theme listing without TUI preview
    --color=: string@$ghostty_theme_color_scheme # Filter themes by color scheme (all, dark, light)
    --help(-h)                                          # Show help for +list-themes
]

# List all named RGB colors recognized by Ghostty.
export extern "ghostty +list-colors" [
    --plain[=]: bool                    # Disable formatted swatch output on a TTY
    --help(-h)                          # Show help for +list-colors
]

# List all available Ghostty keybinding actions.
export extern "ghostty +list-actions" [
    --docs[=]: bool                     # Print documentation for each keybind action
    --help(-h)                          # Show help for +list-actions
]

# Wrap `ssh` to forward Ghostty env vars and install remote `xterm-ghostty` terminfo.
export extern "ghostty +ssh" [
    --forward-env[=]: bool              # Forward COLORTERM/TERM_PROGRAM env vars via SendEnv
    --terminfo[=]: bool                 # Install xterm-ghostty terminfo on first connection
    --cache[=]: bool                    # Use local terminfo installation cache
    --ssh=: path                  # Path to the underlying ssh executable
    --verbose[=]: bool                  # Print +ssh diagnostic status lines to stderr
    --help(-h)                          # Show help for +ssh
    ...ssh_args: string                 # Arguments and destination forwarded to ssh
]

# Manage the SSH terminfo installation cache.
export extern "ghostty +ssh-cache" [
    (
        --clear[=]: bool                        # Clear the entire SSH terminfo cache
        | --add=: ghostty-ssh-target      # Manually record a [user@]host[:port] entry
        | --remove=: ghostty-ssh-target   # Remove a [user@]host[:port] entry from cache
        | --prune=: ghostty-duration       # Remove entries older than duration (e.g. 30d)
        | --host=: ghostty-ssh-target     # Query cached destination (deprecated alias)
    )?
    --help(-h)                                  # Show help for +ssh-cache
    destination?: ghostty-ssh-target            # Cached [user@]host[:port] destination to query
]

# Open the user's Ghostty configuration file in `$VISUAL` or `$EDITOR`.
export extern "ghostty +edit-config" [
    --help(-h)                          # Show help for +edit-config
]

# Print the effective or default Ghostty configuration.
@example "Print the default configuration (including comments)" "ghostty +show-config --default --docs"
export extern "ghostty +show-config" [
    --default[=]: bool                  # Show default configuration instead of user config
    --changes-only[=]: bool             # Only output settings changed from their defaults
    --docs[=]: bool                     # Print documentation comments above each option
    --no-pager[=]: bool                 # Disable automatic paging of output
    --help(-h)                          # Show help for +show-config
]

# Print full documentation for a single config option or keybind action.
export extern "ghostty +explain-config" [
    (
        --option=: string@ghostty-config-keys  # Configuration option name to explain
        | --keybind=: string                # Keybind action name to explain
    )?
    --no-pager                                      # Disable automatic paging of output
    --help(-h)                                      # Show help for +explain-config
    topic?: string@ghostty-config-keys              # Option or keybind action name to explain
]

# Validate a Ghostty configuration file and report diagnostics.
export extern "ghostty +validate-config" [
    --config-file*=: path         # Additional configuration file to load (repeatable)
    --help(-h)                          # Show help for +validate-config
]

# Show which font face Ghostty selects to render a codepoint or UTF-8 string.
export extern "ghostty +show-face" [
    --cp=: string                            # Codepoint in decimal, 0x hex, 0o octal, or 0b binary
    --string=: string                             # UTF-8 string whose codepoints will be inspected
    --style=: string@$ghostty_face_style         # Font style to query
    --presentation=: string@$ghostty_face_presentation # Force text or emoji presentation lookup
    --help(-h)                                          # Show help for +show-face
]

# List saved Ghostty crash reports.
export extern "ghostty +crash-report" [
    --help(-h)                          # Show help for +crash-report
]

# Display the Ghostty ghost animation in the terminal.
export extern "ghostty +boo" [
    --help(-h)                          # Show help for +boo
]

# Open a new window in a running Ghostty instance via platform IPC.
export extern "ghostty +new-window" [
    --class=: string                                    # Application class / Wayland app_id / GTK application ID
    --working-directory=: ghostty-working-dir              # Initial working directory (`home`, `inherit`, or directory)
    --command=: string                                     # Default shell or command string to launch in new surfaces
    --shell-integration=: string@$ghostty_shell_integration # Shell integration auto-injection mode
    --title=: string                                     # Fixed window title override
    -e: ...string@command                                          # Execute remaining arguments as the command
    --help(-h)                                                  # Show help for +new-window
]


# Open a new tab in a running Ghostty instance via platform IPC.
export extern "ghostty +new-tab" [
    --class=: string                                    # Application class / Wayland app_id / GTK application ID
    --surface-id=: int                                      # Target surface ID identifying the window
    --working-directory=: ghostty-working-dir              # Initial working directory (`home`, `inherit`, or directory)
    --command=: string                                     # Default shell or command string to launch in new surfaces
    --shell-integration=: string@$ghostty_shell_integration # Shell integration auto-injection mode
    --title=: string                                     # Fixed window title override
    -e: ...string@command                                          # Execute remaining arguments as the command
    --help(-h)                                                  # Show help for +new-tab
]


# Toggle the quick terminal in a running Ghostty instance via platform IPC.
export extern "ghostty +toggle-quick-terminal" [
    --class=: string            # Application class / Wayland app_id / GTK application ID
    --help(-h)                          # Show help for +toggle-quick-terminal
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
