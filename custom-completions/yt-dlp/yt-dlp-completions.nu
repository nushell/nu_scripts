# Completions for `yt-dlp`, a feature-rich command-line audio/video downloader.

const ytdlp_update_channels = {
    stable: "Official stable release channel (yt-dlp/yt-dlp)"
    nightly: "Automated daily builds channel (yt-dlp-nightly-builds)"
    master: "Latest git master builds channel (yt-dlp-master-builds)"
}

const ytdlp_preset_aliases = {
    mp3: "Extract best MP3 audio (-f ba[acodec^=mp3]/ba/b -x --audio-format mp3)"
    aac: "Extract best AAC audio (-f ba[acodec^=aac]/ba/b -x --audio-format aac)"
    mp4: "Merge and remux into H.264+AAC MP4 container"
    mkv: "Merge/remux to Matroska MKV (--merge-output-format mkv --remux-video mkv)"
    sleep: "Polite rate-limiting delays between requests and downloads"
}

const ytdlp_js_runtimes = {
    deno: "Deno JavaScript runtime (highest default priority)"
    node: "Node.js JavaScript runtime"
    quickjs: "QuickJS lightweight JavaScript engine"
    bun: "Bun JavaScript runtime"
}

const ytdlp_remote_components = {
    "ejs:npm": "Fetch external JavaScript solver components from npm"
    "ejs:github": "Fetch external JavaScript solver components from yt-dlp-ejs GitHub"
}

const ytdlp_default_searches = {
    fixup_error: "Repair broken URLs, error if not a URL (default)"
    auto: "Guess whether input is a URL or search query"
    auto_warning: "Guess URL vs search query and emit a warning"
    error: "Require valid URLs without repair or search"
    ytsearch: "Search YouTube for matching video"
    ytsearchall: "Search YouTube for all matching videos"
    gvsearch: "Search Google Videos"
    scsearch: "Search SoundCloud"
}

const ytdlp_color_streams = {
    stdout: "Apply color policy to standard output"
    stderr: "Apply color policy to standard error"
}

const ytdlp_color_policies = {
    always: "Always emit ANSI color escape codes"
    auto: "Emit colors on a TTY respecting NO_COLOR (default)"
    never: "Disable all ANSI escape sequences"
    no_color: "Disable colors while keeping non-color terminal control codes"
    "auto-tty": "Emit colors based strictly on TTY detection"
    "no_color-tty": "Use non-color terminal codes based strictly on TTY detection"
}

const ytdlp_compat_opts = {
    all: "Enable every youtube-dl compatibility option"
    "youtube-dl": "Compatibility preset matching classic youtube-dl behavior"
    "youtube-dlc": "Compatibility preset matching youtube-dlc behavior"
    "2021": "Revert behavior changes introduced after 2021"
    "2022": "Revert behavior changes introduced after 2022"
    "2023": "Revert behavior changes introduced after 2023"
    "2024": "Revert behavior changes introduced after 2024"
    "2025": "Revert behavior changes introduced after 2025"
    filename: "Use legacy default output filename template"
    "filename-sanitization": "Use legacy filename character sanitization"
    "format-sort": "Use legacy format sorting priorities"
    "abort-on-error": "Abort entire run when an error occurs"
    "format-spec": "Use legacy format selector semantics"
    "no-playlist-metafiles": "Do not write separate playlist metadata files"
    multistreams: "Allow multiple video/audio streams by default"
    "no-live-chat": "Exclude live_chat from automatic subtitle selection"
    "playlist-index": "Use legacy playlist_index numbering behavior"
    "list-formats": "Use legacy non-tabular --list-formats layout"
    "no-direct-merge": "Disable direct single-pass FFmpeg merging"
    "playlist-match-filter": "Apply --match-filters to playlist entries"
    "no-attach-info-json": "Do not attach info.json inside MKV containers"
    "embed-thumbnail-atomicparsley": "Prefer AtomicParsley when embedding MP4 thumbnails"
    "no-external-downloader-progress": "Suppress external downloader progress lines"
    "embed-metadata": "Use legacy metadata embedding mappings"
    "seperate-video-versions": "Treat multiple versions of a video separately"
    "no-clean-infojson": "Keep internal fields in written .info.json files"
    "no-keep-subs": "Delete subtitle files after embedding them"
    "no-certifi": "Do not use certifi CA bundle over system store"
    "no-youtube-channel-redirect": "Do not follow YouTube channel tab redirects"
    "no-youtube-unavailable-videos": "Omit unavailable videos from YouTube playlists"
    "no-youtube-prefer-utc-upload-date": "Do not prefer UTC timestamps for YouTube upload_date"
    "prefer-legacy-http-handler": "Prefer legacy urllib HTTP handler"
    "manifest-filesize-approx": "Compute filesize_approx from HLS/DASH manifests"
    "allow-unsafe-ext": "Allow uncommon or potentially unsafe file extensions"
    "prefer-vp9-sort": "Prefer VP9 over AV1 in default format sort order"
    "mtime-by-default": "Set file mtime from Last-Modified header by default"
    "allow-unsafe-exec-expansion": "Allow legacy %()s expansion inside --exec"
}

const ytdlp_impersonate_clients = {
    chrome: "Google Chrome TLS/HTTP fingerprint"
    edge: "Microsoft Edge TLS/HTTP fingerprint"
    firefox: "Mozilla Firefox TLS/HTTP fingerprint"
    safari: "Apple Safari TLS/HTTP fingerprint"
    tor: "Tor Browser TLS/HTTP fingerprint"
}

const ytdlp_impersonate_os = {
    "windows-10": "Windows 10 platform target"
    "macos-14": "macOS 14 Sonoma platform target"
    "macos-13": "macOS 13 Ventura platform target"
    linux: "Desktop Linux platform target"
    "android-14": "Android 14 mobile platform target"
    "ios-17.0": "iOS 17 mobile platform target"
}

