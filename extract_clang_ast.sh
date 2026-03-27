#!/bin/bash
# extract_clang_ast.sh
# Demonstrates extracting the Clang AST to JSON format

if [ -z "$1" ]; then
    echo "Usage: ./extract_clang_ast.sh <source_file.c>"
    exit 1
fi

SOURCE_FILE="$1"
# Run Clang and dump the AST to JSON format.
# We redirect output to a file with the .ast.json extension
OUTPUT_FILE="${SOURCE_FILE}.ast.json"

clang -Xclang -ast-dump=json -c "$SOURCE_FILE" > "$OUTPUT_FILE"

echo "AST successfully extracted to $OUTPUT_FILE"
