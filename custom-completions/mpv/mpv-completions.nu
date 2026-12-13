# Completions for `mpv`, a free, open-source, and cross-platform command-line media player.

const mpv_bool = {
    yes: "Enable option"
    no: "Disable option"
}

const mpv_auto_bool = {
    auto: "Automatic selection (default)"
    yes: "Enable option"
    no: "Disable option"
}

const mpv_vos = {
    "gpu-next": "Next-generation libplacebo GPU video renderer"
    gpu: "Standard OpenGL/Vulkan/D3D11 shader video output"
    dmabuf_wayland: "Wayland DMA-BUF zero-copy presentation"
    "dmabuf-wayland": "Wayland DMA-BUF zero-copy presentation"
    wlshm: "Wayland shared-memory software video output"
    vaapi: "Intel/AMD VA-API direct X11/Wayland presentation"
    vdpau: "NVIDIA VDPAU hardware X11 video output"
    drm: "Linux Direct Rendering Manager KMS console output"
    x11: "X11 shared-memory software video output"
    xv: "XVideo hardware-overlay X11 output"
    libmpv: "Embedded libmpv render API output"
    sdl: "SDL2 cross-platform window output"
    kitty: "Kitty terminal graphics protocol output"
    sixel: "DEC Sixel terminal graphics output"
    tct: "Truecolor Unicode block terminal output"
    caca: "Color ASCII-art libcaca terminal output"
    image: "Write video frames as image files to disk"
    mediacodec_embed: "Android MediaCodec Surface embedded output"
    direct3d: "Windows Direct3D 9 legacy video output"
    null: "Discard video output (benchmarking/audio-only)"
    help: "List all compiled-in video output drivers"
}

const mpv_aos = {
    pipewire: "PipeWire native Linux audio output"
    pulse: "PulseAudio sound server output"
    alsa: "Advanced Linux Sound Architecture direct output"
    jack: "JACK low-latency pro-audio server output"
    oss: "Open Sound System Unix audio output"
    sndio: "OpenBSD sndio audio server output"
    coreaudio: "macOS CoreAudio shared audio output"
    coreaudio_exclusive: "macOS CoreAudio hog/exclusive mode output"
    avfoundation: "Apple AVFoundation audio output"
    audiounit: "Apple AudioUnit output"
    wasapi: "Windows Audio Session API output"
    openal: "OpenAL cross-platform 3D audio output"
    sdl: "SDL2 cross-platform audio driver"
    pcm: "Write decoded raw PCM/WAV audio to a file"
    lavc: "Encode audio stream via libavcodec"
    null: "Discard audio output while maintaining timing"
    help: "List all compiled-in audio output drivers"
}

const mpv_hwdecs = {
    no: "Force software video decoding (default)"
    yes: "Enable automatic hardware video decoding"
    auto: "Try preferred hardware decoders automatically"
    "auto-safe": "Try only whitelisted safe hardware decoders"
    "auto-copy": "Try only copy-back hardware decoders"
    vaapi: "Linux VA-API zero-copy hardware decoding"
    "vaapi-copy": "VA-API hardware decoding with RAM copy-back"
    nvdec: "NVIDIA NVDEC zero-copy hardware decoding"
    "nvdec-copy": "NVIDIA NVDEC decoding with RAM copy-back"
    vulkan: "Cross-platform Vulkan Video hardware decoding"
    "vulkan-copy": "Vulkan Video decoding with RAM copy-back"
    vdpau: "X11 VDPAU zero-copy hardware decoding"
    "vdpau-copy": "VDPAU hardware decoding with RAM copy-back"
    drm: "Linux DRM PRIME zero-copy hardware decoding"
    "drm-copy": "Linux DRM PRIME decoding with RAM copy-back"
    videotoolbox: "Apple VideoToolbox zero-copy hardware decoding"
    "videotoolbox-copy": "Apple VideoToolbox decoding with RAM copy-back"
    d3d11va: "Windows Direct3D 11 zero-copy hardware decoding"
    "d3d11va-copy": "Windows Direct3D 11 decoding with RAM copy-back"
    dxva2: "Windows DirectX Video Acceleration 2 decoding"
    "dxva2-copy": "Windows DXVA2 decoding with RAM copy-back"
    mediacodec: "Android MediaCodec zero-copy Surface decoding"
    "mediacodec-copy": "Android MediaCodec decoding with RAM copy-back"
    cuda: "NVIDIA CUDA zero-copy decoding"
    "cuda-copy": "NVIDIA CUDA decoding with RAM copy-back"
    rkmpp: "Rockchip MPP hardware video decoding"
    mmal: "Broadcom MMAL Raspberry Pi decoding"
    "mmal-copy": "Broadcom MMAL decoding with RAM copy-back"
    crystalhd: "Broadcom CrystalHD hardware decoder"
    help: "List all supported hardware decoding APIs"
}

const mpv_gpu_apis = {
    auto: "Select best available GPU graphics API (default)"
    vulkan: "Khronos Vulkan graphics and compute API"
    opengl: "OpenGL / OpenGL ES graphics API"
    d3d11: "Windows Direct3D 11 graphics API"
    help: "List compiled-in GPU APIs"
}

const mpv_gpu_contexts = {
    auto: "Detect native windowing GPU context automatically"
    waylandvk: "Wayland native Vulkan WSI surface context"
    wayland: "Wayland EGL OpenGL surface context"
    x11vk: "X11 native Vulkan WSI surface context"
    x11egl: "X11 EGL OpenGL surface context"
    x11: "X11 legacy GLX OpenGL context"
    drm: "Linux KMS/DRM EGL direct display context"
    displayvk: "Vulkan VK_KHR_display direct KMS context"
    d3d11: "Windows Direct3D 11 swapchain context"
    winvk: "Windows native Vulkan WSI context"
    win: "Windows WGL OpenGL context"
    angle: "Windows ANGLE OpenGL ES over D3D11 context"
    dxinterop: "Windows WGL_NV_DX_interop OpenGL/D3D context"
    macvk: "macOS MoltenVK Metal-backed Vulkan context"
    cocoa: "macOS Cocoa NSOpenGL context"
    android: "Android native window EGL/Vulkan context"
    help: "List compiled-in GPU windowing contexts"
}