const ytdlp_browsers = {
    brave: "Brave browser cookie store"
    chrome: "Google Chrome browser cookie store"
    chromium: "Chromium browser cookie store"
    edge: "Microsoft Edge browser cookie store"
    firefox: "Mozilla Firefox browser cookie store"
    opera: "Opera browser cookie store"
    safari: "Apple Safari browser cookie store"
    vivaldi: "Vivaldi browser cookie store"
    whale: "Naver Whale browser cookie store"
}

const ytdlp_keyrings = {
    basictext: "Unencrypted plain-text Chromium keyring"
    gnomekeyring: "GNOME Keyring / libsecret Secret Service"
    kwallet: "KDE Wallet 4 password store"
    kwallet5: "KDE Wallet 5 password store"
    kwallet6: "KDE Wallet 6 password store"
}

const ytdlp_dl_protocols = {
    http: "HTTP and HTTPS progressive downloads"
    https: "HTTPS progressive downloads"
    ftp: "FTP and FTPS downloads"
    ftps: "FTPS downloads"
    m3u8: "HLS (.m3u8) segmented streams"
    m3u8_native: "Native HLS segmented streams"
    dash: "MPEG-DASH segmented manifests"
    rtmp: "RTMP live/on-demand streams"
    rtsp: "RTSP media streams"
    mms: "MMS media streams"
    websocket: "WebSocket media streams"
}

const ytdlp_downloaders = {
    native: "Built-in yt-dlp Python downloader"
    aria2c: "aria2 high-speed multi-connection downloader"
    avconv: "Libav avconv stream downloader"
    axel: "Axel light multi-connection download accelerator"
    curl: "cURL command-line transfer tool"
    ffmpeg: "FFmpeg multimedia stream downloader"
    httpie: "HTTPie CLI HTTP client"
    wget: "GNU Wget network downloader"
}

const ytdlp_retry_types = {
    http: "HTTP connection and request retries (default)"
    fragment: "DASH/HLS/ISM media fragment retries"
    file_access: "Local filesystem open/rename retries"
    extractor: "Extractor webpage/API request retries"
}

const ytdlp_retries = {
    infinite: "Retry indefinitely without giving up"
}

const ytdlp_audio_formats = {
    best: "Keep best available native audio format (default)"
    aac: "Advanced Audio Coding (.m4a/.aac)"
    alac: "Apple Lossless Audio Codec (.m4a)"
    flac: "Free Lossless Audio Codec (.flac)"
    m4a: "MPEG-4 Audio AAC container (.m4a)"
    mp3: "MPEG-1/2 Audio Layer III (.mp3)"
    opus: "Opus interactive audio codec (.opus)"
    vorbis: "Ogg Vorbis audio (.ogg)"
    wav: "Uncompressed Waveform PCM audio (.wav)"
}

const ytdlp_merge_formats = {
    avi: "Audio Video Interleave container (.avi)"
    flv: "Adobe Flash Video container (.flv)"
    mkv: "Matroska multimedia container (.mkv)"
    mov: "QuickTime Movie container (.mov)"
    mp4: "MPEG-4 Part 14 container (.mp4)"
    webm: "WebM open media container (.webm)"
}

const ytdlp_video_formats = {
    avi: "Audio Video Interleave container (.avi)"
    flv: "Adobe Flash Video container (.flv)"
    gif: "Graphics Interchange Format animation (.gif)"
    mkv: "Matroska multimedia container (.mkv)"
    mov: "QuickTime Movie container (.mov)"
    mp4: "MPEG-4 Part 14 container (.mp4)"
    webm: "WebM open media container (.webm)"
    aac: "Advanced Audio Coding (.aac)"
    aiff: "Audio Interchange File Format (.aiff)"
    alac: "Apple Lossless Audio Codec (.m4a)"
    flac: "Free Lossless Audio Codec (.flac)"
    m4a: "MPEG-4 Audio container (.m4a)"
    mka: "Matroska Audio container (.mka)"
    mp3: "MPEG Audio Layer III (.mp3)"
    ogg: "Ogg container (.ogg)"
    opus: "Opus audio (.opus)"
    vorbis: "Ogg Vorbis audio (.ogg)"
    wav: "Waveform PCM audio (.wav)"
}

const ytdlp_sub_formats = {
    ass: "Advanced SubStation Alpha subtitles (.ass)"
    lrc: "LyRiCs synchronized lyrics format (.lrc)"
    srt: "SubRip text subtitles (.srt)"
    vtt: "WebVTT subtitles (.vtt)"
    none: "Disable subtitle format conversion"
}

const ytdlp_thumb_formats = {
    jpg: "JPEG image format (.jpg)"
    png: "Portable Network Graphics format (.png)"
    webp: "WebP image format (.webp)"
    none: "Disable thumbnail format conversion"
}

const ytdlp_concat_policies = {
    never: "Never concatenate playlist videos"
    always: "Always concatenate all playlist videos into one file"
    multi_video: "Concatenate only multi-part single-show entries (default)"
}

const ytdlp_fixup_policies = {
    never: "Never run container/stream fixup postprocessors"
    ignore: "Alias for never (skip all fixups)"
    warn: "Emit warnings for known container faults without fixing"
    detect_or_warn: "Fix container faults when ffmpeg is available, warn otherwise (default)"
    force: "Run fixups even if target file already exists"
}

const ytdlp_when_stages = {
    pre_process: "Right after video metadata extraction"
    after_filter: "After video passes --match-filters"
    video: "After format selection, before --print/--output"
    before_dl: "Immediately before each media download begins"
    post_process: "After each format download finishes (default for PP)"
    after_move: "After moving output file to final destination (default for --exec)"
    after_video: "After downloading and processing all formats of a video"
    playlist: "After completing an entire playlist"
}

