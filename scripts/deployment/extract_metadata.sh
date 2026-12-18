#!/bin/bash

set -e

ZIP_FILE="$1"
OUTPUT_DIR="$2"

if [ -z "$ZIP_FILE" ] || [ -z "$OUTPUT_DIR" ]; then
    echo "Usage: ./scripts/deployment/extract_metadata.sh <zip-file> <output-directory>"
    exit 1
fi

if [ ! -f "$ZIP_FILE" ]; then
    echo "Error: ZIP file not found."
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

unzip -o "$ZIP_FILE" -d "$OUTPUT_DIR"

if [ ! -f "$OUTPUT_DIR/package.xml" ]; then
    echo "Warning: package.xml not found at extraction root."
    echo "Inspect the extracted folder before deployment."
    exit 1
fi

echo "Metadata extraction completed."