const mpv_tone_mappings = {
    auto: "bt.2390 on vo=gpu, spline on vo=gpu-next (default)"
    spline: "libplacebo perceptual spline tone-mapping curve"
    "bt.2390": "ITU-R BT.2390 EETF HDR-to-SDR knee curve"
    "bt.2446a": "ITU-R BT.2446 Method A HDR conversion"
    "st2094-40": "SMPTE ST 2094-40 (HDR10+) dynamic curve"
    "st2094-10": "SMPTE ST 2094-10 dynamic metadata curve"
    reinhard: "Reinhard global luminance compression operator"
    hable: "Uncharted 2 filmic sigmoidal tone curve"
    mobius: "Generalized Mobius linear-knee highlight roll-off"
    gamma: "Non-linear power-law gamma compression"
    linear: "Linear light scaling by tone-mapping-param"
    clip: "Hard-clip out-of-range HDR values without roll-off"
}

const mpv_scalers = {
    bilinear: "Fast hardware bilinear texture filtering"
    bicubic_fast: "Fast Mitchell-Netravali bicubic interpolation"
    oversample: "Pixel-art nearest-neighbor with anti-aliased edges"
    spline16: "2-tap cubic spline filter"
    spline36: "3-tap cubic spline filter (default cscale/dscale)"
    spline64: "4-tap cubic spline filter"
    sinc: "Unwindowed sinc filter"
    lanczos: "Sinc-windowed sinc Lanczos filter (default scale)"
    ginseng: "Jinc-windowed sinc filter"
    ewa_jinc: "Unwindowed Elliptical Weighted Average Jinc"
    ewa_lanczos: "Jinc-windowed EWA Jinc high-quality upscaler"
    ewa_lanczossharp: "Sharpened EWA Lanczos preset"
    ewa_lanczos4sharpest: "4-tap sharpest EWA Lanczos preset"
    ewa_lanczossoft: "Softened ring-free EWA Lanczos preset"
    haasnsoft: "Soft anti-aliasing EWA Hann filter"
    bicubic: "Parameterized B/C cubic spline filter"
    mitchell: "Balanced Mitchell-Netravali cubic filter (default dscale)"
    catmull_rom: "Sharp Catmull-Rom cubic interpolation"
    hermite: "Ring-free Hermite cubic interpolation"
    nearest: "Nearest-neighbor pixel replication"
    box: "Area-averaging box filter"
    triangle: "Linear tent/triangle interpolation"
    gaussian: "Gaussian blur kernel interpolation"
    help: "List all available GPU scaling kernels"
}

const mpv_demuxers = {
    lavf: "FFmpeg libavformat container demuxer"
    mkv: "Native mpv Matroska/WebM demuxer"
    playlist: "Text playlist (.m3u, .m3u8, .pls) demuxer"
    edl: "mpv Edit Decision List virtual timeline demuxer"
    cue: "CUE sheet multi-track audio demuxer"
    rawaudio: "Headerless raw PCM audio demuxer"
    rawvideo: "Headerless raw YUV/RGB video demuxer"
    disc: "Optical DVD/Blu-ray/CDDA disc demuxer"
    libarchive: "ZIP/TAR/7z compressed archive demuxer"
    rar: "Uncompressed RAR archive demuxer"
    mf: "Numbered image sequence demuxer (mf://)"
    null: "Dummy empty stream demuxer"
    help: "List all compiled-in stream demuxers"
}

const mpv_msg_modules = {
    all: "All mpv subsystems and scripts"
    cplayer: "Core player state and command loop"
    lavf: "FFmpeg libavformat demuxing and muxing"
    demux: "Stream packet demuxer layer"
    vo: "Video output driver subsystem"
    ao: "Audio output driver subsystem"
    vd: "Video decoder pipeline"
    ad: "Audio decoder pipeline"
    af: "Audio filter graph"
    vf: "Video filter graph"
    sub: "Subtitle parser and renderer"
    osd: "On-Screen Display and libass layout"
    input: "Keyboard, mouse, and input.conf bindings"
    ipc: "JSON IPC socket server"
    ytdl_hook: "Built-in yt-dlp / youtube-dl hook script"
    osc: "Built-in On-Screen Controller Lua script"
    stats: "Built-in playback statistics overlay script"
    auto_profiles: "Built-in conditional profile watcher script"
    cache: "Stream lookahead ring buffer cache"
    network: "HTTP/TLS network stream transport"
}

const mpv_msg_levels = {
    no: "Completely silence messages from module"
    fatal: "Fatal unrecoverable errors only"
    error: "Runtime errors and fatal failures"
    warn: "Warnings and errors"
    info: "Standard informational notices"
    status: "Playback time/A-V status line updates"
    v: "Verbose diagnostic messages (-v)"
    debug: "Detailed developer debug logs (-v -v)"
    trace: "Per-frame/per-packet trace logs (-v -v -v)"
}

const mpv_builtin_profiles = {
    default: "Standard out-of-the-box mpv defaults"
    fast: "Low-cost GPU scaling and dithering for slow GPUs"
    "high-quality": "EWA Lanczos scaling and high-quality rendering"
    "gpu-hq": "Legacy alias for the high-quality profile"
    "low-latency": "Minimize audio/video buffering for live streams"
    "sw-fast": "Fast software conversion settings"
    "builtin-pseudo-gui": "Internal defaults for standalone GUI window mode"
    "pseudo-gui": "Desktop launcher GUI mode without terminal"
    help: "List all built-in and mpv.conf profiles"
}

const mpv_sub_ass_overrides = {
    no: "Render ASS subtitles strictly as authored"
    yes: "Apply configured --sub-ass-* style overrides"
    scale: "Apply overrides plus --sub-scale factor (default)"
    force: "Aggressively force all --sub-* style options"
    strip: "Strip all ASS tags and render as plain text"
}