const ytdlp_progress_types = {
    download: "Standard terminal download progress line (default)"
    "download-title": "Terminal window title during download"
    postprocess: "Standard terminal post-processing progress line"
    "postprocess-title": "Terminal window title during post-processing"
}

const ytdlp_output_types = {
    default: "Primary media output file template"
    subtitle: "Subtitle file output template"
    thumbnail: "Thumbnail image file output template"
    link: "Internet shortcut link file template"
    description: "Video .description file template"
    annotation: "Legacy video annotation XML template"
    infojson: "Video .info.json metadata file template"
    pl_thumbnail: "Playlist thumbnail image template"
    pl_description: "Playlist .description file template"
    pl_infojson: "Playlist .info.json metadata file template"
    chapter: "Split chapter output file template (--split-chapters)"
    pl_video: "Concatenated playlist video output template (--concat-playlist)"
}

const ytdlp_path_types = {
    home: "Final destination directory for completed files (default)"
    temp: "Temporary directory for in-progress downloads"
    subtitle: "Destination directory for subtitle files"
    thumbnail: "Destination directory for thumbnail images"
    link: "Destination directory for shortcut link files"
    description: "Destination directory for .description files"
    annotation: "Destination directory for annotation files"
    infojson: "Destination directory for .info.json files"
    pl_thumbnail: "Destination directory for playlist thumbnails"
    pl_description: "Destination directory for playlist descriptions"
    pl_infojson: "Destination directory for playlist .info.json files"
    chapter: "Destination directory for split chapter files"
    pl_video: "Destination directory for concatenated playlist video"
}

const ytdlp_postprocessors = {
    FFmpegConcat: "Concatenate multiple media files via FFmpeg"
    FFmpegCopyStream: "Remux media streams losslessly via FFmpeg"
    FFmpegEmbedSubtitle: "Mux external subtitle tracks into container"
    FFmpegExtractAudio: "Extract audio stream via FFmpeg"
    FFmpegFixupDuplicateMoov: "Strip duplicate MP4 moov atoms"
    FFmpegFixupDuration: "Repair missing or inaccurate container duration"
    FFmpegFixupM3u8: "Fix AAC bitstream framing from HLS MPEG-TS"
    FFmpegFixupM4a: "Repair M4A container header compatibility"
    FFmpegFixupStretched: "Restore pixel aspect ratio metadata"
    FFmpegFixupTimestamp: "Normalize non-monotonic DTS/PTS timestamps"
    FFmpegMerger: "Merge separate video and audio streams"
    FFmpegMetadata: "Write stream tags and chapters via FFmpeg"
    FFmpegSplitChapters: "Split media into per-chapter files"
    FFmpegSubtitlesConvertor: "Convert subtitle files between formats"
    FFmpegThumbnailsConvertor: "Convert thumbnail images between formats"
    FFmpegVideoConvertor: "Transcode video container/codecs via FFmpeg"
    FFmpegVideoRemuxer: "Remux video into target container without re-encoding"
    EmbedThumbnail: "Embed cover art thumbnail into media file"
    MetadataFromField: "Extract structured metadata fields via regex"
    MetadataParser: "Parse or replace metadata fields"
    ModifyChapters: "Remove chapters or insert SponsorBlock chapters"
    SponsorBlock: "Query SponsorBlock segment timestamps"
    XAttrMetadata: "Write Dublin Core/XDG extended filesystem attributes"
}

const ytdlp_ppa_targets = {
    default: "Arguments passed to all postprocessors"
    Merger: "FFmpegMerger stream merging postprocessor"
    ModifyChapters: "ModifyChapters postprocessor"
    SplitChapters: "FFmpegSplitChapters postprocessor"
    ExtractAudio: "FFmpegExtractAudio postprocessor"
    VideoRemuxer: "FFmpegVideoRemuxer postprocessor"
    VideoConvertor: "FFmpegVideoConvertor postprocessor"
    Metadata: "FFmpegMetadata postprocessor"
    EmbedSubtitle: "FFmpegEmbedSubtitle postprocessor"
    EmbedThumbnail: "EmbedThumbnail postprocessor"
    SubtitlesConvertor: "FFmpegSubtitlesConvertor postprocessor"
    ThumbnailsConvertor: "FFmpegThumbnailsConvertor postprocessor"
    FixupStretched: "FFmpegFixupStretched postprocessor"
    FixupM4a: "FFmpegFixupM4a postprocessor"
    FixupM3u8: "FFmpegFixupM3u8 postprocessor"
    FixupTimestamp: "FFmpegFixupTimestamp postprocessor"
    FixupDuration: "FFmpegFixupDuration postprocessor"
    AtomicParsley: "AtomicParsley MP4 cover-art executable"
    ffmpeg: "FFmpeg executable invocations"
    ffprobe: "FFprobe executable invocations"
}

const ytdlp_sb_mark_categories = {
    all: "All SponsorBlock segment categories"
    default: "Default SponsorBlock mark set (all categories)"
    sponsor: "Paid promotion, paid referrals, and direct advertisements"
    intro: "Intermission or intro animation without content"
    outro: "Endcards or closing credits"
    selfpromo: "Unpaid or self-promotion (merch, Patreon, channel plugs)"
    preview: "Preview of upcoming content or recap of previous video"
    filler: "Tangential scenes or filler jokes not required to understand video"
    interaction: "Reminders to like, subscribe, comment, or follow"
    music_offtopic: "Non-music talking/skit section inside a music video"
    hook: "Opening hook or greeting segment"
    poi_highlight: "Point-of-interest key highlight timestamp"
    chapter: "Community-submitted SponsorBlock chapter marker"
}

