# Completions for FFmpeg, in the completion language.
#
#   ffmpeg [global options] {[input options] -i input}... {[output options] output}...
#
# Names come from the local ffmpeg (`-encoders`, `-decoders`, `-muxers`, `-demuxers`,
# `-filters`, `-pix_fmts`, `-bsfs`, `-protocols`, ...), read once per session. Every provider
# yields an empty table when ffmpeg is missing or fails.
#
# - `-c:v ⌶ out.webm` offers the video encoders a WebM file can hold: the output's extension
#   (right of the cursor too) joins `ff-codecs` by `ext`, the glued stream specifier picks the
#   stream type. `-c:a libopus out.⌶` offers only the extensions that hold Opus audio.
# - `-map 1:⌶` offers the streams of the second input, read with ffprobe from the `-i` files.
# - `-vf`/`-af`/`-filter_complex` read a filtergraph: labels, filter names (video filters for
#   `-vf`, audio filters for `-af`) and each filter's own options (`scale=⌶` → `w`, `h`, ...).
# - `-f mp4 -⌶` opens the mp4 muxer's options (`-movflags`), `-f hls` the HLS options, and so on;
#   of several `-f`, the last one counts.
#
# Load with `use ffmpeg-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# The table after a `---`/`------` rule in one of ffmpeg's listings, as lines.
def ff-listing [what: string]: nothing -> list<string> {
    let run = try { ^ffmpeg -hide_banner $what | complete } catch { return [] }
    if $run.exit_code != 0 { return [] }
    $run.stdout | lines | skip until {|l| $l =~ '^\s*-{3,}\s*$' } | skip 1
}

# What a codec listing's first letter means.
const ff_stream_letters = {V: v, A: a, S: s, D: d, T: t}

# Encoders: the codec name, the kind of stream it encodes and the codec family it produces.
@refresh once
def ff-encoders []: nothing -> table<codec: string, stream: string, family: string, description: string> {
    try {
        ff-listing "-encoders"
        | parse --regex '^ (?<k>[VASDT])[.A-Z]{5} (?<codec>\S+)\s+(?<description>.*)$'
        | each {|r|
                let family = ($r.description | parse --regex '\(codec (?<f>[^)]+)\)$' | get -o 0.f | default $r.codec)
                {codec: $r.codec, stream: ($ff_stream_letters | get $r.k), family: $family, description: $r.description}
            }
    } catch { [] }
}

# Decoders, for the codec of an input stream (`-c:v h264_cuvid -i in.mkv`).
@refresh once
def ff-decoders []: nothing -> table<codec: string, stream: string, description: string> {
    try {
        ff-listing "-decoders"
        | parse --regex '^ (?<k>[VASDT])[.A-Z]{5} (?<codec>\S+)\s+(?<description>.*)$'
        | each {|r| {codec: $r.codec, stream: ($ff_stream_letters | get $r.k), description: $r.description} }
    } catch { [] }
}

# Which codec families a container holds, by file extension and stream type. `*` is any
# family of that stream type (Matroska, NUT, MOV hold nearly anything).
const ff_containers = [
    [ext stream family];
    [mkv v *] [mkv a *] [mkv s *] [mka a *] [mks s *] [nut v *] [nut a *] [nut s *]
    [mov v *] [mov a *] [mov s mov_text]
    [mp4 v h264] [mp4 v hevc] [mp4 v av1] [mp4 v vp9] [mp4 v mpeg4] [mp4 v mjpeg]
    [mp4 a aac] [mp4 a mp3] [mp4 a ac3] [mp4 a eac3] [mp4 a opus] [mp4 a flac] [mp4 a alac] [mp4 s mov_text]
    [m4v v h264] [m4v v hevc] [m4v a aac] [m4a a aac] [m4a a alac] [m4a a ac3]
    [3gp v h263] [3gp v h264] [3gp a aac] [3gp a amr_nb]
    [webm v vp8] [webm v vp9] [webm v av1] [webm a opus] [webm a vorbis] [webm s webvtt]
    [ts v h264] [ts v hevc] [ts v mpeg2video] [ts a aac] [ts a ac3] [ts a mp2] [ts a mp3] [ts s dvb_subtitle]
    [m2ts v h264] [m2ts v hevc] [m2ts a ac3] [m2ts a aac] [m3u8 v h264] [m3u8 v hevc] [m3u8 a aac] [m3u8 a ac3]
    [mpd v h264] [mpd v hevc] [mpd v vp9] [mpd v av1] [mpd a aac] [mpd a opus]
    [flv v flv1] [flv v h264] [flv a aac] [flv a mp3]
    [avi v mpeg4] [avi v h264] [avi v mjpeg] [avi v rawvideo] [avi a mp3] [avi a ac3] [avi a pcm_s16le]
    [mpg v mpeg1video] [mpg v mpeg2video] [mpg a mp2] [mpg a mp3] [vob v mpeg2video] [vob a ac3] [vob a mp2]
    [ogv v theora] [ogv a vorbis] [ogg a vorbis] [ogg a opus] [ogg a flac] [oga a vorbis] [oga a opus] [opus a opus]
    [mp3 a mp3] [aac a aac] [ac3 a ac3] [flac a flac] [alac a alac] [caf a alac] [caf a aac] [caf a opus]
    [wav a pcm_s16le] [wav a pcm_s24le] [wav a pcm_s32le] [wav a pcm_f32le] [wav a pcm_u8]
    [aiff a pcm_s16be] [aiff a pcm_s24be] [wv a wavpack] [mxf v mpeg2video] [mxf v dnxhd] [mxf a pcm_s24le]
    [gif v gif] [apng v apng] [png v png] [jpg v mjpeg] [jpeg v mjpeg] [bmp v bmp] [tiff v tiff] [webp v webp]
    [y4m v rawvideo] [h264 v h264] [264 v h264] [hevc v hevc] [265 v hevc] [ivf v vp8] [ivf v vp9] [ivf v av1] [obu v av1]
    [srt s subrip] [vtt s webvtt] [ass s ass] [ssa s ass] [lrc s text]
]

# Encoders joined with the container table: the codecs an output file of each extension can
# hold, of the stream type the specifier names (`-c:v`, `-c:a:1`). `copy` (stream copy, no
# re-encoding) fits every extension and stream type.
@refresh once
def ff-codecs [stream?: string]: nothing -> table<codec: string, ext: string, description: string> {
    let k = ($stream | default "" | split row ":" | first | str lowercase)
    let encoders = if $k in [v a s d t] { ff-encoders | where stream == $k } else { ff-encoders }
    let containers = if $k in [v a s d t] { $ff_containers | where stream == $k } else { $ff_containers }
    let copies = ($containers | select ext | uniq | insert codec copy | insert description "Copy stream without re-encoding")
    let exact = (
        $containers | where family != "*"
        | join $encoders family
        | where stream == stream_
        | select codec ext description
    )
    let wild = (
        $containers | where family == "*"
        | join $encoders stream
        | select codec ext description
    )
    $copies | append $exact | append $wild
}

