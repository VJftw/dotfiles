#!/usr/bin/env nu

mkdir 1080p

# Find all .mp4 files case-insensitively
let files = (ls | where type == file and name =~ '(?i)\.mp4$' | get name)

if ($files | is-empty) {
    print "No .mp4 files found in the current directory."
    exit 0
}

let total = ($files | length)

$files | enumerate | each { |item|
    let current = ($item.index + 1)
    let file = $item.item
    let out_file = ($"1080p/($file | path basename)")

    # Skip if the output file already exists
    if ($out_file | path exists) {
        print $"[($current)/($total)] Skipping \(already exists\): ($file)"
        return
    }

    print $"[($current)/($total)] Encoding: ($file) -> ($out_file)"

    (
        ffmpeg
        -hide_banner
        -loglevel error
        -stats
        -hwaccel vaapi
        -hwaccel_device /dev/dri/renderD128
        -hwaccel_output_format vaapi
        -i $file
        -map_metadata 0
        -vf "scale_vaapi=w=-2:h=1080"
        -c:v hevc_vaapi
        -qp 25
        -c:a copy
        $out_file
    )
}

print $"Batch complete! Processed ($total) total files."