const ytdlp_sb_remove_categories = {
    all: "All skippable SponsorBlock categories"
    default: "All skippable categories except filler (all,-filler)"
    sponsor: "Paid promotion, paid referrals, and direct advertisements"
    intro: "Intermission or intro animation without content"
    outro: "Endcards or closing credits"
    selfpromo: "Unpaid or self-promotion (merch, Patreon, channel plugs)"
    preview: "Preview of upcoming content or recap of previous video"
    filler: "Tangential scenes or filler jokes"
    interaction: "Reminders to like, subscribe, comment, or follow"
    music_offtopic: "Non-music talking/skit section inside a music video"
    hook: "Opening hook or greeting segment"
}

const ytdlp_common_extractors = {
    youtube: "YouTube video, playlist, and live extractor"
    youtubetab: "YouTube channel, tab, and playlist page extractor"
    twitch: "Twitch VOD, clip, and livestream extractor"
    bilibili: "Bilibili video and bangumi extractor"
    soundcloud: "SoundCloud track and set extractor"
    vimeo: "Vimeo video extractor"
    tiktok: "TikTok video extractor"
    twitter: "Twitter / X video broadcast extractor"
    instagram: "Instagram post and reel extractor"
    reddit: "Reddit hosted video extractor"
    bandcamp: "Bandcamp track and album extractor"
    generic: "Generic HTML5/manifest fallback extractor"
}

const ytdlp_print_fields = {
    id: "Unique video identifier"
    title: "Video title"
    fulltitle: "Video title ignoring live timestamp suffix"
    ext: "Media filename extension"
    alt_title: "Secondary or localized video title"
    uploader: "Full name of the video uploader"
    channel: "Full name of the channel"
    channel_id: "Unique channel identifier"
    duration: "Length of the video in seconds"
    duration_string: "Formatted duration (HH:MM:SS)"
    view_count: "Total view count"
    like_count: "Total positive rating count"
    upload_date: "Upload date formatted as YYYYMMDD"
     timestamp: "UNIX epoch timestamp of upload"
    filepath: "Final local path of downloaded file"
    filename: "Target output filename"
    webpage_url: "Canonical webpage URL of media item"
    urls: "Direct manifest or stream URLs"
    format: "Human-readable selected format description"
    format_id: "Selected format code string"
}

const ytdlp_xff_presets = {
    default: "Apply X-Forwarded-For bypass when known to help"
    never: "Never spoof X-Forwarded-For HTTP headers"
}

type ytdlp-update-target = [(channel: string@$ytdlp_update_channels | string)? ("@" tag: string)?]
type ytdlp-js-runtime = [runtime: string@$ytdlp_js_runtimes (":" bin_path: path)?]
type ytdlp-plugin-dir = string@["default"] | directory
type ytdlp-color-spec = [(stream: string@$ytdlp_color_streams ":")? policy: string@$ytdlp_color_policies]
type ytdlp-compat-item = [("-")? opt: string@$ytdlp_compat_opts]
type ytdlp-impersonate-spec = [client: string@$ytdlp_impersonate_clients | string (":" os_target: string@$ytdlp_impersonate_os | string)?]
type ytdlp-retries-val = string@$ytdlp_retries | int
type ytdlp-retry-sleep-spec = [(retry_type: string@$ytdlp_retry_types ":")? expr: string]
type ytdlp-downloader-spec = [(protos: list<string@$ytdlp_dl_protocols> ":")? dl: string@$ytdlp_downloaders | path]
type ytdlp-downloader-args-spec = [(dl: string@$ytdlp_downloaders | string ":")? dl_args: string]
type ytdlp-header-spec = [header_name: string ":" header_val: string]
type ytdlp-print-spec = [(when: string@$ytdlp_when_stages ":")? template: string@$ytdlp_print_fields | string]
type ytdlp-progress-spec = [(prog_type: string@$ytdlp_progress_types ":")? template: string]
type ytdlp-paths-spec = [(path_types: list<string@$ytdlp_path_types> ":")? target_dir: directory]
type ytdlp-output-spec = [(out_types: list<string@$ytdlp_output_types> ":")? template: string]
type ytdlp-audio-rule = [(src_ext: string ">")? target: string@$ytdlp_audio_formats]
type ytdlp-audio-format-spec = [first: ytdlp-audio-rule ("/" next: ytdlp-audio-rule)*]
type ytdlp-merge-format-spec = [first: string@$ytdlp_merge_formats ("/" next: string@$ytdlp_merge_formats)*]
type ytdlp-video-rule = [(src_ext: string ">")? target: string@$ytdlp_video_formats]
type ytdlp-video-format-spec = [first: ytdlp-video-rule ("/" next: ytdlp-video-rule)*]
type ytdlp-thumb-rule = [(src_ext: string ">")? target: string@$ytdlp_thumb_formats]
type ytdlp-thumb-format-spec = [first: ytdlp-thumb-rule ("/" next: ytdlp-thumb-rule)*]
type ytdlp-ppa-spec = [(target: string@$ytdlp_ppa_targets | string ":")? pp_args: string]
type ytdlp-parse-meta-spec = [(when: string@$ytdlp_when_stages ":")? from_field: string ":" to_pattern: string]
type ytdlp-when-fields-spec = [(when: string@$ytdlp_when_stages ":")? fields: string]
type ytdlp-exec-spec = [(when: string@$ytdlp_when_stages ":")? cmd: string]
type ytdlp-use-pp-spec = [pp_name: string@$ytdlp_postprocessors | string (":" pp_args: string)?]
type ytdlp-sb-mark-item = [("-")? cat: string@$ytdlp_sb_mark_categories]
type ytdlp-sb-remove-item = [("-")? cat: string@$ytdlp_sb_remove_categories]
type ytdlp-extractor-args-spec = [ie_key: string@$ytdlp_common_extractors | string ":" ie_args: string]
type ytdlp-browser-cookies = [
    browser: string@$ytdlp_browsers
    ("+" keyring: string@$ytdlp_keyrings)?
    (":" profile: string)?
    ("::" container: string)?
]