# Video/audio/subtitle codecs for fixed `-vcodec`, `-acodec`, `-scodec`, `-dcodec`.
@refresh once
def ff-video-codecs []: nothing -> table<codec: string, ext: string, description: string> { ff-codecs "v" }
@refresh once
def ff-audio-codecs []: nothing -> table<codec: string, ext: string, description: string> { ff-codecs "a" }
@refresh once
def ff-sub-codecs []: nothing -> table<codec: string, ext: string, description: string> { ff-codecs "s" }

# Muxers (output formats).
@refresh once
def ff-muxers []: nothing -> table<format: string, description: string> {
    try {
        ff-listing "-muxers"
        | parse --regex '^ [D ]E[d ]? (?<names>\S+)\s+(?<description>.*)$'
        | each {|r| $r.names | split row "," | each {|n| {format: $n, description: $r.description} } }
        | flatten
    } catch { [] }
}

# Demuxers (input formats), devices included (`-f avfoundation`, `-f v4l2`, `-f lavfi`).
@refresh once
def ff-demuxers []: nothing -> table<format: string, description: string> {
    try {
        ff-listing "-demuxers"
        | parse --regex '^ D[E ]?(?<dev>[d ])? (?<names>\S+)\s+(?<description>.*)$'
        | each {|r|
            let what = if $r.dev == "d" { $"device: ($r.description)" } else { $r.description }
            $r.names | split row "," | each {|n| {format: $n, description: $what} }
        }
        | flatten
    } catch { [] }
}

# All muxer and demuxer formats for `-f`.
@refresh once
def ff-formats []: nothing -> table<format: string, description: string> {
    let mux = ff-muxers
    let demux = ff-demuxers
    ($mux | append $demux) | uniq-by format
}

# Pixel formats, with their components, bits per pixel and what they support.
@refresh once
def ff-pix-fmts []: nothing -> table<fmt: string, description: string> {
    try {
        ff-listing "-pix_fmts"
        | parse --regex '^(?<flags>[I.][O.][H.][P.][B.])\s+(?<fmt>\S+)\s+(?<comp>\d+)\s+(?<bpp>\d+)\s*(?<depths>\S*)'
        | each {|r|
                let io = [(if ($r.flags | str starts-with "I") { "in" }) (if ($r.flags | str substring 1..1) == "O" { "out" }) (if ($r.flags | str substring 2..2) == "H" { "hw" })] | compact | str join "/"
                {fmt: $r.fmt, description: $"($r.comp) components, ($r.bpp) bpp ($r.depths) ($io)"}
            }
    } catch { [] }
}

# Audio sample formats.
@refresh once
def ff-sample-fmts []: nothing -> table<fmt: string, description: string> {
    try {
        ^ffmpeg -hide_banner -sample_fmts | complete | get stdout | lines | skip 1
        | parse --regex '^(?<fmt>\S+)\s+(?<depth>\d+)'
        | each {|r| {fmt: $r.fmt, description: ($"($r.depth) bits" + (if ($r.fmt | str ends-with "p") { ", planar" } else { "" }))} }
    } catch { [] }
}

# Standard channel layouts (`stereo`, `5.1`, ...), with the channels they hold.
@refresh once
def ff-layouts []: nothing -> table<layout: string, description: string> {
    try {
        ^ffmpeg -hide_banner -layouts | complete | get stdout | lines
        | skip until {|l| $l starts-with "Standard channel layouts" } | skip 2
        | parse --regex '^(?<layout>\S+)\s+(?<description>\S+)$'
    } catch { [] }
}

# Filters, by what they take and give: `video` (video in, video out), `audio`, or `other`
# (sources, sinks, and filters that convert between media or take several inputs).
@refresh once
def ff-filters []: nothing -> table<filter: string, kind: string, description: string> {
    try {
        ff-listing "-filters"
        | parse --regex '^ [T.][S.] (?<filter>\S+)\s+(?<io>\S+)\s+(?<description>.*)$'
        | each {|r|
                let kind = if $r.io =~ '^V+->V+$' { "video" } else if $r.io =~ '^A+->A+$' { "audio" } else { "other" }
                {filter: $r.filter, kind: $kind, description: $"($r.io)  ($r.description)"}
            }
    } catch { [] }
}

# The options of one filter (`ffmpeg -h filter=scale`), for `scale=⌶`.
@refresh once
def ff-filter-options [filter: string = ""]: nothing -> table<option: string, description: string> {
    if $filter == "" { return [] }
    try {
        ^ffmpeg -hide_banner -h $"filter=($filter)" | complete | get stdout | lines
        | parse --regex '^   (?<option>\w+)\s+<(?<kind>\w+)>\s+\S+\s*(?<description>.*)$'
        | each {|r| {option: $r.option, description: $"<($r.kind)> ($r.description)"} }
    } catch { [] }
}

# Bitstream filters (`-bsf:v h264_mp4toannexb`).
@refresh once
def ff-bsfs []: nothing -> table<bsf: string> {
    try {
        let lines = (^ffmpeg -hide_banner -bsfs | complete | get stdout | lines)
        $lines | skip 1 | str trim | where $it != "" | wrap bsf
    } catch { [] }
}

# Protocols, with the directions this build supports them in.
@refresh once
def ff-protocols []: nothing -> table<protocol: string, description: string> {
    try {
        let text = (^ffmpeg -hide_banner -protocols | complete | get stdout | lines | str trim)
        let inputs = $text | skip until {|l| $l == "Input:" } | skip 1 | take until {|l| $l == "Output:" } | where $it != ""
        let outputs = $text | skip until {|l| $l == "Output:" } | skip 1 | where $it != ""
        $inputs | append $outputs | uniq | each {|p|
            let dirs = [(if $p in $inputs { "input" }) (if $p in $outputs { "output" })] | compact | str join "/"
            {protocol: $p, description: $dirs}
        }
    } catch { [] }
}

# Hardware acceleration methods this build has.
@refresh once
def ff-hwaccels []: nothing -> table<method: string, description: string> {
    let found = try { ^ffmpeg -hide_banner -hwaccels | complete | get stdout | lines | skip 1 | str trim | where $it != "" } catch { [] }
    [[method description]; [auto "Pick hardware method automatically"] [none "Decode in software"]]
    | append ($found | each {|m| {method: $m, description: "Hardware acceleration"} })
}

