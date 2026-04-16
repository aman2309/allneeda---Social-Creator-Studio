#!/bin/bash
# Bash script to download Figma assets
# Usage: ./scripts/download_figma_assets.sh <asset_url> <output_path> <asset_name>

ASSET_URL=$1
OUTPUT_PATH=$2
ASSET_NAME=$3

# Check if asset already exists
if [ -f "$OUTPUT_PATH" ]; then
    echo "Asset already exists: $OUTPUT_PATH - Skipping download"
    exit 0
fi

# Create directory if it doesn't exist
mkdir -p "$(dirname "$OUTPUT_PATH")"

# Download asset
echo "Downloading $ASSET_NAME..."
curl -L "$ASSET_URL" -o "$OUTPUT_PATH"

if [ $? -eq 0 ]; then
    echo "Successfully downloaded: $OUTPUT_PATH"
else
    echo "Error downloading asset"
    exit 1
fi