# General options
type ytdlp-general-options = (
    --help(-h)                                          # Print help text and exit
    --version                                           # Print program version and exit
    --[no-]update(-U)                                   # Update yt-dlp to the latest channel release
    --update-to: ytdlp-update-target                    # Upgrade or downgrade to [CHANNEL]@[TAG]
    --[no-]ignore-errors(-i)                            # Ignore download and postprocessing errors
    --[no-]abort-on-error                               # Abort further downloads if an error occurs
    --list-extractors                                   # List all supported extractors and exit
    --extractor-descriptions                            # Output descriptions of all supported extractors
    --use-extractors(--ies)*: string                    # Comma-separated extractor names or regexes to use
    --force-generic-extractor                           # Force extraction via the generic fallback extractor
    --default-search: string@$ytdlp_default_searches | string # Prefix for unqualified non-URL inputs
    --ignore-config(--no-config)                        # Do not load additional configuration files
    --no-config-locations                               # Ignore custom configuration file locations
    --config-locations*: path                           # Path to main config file or directory ('-' for stdin)
    --plugin-dirs*: ytdlp-plugin-dir                    # Additional directory to search for plugins
    --no-plugin-dirs                                    # Clear all plugin search directories
    --js-runtimes*: ytdlp-js-runtime                    # Enable JS runtime with optional binary path
    --no-js-runtimes                                    # Clear all enabled JavaScript runtimes
    --remote-components*: string@$ytdlp_remote_components # Allow fetching remote solver components
    --no-remote-components                              # Disallow fetching any remote components
    --[no-]flat-playlist                                # Do not extract individual playlist entry URLs
    --[no-]live-from-start                              # Download livestreams from their beginning
    --wait-for-video: string                            # Wait MIN[-MAX] seconds for scheduled streams
    --no-wait-for-video                                 # Do not wait for scheduled streams
    --[no-]mark-watched                                 # Mark videos as watched on supported sites
    --color*: ytdlp-color-spec                          # Emit ANSI color codes ([STREAM:]POLICY)
    --no-colors                                         # Disable color output (legacy alias)
    --no-colours                                        # Disable color output (legacy alias)
    --compat-options*: list<ytdlp-compat-item>          # Enable youtube-dl/youtube-dlc compatibility flags
    --alias*: (aliases: string, options: string)        # Define custom CLI option aliases
    --preset-alias(-t)*: string@$ytdlp_preset_aliases   # Apply a predefined option preset
)

# Network and geo-restriction options
type ytdlp-network-options = (
    --proxy: string                                     # HTTP, HTTPS, or SOCKS proxy URL ("" for direct)
    --socket-timeout: number                            # Network socket timeout in seconds
    --source-address: string                            # Client-side local IP address to bind to
    --impersonate: ytdlp-impersonate-spec               # Client TLS/HTTP fingerprint to impersonate (CLIENT[:OS])
    --list-impersonate-targets                          # List available client impersonation targets
    --force-ipv4(-4)                                    # Route all connections over IPv4
    --force-ipv6(-6)                                    # Route all connections over IPv6
    --enable-file-urls                                  # Allow local file:// URLs
    --geo-verification-proxy: string                    # Proxy used to verify geo-restricted IP checks
    --xff: string@$ytdlp_xff_presets | string           # Spoof X-Forwarded-For header (default, never, CIDR, or ISO code)
    --[no-]geo-bypass                                   # Bypass geographic restrictions via fake X-Forwarded-For
    --geo-bypass-country: string                        # Two-letter ISO 3166-2 country code for geo-bypass
    --geo-bypass-ip-block: string                       # IP CIDR block for geo-bypass
)

# Video selection options
type ytdlp-selection-options = (
    --playlist-start: int                               # Playlist index to start at (legacy, prefer -I)
    --playlist-end: int                                 # Playlist index to stop at (legacy, prefer -I)
    --playlist-items(-I): string                        # Playlist indices or slices ([START]:[STOP][:STEP])
    --match-title: string                               # Download only titles matching regex (legacy)
    --reject-title: string                              # Skip titles matching regex (legacy)
    --min-filesize: string                              # Abort download if smaller than SIZE (e.g. 50k, 44.6M)
    --max-filesize: string                              # Abort download if larger than SIZE (e.g. 50k, 44.6M)
    --date: string                                      # Download only videos uploaded on DATE (YYYYMMDD or relative)
    --datebefore: string                                # Download only videos uploaded on or before DATE
    --dateafter: string                                 # Download only videos uploaded on or after DATE
    --min-views: int                                    # Skip videos with fewer than COUNT views
    --max-views: int                                    # Skip videos with more than COUNT views
    --match-filters*: string                            # Filter videos by metadata predicate expression
    --no-match-filters                                  # Clear all --match-filters predicates
    --break-match-filters*: string                      # Filter videos and stop queue on first rejection
    --no-break-match-filters                            # Clear all --break-match-filters predicates
    --no-playlist                                       # Download only single video when URL also names a playlist
    --yes-playlist                                      # Download full playlist when URL names video and playlist
    --age-limit: int                                    # Download only videos appropriate for given age
    --download-archive: path                            # Record and skip already-downloaded video IDs in FILE
    --no-download-archive                               # Disable download archive tracking
    --max-downloads: int                                # Abort after downloading NUMBER files
    --[no-]break-on-existing                            # Stop queue upon hitting an ID in --download-archive
    --break-on-reject                                   # Stop queue upon hitting any rejected video
    --[no-]break-per-input                              # Reset --max-downloads and break flags per input URL
    --skip-playlist-after-errors: int                   # Skip remaining playlist items after N errors
)