# The streams of the input files (`-i`), read with ffprobe: input index, stream type, index
# among that input's streams of that type, and a `0:v:0`-style link for filtergraphs.
@refresh 30sec
def ff-streams [i: list<string> = []]: nothing -> table<file: int, kind: string, index: int, link: string, description: string> {
    $i | enumerate | each {|input|
        if not ($input.item | path exists) { return [] }
        let probe = try { ^ffprobe -v quiet -of json -show_streams $input.item | complete } catch { return [] }
        if $probe.exit_code != 0 { return [] }
        let streams = try { $probe.stdout | from json | get streams } catch { [] }
        $streams | group-by --to-table codec_type | each {|g|
            let kind = {video: v, audio: a, subtitle: s, data: d, attachment: t} | get -o $g.codec_type | default d
            $g.items | enumerate | each {|s|
                let detail = match $g.codec_type {
                    video => $"($s.item.width? | default '?')x($s.item.height? | default '?')"
                    audio => $"($s.item.sample_rate? | default '?') Hz, ($s.item.channel_layout? | default $'($s.item.channels? | default 0) ch')"
                    _ => ""
                }
                let lang = $s.item.tags?.language? | default ""
                {
                    file: $input.index, kind: $kind, index: $s.index, link: $"($input.index):($kind):($s.index)"
                    description: ([$"#($s.item.index)" $g.codec_type ($s.item.codec_name? | default "") $detail $lang $"in ($input.item)"] | where $it != "" | str join " ")
                }
            }
        } | flatten
    } | flatten
}

# The output labels a `-filter_complex` graph defines (`[out]`), for `-map [out]`.
@refresh once
def ff-labels [filter_complex: string = ""]: nothing -> table<link: string, description: string> {
    $filter_complex | split row ";" | each {|chain|
        let tail = $chain | str trim | parse --regex '(?<tail>(?:\[[^\]\[]+\])+)$' | get -o 0.tail | default ""
        $tail | parse --regex '\[(?<link>[^\]\[]+)\]' | get link
    } | flatten | uniq | each {|l| {link: $l, description: "filtergraph output"} }
}

# --- Value tables ---------------------------------------------------------------------------------

# Stream type specifiers, for `-c:v`, `-b:a`, `-filter:v`, ...
const ff_stream_types = {
    v: "video streams"
    V: "video streams that are not attached pictures"
    a: "audio streams"
    s: "subtitle streams"
    d: "data streams"
    t: "attachments"
}

const ff_metadata_targets = {
    g: "Global container metadata"
    s: "Per-stream metadata (s:a:0, s:v:0, ...)"
    c: "Per-chapter metadata (c:0, ...)"
    p: "Per-program metadata (p:0, ...)"
}

const ff_metadata_keys = {
    title: "Title"
    artist: "Artist"
    album: "Album"
    album_artist: "Album artist"
    composer: "Composer"
    date: "Release date"
    year: "Year"
    genre: "Genre"
    track: "Track number (n or n/total)"
    disc: "Disc number"
    comment: "Comment"
    description: "Description"
    copyright: "Copyright"
    language: "Language (ISO 639-2, e.g. eng)"
    encoder: "Encoder"
    handler_name: "Stream handler name"
    creation_time: "Creation time (ISO 8601)"
    rotate: "Rotation in degrees"
}

const ff_log_levels = {
    quiet: "Show nothing"
    panic: "Only unrecoverable errors"
    fatal: "Only fatal errors"
    error: "All errors"
    warning: "Warnings and errors"
    info: "Informative messages (default)"
    verbose: "More informative messages"
    debug: "Debugging information"
    trace: "Everything"
}

const ff_sizes = {
    sqcif: "128x96"
    qcif: "176x144"
    cif: "352x288"
    "4cif": "704x576"
    qqvga: "160x120"
    qvga: "320x240"
    vga: "640x480"
    svga: "800x600"
    xga: "1024x768"
    sxga: "1280x1024"
    uxga: "1600x1200"
    wxga: "1366x768"
    hd480: "852x480"
    hd720: "1280x720"
    hd1080: "1920x1080"
    "2k": "2048x1080"
    "2kflat": "1998x1080"
    "2kscope": "2048x858"
    "4k": "4096x2160"
    "4kflat": "3996x2160"
    "4kscope": "4096x1716"
    uhd2160: "3840x2160"
    uhd4320: "7680x4320"
    ntsc: "720x480"
    pal: "720x576"
    film: "352x240"
}

const ff_rates = {
    ntsc: "30000/1001"
    pal: "25/1"
    film: "24/1"
    ntsc-film: "24000/1001"
    qntsc: "30000/1001"
    qpal: "25/1"
    "24": "24 fps"
    "25": "25 fps"
    "30": "30 fps"
    "50": "50 fps"
    "60": "60 fps"
    "23.976": "24000/1001"
    "29.97": "30000/1001"
    "59.94": "60000/1001"
}

# Encoder presets of x264/x265, SVT-AV1 (0-13), NVENC (p1-p7) and VideoToolbox-free encoders.
const ff_presets = {
    ultrafast: "x264/x265: fastest, largest"
    superfast: "x264/x265"
    veryfast: "x264/x265"
    faster: "x264/x265"
    fast: "x264/x265"
    medium: "x264/x265: default"
    slow: "x264/x265"
    slower: "x264/x265"
    veryslow: "x264/x265"
    placebo: "x264/x265: slowest"
    p1: "NVENC: fastest"
    p2: "NVENC"
    p3: "NVENC"
    p4: "NVENC: default"
    p5: "NVENC"
    p6: "NVENC"
    p7: "NVENC: slowest"
    "0": "SVT-AV1: slowest"
    "4": "SVT-AV1"
    "6": "SVT-AV1"
    "8": "SVT-AV1"
    "10": "SVT-AV1: default"
    "12": "SVT-AV1"
    "13": "SVT-AV1: fastest"
}

const ff_tunes = {
    film: "x264: live-action film"
    animation: "x264/x265: animation"
    grain: "x264/x265: film grain"
    stillimage: "x264: still images"
    fastdecode: "x264/x265: fast decoding"
    zerolatency: "x264/x265: low latency"
    psnr: "x264/x265: PSNR metric"
    ssim: "x264/x265: SSIM metric"
    hq: "NVENC: high quality"
    ll: "NVENC: low latency"
    ull: "NVENC: ultra low latency"
    lossless: "NVENC: lossless"
}

const ff_profiles = {
    baseline: "H.264"
    main: "H.264/HEVC"
    high: "H.264"
    high10: "H.264 10-bit"
    high422: "H.264 4:2:2"
    high444: "H.264 4:4:4"
    main10: "HEVC 10-bit"
    main444-8: "HEVC 4:4:4"
    mainstillpicture: "HEVC"
    aac_low: "AAC-LC"
    aac_he: "HE-AAC"
    aac_he_v2: "HE-AAC v2"
    "0": "ProRes Proxy / VP9 profile 0"
    "1": "ProRes LT / VP9 profile 1"
    "2": "ProRes 422 / VP9 profile 2"
    "3": "ProRes 422 HQ / VP9 profile 3"
    "4": "ProRes 4444"
    "5": "ProRes 4444 XQ"
}

