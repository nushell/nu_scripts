# Completions for FFmpeg, in the completion language.
#
#   ffmpeg [global options] {[input options] -i input}... {[output options] output}...
#
# The command line is read as ffmpeg reads it: global options anywhere, then input groups
# (`ff-input`: per-input options ending in `-i FILE`), then output groups (`ff-output`:
# per-output options ending in the output file). Options apply to the file that follows them.
#
# Names come from the local ffmpeg (`-encoders`, `-decoders`, `-muxers`, `-demuxers`,
# `-filters`, `-pix_fmts`, `-bsfs`, `-protocols`, ...), read once per session. Every provider
# yields an empty table when ffmpeg is missing or fails.
#
# What the structure buys:
# - `-c:v ⌶ out.webm` offers the video encoders a WebM file can hold: the output's extension
#   (right of the cursor too) joins `ff-codecs` by `ext`, the glued stream specifier by `stream`.
#   `-c:a libopus out.⌶` offers only the extensions that hold Opus audio.
# - `-map 1:⌶` offers the streams of the second input, read with ffprobe from the `-i` files.
# - `-vf`/`-af`/`-filter_complex` read a filtergraph: labels, filter names (video filters for
#   `-vf`, audio filters for `-af`) and each filter's own options (`scale=⌶` → `w`, `h`, ...).
# - `-f mp4 -⌶` opens the mp4 muxer's options (`-movflags`), `-f hls` the HLS options, and so on.
#
# Load with `use ffmpeg-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# The table after a `---`/`------` rule in one of ffmpeg's listings, as lines.
def ff-listing [what: string]: nothing -> list<string> {
    let run = (^ffmpeg -hide_banner $what | complete)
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
# hold. `copy` (stream copy, no re-encoding) fits every extension and stream type.
@refresh once
def ff-codecs []: nothing -> table<codec: string, stream: string, ext: string, description: string> {
    let encoders = ff-encoders
    let copies = $ff_containers | select ext stream | uniq
        | insert codec copy | insert description "Copy the stream without re-encoding"
    let held = $ff_containers | each {|c|
        $encoders
        | where stream == $c.stream and ($c.family == "*" or family == $c.family)
        | each {|e| {codec: $e.codec, stream: $e.stream, ext: $c.ext, description: $e.description} }
    } | flatten
    $copies | append $held
}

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
    try { ^ffmpeg -hide_banner -bsfs | complete | get stdout | lines | skip 1 | str trim | where $it != "" | wrap bsf } catch { [] }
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
    [[method description]; [auto "Pick a method automatically"] [none "Decode in software"]]
    | append ($found | each {|m| {method: $m, description: "Hardware decoding"} })
}