# Authentication and TLS client certificate options
type ytdlp-auth-options = (
    --username(-u): string                              # Account login username or ID
    --password(-p): string                              # Account login password
    --twofactor(-2): string                             # Two-factor authentication code
    --netrc(-n)                                         # Read credentials from ~/.netrc
    --netrc-location: path                              # Custom .netrc file or containing directory path
    --netrc-cmd: string                                 # Shell command to retrieve extractor credentials
    --video-password: string                            # Video-specific protection password
    --ap-mso: string                                    # Adobe Pass TV provider MSO identifier
    --ap-username: string                               # Adobe Pass MSO account login
    --ap-password: string                               # Adobe Pass MSO account password
    --ap-list-mso                                       # List all supported Adobe Pass MSOs and exit
    --client-certificate: path                          # PEM client certificate file path
    --client-certificate-key: path                      # Private key file for client certificate
    --client-certificate-password: string               # Password for encrypted client certificate key
)

# Video format and subtitle options
type ytdlp-format-options = (
    --format(-f): string                                # Video/audio format selector expression
    --format-sort(-S)*: string                          # Sort formats by comma-separated field priorities
    --format-sort-reset                                 # Reset user format sort order back to default
    --[no-]format-sort-force                            # Give user format sort order precedence over all fields
    --S-force                                           # Alias for --format-sort-force
    --[no-]video-multistreams                           # Allow merging multiple video streams into one file
    --[no-]audio-multistreams                           # Allow merging multiple audio streams into one file
    --all-formats                                       # Download every available format (legacy)
    --[no-]prefer-free-formats                          # Prefer free containers over non-free of equal quality
    --[no-]check-formats                                # Verify selected formats are actually downloadable
    --check-all-formats                                 # Probe all listed formats for downloadability
    --list-formats(-F)                                  # List available media formats of each video
    --[no-]list-formats-as-table                        # Render --list-formats output as a table
    --list-formats-old                                  # Render --list-formats in legacy plain layout
    --merge-output-format: ytdlp-merge-format-spec      # Target container(s) when merging streams (e.g. mp4/mkv)
    --[no-]allow-unplayable-formats                     # Allow listing and selecting DRM/unplayable streams
    --[no-]write-subs                                   # Write subtitle file to disk
    --[no-]write-srt                                    # Alias for --[no-]write-subs
    --[no-]write-auto-subs                              # Write automatically generated subtitles
    --[no-]write-automatic-subs                         # Alias for --[no-]write-auto-subs
    --all-subs                                          # Download all available subtitle languages (legacy)
    --list-subs                                         # List available subtitle tracks for each video
    --sub-format: string                                # Subtitle format preference list (e.g. ass/srt/best)
    --sub-langs(--srt-langs)*: string                   # Comma-separated subtitle language tags or regexes
)

# Download, retry, and network workaround options
type ytdlp-downloader-options = (
    --concurrent-fragments(-N): int                     # Number of DASH/HLS fragments downloaded in parallel
    --limit-rate(-r --rate-limit): string               # Maximum download rate per second (e.g. 50K, 4.2M)
    --throttled-rate: string                            # Minimum byte rate below which stream is re-extracted
    --retries(-R): ytdlp-retries-val                    # Download retry count or 'infinite'
    --file-access-retries: ytdlp-retries-val            # File access retry count or 'infinite'
    --fragment-retries: ytdlp-retries-val               # Media fragment retry count or 'infinite'
    --retry-sleep*: ytdlp-retry-sleep-spec              # Retry backoff ([TYPE:]EXPR, e.g. fragment:exp=1:20)
    --[no-]skip-unavailable-fragments                   # Skip unavailable DASH/HLS/ISM fragments
    --[no-]abort-on-unavailable-fragments               # Abort download when a media fragment is unavailable
    --[no-]keep-fragments                               # Keep downloaded fragments on disk after merging
    --buffer-size: string                               # Download socket buffer size (e.g. 1024, 16K)
    --[no-]resize-buffer                                # Automatically adjust download buffer size
    --http-chunk-size: string                           # Chunk size for range-based HTTP requests (e.g. 10M)
    --test                                              # Download only initial byte chunk for testing
    --[no-]playlist-reverse                             # Download playlist entries in reverse order
    --playlist-random                                   # Download playlist entries in random order
    --[no-]lazy-playlist                                # Process playlist entries lazily as pages arrive
    --hls-prefer-native                                 # Prefer built-in HLS downloader (legacy)
    --hls-prefer-ffmpeg                                 # Prefer FFmpeg for HLS streams (legacy)
    --[no-]hls-use-mpegts                               # Use MPEG-TS container for HLS downloads
    --download-sections*: string                        # Download chapters matching regex or '*START-END' range
    --downloader(--external-downloader)*: ytdlp-downloader-spec  # External downloader ([PROTO:]NAME)
    --downloader-args(--external-downloader-args)*: ytdlp-downloader-args-spec  # Arguments passed to external downloader (NAME:ARGS)
    --encoding: string                                  # Force character encoding for input/metadata
    --legacy-server-connect                             # Allow HTTPS servers without RFC 5746 renegotiation
    --no-check-certificates                             # Disable HTTPS TLS certificate verification
    --prefer-insecure(--prefer-unsecure)                # Use unencrypted HTTP for metadata extraction
    --user-agent: string                                # Custom HTTP User-Agent header string
    --referer: string                                   # Custom HTTP Referer URL
    --add-headers*: ytdlp-header-spec                   # Custom HTTP header (FIELD:VALUE)
    --bidi-workaround                                   # Apply bidiv/fribidi workaround for RTL terminal text
    --sleep-requests: number                            # Seconds to sleep between extraction HTTP requests
    --sleep-interval(--min-sleep-interval): number      # Minimum seconds to sleep before each download
    --max-sleep-interval: number                        # Maximum random sleep seconds with --sleep-interval
    --sleep-subtitles: number                           # Seconds to sleep before each subtitle download
)