const ff_dispositions = {
    default: "Play this stream by default"
    "0": "Clear all dispositions"
    dub: "Dubbed"
    original: "Original language"
    comment: "Commentary"
    lyrics: "Lyrics"
    karaoke: "Karaoke"
    forced: "Forced subtitles"
    hearing_impaired: "For the hearing impaired"
    visual_impaired: "For the visually impaired"
    clean_effects: "Clean effects"
    attached_pic: "Cover art"
    timed_thumbnails: "Timed thumbnails"
    captions: "Captions"
    descriptions: "Descriptions"
    metadata: "Metadata"
    dependent: "Dependent stream"
    still_image: "Still image"
    non_diegetic: "Not part of the scene (non-diegetic audio)"
    multilayer: "Multi-layer video"
}

const ff_movflags = {
    faststart: "Move the index (moov) to the start, for progressive download"
    frag_keyframe: "Start a fragment at each video keyframe"
    empty_moov: "Write an initial moov with no samples"
    default_base_moof: "Omit base data offset in tfhd"
    separate_moof: "Write a moof per track"
    frag_custom: "Flush fragments on demand"
    omit_tfhd_offset: "Omit base data offset in tfhd"
    negative_cts_offsets: "Use negative CTS offsets"
    isml: "Smooth Streaming"
    cmaf: "CMAF compatible"
    use_metadata_tags: "Write arbitrary metadata as mdta tags"
    write_colr: "Write colr atom"
}

const ff_hls_flags = {
    delete_segments: "Delete segments no longer in the playlist"
    append_list: "Append to an existing playlist"
    omit_endlist: "Do not write #EXT-X-ENDLIST"
    split_by_time: "Split at -hls_time even off keyframes"
    independent_segments: "Every segment starts with a keyframe"
    program_date_time: "Write #EXT-X-PROGRAM-DATE-TIME"
    single_file: "All segments in one file"
    temp_file: "Write segments to a temporary file first"
    round_durations: "Round segment durations"
    discont_start: "Start with #EXT-X-DISCONTINUITY"
}

const ff_fflags = {
    discardcorrupt: "Discard corrupted packets"
    fastseek: "Enable fast but inaccurate seeking"
    genpts: "Generate missing PTS"
    igndts: "Ignore DTS"
    ignidx: "Ignore index"
    nobuffer: "Reduce buffering latency"
    nofillin: "Do not fill in missing packet values"
    noparse: "Disable AVParsers"
    sortdts: "Sort packets by DTS"
    bitexact: "Do not write non-deterministic data"
    flush_packets: "Flush I/O context after each packet"
}

# --- Structured types -----------------------------------------------------------------------------

# Full FFmpeg stream specifier (`v`, `a`, `s`, `v:0`, `a:1`, `0`, `p:1:v`, `i:0x100`, `#0x100`, `m:language:eng`, `u`).
type ff-stream-spec = [
    kind: string@$ff_stream_types (
        ":" (
            idx: int
            | "p:" prog: int (":" idx: int)?
            | ("i:" | "#") id: string
            | "m:" key: string@$ff_metadata_keys (":" val: text)?
            | "m:" raw: text
            | "u"
        )
    )?
    | idx: int
    | "p:" prog: int (":" kind: string@$ff_stream_types (":" idx: int)?)?
    | ("i:" | "#") id: string
    | "m:" key: string@$ff_metadata_keys (":" val: text)?
    | "m:" raw: text
    | "u"
]

# Metadata target specifier (`g`, `s`, `s:a:0`, `c:0`, `p:0`).
type ff-metadata-spec = [
    "g"
    | "s" (":" ff-stream-spec)?
    | ("c" | "p") ":" idx: int
    | target: string@$ff_metadata_targets
]

# Disposition expression (`default`, `+default-forced`, `0`).
type ff-disposition = [
    ("+" | "-")? flag: string@$ff_dispositions (("+" | "-") flag: string@$ff_dispositions)*
]

# Format flags (`+genpts+igndts`).
type ff-fflags-spec = [
    ("+" | "-")? (flag: string@$ff_fflags | flag: text) (("+" | "-") (flag: string@$ff_fflags | flag: text))*
]

# Log level (`warning`, `repeat+level+info`).
type ff-loglevel = [
    (("+" | "-")? mod: string@[repeat level] "+")* lvl: string@$ff_log_levels
    | n: int
]

type ff-profile = string@$ff_profiles | string

# A frame size: `1280x720` or an abbreviation (`hd720`).
type ff-size = [w: int "x" h: int] | [name: string@$ff_sizes]

# A frame rate: `30`, `30000/1001` or an abbreviation (`ntsc`).
type ff-rate = [name: string@$ff_rates] | [num: int ("/" den: int)?] | [fps: float]

# Bitrate or byte count with unit (`2M`, `128k`, `4000k`).
type ff-bitrate = [n: float (unit: string@[k M G B])?] | [raw: text]

# `-map`: an input's streams (`0`, `0:v`, `1:a:0`, `-0:s` to exclude, a trailing `?` to make
# it optional), or a filtergraph's output label (`[out]`).
type ff-map = [
    ("-")? file: int@ff-streams.file
    (":" kind: string@ff-streams.kind (":" index: int@ff-streams.index)?)? ("?")?
] | ["[" link: string@ff-labels.link "]"]

# `-metadata key=value`.
type ff-metadata = [(key: string@$ff_metadata_keys | name: string) "=" (val: text)?]

# A filtergraph (`-filter_complex`): chains separated by `;`, each `[in]filter,filter[out]`.
type ff-filtergraph = [ff-filterchain (";" ff-filterchain)*]
type ff-filterchain = [
    ("[" link: string@ff-streams.link "]" | "[" pad: text "]")*
    ff-filter ("," ff-filter)*
    ("[" label: string "]")*
]
# One filter: `name`, `name@id`, `name=a:b`, `name=w=1280:h=-1`.
type ff-filter = [filter: string@ff-filters.filter ("@" id: string)? ("=" ff-filter-args)?]
# A filter's arguments: positional or `option=value`, separated by `:`. The options are the
# filter's own (`ffmpeg -h filter=NAME`).
type ff-filter-args = [ff-filter-arg (":" ff-filter-arg)*]
type ff-filter-arg = [(option: string@ff-filter-options.option "=")? text]

