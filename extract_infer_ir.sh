#!/bin/bash
# extract_infer_ir.sh
# Demonstrates extracting Infer's Textual IR (SIL) from a C file

if [ -z "$1" ]; then
    echo "Usage: ./extract_infer_ir.sh <source_file.c>"
    exit 1
fi

SOURCE_FILE="$1"

# We assume 'infer' is installed and in your PATH.
# If compiling infer locally, replace 'infer' with '/path/to/infer/bin/infer'

# Run infer with the --dump-textual flag
infer capture --dump-textual -- clang -c "$SOURCE_FILE"

# Infer places the generated textual IR (.sil file) alongside the source file.
# We look for it to confirm.
OUTPUT_FILE="${SOURCE_FILE%.*}.sil"

if [ -f "$OUTPUT_FILE" ]; then
    echo "Textual IR successfully extracted to $OUTPUT_FILE"
else
    echo "Failed to extract IR. Ensure Infer is built and correctly installed."
fi