# Verbosity, simulation, and output printing options
type ytdlp-verbosity-options = (
    --[no-]quiet(-q)                                    # Activate quiet mode
    --no-warnings                                       # Suppress warning messages
    --[no-]simulate(-s)                                 # Simulate extraction without downloading files
    --[no-]ignore-no-formats-error                      # Ignore 'No video formats found' errors
    --skip-download(--no-download)                      # Skip media download while writing sidecar files
    --print(-O)*: ytdlp-print-spec                      # Print field or template ([WHEN:]TEMPLATE)
    --print-to-file*: (spec: ytdlp-print-spec, out_file: path) # Append rendered template to FILE ([WHEN:]TEMPLATE FILE)
    --get-url(-g)                                       # Print resolved media URLs (legacy, prefer -O urls)
    --get-title(-e)                                     # Print video title (legacy, prefer -O title)
    --get-id                                            # Print video ID (legacy, prefer -O id)
    --get-thumbnail                                     # Print thumbnail URL (legacy, prefer -O thumbnail)
    --get-description                                   # Print video description (legacy, prefer -O description)
    --get-duration                                      # Print video duration (legacy, prefer -O duration_string)
    --get-filename                                      # Print output filename (legacy, prefer -O filename)
    --get-format                                        # Print selected format (legacy, prefer -O format)
    --dump-json(-j)                                     # Print per-video metadata JSON line
    --dump-single-json(-J)                              # Print single combined JSON object for input URL/playlist
    --print-json                                        # Download and print per-video JSON metadata
    --force-write-archive(--force-write-download-archive --force-download-archive)  # Record entries in download archive even when simulating
    --newline                                           # Emit progress updates on separate lines
    --[no-]progress                                     # Show or hide download progress bar
    --console-title                                     # Display download progress in terminal titlebar
    --progress-template*: ytdlp-progress-spec           # Custom progress template ([TYPES:]TEMPLATE)
    --progress-delta: number                            # Minimum seconds between progress updates
    --verbose(-v)                                       # Print verbose debugging diagnostics
    --dump-pages                                        # Dump base64-encoded downloaded web pages
    --write-pages                                       # Save intermediate fetched web pages to disk
    --load-pages                                        # Load intermediate pages saved by --write-pages
    --print-traffic                                     # Print raw HTTP request and response headers
)

# Filesystem, thumbnails, and shortcut link options
type ytdlp-filesystem-options = (
    --batch-file(-a): path                              # Read newline-separated URLs from FILE ('-' for stdin)
    --no-batch-file                                     # Ignore previously set --batch-file
    --id                                                # Use only video ID in filename (legacy)
    --paths(-P)*: ytdlp-paths-spec                      # Output directory per file type ([TYPES:]PATH)
    --output(-o)*: ytdlp-output-spec                    # Output filename template ([TYPES:]TEMPLATE)
    --output-na-placeholder: string                     # Placeholder string for unavailable template fields
    --autonumber-size: int                              # Digit width for %(autonumber)s field
    --autonumber-start: int                             # Initial value for %(autonumber)s counter
    --[no-]restrict-filenames                           # Restrict filenames to ASCII without spaces or '&'
    --[no-]windows-filenames                            # Sanitize filenames for Windows compatibility
    --trim-filenames(--trim-file-names): int            # Cap filename length (excluding extension) to N chars
    --no-overwrites(-w)                                 # Do not overwrite any existing files
    --[no-]force-overwrites                             # Overwrite all existing media and metadata files
    --yes-overwrites                                    # Alias for --force-overwrites
    --[no-]continue(-c)                                 # Resume partially downloaded files and fragments
    --[no-]part                                         # Write downloads into .part temporary files first
    --[no-]mtime                                        # Set file mtime from HTTP Last-Modified header
    --[no-]write-description                            # Write video description to a .description file
    --[no-]write-info-json                              # Write video metadata to a .info.json file
    --[no-]write-playlist-metafiles                     # Write playlist-level metadata sidecar files
    --[no-]clean-info-json                              # Strip private/internal fields from .info.json
    --[no-]clean-infojson                               # Alias for --[no-]clean-info-json
    --[no-]write-comments                               # Fetch video comments into .info.json
    --[no-]get-comments                                 # Alias for --[no-]write-comments
    --load-info-json: path                              # Load video metadata from an existing .info.json file
    --cookies: path                                     # Netscape-format cookie jar file to read and update
    --no-cookies                                        # Disable reading or writing cookie jar file
    --cookies-from-browser: ytdlp-browser-cookies       # Load cookies from browser (BROWSER[+KEYRING][:PROFILE][::CONTAINER])
    --no-cookies-from-browser                           # Disable browser cookie extraction
    --cache-dir: directory                              # Directory for persistent yt-dlp extractor caches
    --no-cache-dir                                      # Disable persistent filesystem caching
    --rm-cache-dir                                      # Delete all cached files in --cache-dir
    --[no-]write-thumbnail                              # Save video thumbnail image to disk
    --write-all-thumbnails                              # Save all available thumbnail image variants
    --list-thumbnails                                   # List available thumbnail formats for each video
    --write-link                                        # Write platform-native internet shortcut file
    --write-url-link                                    # Write Windows .url internet shortcut file
    --write-webloc-link                                 # Write macOS .webloc internet shortcut file
    --write-desktop-link                                # Write Linux .desktop internet shortcut file
)

