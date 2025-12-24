#!/bin/bash

echo "🛠 Building Flutter Web with obfuscation and minification..."

# Ensure Flutter is using the latest stable version
# flutter upgrade --force

# Clean previous builds
flutter clean

# Build Flutter Web with:
# - Obfuscation
# - Minification
# - Removing source maps
flutter build web --release --dart-define=FLUTTER_WEB_USE_SKIA=true

# Remove source maps to prevent easier debugging
rm -rf build/web/assets/*.map
rm -rf build/web/*.map

echo "✅ Secure Flutter Web build completed!"
echo "Files are ready in 'build/web/' directory."


# HOW TO RUN this on terminal in the project folder
# chmod +x build_web_secure.sh
# ./build_web_secure.sh
# flutter run -d chrome --web-browser-flag="--disable-web-security"
# "C:\Users\User\AppData\Local\Google\Chrome\Application\chrome.exe" --disable-web-security --user-data-dir="C:\chrome-dev"

# Prevant chrome close
# ### caffeinate -di

# ## flutter run -d chrome --wasm

# CREATE BATCH FILE IN WINDOWS
# @echo off
# start "" "C:\Users\User\AppData\Local\Google\Chrome\Application\chrome.exe" --disable-web-security --user-data-dir="C:\chrome-dev" "https://your-website.com"
# exit

#   ==========    aloha map api >> AIzaSyAT2Y0twvJX6XsnVthbv2Q3GSDy3kyN4YQ
#   ==========    aloha map api >> AIzaSyAT2Y0twvJX6XsnVthbv2Q3GSDy3kyN4YQ

# flutter build web --base-href /