const mpv_loop_file_modes = {
    no: "Play each file once without looping (default)"
    inf: "Loop the current file infinitely"
    yes: "Alias for inf (loop current file infinitely)"
}

const mpv_loop_playlist_modes = {
    no: "Play the playlist once without repeating (default)"
    inf: "Repeat the entire playlist infinitely"
    yes: "Alias for inf (repeat playlist infinitely)"
    force: "Repeat playlist infinitely and keep retrying failed items"
}

const mpv_track_ids = {
    auto: "Select default or highest-priority matching track"
    no: "Disable playback of this stream type"
}

const mpv_operation_modes = {
    cplayer: "Standard command-line media player mode (default)"
    "pseudo-gui": "Standalone window mode with idle keep-open"
}

const mpv_keep_open_modes = {
    no: "Advance or exit normally when file ends (default)"
    yes: "Pause at end of last playlist item instead of exiting"
    always: "Pause at the end of every individual playlist item"
}

const mpv_video_sync_modes = {
    audio: "Sync video frames to audio clock (default)"
    "display-resample": "Resample audio slightly to match display VSync"
    "display-resample-vdrop": "Match display VSync by dropping/repeating video frames"
    "display-resample-desync": "Match display VSync allowing audio drift"
    "display-tempo": "Adjust audio pitch-corrected tempo to match VSync"
    "display-adrop": "Drop or duplicate audio packets to match VSync"
    "display-vdrop": "Drop or repeat video frames to match VSync"
    "display-desync": "Lock frames to VSync without A/V drift correction"
    desync: "Decode and display frames freely without A/V sync"
}

const mpv_hr_seek_modes = {
    no: "Always seek to nearest preceding keyframe"
    absolute: "Use exact frame seeks only for absolute timestamps"
    yes: "Use frame-accurate seeks whenever possible"
    always: "Alias for yes (always decode to exact target frame)"
    default: "Exact seeks for chapter/ precise jumps, keyframe otherwise"
}

const mpv_framedrop_modes = {
    no: "Never drop decoded video frames"
    vo: "Drop late frames at video output presentation stage (default)"
    decoder: "Skip decoding non-reference frames when behind"
    "decoder+vo": "Drop frames at both decoder and VO stages"
}

const mpv_replaygain_modes = {
    no: "Ignore ReplayGain loudness tags (default)"
    track: "Apply per-track ReplayGain normalization"
    album: "Apply album-wide ReplayGain normalization"
}

const mpv_gapless_modes = {
    no: "Reinitialize audio output between consecutive files"
    yes: "Force gapless audio transitions across matching formats"
    weak: "Keep audio device open when sample format matches (default)"
}

const mpv_screenshot_formats = {
    jpg: "JPEG lossy compressed screenshot (default)"
    jpeg: "Alias for jpg screenshot format"
    png: "Lossless PNG screenshot"
    webp: "WebP lossy or lossless screenshot"
    jxl: "JPEG XL next-gen screenshot format"
    avif: "AV1 Image File Format screenshot"
}

const mpv_idle_modes = {
    no: "Exit immediately when no files remain to play (default)"
    once: "Stay open until the first playlist finishes"
    yes: "Stay open idling even when started with no files"
}

const mpv_force_window_modes = {
    no: "Create window only when video or cover art exists (default)"
    yes: "Create a video window even for audio-only streams"
    immediate: "Open the video window before network streams finish probing"
}

const mpv_sub_auto_modes = {
    no: "Do not automatically load external sidecar files"
    exact: "Load external files whose basename matches media file (default)"
    fuzzy: "Load external files containing the media filename"
    all: "Load every matching extension file in the directory"
}

const mpv_audio_displays = {
    no: "Disable cover art display for audio files"
    "embedded-first": "Display embedded tags before external cover files (default)"
    "external-first": "Display external cover files before embedded tags"
}

const mpv_osd_levels = {
    "0": "Disable OSD completely (subtitles only)"
    "1": "Show OSD only on user interaction (default)"
    "2": "Show playback time continuously"
    "3": "Show elapsed time, total duration, and percentage continuously"
}

const mpv_osd_on_seek = {
    no: "Show nothing on OSD when seeking"
    bar: "Show progress bar when seeking (default)"
    msg: "Show timestamp text message when seeking"
    "msg-bar": "Show both progress bar and timestamp when seeking"
}

const mpv_subs_matching_audio = {
    no: "Skip subtitles matching audio language"
    forced: "Select only forced subtitles matching audio language"
    yes: "Allow selecting subtitles matching audio language"
}

const mpv_subs_fallback = {
    no: "Select no subtitle track if preferred languages miss"
    default: "Fall back to tracks marked default (default)"
    yes: "Fall back to any available subtitle track"
}

const mpv_subs_fallback_forced = {
    no: "Ignore forced flag during subtitle auto-selection"
    yes: "Prefer forced subtitle tracks matching audio (default)"
    always: "Unconditionally prefer forced tracks"
}

const mpv_video_unscaled = {
    no: "Scale video to fit window size (default)"
    yes: "Render video 1:1 at native pixel resolution"
    "downscale-big": "Render 1:1 unless video exceeds window size"
}

const mpv_play_directions = {
    forward: "Normal forward playback (default)"
    "+": "Alias for forward playback"
    backward: "Reverse playback from end to start"
    "-": "Alias for backward playback"
}

const mpv_drag_and_drop = {
    no: "Ignore files dragged onto the player window"
    auto: "Platform default drag-and-drop action (replace)"
    replace: "Replace current playlist with dropped files"
    append: "Append dropped files to current playlist"
    "insert-next": "Queue dropped files immediately after current item"
}

const mpv_focus_on = {
    never: "Never request window focus automatically"
    open: "Request window focus when opening the window (default)"
    all: "Request window focus on every new file"
}