# Post-processing, SponsorBlock, and extractor options
type ytdlp-postproc-options = (
    --extract-audio(-x)                                 # Convert downloaded media to audio-only file
    --audio-format: ytdlp-audio-format-spec             # Target audio format or mapping rule (e.g. best, mp3, flac, opus)
    --audio-quality: string                             # VBR quality (0 best..10 worst) or bitrate (e.g. 192K)
    --remux-video: ytdlp-video-format-spec              # Remux into target container rules (e.g. aac>m4a/mov>mp4/mkv)
    --recode-video: ytdlp-video-format-spec             # Re-encode video into target format rules
    --postprocessor-args(--ppa)*: ytdlp-ppa-spec        # Arguments for postprocessors/executables (NAME:ARGS)
    --[no-]keep-video(-k)                               # Keep intermediate video file after post-processing
    --[no-]post-overwrites                              # Overwrite existing post-processed output files
    --[no-]embed-subs                                   # Embed subtitles into mp4, webm, or mkv files
    --[no-]embed-thumbnail                              # Embed thumbnail image as cover art
    --[no-]embed-metadata                               # Embed metadata tags, chapters, and infojson
    --[no-]add-metadata                                 # Alias for --[no-]embed-metadata
    --[no-]embed-chapters                               # Write chapter markers into output container
    --[no-]add-chapters                                 # Alias for --[no-]embed-chapters
    --[no-]embed-info-json                              # Attach .info.json inside mkv/mka containers
    --metadata-from-title: string                       # Parse metadata from title (legacy, prefer --parse-metadata)
    --parse-metadata*: ytdlp-parse-meta-spec            # Extract metadata fields ([WHEN:]FROM:TO)
    --replace-in-metadata*: (target: ytdlp-when-fields-spec, pattern: string, replacement: string) # Regex replace in metadata ([WHEN:]FIELDS REGEX REPLACE)
    --xattrs(--xattr)                                   # Write Dublin Core/XDG metadata to file xattrs
    --concat-playlist: string@$ytdlp_concat_policies    # Playlist concatenation policy (never, always, multi_video)
    --fixup: string@$ytdlp_fixup_policies               # Container fault fixup policy
    --ffmpeg-location: path                             # Path to ffmpeg binary or its directory
    --exec*: ytdlp-exec-spec                            # Run shell command at lifecycle stage ([WHEN:]CMD)
    --no-exec                                           # Clear all previously defined --exec commands
    --exec-before-download*: string                     # Run command before download (legacy)
    --no-exec-before-download                           # Clear --exec-before-download commands
    --convert-subs(--convert-sub --convert-subtitles): string@$ytdlp_sub_formats  # Convert subtitles to format
    --convert-thumbnails: ytdlp-thumb-format-spec # Convert thumbnails to format (jpg, png, webp, none)
    --[no-]split-chapters                               # Split video into separate files per internal chapter
    --[no-]split-tracks                                 # Alias for --[no-]split-chapters
    --remove-chapters*: string                          # Remove chapters matching title regex or '*START-END'
    --no-remove-chapters                                # Do not remove any chapters
    --[no-]force-keyframes-at-cuts                      # Re-encode around cuts for frame-accurate boundaries
    --use-postprocessor*: ytdlp-use-pp-spec             # Enable plugin postprocessor (NAME[:ARGS])
    --sponsorblock-mark*: list<ytdlp-sb-mark-item>      # SponsorBlock categories to mark as chapters
    --sponsorblock-remove*: list<ytdlp-sb-remove-item>  # SponsorBlock categories to cut from media
    --sponsorblock-chapter-title: string                # Template for SponsorBlock chapter titles
    --no-sponsorblock                                   # Disable all SponsorBlock marking and removal
    --sponsorblock-api: string                          # SponsorBlock API base URL
    --extractor-retries: ytdlp-retries-val              # Retry count for known extractor errors or 'infinite'
    --[no-]allow-dynamic-mpd                            # Process dynamic live DASH MPD manifests
    --[no-]ignore-dynamic-mpd                           # Skip dynamic live DASH MPD manifests
    --[no-]hls-split-discontinuity                      # Split HLS formats across ad/stream discontinuities
    --extractor-args*: ytdlp-extractor-args-spec        # Pass arguments to an extractor (IE_KEY:ARGS)
)

# Feature-rich command-line audio and video downloader.
@example "Download a video or playlist (with the default options from command below)" 'yt-dlp "<https_www_youtube_com_watch_v_oHg5SJYRHA0>"'
@example "List the available downloadable formats for a video" 'yt-dlp -F "<https_www_youtube_com_watch_v_oHg5SJYRHA0>"'
@example 'Download a video or playlist using the best MP4 video available (default is "bv\*+ba/b")' 'yt-dlp -f "<bv_ext_mp4_ba_ext_m4a_b_ext_mp4>" "<https_www_youtube_com_watch_v_oHg5SJYRHA0>"'
@example "Extract audio from a video (requires ffmpeg or ffprobe)" 'yt-dlp -x "<https_www_youtube_com_watch_v_oHg5SJYRHA0>"'
@example "Specify audio format and audio quality of extracted audio (between 0 (best) and 10 (worst), default = 5)" 'yt-dlp -x --audio-format <mp3> --audio-quality <0> "<https_www_youtube_com_watch_v_oHg5SJYRHA0>"'
@example "Download only the second, fourth, fifth, sixth, and last items in a playlist (the first item is 1, not 0)" 'yt-dlp -I 2,4:6,-1 "<https_youtube_com_playlist_list_PLbzoR-pLrL6pTJfLQ3UwtB-3V4fimdqnA>"'
@example "Download all playlists of a YouTube channel/user keeping each playlist in a separate directory" 'yt-dlp -o "<uploader_s_playlist_s_playlist_index_s_-_title_s_ext_s>" "<https_www_youtube_com_user_TheLinuxFoundation_playlists>"'
@example "Download a Udemy course keeping each chapter in a separate directory" 'yt-dlp -u <user> -p <password> -P "<path_to_directory>" -o "<playlist_s_chapter_number_s_-_chapter_s_title_s_ext_s>" "<https_www_udemy_com_java-tutorial>"'
export extern yt-dlp [
    ...ytdlp-general-options
    ...ytdlp-network-options
    ...ytdlp-selection-options
    ...ytdlp-auth-options
    ...ytdlp-format-options
    ...ytdlp-downloader-options
    ...ytdlp-verbosity-options
    ...ytdlp-filesystem-options
    ...ytdlp-postproc-options
    ...urls: string                                     # Video or playlist URLs or search queries
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