# A simple video filtergraph (`-vf`): video filters, separated by `,`.
type ff-video-filters = [ff-video-filter ("," ff-video-filter)*]
type ff-video-filter = [filter: string@ff-filters.filter(kind: video) ("@" id: string)? ("=" ff-filter-args)?]
# A simple audio filtergraph (`-af`): audio filters, separated by `,`.
type ff-audio-filters = [ff-audio-filter ("," ff-audio-filter)*]
type ff-audio-filter = [filter: string@ff-filters.filter(kind: audio) ("@" id: string)? ("=" ff-filter-args)?]

# `-movflags +faststart+frag_keyframe`.
type ff-movflags = [("+" | "-")? (flag: string@$ff_movflags | flag: text) (("+" | "-") (flag: string@$ff_movflags | flag: text))*]
# `-hls_flags delete_segments+append_list`.
type ff-hls-flags = [("+" | "-")? (flag: string@$ff_hls_flags | flag: text) (("+" | "-") (flag: string@$ff_hls_flags | flag: text))*]

# Output target: file with container extension, `-` for stdout, `proto://...` URL, or device/file path.
type ff-target = [
    text "." ext: string@ff-codecs.ext
    | "-"
    | "/dev/" text
    | protocol: string@ff-protocols.protocol "://" text
]

# What `ffmpeg -h` explains: `long`, `full`, or one component (`encoder=libx264`).
type ff-help-topic = [string@[long full]] | [
    topic: string@[decoder encoder demuxer muxer filter bsf protocol] "=" name: string@ff-help-names.name
]

# The names `ffmpeg -h TOPIC=⌶` can explain.
@refresh once
def ff-help-names [topic: string = ""]: nothing -> table<name: string, description: string> {
    match $topic {
        encoder => (ff-encoders | select codec description | rename name)
        decoder => (ff-decoders | select codec description | rename name)
        muxer => (ff-muxers | rename name)
        demuxer => (ff-demuxers | rename name)
        filter => (ff-filters | select filter description | rename name)
        bsf => (ff-bsfs | rename name | insert description "")
        protocol => (ff-protocols | rename name)
        _ => []
    }
}

# --- ffmpeg ---------------------------------------------------------------------------------------

# Print information about this ffmpeg instead of converting.
@example "Extract the sound from a video and save it as MP3" "ffmpeg -i <path_to_video_mp4> -vn <path_to_sound_mp3>"
@example "Transcode a FLAC file to Red Book CD format (44100Hz, 16bit)" "ffmpeg -i <path_to_input_audio_flac> -ar 44100 -sample_fmt s16 <path_to_output_audio_wav>"
@example "Save a video as GIF, scaling the height to 1000px and setting framerate to 15" "ffmpeg -i <path_to_video_mp4> -vf 'scale=-1:1000' -r 15 <path_to_output_gif>"
@example "Trim a video from a given start time mm:ss to an end time mm2:ss2 (omit the -to flag to trim till the end)" "ffmpeg -i <path_to_input_video_mp4> -ss <mm_ss> -to <mm2_ss2> -c copy <path_to_output_video_mp4>"
@example "Convert AVI video to MP4" "ffmpeg -i <path_to_input_video>.avi -c:a aac -b:a 128k -c:v libx264 -crf 23 <path_to_output_video>.mp4"
@example "Remux MKV video to MP4 without re-encoding audio or video streams" "ffmpeg -i <path_to_input_video>.mkv -c copy <path_to_output_video>.mp4"
@example "Convert MP4 video to VP9 codec" "ffmpeg -i <path_to_input_video>.mp4 -c:v libvpx-vp9 -crf <30> -b:v 0 -c:a libopus -vbr on -threads <number_of_threads> <path_to_output_video>.webm"
@example "Convert IN_FILE to OUT_FILE, based on its extension" "ffmpeg -i IN_FILE OUT_FILE"
@example "Obviously ffmpeg(1) works with audio files, but it can also work on images" "ffmpeg -i ImageFile.jpg ImageFile.png"
@example "By default, ffmpeg(1) is really verbose, so shut it up, displaying only the more important information, by using the `-v` flag, followed by its `0` argument; this argument means that only 'panic' messages will be shown" "ffmpeg -v 0 -i IN_FILE OUT_FILE"
@example "If you want to see ongoing but not over-the-top statistics for the file on which ffmpeg(1) is currently working, you can make use of the `-stats` flag" "ffmpeg -stats -i IN_FILE OUT_FILE"
@example "Print file metadata" "ffmpeg -i <file>"
@example "Convert video from .foo to .bar -g : GOP, for searchability" "ffmpeg -i input.foo -vcodec bar -acodec baz -b:v 21000k -b:a 320k -g 150 -threads 4 output.bar"
@example "Convert image sequence to video" "ffmpeg -r 18 -pattern_type glob -i '*.png' -b:v 21000k -s hd1080 -vcodec vp9 -an -pix_fmt yuv420p -deinterlace output.ext"
@example "Combine video and audio into one file" "ffmpeg -i video.ext -i audio.ext -c:v copy -c:a copy output.ext"
@example "Add ass subtitle to the video" "ffmpeg -i input_video.mp4 -vf ass=sub.ass output_video_subtitles.mp4"
@example "Convert webm to mp4" "ffmpeg -i input_video.webm output_video.mp4"
@example "Convert mp4 to mov" "ffmpeg -i input_video.mp4 -acodec copy -vcodec copy -f mov output_video.mov"
@example "Convert mov to mp4" "ffmpeg -i input_video.mov -vcodec copy -acodec copy output_video.mp4"
@example "Listen to 10 seconds of audio from a video file -ss : start time -t  : seconds to cut -autoexit : closes ffplay as soon as the audio finishes" "ffmpeg -ss 00:34:24.85 -t 10 -i path/to/file.mp4 -f mp3 pipe:play | ffplay -i pipe:play -autoexit"
export extern ffmpeg [
    -hide_banner  # Do not print the banner
    (
        -version  # Show the version
        | -h?: ff-help-topic  # Show help: long, full, or encoder=NAME, filter=NAME, ...
        | -??: ff-help-topic  # Same as -h
        | -help?: ff-help-topic  # Same as -h
        | --help?: ff-help-topic  # Same as -h
        | -L  # Show the license
        | -buildconf  # Show the build configuration
        | -formats  # List the formats
        | -muxers  # List the muxers
        | -demuxers  # List the demuxers
        | -devices  # List the devices
        | -codecs  # List the codecs
        | -decoders  # List the decoders
        | -encoders  # List the encoders
        | -bsfs  # List the bitstream filters
        | -protocols  # List the protocols
        | -filters  # List the filters
        | -pix_fmts  # List the pixel formats
        | -layouts  # List the channel layouts
        | -sample_fmts  # List the audio sample formats
        | -dispositions  # List the stream dispositions
        | -colors  # List the color names
        | -hwaccels  # List the hardware acceleration methods
        | -sources: string@ff-demuxers.format  # List the sources of an input device
        | -sinks: string@ff-muxers.format  # List the sinks of an output device
    )
]