const mpv_term_osd = {
    auto: "Enable terminal OSD when no video window is open (default)"
    force: "Always render terminal OSD status even with video"
    no: "Disable terminal OSD status output"
}

const mpv_term_show_list = {
    all: "Print all tracks/editions in terminal header (default)"
    selected: "Print only active selected tracks/editions"
    none: "Hide track/edition list from terminal output"
}

const mpv_wayland_content_types = {
    auto: "Set photo for still images and video otherwise (default)"
    none: "Do not advertise a Wayland content type"
    photo: "Advertise static photo content type"
    video: "Advertise moving video content type"
    game: "Advertise low-latency game content type"
}

const mpv_cache_modes = {
    auto: "Enable stream cache automatically for network streams (default)"
    yes: "Always enable demuxer lookahead cache"
    no: "Disable demuxer packet caching"
}

# Read custom `[profile]` names from the user's `mpv.conf` if present.
def mpv-user-profiles []: nothing -> list<string> {
    let config_root = ($env.XDG_CONFIG_HOME? | default ($nu.home-dir? | default "~" | path expand | path join ".config"))
    let conf_file = ($config_root | path join "mpv" "mpv.conf")
    try {
        open --raw $conf_file
        | lines
        | parse --regex '^\s*\[(?<prof>[^\]\s#]+)\]\s*$'
        | get prof
        | where $it != "default"
    } catch { [] }
}

type mpv-scaler = string@$mpv_scalers | string
type mpv-demuxer = string@$mpv_demuxers | string
type mpv-msg-pair = [module: string@$mpv_msg_modules | string "=" level: string@$mpv_msg_levels]
type mpv-kv-pair = [opt_key: string "=" opt_val: string]
type mpv-profile-item = string@$mpv_builtin_profiles | string@mpv-user-profiles | string
type mpv-track-id = string@$mpv_track_ids | int
type mpv-loop-file = string@$mpv_loop_file_modes | int
type mpv-media-input = string@["-"] | path
type mpv-auto-int = string@["auto"] | int
type mpv-auto-no-int = string@["auto" "no"] | int
type mpv-inf-int = string@["inf"] | int
type mpv-all-int = string@["all"] | int
type mpv-no-int = string@["no"] | int
type mpv-default-int = string@["default"] | int
type mpv-fs-screen = string@["all" "current"] | int
type mpv-cursor-autohide = string@["no" "always"] | int

# CLI, logging, config, and scripting options
type mpv-program-options = (
    --help(-h)?: string                                     # Print general help or search matching options
    --version(-V)                                           # Print mpv and FFmpeg library versions and exit
    -v*                                                     # Increase verbosity level (repeat for debug/trace)
    --list-options                                          # List all command-line options and exit
    --[no-]list-properties[=]: string@$mpv_bool             # List all available mpv properties and exit
    --list-protocols                                        # List all supported stream URL protocols and exit
    "--{"*                                                  # Begin per-file option group
    "--}"*                                                  # End per-file option group
    "-{"*                                                   # Begin per-file option group (short form)
    "-}"*                                                   # End per-file option group (short form)
    --player-operation-mode: string@$mpv_operation_modes    # Set cplayer or pseudo-gui operation mode
    --[no-]quiet[=]*: string@$mpv_bool                      # Reduce console status output
    --[no-]really-quiet[=]*: string@$mpv_bool               # Suppress almost all console output
    --[no-]terminal[=]*: string@$mpv_bool                   # Attach to terminal stdin/stdout/stderr
    --msg-level*: list<mpv-msg-pair>                        # Per-module log verbosity list (e.g. all=warn,vo=v)
    --[no-]msg-color[=]*: string@$mpv_bool                  # Enable colored log messages on terminal
    --[no-]msg-module[=]*: string@$mpv_bool                 # Prepend module name to each console message
    --[no-]msg-time[=]*: string@$mpv_bool                   # Prepend timestamp to each console message
    --log-file*: path                                       # Write verbose debug log messages to file
    --dump-stats*: path                                     # Write playback timing statistics to file
    --[no-]config[=]*: string@$mpv_bool                     # Load default user/system configuration files
    --config-dir*: directory                                # Override mpv configuration directory path
    --include*: path                                        # Parse an additional configuration file
    --profile*: list<mpv-profile-item>                      # Apply one or more named configuration profiles
    --show-profile?: mpv-profile-item                       # Show contents of a profile or list all profiles
    --[no-]use-filedir-conf[=]*: string@$mpv_bool           # Look for directory-local mpv.conf beside media
    --reset-on-next-file*: list<string>                     # Reset listed options on every playlist transition
    --script*: path                                         # Append a Lua or JavaScript user script
    --scripts*: list<path>                                  # Set list of Lua/JS user scripts to load
    --script-opts*: list<mpv-kv-pair>                       # Pass key=value options to scripts (comma-separated)
    --script-opt*: mpv-kv-pair                              # Append a single key=value script option
    --[no-]load-scripts[=]*: string@$mpv_bool               # Auto-load scripts from ~/.config/mpv/scripts/
    --[no-]osc[=]*: string@$mpv_bool                        # Load the built-in On-Screen Controller UI
    --[no-]ytdl[=]*: string@$mpv_bool                       # Enable the built-in yt-dlp / youtube-dl URL hook
    --ytdl-format*: string                                  # Format selector passed to yt-dlp (e.g. bestvideo+bestaudio)
    --ytdl-raw-options*: list<mpv-kv-pair>                  # Raw key=value CLI flags forwarded to yt-dlp
    --[no-]load-stats-overlay[=]*: string@$mpv_bool         # Load the built-in playback statistics overlay (i/I)
    --[no-]load-console[=]*: string@$mpv_bool               # Load the built-in interactive REPL console (`)
    --[no-]load-auto-profiles[=]*: string@$mpv_auto_bool    # Load conditional profile evaluation script
    --[no-]load-select[=]*: string@$mpv_bool                # Load the built-in interactive track/playlist menu
    --[no-]load-positioning[=]*: string@$mpv_bool           # Load built-in pan/zoom mouse controls
    --[no-]load-commands[=]*: string@$mpv_bool              # Load built-in command palette helpers
    --[no-]load-context-menu[=]*: string@$mpv_bool          # Load built-in right-click context menu
    --[no-]media-controls[=]*: string@$mpv_bool             # Integrate with OS media transport controls
    --[no-]idle[=]*: string@$mpv_idle_modes                 # Keep mpv running when no file is playing
    --input-conf*: path                                     # Custom input keybindings configuration file
    --input-ipc-server*: path                               # UNIX socket or named pipe path for JSON IPC
    --input-ipc-client*: string                             # Connect IPC to an inherited file descriptor
    --input-commands*: list<string>                         # Execute mpv input commands at startup
    --[no-]input-default-bindings[=]*: string@$mpv_bool     # Enable built-in default keyboard/mouse bindings
    --[no-]input-Media-keys[=]*: string@$mpv_bool           # Respond to multimedia hardware keys
    --[no-]input-terminal[=]*: string@$mpv_bool             # Read keyboard shortcuts from controlling terminal
    --[no-]input-test[=]*: string@$mpv_bool                 # Display key names on OSD instead of running commands
)

