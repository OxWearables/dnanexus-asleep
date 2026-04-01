#!/bin/bash

set -euo pipefail

retry() {
    local max_retries=3 attempt=1 delay=5
    while (( attempt <= max_retries )); do
        if "$@"; then return 0; fi
        echo "WARN: attempt $attempt/$max_retries failed, retrying in ${delay}s..." >&2
        sleep $delay
        attempt=$((attempt + 1))
        delay=$((delay * 2))
    done
    echo "FAILED after $max_retries attempts: $*" >&2
    return 1
}

main() {

    echo Input file ID: "$input_file"

    local_input_file=$(retry dx describe "$input_file" --name)
    echo Input file name: "$local_input_file"

    retry dx download "$input_file" -o "$local_input_file" -f

    cmd=(get_sleep "$local_input_file" --pytorch_device cpu --remove_intermediate_files
         --min_wear "$min_wear" --time_shift "$time_shift")
    if [ "$report_light_and_temp" = "true" ]; then
        cmd+=(--report_light_and_temp)
    fi

    echo "Running: ${cmd[*]}"
    "${cmd[@]}"

    mkdir -p ~/out/outputs/
    mv outputs ~/out/outputs/
    dx-upload-all-outputs

}