# Convert, filter and stream audio and video.
export extern ffmpeg [
    output?: ff-target  # Primary output file, URL, or `-`
    ...extra_outputs: ff-target  # Additional output files or URLs
    -i*: path  # Input file, URL, or device
    (-f: string@ff-formats.format)*  # Force input/output container format (the last one opens its options)
    "-c:<stream: ff-stream-spec>"*: string@ff-codecs.codec  # Codec for matching streams (`copy` to remux)
    -c*: string@ff-codecs.codec  # Codec for all streams
    "-codec:<stream: ff-stream-spec>"*: string@ff-codecs.codec  # Alias for -c:<stream>
    -codec*: string@ff-codecs.codec  # Alias for -c
    -vcodec*: string@ff-video-codecs.codec  # Video codec (same as -c:v)
    -acodec*: string@ff-audio-codecs.codec  # Audio codec (same as -c:a)
    -scodec*: string@ff-sub-codecs.codec  # Subtitle codec (same as -c:s)
    -dcodec*: string@["copy"]  # Data codec (same as -c:d)
    -map*: ff-map  # Map input streams or `[label]` pads to output
    -map_metadata*: string  # Copy metadata from input
    "-map_metadata:<spec: ff-metadata-spec>"*: string  # Copy metadata for target spec
    -map_chapters*: int  # Copy chapters from input index (-1 for none)
    -vn*  # Disable video
    -an*  # Disable audio
    -sn*  # Disable subtitles
    -dn*  # Disable data streams
    -ignore_unknown  # Ignore unknown input stream types
    -copy_unknown  # Copy unknown input stream types
    -recast_media  # Allow forcing decoder of different media type
    "-b:<stream: ff-stream-spec>"*: ff-bitrate  # Target bitrate for matching streams (e.g. 4M, 128k)
    -b*: ff-bitrate  # Video bitrate (prefer -b:v)
    -vb*: ff-bitrate  # Video bitrate
    -ab*: ff-bitrate  # Audio bitrate (prefer -b:a)
    "-q:<stream: ff-stream-spec>"*: float  # Fixed quality scale (VBR) for matching streams
    -q*: float  # Fixed quality scale (VBR)
    "-qscale:<stream: ff-stream-spec>"*: float  # Alias for -q:<stream>
    -qscale*: float  # Alias for -q
    -aq*: float  # Audio quality (codec-specific)
    -crf*: float  # Constant Rate Factor (x264/x265/SVT-AV1/VP9)
    -qp*: int  # Constant quantizer
    -preset*: string@$ff_presets | string  # Encoder speed/compression preset
    "-pre:<stream: ff-stream-spec>"*: string  # Preset file (.ffpreset) for matching streams
    -tune*: string@$ff_tunes | string  # Encoder content/latency tuning
    "-profile:<stream: ff-stream-spec>"*: ff-profile  # Encoder profile for matching streams
    -profile*: ff-profile  # Encoder profile
    -level*: string  # Encoder level (e.g. 4.1, 5.1)
    "-maxrate:<stream: ff-stream-spec>"*: ff-bitrate  # Maximum VBV bitrate
    -maxrate*: ff-bitrate  # Maximum VBV bitrate
    "-minrate:<stream: ff-stream-spec>"*: ff-bitrate  # Minimum bitrate
    -minrate*: ff-bitrate  # Minimum bitrate
    "-bufsize:<stream: ff-stream-spec>"*: ff-bitrate  # Rate-control VBV buffer size
    -bufsize*: ff-bitrate  # Rate-control VBV buffer size
    -g*: int  # Keyframe interval (GOP size)
    -bf*: int  # Max B-frames between reference frames
    "-pass:<stream: ff-stream-spec>"*: int@[1 2 3]  # Multi-pass encoding pass number
    -pass*: int@[1 2 3]  # Multi-pass encoding pass number
    "-passlogfile:<stream: ff-stream-spec>"*: path  # Two-pass log file prefix
    -passlogfile*: path  # Two-pass log file prefix
    "-force_key_frames:<stream: ff-stream-spec>"*: string  # Force keyframes at timestamps or expr:...
    -force_key_frames*: string  # Force keyframes at timestamps or expr:...
    -x264-params*: string  # Colon-separated libx264 key=value parameters
    -x265-params*: string  # Colon-separated libx265 key=value parameters
    -svtav1-params*: string  # Colon-separated SVT-AV1 key=value parameters
    "-filter:<stream: ff-stream-spec>"*: ff-filtergraph  # Filtergraph for matching streams
    -filter*: ff-filtergraph  # Stream filtergraph
    -vf*: ff-video-filters  # Simple video filterchain (alias for -filter:v)
    -af*: ff-audio-filters  # Simple audio filterchain (alias for -filter:a)
    "-filter_script:<stream: ff-stream-spec>"*: path  # Read per-stream filtergraph from file
    -filter_script*: path  # Read stream filtergraph from file
    (
        -filter_complex: ff-filtergraph  # Complex filtergraph (several inputs or outputs)
        | -lavfi: ff-filtergraph  # Alias for -filter_complex
        | -filter_complex_script: path  # Read complex filtergraph from file
    )?
    -filter_threads: int  # Threads for simple filtergraphs
    -filter_complex_threads: int  # Threads for complex filtergraphs
    "-bsf:<stream: ff-stream-spec>"*: list<string@ff-bsfs.bsf>  # Bitstream filters for matching streams
    -bsf*: list<string@ff-bsfs.bsf>  # Bitstream filters
    -metadata*: ff-metadata  # Set global metadata key=value
    "-metadata:<spec: ff-metadata-spec>"*: ff-metadata  # Set stream/chapter/program metadata
    "-disposition:<stream: ff-stream-spec>"*: ff-disposition  # Set stream disposition flags
    -disposition*: ff-disposition  # Set stream disposition flags
    "-tag:<stream: ff-stream-spec>"*: string  # Force codec FourCC/tag (e.g. hvc1)
    -tag*: string  # Force codec FourCC/tag
    -vtag*: string  # Force video FourCC/tag
    -atag*: string  # Force audio FourCC/tag
    -stag*: string  # Force subtitle FourCC/tag
    -program*: string  # Create program with title=...:st=...
    -attach*: path  # Attach file as stream to output
    "-dump_attachment:<stream: ff-stream-spec>"*: path  # Extract attachment stream to file
    -target*: string@[vcd svcd dvd dv dv50 pal-vcd pal-svcd pal-dvd ntsc-vcd ntsc-svcd ntsc-dvd film-dvd]  # Preconfigured target type
    -ss*: string  # Start time offset
    -sseof*: string  # Start time offset relative to EOF
    -t*: string  # Duration to read or write
    -to*: string  # Stop time position
    -fs*: ff-bitrate  # Output file size limit
    -timestamp*: string@[now]  # Set recording timestamp
    -itsoffset*: string  # Input timestamp offset
    "-itsscale:<stream: ff-stream-spec>"*: float  # Scale input stream timestamps
    -itsscale*: float  # Scale input timestamps
    -shortest*  # Finish when shortest input stream ends
    -accurate_seek*  # Accurate seeking with -ss
    -noaccurate_seek*  # Keyframe-only seeking with -ss
    -seek_timestamp*  # Seek by raw timestamps with -ss
    -copyts  # Keep the input timestamps
    -start_at_zero  # With -copyts, shift timestamps to start at 0
    -copytb: int@[-1 0 1]  # Stream-copy timebase source
    -copyinkf*  # Copy initial non-keyframes
    "-frames:<stream: ff-stream-spec>"*: int  # Stop after N frames on matching streams
    -frames*: int  # Stop after N frames
    -vframes*: int  # Stop after N video frames
    -aframes*: int  # Stop after N audio frames
    -dframes*: int  # Stop after N data frames
    -re*  # Read input at native frame rate
    -readrate*: float  # Read input at multiple of native rate
    -stream_loop*: int  # Loop input N times (-1 for infinite)
    "-r:<stream: ff-stream-spec>"*: ff-rate  # Frame rate for matching streams
    -r*: ff-rate  # Frame rate
    -framerate*: ff-rate  # Demuxer/device sequence frame rate
    "-fpsmax:<stream: ff-stream-spec>"*: ff-rate  # Ceiling frame rate
    -fpsmax*: ff-rate  # Ceiling frame rate
    "-fps_mode:<stream: ff-stream-spec>"*: string@[passthrough cfr vfr drop auto]  # Frame sync mode
    -fps_mode*: string@[passthrough cfr vfr drop auto]  # Frame sync mode
    "-s:<stream: ff-stream-spec>"*: ff-size  # Frame dimensions WxH or preset
    -s*: ff-size  # Frame dimensions WxH or preset
    "-aspect:<stream: ff-stream-spec>"*: string@["4:3" "16:9" "1.3333" "1.7777" "2.35"]  # Display aspect ratio
    -aspect*: string@["4:3" "16:9" "1.3333" "1.7777" "2.35"]  # Display aspect ratio
    "-pix_fmt:<stream: ff-stream-spec>"*: string@ff-pix-fmts.fmt  # Pixel format for matching streams
    -pix_fmt*: string@ff-pix-fmts.fmt  # Pixel format
    -bits_per_raw_sample*: int  # Bits per raw sample
    -timecode*: string  # Initial SMPTE timecode hh:mm:ss[:;.]ff
    -autoscale*  # Insert automatic scale filter
    -noautoscale*  # Disable automatic scale filter
    -autorotate*  # Auto-rotate video from display matrix
    -noautorotate*  # Ignore display rotation metadata
    "-display_rotation:<stream: ff-stream-spec>"*: float  # Override input display rotation degrees
    "-hwaccel:<stream: ff-stream-spec>"*: string@ff-hwaccels.method  # Hardware decoding acceleration
    -hwaccel*: string@ff-hwaccels.method  # Hardware decoding acceleration
    "-hwaccel_device:<stream: ff-stream-spec>"*: string  # Device used by -hwaccel
    -hwaccel_device*: string  # Device used by -hwaccel
    "-hwaccel_output_format:<stream: ff-stream-spec>"*: string@ff-pix-fmts.fmt  # Hardware decoded frame format
    -hwaccel_output_format*: string@ff-pix-fmts.fmt  # Hardware decoded frame format
    -init_hw_device*: string  # Initialize a hardware device, type[=name][:device]
    -filter_hw_device: string  # Hardware device for filters
    -vaapi_device: path  # VAAPI DRM node or X11 display
    -qsv_device: string  # Intel QSV hardware device
    "-ar:<stream: ff-stream-spec>"*: int@[8000 11025 16000 22050 32000 44100 48000 88200 96000 192000]  # Audio sample rate (Hz)
    -ar*: int@[8000 11025 16000 22050 32000 44100 48000 88200 96000 192000]  # Audio sample rate (Hz)
    "-ac:<stream: ff-stream-spec>"*: int  # Audio channel count
    -ac*: int  # Audio channel count
    "-ch_layout:<stream: ff-stream-spec>"*: string@ff-layouts.layout  # Audio channel layout
    -ch_layout*: string@ff-layouts.layout  # Audio channel layout
    "-channel_layout:<stream: ff-stream-spec>"*: string@ff-layouts.layout  # Alias for -ch_layout:<stream>
    -channel_layout*: string@ff-layouts.layout  # Alias for -ch_layout
    "-sample_fmt:<stream: ff-stream-spec>"*: string@ff-sample-fmts.fmt  # Audio sample format
    -sample_fmt*: string@ff-sample-fmts.fmt  # Audio sample format
    -apad*  # Pad output audio stream with silence
    -fix_sub_duration*  # Fix overlapping subtitle durations
    -canvas_size*: ff-size  # Subtitle canvas size
    -fflags*: ff-fflags-spec  # Format-level I/O flags (+genpts, +nobuffer, ...)
    -probesize*: ff-bitrate  # Bytes probed to detect stream info
    -analyzeduration*: int  # Microseconds analyzed to detect stream info
    -thread_queue_size*: int  # Queued packets per input demuxer
    -max_muxing_queue_size*: int  # Max packets buffered before muxer init
    -muxdelay*: float  # Maximum demux-decode delay in seconds
    -muxpreload*: float  # Initial demux-decode delay in seconds
    -protocol_whitelist*: list<string@ff-protocols.protocol>  # Allowed input protocols
    "-discard:<stream: ff-stream-spec>"*: string@[none default noref bidir nokey all]  # Discard frames at demuxer
    -discard*: string@[none default noref bidir nokey all]  # Discard frames at demuxer
    "-time_base:<stream: ff-stream-spec>"*: string  # Output stream timebase hint
    "-enc_time_base:<stream: ff-stream-spec>"*: string  # Encoder timebase
    -threads*: int  # Codec worker threads (0 = auto)
    -strict*: string@[very strict normal unofficial experimental "-2"]  # Standards compliance level
    -bitexact*  # Enable bitexact output mode
    -hide_banner  # Do not print the banner
    (
        -y  # Overwrite output files without asking
        | -n  # Never overwrite existing output files
    )?
    (
        -loglevel: ff-loglevel  # Logging level (append +repeat+level as needed)
        | -v: ff-loglevel  # Alias for -loglevel
    )?
    -report  # Write a report file
    (
        -stats  # Print the encoding progress
        | -nostats  # Hide live encoding progress
    )*
    -stats_period: float  # Seconds between progress updates
    -progress: string  # Write machine-readable progress to this URL
    (
        -stdin  # Enable interactive keyboard commands
        | -nostdin  # Do not read the keyboard
    )?
    -timelimit: int  # Exit after N seconds of CPU user time
    -max_alloc: int  # Max bytes in a single allocation
    -benchmark  # Show timings at the end
    -benchmark_all  # Show timings at each step
    -xerror  # Stop on the first error
    -max_error_rate: float  # Fraction of decoding errors that fails (0.0-1.0)
    -abort_on: string@[empty_output empty_output_stream]  # Abort on these conditions
    -sdp_file: path  # Write RTP SDP description to file
    -dump  # Dump each input packet to stderr
    -hex  # With -dump, dump the payload too
    -debug_ts  # Print timestamp information
    -vstats  # Write video coding statistics to vstats_HHMMSS.log
    -vstats_file: path  # Write video coding statistics to file
]