# Track selection and playback control options
type mpv-playback-options = (
    --[no-]aid[=]*: mpv-track-id                            # Select audio track ID, 'auto', or 'no'
    --[no-]audio[=]*: mpv-track-id                          # Alias for --aid (or --no-audio to disable audio)
    --[no-]vid[=]*: mpv-track-id                            # Select video track ID, 'auto', or 'no'
    --[no-]video[=]*: mpv-track-id                          # Alias for --vid (or --no-video to disable video)
    --[no-]sid[=]*: mpv-track-id                            # Select primary subtitle track ID, 'auto', or 'no'
    --[no-]sub[=]*: mpv-track-id                            # Alias for --sid (or --no-sub to disable subtitles)
    --[no-]secondary-sid[=]*: mpv-track-id                  # Select secondary top subtitle track ID
    --alang*: list<string>                                  # Prioritized IETF audio language codes (e.g. jpn,eng)
    --slang*: list<string>                                  # Prioritized IETF subtitle language codes (e.g. eng,en)
    --vlang*: list<string>                                  # Prioritized IETF video language codes
    --[no-]track-auto-selection[=]*: string@$mpv_bool       # Enable automatic stream selection on load
    --[no-]subs-with-matching-audio[=]*: string@$mpv_subs_matching_audio # Select subtitles even when audio matches language
    --[no-]subs-match-os-language[=]*: string@$mpv_bool     # Fall back to OS locale language for subtitles
    --[no-]subs-fallback[=]*: string@$mpv_subs_fallback     # Fallback policy when preferred subtitle languages miss
    --[no-]subs-fallback-forced[=]*: string@$mpv_subs_fallback_forced # Forced-track preference during subtitle selection
    --edition*: mpv-auto-int                     # Matroska edition or disc title index to play
    --[no-]flatten-editions[=]*: string@$mpv_bool           # Expose container editions as flat tracks
    --[no-]show-dependent-tracks[=]*: string@$mpv_bool      # Display dependent stream tracks in track list
    --start*: string                                        # Seek to timestamp or percentage on file start
    --end*: string                                          # Stop playback at timestamp or offset
    --length*: string                                       # Stop playback after relative duration from --start
    --[no-]rebase-start-time[=]*: string@$mpv_bool          # Shift stream start timestamp to 00:00:00
    --speed*: number                                        # Playback speed multiplier (0.01..100.0)
    --pitch*: number                                        # Audio pitch multiplier without speed change
    --[no-]audio-pitch-correction[=]*: string@$mpv_bool     # Preserve audio pitch when --speed != 1.0
    --[no-]pause[=]*: string@$mpv_bool                      # Start playback in paused state
    --[no-]shuffle[=]*: string@$mpv_bool                    # Shuffle playlist order before starting playback
    --playlist*: path                                       # Load media entries from a playlist file
    --playlist-start*: mpv-auto-no-int         # Zero-based playlist index to start playback from
    --[no-]playlist-inherit-options[=]*: string@[no yes current] # Propagate per-file options to expanded playlists
    --[no-]loop-file[=]*: mpv-loop-file                     # Loop current file N times, 'inf', or 'no'
    --[no-]loop[=]*: mpv-loop-file                          # Alias for --loop-file
    --[no-]loop-playlist[=]*: string@$mpv_loop_playlist_modes | int  # Loop entire playlist N times, 'inf', 'force', or 'no'
    --ab-loop-a*: string                                    # Set A-B repeat start timestamp (or 'no')
    --ab-loop-b*: string                                    # Set A-B repeat end timestamp (or 'no')
    --ab-loop-count*: mpv-inf-int                # Number of A-B loop repetitions before continuing
    --frames*: mpv-all-int                       # Stop after rendering N video frames
    --play-direction*: string@$mpv_play_directions          # Play media forward (+) or backward (-)
    --[no-]keep-open[=]*: string@$mpv_keep_open_modes       # Keep player open when file or playlist ends
    --[no-]keep-open-pause[=]*: string@$mpv_bool            # Pause automatically when --keep-open triggers
    --image-display-duration*: number                       # Seconds to display still image files (or inf)
    --[no-]hr-seek[=]*: string@$mpv_hr_seek_modes           # Frame-accurate seeking policy
    --hr-seek-demuxer-offset*: number                       # Extra back-seek seconds during exact seeks
    --[no-]hr-seek-framedrop[=]*: string@$mpv_bool          # Allow dropping frames to speed up exact seeks
    --sstep*: number                                        # Seconds to skip between displayed frames
    --[no-]resume-playback[=]*: string@$mpv_bool            # Restore saved watch-later playback position
    --[no-]resume-playback-check-mtime[=]*: string@$mpv_bool # Only resume watch-later if file mtime matches
    --[no-]save-position-on-quit[=]*: string@$mpv_bool      # Automatically save watch-later state on quit
    --watch-later-dir*: directory                           # Custom directory for watch-later state files
    --watch-later-options*: list<string>                    # Options persisted in watch-later config files
    --[no-]save-watch-history[=]*: string@$mpv_bool         # Record played files in watch history log
    --watch-history-path*: path                             # Custom path for watch history log file
    --[no-]ordered-chapters[=]*: string@$mpv_bool           # Play linked Matroska ordered chapters
    --ordered-chapters-files*: path                         # Playlist of files searched for ordered chapters
    --chapters-file*: path                                  # Load chapter markers from external metadata file
    --[no-]merge-files[=]*: string@$mpv_bool                # Play all playlist items seamlessly as one timeline
)