# The streams of the input files (`-i`), read with ffprobe: input index, stream type, index
# among that input's streams of that type, and a `0:v:0`-style link for filtergraphs.
@refresh 30sec
def ff-streams [i: list<string> = []]: nothing -> table<file: int, kind: string, index: int, link: string, description: string> {
    $i | enumerate | each {|input|
        if not ($input.item | path exists) { return [] }
        let probe = (^ffprobe -v quiet -of json -show_streams $input.item | complete)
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
const ff_stream_types = [
    [value description];
    [v "video streams"] [a "audio streams"] [s "subtitle streams"] [d "data streams"]
    [t "attachments"] [V "video streams that are not attached pictures"]
]

# Metadata specifiers for `-metadata:<spec>`: global, per stream, chapter, program.
const ff_metadata_specs = [
    [value description];
    [g "global (the default)"] [s "per stream (s:a:0 is the first audio stream)"] [c "per chapter (c:0)"] [p "per program (p:0)"]
]

const ff_metadata_keys = [
    [value description];
    [title "Title"] [artist "Artist"] [album "Album"] [album_artist "Album artist"] [composer "Composer"]
    [date "Release date"] [year "Year"] [genre "Genre"] [track "Track number (n or n/total)"] [disc "Disc number"]
    [comment "Comment"] [description "Description"] [copyright "Copyright"] [language "Language (ISO 639-2, e.g. eng)"]
    [encoder "Encoder"] [handler_name "Stream handler name"] [creation_time "Creation time (ISO 8601)"] [rotate "Rotation in degrees"]
]

const ff_log_levels = [
    [value description];
    [quiet "Show nothing"] [panic "Only unrecoverable errors"] [fatal "Only fatal errors"] [error "All errors"]
    [warning "Warnings and errors"] [info "Informative messages (default)"] [verbose "More informative messages"]
    [debug "Debugging information"] [trace "Everything"]
]

const ff_sizes = [
    [value description];
    [sqcif 128x96] [qcif 176x144] [cif 352x288] [4cif 704x576] [qqvga 160x120] [qvga 320x240] [vga 640x480]
    [svga 800x600] [xga 1024x768] [sxga 1280x1024] [uxga 1600x1200] [wxga 1366x768] [hd480 852x480]
    [hd720 1280x720] [hd1080 1920x1080] [2k 2048x1080] [2kflat 1998x1080] [2kscope 2048x858]
    [4k 4096x2160] [4kflat 3996x2160] [4kscope 4096x1716] [uhd2160 3840x2160] [uhd4320 7680x4320]
    [ntsc 720x480] [pal 720x576] [film 352x240]
]

const ff_rates = [
    [value description];
    [ntsc "30000/1001"] [pal "25/1"] [film "24/1"] [ntsc-film "24000/1001"] [qntsc "30000/1001"] [qpal "25/1"]
    [24 "24 fps"] [25 "25 fps"] [30 "30 fps"] [50 "50 fps"] [60 "60 fps"] [23.976 "24000/1001"] [29.97 "30000/1001"] [59.94 "60000/1001"]
]

# Encoder presets of x264/x265, SVT-AV1 (0-13), NVENC (p1-p7) and VideoToolbox-free encoders.
const ff_presets = [
    [value description];
    [ultrafast "x264/x265: fastest, largest"] [superfast "x264/x265"] [veryfast "x264/x265"] [faster "x264/x265"]
    [fast "x264/x265"] [medium "x264/x265: default"] [slow "x264/x265"] [slower "x264/x265"]
    [veryslow "x264/x265"] [placebo "x264/x265: slowest"]
    [p1 "NVENC: fastest"] [p2 "NVENC"] [p3 "NVENC"] [p4 "NVENC: default"] [p5 "NVENC"] [p6 "NVENC"] [p7 "NVENC: slowest"]
    [0 "SVT-AV1: slowest"] [4 "SVT-AV1"] [6 "SVT-AV1"] [8 "SVT-AV1"] [10 "SVT-AV1: default"] [12 "SVT-AV1"] [13 "SVT-AV1: fastest"]
]

const ff_tunes = [
    [value description];
    [film "x264: high-quality film"] [animation "x264: cartoons"] [grain "x264/x265: preserve grain"]
    [stillimage "x264: slideshows"] [fastdecode "x264/x265"] [zerolatency "x264/x265: streaming"]
    [psnr "x264/x265"] [ssim "x264/x265"] [animation "x265"] [hq "NVENC: high quality"] [ll "NVENC: low latency"]
    [ull "NVENC: ultra low latency"] [lossless "NVENC"]
]

const ff_profiles = [
    [value description];
    [baseline "H.264"] [main "H.264/HEVC"] [high "H.264"] [high10 "H.264 10-bit"] [high422 "H.264 4:2:2"]
    [high444 "H.264 4:4:4"] [main10 "HEVC 10-bit"] [main444-8 "HEVC 4:4:4"] [mainstillpicture "HEVC"]
    [aac_low "AAC-LC"] [aac_he "HE-AAC"] [aac_he_v2 "HE-AAC v2"]
    [0 "ProRes Proxy / VP9 profile 0"] [1 "ProRes LT / VP9 profile 1"] [2 "ProRes 422 / VP9 profile 2"]
    [3 "ProRes 422 HQ / VP9 profile 3"] [4 "ProRes 4444"] [5 "ProRes 4444 XQ"]
]

const ff_dispositions = [
    [value description];
    [default "Play this stream by default"] [0 "Clear all dispositions"] [forced "Forced subtitles"] [dub "Dubbed"]
    [original "Original language"] [comment "Commentary"] [lyrics "Lyrics"] [karaoke "Karaoke"]
    [hearing_impaired "For the hearing impaired"] [visual_impaired "For the visually impaired"]
    [captions "Captions"] [descriptions "Descriptions"] [attached_pic "Cover art"] [metadata "Metadata"]
]

const ff_movflags = [
    [value description];
    [faststart "Move the index (moov) to the start, for progressive download"]
    [frag_keyframe "Start a fragment at each video keyframe"] [empty_moov "Write an initial moov with no samples"]
    [default_base_moof "Omit base data offset in tfhd"] [separate_moof "Write a moof per track"]
    [frag_custom "Flush fragments on demand"] [omit_tfhd_offset "Omit base data offset in tfhd"]
    [negative_cts_offsets "Use negative CTS offsets"] [isml "Smooth Streaming"] [cmaf "CMAF compatible"]
    [use_metadata_tags "Write arbitrary metadata as mdta tags"] [write_colr "Write colr atom"]
]

const ff_hls_flags = [
    [value description];
    [delete_segments "Delete segments no longer in the playlist"] [append_list "Append to an existing playlist"]
    [omit_endlist "Do not write #EXT-X-ENDLIST"] [split_by_time "Split at -hls_time even off keyframes"]
    [independent_segments "Every segment starts with a keyframe"] [program_date_time "Write #EXT-X-PROGRAM-DATE-TIME"]
    [single_file "All segments in one file"] [temp_file "Write segments to a temporary file first"]
    [round_durations "Round segment durations"] [discont_start "Start with #EXT-X-DISCONTINUITY"]
]

# --- Value types ----------------------------------------------------------------------------------

# A frame size: `1280x720` or an abbreviation (`hd720`).
type ff-size = [width: int@none "x" height: int@none] | [string@$ff_sizes]

# A frame rate: `30`, `30000/1001` or an abbreviation (`ntsc`).
type ff-rate = [num: int@none ("/" den: int@none)?] | [string@$ff_rates]

# `-map`: an input's streams (`0`, `0:v`, `1:a:0`, `-0:s` to exclude, a trailing `?` to make
# it optional), or a filtergraph's output label (`[out]`).
type ff-map = [
    ("-")? file: int@ff-streams.file
    (":" kind: string@ff-streams.kind (":" index: int@ff-streams.index)?)? ("?")?
] | ["[" link: string@ff-labels.link "]"]

# `-metadata key=value`.
type ff-metadata = [(key: string@$ff_metadata_keys | name: string@none) "=" text]

# A filtergraph (`-filter_complex`): chains separated by `;`, each `[in]filter,filter[out]`.
type ff-filtergraph = [ff-filterchain (";" ff-filterchain)*]
type ff-filterchain = [
    ("[" link: string@ff-streams.link "]")* ff-filter ("," ff-filter)* ("[" label: string@none "]")*
]
# One filter: `name`, `name@id`, `name=a:b`, `name=w=1280:h=-1`.
type ff-filter = [filter: string@ff-filters.filter ("@" id: string@none)? ("=" ff-filter-args)?]
# A filter's arguments: positional or `option=value`, separated by `:`. The options are the
# filter's own (`ffmpeg -h filter=NAME`).
type ff-filter-args = [ff-filter-arg (":" ff-filter-arg)*]
type ff-filter-arg = [(option: string@ff-filter-options.option "=")? text]

# A simple video filtergraph (`-vf`): video filters, separated by `,`.
type ff-video-filters = [ff-video-filter ("," ff-video-filter)*]
type ff-video-filter = [filter: string@ff-filters.filter(kind: video) ("@" id: string@none)? ("=" ff-filter-args)?]
# A simple audio filtergraph (`-af`): audio filters, separated by `,`.
type ff-audio-filters = [ff-audio-filter ("," ff-audio-filter)*]
type ff-audio-filter = [filter: string@ff-filters.filter(kind: audio) ("@" id: string@none)? ("=" ff-filter-args)?]

# `-movflags +faststart+frag_keyframe`.
type ff-movflags = [("+" | "-")? flag: string@$ff_movflags (("+" | "-") flag: string@$ff_movflags)*]
# `-hls_flags delete_segments+append_list`.
type ff-hls-flags = [("+" | "-")? flag: string@$ff_hls_flags (("+" | "-") flag: string@$ff_hls_flags)*]

# --- Inputs ---------------------------------------------------------------------------------------

# Options of an image-sequence input (`-f image2 -i frame%04d.png`).
extern "ff-input -f image2" [
    -framerate: ff-rate  # Frame rate of the sequence
    -pattern_type: string@[sequence glob none]  # How the file name is a pattern
    -start_number: int@none  # First number of the sequence
    -loop: string@["0" "1"]  # Loop over the images
]
# Options of a concat-list input (`-f concat -i list.txt`).
extern "ff-input -f concat" [
    -safe: string@["0" "1"]  # 0 allows absolute and unsafe paths in the list
    -auto_convert: string@["0" "1"]  # Convert packet data to keep streams continuous
]
# Options of a macOS capture device (`-f avfoundation -i "0:0"`).
extern "ff-input -f avfoundation" [
    -list_devices: string@["true" "false"]  # List the capture devices and exit
    -framerate: ff-rate  # Capture frame rate
    -video_size: ff-size  # Capture frame size
    -pixel_format: string@ff-pix-fmts.fmt  # Capture pixel format
    -capture_cursor: string@["0" "1"]  # Capture the mouse cursor
    -capture_mouse_clicks: string@["0" "1"]  # Show mouse clicks
]
# Options of a Linux capture device (`-f v4l2 -i /dev/video0`).
extern "ff-input -f v4l2" [
    -framerate: ff-rate  # Capture frame rate
    -video_size: ff-size  # Capture frame size
    -input_format: string@ff-pix-fmts.fmt  # Capture pixel or compressed format
    -list_formats: string@[all raw compressed]  # List the formats and exit
]

# One input: its options, then `-i` and the file or URL.
type ff-input = [
    (
        -f: string@ff-demuxers.format  # Force the input format
        | "-c:<stream: string@$ff_stream_types>": string@ff-decoders.codec  # Decoder for these streams
        | -c: string@ff-decoders.codec  # Decoder for every stream
        | -ss: string@none  # Seek to this position before reading
        | -sseof: string@none  # Seek relative to the end (negative)
        | -t: string@none  # Read only this duration
        | -to: string@none  # Stop reading at this position
        | -itsoffset: string@none  # Offset the input's timestamps
        | -itsscale: string@none  # Scale the input's timestamps
        | -re  # Read at the native frame rate (live streaming)
        | -readrate: string@none  # Read at this multiple of the native rate
        | -stream_loop: int@none  # Loop the input this many times (-1: forever)
        | -r: ff-rate  # Force the input frame rate
        | -framerate: ff-rate  # Frame rate of a sequence or device
        | -s: ff-size  # Frame size of raw video
        | -pix_fmt: string@ff-pix-fmts.fmt  # Pixel format of raw video
        | -ar: string@["8000" "11025" "16000" "22050" "32000" "44100" "48000" "88200" "96000"]  # Sample rate of raw audio
        | -ac: int@none  # Channel count of raw audio
        | -hwaccel: string@ff-hwaccels.method  # Hardware decoding
        | -hwaccel_device: string@none  # Device for hardware decoding
        | -hwaccel_output_format: string@ff-pix-fmts.fmt  # Pixel format of hardware-decoded frames
        | -thread_queue_size: int@none  # Packets queued from this input
        | -probesize: int@none  # Bytes to probe for stream information
        | -analyzeduration: int@none  # Microseconds to analyze for stream information
        | -fflags: string@none  # Format flags (+genpts, +igndts, ...)
        | -protocol_whitelist: list<string@ff-protocols.protocol>  # Protocols the input may use
        | -noaccurate_seek  # Seek to the keyframe only
        | -discard: string@[none default noref bidir nokey all]  # Frames to discard while demuxing
        | -display_rotation: string@none  # Rotate the video by this many degrees
    )*
    -i: path  # The input file, URL or device
]

# --- Outputs --------------------------------------------------------------------------------------

# Options of the MP4/MOV muxer.
extern "ff-output -f mp4" [
    -movflags: ff-movflags  # Muxer flags, e.g. +faststart
    -brand: string@none  # Major brand of the file
    -frag_duration: int@none  # Fragment duration in microseconds
]
extern "ff-output -f mov" [
    -movflags: ff-movflags  # Muxer flags, e.g. +faststart
]
extern "ff-output -f ipod" [
    -movflags: ff-movflags  # Muxer flags, e.g. +faststart
]
# Options of the HLS muxer (`-f hls out.m3u8`).
extern "ff-output -f hls" [
    -hls_time: string@none  # Target segment duration in seconds
    -hls_list_size: int@none  # Playlist entries kept (0: all)
    -hls_playlist_type: string@[vod event]  # Playlist type
    -hls_segment_type: string@[mpegts fmp4]  # Segment container
    -hls_segment_filename: string@none  # Segment file name pattern (seg%03d.ts)
    -hls_flags: ff-hls-flags  # Flags, e.g. delete_segments+append_list
    -hls_base_url: string@none  # URL prefix for the segments
    -master_pl_name: string@none  # Write a master playlist of this name
    -hls_key_info_file: path  # Encryption key info file
]
# Options of the segment muxer (`-f segment out%03d.mp4`).
extern "ff-output -f segment" [
    -segment_time: string@none  # Segment duration
    -segment_format: string@ff-muxers.format  # Container of the segments
    -segment_list: path  # Write a list of the segments
    -segment_list_type: string@[flat csv ext ffconcat m3u8]  # Format of the segment list
    -reset_timestamps: string@["0" "1"]  # Start each segment's timestamps at 0
    -segment_times: list<string@none>  # Split at these times
]
# Options of the DASH muxer (`-f dash out.mpd`).
extern "ff-output -f dash" [
    -seg_duration: string@none  # Segment duration in seconds
    -window_size: int@none  # Segments kept in the manifest
    -use_template: string@["0" "1"]  # Use SegmentTemplate
    -use_timeline: string@["0" "1"]  # Use SegmentTimeline
    -adaptation_sets: string@none  # Adaptation sets, e.g. "id=0,streams=v id=1,streams=a"
]
# Options of the image muxer (`-f image2 frame%04d.png`).
extern "ff-output -f image2" [
    -update: string@["0" "1"]  # Overwrite one image instead of numbering
    -start_number: int@none  # First number of the sequence
    -strftime: string@["0" "1"]  # Expand strftime patterns in the name
]
# Options of the GIF muxer.
extern "ff-output -f gif" [
    -loop: int@none  # Loop count (0: forever, -1: no loop)
    -final_delay: int@none  # Delay after the last frame (centiseconds)
]
# Options of the Matroska/WebM muxer.
extern "ff-output -f matroska" [
    -cluster_size_limit: int@none  # Cluster size limit in bytes
    -cluster_time_limit: int@none  # Cluster time limit in milliseconds
    -reserve_index_space: int@none  # Reserve space for the index at the start
]
extern "ff-output -f webm" [
    -cluster_size_limit: int@none  # Cluster size limit in bytes
    -cluster_time_limit: int@none  # Cluster time limit in milliseconds
    -dash: string@["0" "1"]  # Write a WebM DASH stream
]
# Options of the MPEG-TS muxer.
extern "ff-output -f mpegts" [
    -mpegts_service_id: int@none  # Service ID
    -mpegts_flags: string@[resend_headers latm pat_pmt_at_frames system_b initial_discontinuity]  # Muxer flags
    -muxrate: string@none  # Constant mux rate
]

# One output: its options, then the output file (its extension picks the container and so the
# codecs `-c:v`/`-c:a` offer), `-` for standard output, or a URL.
type ff-output = [
    (
        -f: string@ff-muxers.format  # Force the output format
        | "-c:<stream: string@$ff_stream_types>": string@ff-codecs.codec  # Encoder for these streams (copy: no re-encoding)
        | -c: string@ff-codecs.codec  # Encoder for every stream (copy: no re-encoding)
        | -vcodec: string@ff-codecs.codec(stream: v)  # Video encoder (same as -c:v)
        | -acodec: string@ff-codecs.codec(stream: a)  # Audio encoder (same as -c:a)
        | -scodec: string@ff-codecs.codec(stream: s)  # Subtitle encoder (same as -c:s)
        | -map: ff-map  # Take these input streams (repeatable)
        | -map_metadata: string@none  # Copy metadata from this input (-1: none)
        | -map_chapters: int@none  # Copy chapters from this input (-1: none)
        | "-b:<stream: string@$ff_stream_types>": string@none  # Bitrate of these streams (e.g. 2M, 128k)
        | -b: string@none  # Bitrate of every stream
        | -vb: string@none  # Video bitrate (same as -b:v)
        | -ab: string@none  # Audio bitrate (same as -b:a)
        | "-q:<stream: string@$ff_stream_types>": string@none  # Fixed quality (VBR) of these streams
        | -q: string@none  # Fixed quality (VBR)
        | -crf: int@none  # Constant rate factor (x264/x265: 0-51, lower is better)
        | -qp: int@none  # Constant quantizer
        | -preset: string@$ff_presets  # Encoder speed/quality preset
        | -tune: string@$ff_tunes  # Encoder tuning
        | "-profile:<stream: string@$ff_stream_types>": string@$ff_profiles  # Encoder profile of these streams
        | -level: string@none  # Encoder level (4.1, 5.1, ...)
        | -maxrate: string@none  # Maximum bitrate
        | -minrate: string@none  # Minimum bitrate
        | -bufsize: string@none  # Rate-control buffer size
        | -g: int@none  # Keyframe interval (GOP size)
        | -bf: int@none  # B-frames between reference frames
        | -pass: string@["1" "2" "3"]  # Pass of a two-pass encode
        | -passlogfile: path  # Prefix of the two-pass log file
        | "-filter:<stream: string@$ff_stream_types>": ff-filtergraph  # Filtergraph for these streams
        | -vf: ff-video-filters  # Video filters (same as -filter:v)
        | -af: ff-audio-filters  # Audio filters (same as -filter:a)
        | -filter_script: path  # Read the filtergraph from a file
        | "-bsf:<stream: string@$ff_stream_types>": list<string@ff-bsfs.bsf>  # Bitstream filters for these streams
        | -metadata: ff-metadata  # Set global metadata, key=value
        | "-metadata:<spec: string@$ff_metadata_specs>": ff-metadata  # Set metadata of a stream, chapter or program
        | "-disposition:<stream: string@$ff_stream_types>": string@$ff_dispositions  # Stream disposition
        | "-tag:<stream: string@$ff_stream_types>": string@none  # Codec tag (FourCC), e.g. hvc1
        | "-frames:<stream: string@$ff_stream_types>": int@none  # Stop after this many frames
        | -frames: int@none  # Stop after this many frames
        | -vframes: int@none  # Stop after this many video frames
        | -aframes: int@none  # Stop after this many audio frames
        | -ss: string@none  # Start writing at this position (decodes up to it)
        | -t: string@none  # Write only this duration
        | -to: string@none  # Stop writing at this position
        | -fs: string@none  # Stop at this file size in bytes
        | -shortest  # Stop when the shortest stream ends
        | -vn  # No video
        | -an  # No audio
        | -sn  # No subtitles
        | -dn  # No data streams
        | -r: ff-rate  # Output frame rate
        | -fpsmax: ff-rate  # Maximum frame rate
        | -fps_mode: string@[passthrough cfr vfr drop auto]  # Frame rate (sync) mode
        | -s: ff-size  # Frame size
        | -aspect: string@["4:3" "16:9" "1.3333" "1.7777" "2.35"]  # Display aspect ratio
        | -pix_fmt: string@ff-pix-fmts.fmt  # Pixel format
        | -ar: string@["8000" "11025" "16000" "22050" "32000" "44100" "48000" "88200" "96000"]  # Audio sample rate
        | -ac: int@none  # Audio channel count
        | -ch_layout: string@ff-layouts.layout  # Audio channel layout
        | -sample_fmt: string@ff-sample-fmts.fmt  # Audio sample format
        | -vol: int@none  # Audio volume (256 is normal)
        | -threads: int@none  # Encoder threads (0: automatic)
        | -strict: string@[very strict normal unofficial experimental "-2"]  # How strictly to follow the standards
        | -timecode: string@none  # Initial timecode, hh:mm:ss[:;.]ff
        | -x264-params: string@none  # libx264 options, key=value:key=value
        | -x265-params: string@none  # libx265 options, key=value:key=value
        | -svtav1-params: string@none  # SVT-AV1 options, key=value:key=value
    )*
    out: [(text "." ext: string@ff-codecs.ext | "-" | protocol: string@ff-protocols.protocol "://" text)]  # The output file, - or URL
]

# --- ffmpeg ---------------------------------------------------------------------------------------

# Convert, filter and stream audio and video.
export extern ffmpeg [
    ...inputs: ff-input  # The inputs, each with its options
    ...outputs: ff-output  # The outputs, each with its options
    -hide_banner  # Do not print the banner
    (-y | -n)?  # Overwrite output files / never overwrite them
    (-loglevel: string@$ff_log_levels | -v: string@$ff_log_levels)?  # Logging level (append +repeat+level as needed)
    -report  # Write a report file
    (-stats | -nostats)*  # Print (or not) the encoding progress
    -stats_period: string@none  # Seconds between progress updates
    -progress: string@none  # Write machine-readable progress to this URL
    -nostdin  # Do not read the keyboard
    -benchmark  # Show timings at the end
    -benchmark_all  # Show timings at each step
    (-filter_complex: ff-filtergraph | -lavfi: ff-filtergraph | -filter_complex_script: path)?  # Complex filtergraph (several inputs or outputs)
    -filter_threads: int@none  # Threads for simple filtergraphs
    -filter_complex_threads: int@none  # Threads for complex filtergraphs
    -copyts  # Keep the input timestamps
    -start_at_zero  # With -copyts, shift timestamps to start at 0
    -xerror  # Stop on the first error
    -max_error_rate: string@none  # Fraction of decoding errors that fails (0.0-1.0)
    -abort_on: string@[empty_output empty_output_stream]  # Abort on these conditions
    -dump  # Dump each input packet to stderr
    -hex  # With -dump, dump the payload too
    -debug_ts  # Print timestamp information
    -init_hw_device: string@none  # Initialize a hardware device, type[=name][:device]
    -filter_hw_device: string@none  # Hardware device for filters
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

# Print information about this ffmpeg instead of converting.
export extern ffmpeg [
    -hide_banner  # Do not print the banner
    (
        -version  # Show the version
        | -h: ff-help-topic  # Show help: long, full, or encoder=NAME, filter=NAME, ...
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