# --- Format / Muxer / Demuxer sections (the last `-f` opens its own) ------------------------------

export extern "ffmpeg -f mp4" [
    -movflags: ff-movflags  # MP4 muxer flags (e.g. +faststart)
    -brand: string  # Major ISO BMFF brand
    -frag_duration: int  # Fragment duration in microseconds
    -frag_size: int  # Max fragment size in bytes
    -min_frag_duration: int  # Minimum fragment duration in microseconds
]

export extern "ffmpeg -f mov" [
    -movflags: ff-movflags  # MOV muxer flags (e.g. +faststart)
    -brand: string  # Major QuickTime brand
    -frag_duration: int  # Fragment duration in microseconds
]

export extern "ffmpeg -f ipod" [
    -movflags: ff-movflags  # iPod/M4A muxer flags
]

export extern "ffmpeg -f hls" [
    -hls_time: float  # Target segment duration in seconds
    -hls_init_time: float  # Initial segment duration in seconds
    -hls_list_size: int  # Max playlist entries (0 = keep all)
    -hls_playlist_type: string@[vod event]  # HLS playlist mutability type
    -hls_segment_type: string@[mpegts fmp4]  # Segment container format
    -hls_segment_filename: string  # Segment file pattern (e.g. seg%03d.ts)
    -hls_fmp4_init_filename: string  # fMP4 initialization segment name
    -hls_flags: ff-hls-flags  # HLS muxer flags
    -hls_base_url: string  # Base URL prepended to each segment entry
    -master_pl_name: string  # Emit master playlist with this filename
    -var_stream_map: string  # Variant stream grouping map
    -hls_key_info_file: path  # AES-128 key info file
]

