#!/bin/bash

join_videos() {
    local input_dir="$1"
    local output="$2"
    local safe_mode="$3"
    local list_file="/tmp/concat_list.txt"

    rm -f "$list_file"

    for f in "$input_dir"/*.mp4; do
        echo "file '$f'" >> "$list_file"
    done

    if [[ "$safe_mode" == true ]]; then
        log "INFO" "Safe mode enabled (re-encode)"

        ffmpeg -f concat -safe 0 -i "$list_file" \
            -fflags +genpts \
            -c:v libx264 -preset fast -crf 18 \
            -c:a aac -b:a 192k \
            "$output"
    else
        log "INFO" "Fast mode (stream copy)"

        ffmpeg -f concat -safe 0 -i "$list_file" \
            -c copy \
            "$output"
    fi
}
