#!/bin/bash

# Generate placeholder PWA icons using ImageMagick
# Run: chmod +x generate_icons.sh && ./generate_icons.sh

# Check if ImageMagick is installed
if ! command -v convert &> /dev/null; then
    echo "ImageMagick not found. Installing..."
    sudo apt-get update && sudo apt-get install -y imagemagick
fi

# Create a simple icon with gradient background
convert -size 512x512 \
    -define gradient:angle=135 \
    gradient:'#667eea'-'#764ba2' \
    -gravity center \
    -pointsize 200 \
    -font "DejaVu-Sans-Bold" \
    -fill white \
    -annotate +0+0 "TH" \
    public/icon-512.png

# Create 192x192 version
convert public/icon-512.png -resize 192x192 public/icon-192.png

# Create favicon
convert public/icon-192.png -resize 32x32 public/icon.png

echo "✅ Icons generated:"
echo "  - public/icon-512.png (512x512)"
echo "  - public/icon-192.png (192x192)"
echo "  - public/icon.png (32x32 favicon)"
echo ""
echo "Note: Replace these with your actual logo/icon for production!"