# Video, window, and GPU renderer options
type mpv-video-options = (
    --vo*: list<string@$mpv_vos | string>                   # Video output driver priority list
    --[no-]hwdec[=]*: list<string@$mpv_hwdecs | string>     # Hardware video decoding API priority list
    --hwdec-codecs*: string                                 # Comma-separated codecs eligible for --hwdec (default: all)
    --gpu-api*: string@$mpv_gpu_apis | string               # GPU graphics API
    --gpu-context*: string@$mpv_gpu_contexts | string       # GPU windowing backend
    --tone-mapping*: string@$mpv_tone_mappings              # HDR-to-SDR and gamut tone-mapping operator
    --tone-mapping-param*: number                           # Tunable curve parameter for --tone-mapping
    --[no-]target-colorspace-hint[=]*: string@$mpv_auto_bool # Pass HDR/colorspace metadata to display swapchain
    --target-prim*: string                                  # Target display color primaries (e.g. auto, bt.709, bt.2020)
    --target-trc*: string                                   # Target display transfer curve (e.g. auto, pq, srgb, gamma2.2)
    --target-peak*: mpv-auto-int                 # Target display peak luminance in cd/m^2 (nits)
    --scale*: mpv-scaler                                    # Luma upscaling filter kernel (e.g. lanczos, ewa_lanczos)
    --cscale*: mpv-scaler                                   # Chroma upscaling filter kernel
    --dscale*: mpv-scaler                                   # Video downscaling filter kernel (e.g. mitchell, hermite)
    --tscale*: string                                       # Temporal frame interpolation kernel
    --[no-]interpolation[=]*: string@$mpv_bool              # Enable display-synced temporal frame interpolation
    --[no-]deband[=]*: string@$mpv_bool                     # Enable GPU color-banding removal filter
    --[no-]correct-downscaling[=]*: string@$mpv_bool        # Extend convolution kernel size when downscaling
    --[no-]linear-downscaling[=]*: string@$mpv_bool         # Downscale in linear light instead of gamma light
    --[no-]sigmoid-upscaling[=]*: string@$mpv_bool          # Upscale through sigmoidal contrast curve to curb ringing
    --glsl-shaders*: list<path>                             # List of custom GLSL user hook shaders
    --glsl-shader*: path                                    # Append a single custom GLSL user hook shader
    --gpu-shader-cache-dir*: directory                      # Directory for compiled GPU shader disk cache
    --vf*: string                                           # Video filter chain specification (e.g. scale, crop, lavfi)
    --lavfi-complex*: string                                # Complex multi-input FFmpeg filtergraph expression
    --video-sync*: string@$mpv_video_sync_modes             # Video-to-audio/display synchronization mode
    --[no-]framedrop[=]*: string@$mpv_framedrop_modes       # Frame dropping policy when decoding lags
    --[no-]deinterlace[=]*: string@$mpv_auto_bool | string # Enable video deinterlacing (no, yes, auto)
    --video-aspect-override*: string                        # Override video display aspect ratio (e.g. 16:9, no)
    --video-rotate*: mpv-no-int                  # Rotate video clockwise in degrees (0..359 or no)
    --video-zoom*: number                                   # Log2 video zoom factor (-20..20)
    --video-pan-x*: number                                  # Horizontal video pan fraction
    --video-pan-y*: number                                  # Vertical video pan fraction
    --video-crop*: string                                   # Crop decoded video rectangle (WxH+X+Y)
    --[no-]video-unscaled[=]*: string@$mpv_video_unscaled   # Disable scaling to window dimensions
    --panscan*: number                                      # Pan-and-scan crop-to-fill factor (0.0..1.0)
    --brightness*: number                                   # Video brightness adjustment (-100..100)
    --contrast*: number                                     # Video contrast adjustment (-100..100)
    --saturation*: number                                   # Video color saturation adjustment (-100..100)
    --gamma*: number                                        # Video gamma adjustment (-100..100)
    --hue*: number                                          # Video hue rotation adjustment (-100..100)
    --[no-]fs[=]*: string@$mpv_bool                         # Fullscreen video playback
    --[no-]fullscreen[=]*: string@$mpv_bool                 # Fullscreen video playback
    --[no-]ontop[=]*: string@$mpv_bool                      # Keep player window above other windows
    --[no-]border[=]*: string@$mpv_bool                     # Draw OS window manager decorations and border
    --[no-]title-bar[=]*: string@$mpv_bool                  # Draw OS window title bar
    --[no-]on-all-workspaces[=]*: string@$mpv_bool          # Show window across all virtual desktops
    --geometry*: string                                     # Initial window size and position ([W[xH]][+-x+-y])
    --autofit*: string                                      # Fit initial window to target dimensions (WxH or N%)
    --autofit-larger*: string                               # Cap initial window size when video is larger
    --autofit-smaller*: string                              # Raise initial window size when video is smaller
    --window-scale*: number                                 # Window size multiplier relative to video size
    --[no-]window-minimized[=]*: string@$mpv_bool           # Start player window minimized
    --[no-]window-maximized[=]*: string@$mpv_bool           # Start player window maximized
    --[no-]auto-window-resize[=]*: string@$mpv_bool         # Resize window automatically on video resolution change
    --[no-]keepaspect[=]*: string@$mpv_bool                 # Preserve video aspect ratio when scaling
    --[no-]keepaspect-window[=]*: string@$mpv_bool          # Lock window aspect ratio to video aspect ratio
    --[no-]hidpi-window-scale[=]*: string@$mpv_bool         # Scale window dimensions by OS HiDPI factor
    --[no-]force-window[=]*: string@$mpv_force_window_modes # Create GUI window even without video stream
    --screen*: mpv-default-int                   # Target monitor index for window placement
    --fs-screen*: mpv-fs-screen          # Target monitor index for fullscreen mode
    --title*: string                                        # Window title template string
    --force-media-title*: string                            # Override media-title property string
    --wayland-app-id*: string                               # Wayland xdg_toplevel application ID (default: mpv)
    --wayland-content-type*: string@$mpv_wayland_content_types # Wayland content-type hint protocol value
    --x11-name*: string                                     # X11 WM_CLASS instance name
    --[no-]cursor-autohide[=]*: mpv-cursor-autohide # Hide mouse cursor after N ms (or no/always)
    --[no-]cursor-autohide-fs-only[=]*: string@$mpv_bool    # Only auto-hide cursor while in fullscreen
    --[no-]stop-screensaver[=]*: string@[no yes always]     # Inhibit desktop screensaver and DPMS sleep
    --drag-and-drop*: string@$mpv_drag_and_drop             # Action when files are dragged onto window
    --focus-on*: string@$mpv_focus_on                       # Window focus request policy
    --wid*: int                                             # Embed video output inside existing X11/Win32 window ID
    --display-fps-override*: number                         # Override detected monitor refresh rate in Hz
)