export extern "ffmpeg -f segment" [
    -segment_time: string  # Target segment duration
    -segment_format: string@ff-muxers.format  # Segment container format
    -segment_list: path  # Write playlist/list file
    -segment_list_type: string@[flat csv ext ffconcat m3u8]  # Segment list format
    -reset_timestamps: int@[0 1]  # Reset timestamps at start of each segment
    -segment_times: list<string>  # Explicit split timestamps
    -segment_wrap: int  # Wrap segment index after N
]

export extern "ffmpeg -f dash" [
    -seg_duration: float  # Segment duration in seconds
    -window_size: int  # Number of segments kept in manifest
    -extra_window_size: int  # Segments kept on disk outside manifest
    -use_template: int@[0 1]  # Use SegmentTemplate instead of SegmentList
    -use_timeline: int@[0 1]  # Use SegmentTimeline inside SegmentTemplate
    -init_seg_name: string  # Initialization segment filename template
    -media_seg_name: string  # Media segment filename template
    -adaptation_sets: string  # Adaptation set assignment string
    -remove_at_exit: int@[0 1]  # Delete all segments when stopping
]

@example "Combine numbered images (`frame_1.jpg`, `frame_2.jpg`, etc.) into a video or GIF" "ffmpeg -f image2 -i <path_to_frame__d_jpg> <video_mpg_video_gif>"
export extern "ffmpeg -f image2" [
    -pattern_type: string@[sequence glob none]  # Input filename pattern mode
    -start_number: int  # First sequence index
    -update: int@[0 1]  # Continually overwrite single output image
    -strftime: int@[0 1]  # Expand strftime tokens in output filename
    -loop: int@[0 1]  # Loop over input image sequence
]

export extern "ffmpeg -f concat" [
    -safe: int@[0 1]  # 0 allows arbitrary file paths in list
    -auto_convert: int@[0 1]  # Automatically convert bitstream packet format
]

export extern "ffmpeg -f gif" [
    -loop: int  # Loop count (0 = infinite, -1 = no loop)
    -final_delay: int  # Delay after last frame in centiseconds
]

export extern "ffmpeg -f matroska" [
    -cluster_size_limit: int  # Max cluster size in bytes
    -cluster_time_limit: int  # Max cluster duration in milliseconds
    -reserve_index_space: int  # Bytes reserved at start for Cues index
    -default_mode: string@[infer infer_no_subs passthrough]  # How default track flag is written
]

export extern "ffmpeg -f webm" [
    -cluster_size_limit: int  # Max cluster size in bytes
    -cluster_time_limit: int  # Max cluster duration in milliseconds
    -dash: int@[0 1]  # Emit WebM DASH compliant stream
]

export extern "ffmpeg -f mpegts" [
    -mpegts_service_id: int  # MPEG-TS service_id
    -mpegts_pmt_start_pid: int  # First PID for PMT tables
    -mpegts_start_pid: int  # First PID for elementary streams
    -mpegts_flags: string@[resend_headers latm pat_pmt_at_frames system_b initial_discontinuity nit]  # MPEG-TS muxer flags
    -muxrate: ff-bitrate  # Constant transport stream muxrate
]

export extern "ffmpeg -f flv" [
    -flvflags: string@[aac_seq_header_detect no_sequence_end no_metadata no_duration_filesize ext_header]  # FLV muxer flags
]

export extern "ffmpeg -f v4l2" [
    -input_format: string@ff-pix-fmts.fmt  # V4L2 pixel or compressed format
    -video_size: ff-size  # Capture resolution
    -list_formats: string@[all raw compressed]  # Print supported V4L2 formats and exit
    -standard: string  # Video standard (NTSC, PAL, ...)
]

export extern "ffmpeg -f avfoundation" [
    -list_devices: string@["true" "false"]  # List macOS AVFoundation devices and exit
    -video_device_index: int  # Video capture device index
    -audio_device_index: int  # Audio capture device index
    -video_size: ff-size  # Capture resolution
    -pixel_format: string@ff-pix-fmts.fmt  # Capture pixel format
    -capture_cursor: int@[0 1]  # Include mouse cursor
    -capture_mouse_clicks: int@[0 1]  # Highlight mouse clicks
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
