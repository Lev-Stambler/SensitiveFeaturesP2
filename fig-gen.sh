#!/bin/bash

while true; do
    inotifywait -e modify "fig-general.typ"
    # Loop over all matching files
    for file in fig-*.typ; do
	# Check if the file exists
	if [[ -f "$file" ]]; then
	    # Compile the Typst file to SVG
	    typst compile "$file" -f svg
	fi
    done
done