# Audio, subtitle, OSD, screenshot, demuxer, cache, and encoding options
type mpv-audio-sub-io-options = (
    --ao*: list<string@$mpv_aos | string>                   # Audio output driver priority list
    --audio-device*: string                                 # Specific audio hardware device ('help' to list)
    --[no-]audio-exclusive[=]*: string@$mpv_bool            # Request exclusive hardware audio output mode
    --[no-]audio-fallback-to-null[=]*: string@$mpv_bool     # Fall back to null audio output if no device opens
    --audio-channels*: string                               # Output audio channel layout (e.g. auto-safe, auto, stereo, 5.1)
    --audio-samplerate*: int                                # Force output audio sample rate in Hz
    --audio-format*: string                                 # Force output audio sample format (e.g. s16, s32, float)
    --audio-spdif*: string                                  # Codecs passed through compressed S/PDIF or HDMI (e.g. ac3,dts-hd)
    --af*: string                                           # Audio filter chain specification
    --volume*: number                                       # Initial software/AO playback volume (0..1000)
    --volume-max*: number                                   # Maximum allowed volume percentage (100..1000)
    --volume-gain*: number                                  # Additional decibel gain offset (-150..150 dB)
    --[no-]mute[=]*: string@$mpv_bool                       # Mute audio output on startup
    --audio-delay*: number                                  # Shift audio relative to video in seconds
    --replaygain*: string@$mpv_replaygain_modes             # ReplayGain loudness normalization mode (no, track, album)
    --replaygain-preamp*: number                            # Pre-amplification gain in dB for ReplayGain tracks
    --[no-]replaygain-clip[=]*: string@$mpv_bool            # Allow ReplayGain to clip above full scale
    --[no-]gapless-audio[=]*: string@$mpv_gapless_modes     # Gapless playback across consecutive audio files
    --audio-file*: path                                     # Append an external audio track file
    --audio-files*: list<path>                              # Set external audio track files
    --audio-file-paths*: list<directory>                    # Directories searched for external audio tracks
    --[no-]audio-file-auto[=]*: string@$mpv_sub_auto_modes  # Auto-load matching external audio files
    --[no-]audio-display[=]*: string@$mpv_audio_displays    # Display embedded or external cover art for audio
    --cover-art-file*: path                                 # Append an external album cover art image
    --cover-art-files*: list<path>                          # Set external album cover art images
    --[no-]cover-art-auto[=]*: string@$mpv_sub_auto_modes   # Auto-load album art images from media directory
    --sub-file*: path                                       # Append an external subtitle file
    --sub-files*: list<path>                                # Set external subtitle files
    --sub-file-paths*: list<directory>                      # Directories searched for external subtitle files
    --[no-]sub-auto[=]*: string@$mpv_sub_auto_modes         # Auto-load matching external subtitle files
    --sub-delay*: number                                    # Shift primary subtitles in seconds
    --sub-speed*: number                                    # Multiply subtitle event timestamps by factor
    --sub-pos*: number                                      # Vertical subtitle position percentage (0..150)
    --sub-scale*: number                                    # Subtitle font size multiplier
    --sub-font*: string                                     # Subtitle font family name
    --sub-font-size*: number                                # Base subtitle font size in scaled pixels
    --sub-color*: string                                    # Subtitle fill color (#RRGGBB or #AARRGGBB)
    --sub-border-size*: number                              # Subtitle outline border thickness
    --sub-codepage*: string                                 # Subtitle character encoding (e.g. auto, utf-8, cp1252)
    --[no-]sub-visibility[=]*: string@$mpv_bool             # Show or hide rendered primary subtitles
    --[no-]secondary-sub-visibility[=]*: string@$mpv_bool   # Show or hide rendered secondary subtitles
    --[no-]sub-ass-override[=]*: string@$mpv_sub_ass_overrides # ASS subtitle style override policy
    --[no-]embeddedfonts[=]*: string@$mpv_bool              # Use TrueType/OpenType fonts embedded in Matroska
    --[no-]stretch-image-subs-to-screen[=]*: string@$mpv_bool # Stretch DVD/PGS bitmap subtitles to window
    --osd-level*: string@$mpv_osd_levels                    # Default OSD information verbosity level (0..3)
    --osd-on-seek*: string@$mpv_osd_on_seek                 # OSD indicator shown during seeks
    --osd-duration*: int                                    # OSD message visibility duration in milliseconds
    --[no-]osd-fractions[=]*: string@$mpv_bool              # Show millisecond/centisecond fractions on OSD timestamps
    --[no-]osd-bar[=]*: string@$mpv_bool                    # Enable showing on-screen seek/volume bars
    --osd-font*: string                                     # Font family used for On-Screen Display text
    --osd-font-size*: number                                # OSD text size in scaled pixels
    --[no-]video-osd[=]*: string@$mpv_bool                  # Enable rendering OSD overlays onto video output
    --[no-]term-osd[=]*: string@$mpv_term_osd               # Terminal status line OSD policy (auto, force, no)
    --[no-]term-osd-bar[=]*: string@$mpv_bool               # Draw ASCII progress bar in terminal status line
    --term-show-tracks*: string@$mpv_term_show_list         # Track listing verbosity in terminal output
    --screenshot-format*: string@$mpv_screenshot_formats    # Image format for saved screenshots
    --screenshot-template*: string                          # Filename template for saved screenshots
    --screenshot-dir(--screenshot-directory)*: directory    # Destination directory for saved screenshots
    --[no-]screenshot-tag-colorspace[=]*: string@$mpv_bool  # Tag screenshots with accurate ICC/CICP colorspace
    --[no-]screenshot-high-bit-depth[=]*: string@$mpv_bool  # Save 10/16-bit screenshots matching source depth
    --screenshot-png-compression*: int                      # PNG zlib compression level for screenshots (0..9)
    --screenshot-jpeg-quality*: int                         # JPEG quality level for screenshots (0..100)
    --screenshot-webp-quality*: int                         # WebP quality level for screenshots (0..100)
    --[no-]screenshot-webp-lossless[=]*: string@$mpv_bool   # Encode WebP screenshots losslessly
    --[no-]screenshot-sw[=]*: string@$mpv_bool              # Render screenshots in software instead of VO
    --demuxer*: mpv-demuxer                                 # Force stream container demuxer (e.g. lavf, mkv, playlist)
    --audio-demuxer*: mpv-demuxer                           # Demuxer used for --audio-file streams
    --sub-demuxer*: mpv-demuxer                             # Demuxer used for --sub-file streams
    --[no-]demuxer-thread[=]*: string@$mpv_bool             # Run packet demuxer on a separate background thread
    --demuxer-max-bytes*: string                            # Maximum forward demuxer packet buffer size (e.g. 150MiB)
    --demuxer-max-back-bytes*: string                       # Maximum backward demuxer packet history (e.g. 50MiB)
    --demuxer-lavf-o*: list<mpv-kv-pair>                    # Pass key=value options directly to libavformat demuxer
    --[no-]cache[=]*: string@$mpv_cache_modes               # Stream lookahead packet caching mode (auto, yes, no)
    --cache-secs*: number                                   # Seconds of media to buffer ahead in cache
    --[no-]cache-on-disk[=]*: string@$mpv_bool              # Back stream cache with temporary disk file
    --cache-dir*: directory                                 # Directory for --cache-on-disk temporary files
    --[no-]cache-pause[=]*: string@$mpv_bool                # Pause automatically when stream cache underruns
    --cache-pause-wait*: number                             # Seconds of buffered data needed before unpausing
    --[no-]cache-pause-initial[=]*: string@$mpv_bool        # Buffer --cache-pause-wait seconds before initial start
    --[no-]prefetch-playlist[=]*: string@$mpv_bool          # Pre-open next playlist URL before current finishes
    --user-agent*: string                                   # Custom HTTP User-Agent string for network streams
    --cookies-file*: path                                   # Netscape cookie file read for HTTP requests
    --[no-]cookies[=]*: string@$mpv_bool                    # Enable sending HTTP cookies from --cookies-file
    --http-header-fields*: list<string>                     # Custom HTTP headers for network streams
    --http-proxy*: string                                   # HTTP/SOCKS proxy URL for network streams
    --referrer*: string                                     # Custom HTTP Referer URL for network streams
    --network-timeout*: number                              # Network socket read/connect timeout in seconds
    --[no-]tls-verify[=]*: string@$mpv_bool                 # Verify peer TLS/SSL certificates on HTTPS streams
    --tls-ca-file*: path                                    # Custom PEM Certificate Authority bundle file
    --stream-dump*: path                                    # Dump raw incoming input stream bytes to file
    --dvd-device*: path                                     # DVD drive device node or ISO image path
    --bluray-device*: path                                  # Blu-ray drive device node or BDMV folder path
    --cdda-device*: path                                    # Audio CD drive device node path
    --o*: path                                              # Enable encoding mode and write output media to file
    --of*: string                                           # Output container format for --o encoding ('help' to list)
    --ofopts*: list<mpv-kv-pair>                            # libavformat muxer key=value options for encoding
    --oac*: string                                          # Output audio codec for --o encoding ('help' to list)
    --oacopts*: list<mpv-kv-pair>                           # libavcodec audio encoder key=value options
    --ovc*: string                                          # Output video codec for --o encoding ('help' to list)
    --ovcopts*: list<mpv-kv-pair>                           # libavcodec video encoder key=value options
)

# Command-line media player supporting local files, streams, and yt-dlp URLs.
@example "Play a video or audio from a URL or file" "mpv <url_path_to_file>"
@example "Add subtitles from a file" "mpv --sub-file=<path_to_file>"
@example "Play a file at a specified speed (1 by default)" "mpv --speed <0_01_100> <path_to_file>"
@example "Play a file using a profile defined in the `mpv.conf` file" "mpv --profile <profile_name> <path_to_file>"
export extern mpv [
    ...mpv-program-options
    ...mpv-playback-options
    ...mpv-video-options
    ...mpv-audio-sub-io-options
    ...media: mpv-media-input                               # Media files, directories, stream URLs, or '-' for stdin
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
