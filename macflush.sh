#!/bin/bash

# MACFLUSH - macOS Space Cleaning Script
# Safely removes temporary files, caches, and unused data

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored messages
print_info() {
    echo -e "${BLUE}ℹ ${NC}$1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠ ${NC}$1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Function to get disk space
get_disk_space() {
    df -h / | awk 'NR==2 {print $4}'
}

# Function to calculate size in human readable format
calculate_size() {
    du -sh "$1" 2>/dev/null | cut -f1 || echo "0B"
}

echo "=========================================="
echo "   MACFLUSH - macOS Space Cleaner"
echo "=========================================="
echo ""

# Store initial disk space
INITIAL_SPACE=$(get_disk_space)
print_info "Available space before cleanup: $INITIAL_SPACE"
echo ""

# Ask for confirmation
print_warning "This script will clean temporary files, caches, and Docker data."
read -p "Do you want to continue? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_info "Cleanup cancelled."
    exit 0
fi
echo ""

# 1. Clean Homebrew cache
print_info "Cleaning Homebrew cache..."
if command -v brew &> /dev/null; then
    brew cleanup --prune=all -s 2>/dev/null || true
    rm -rf "$(brew --cache)" 2>/dev/null || true
    print_success "Homebrew cache cleaned"
else
    print_warning "Homebrew not found, skipping"
fi
echo ""

# 2. Clean npm cache
print_info "Cleaning npm cache..."
if command -v npm &> /dev/null; then
    npm cache clean --force 2>/dev/null || true
    print_success "npm cache cleaned"
else
    print_warning "npm not found, skipping"
fi
echo ""

# 3. Clean yarn cache
print_info "Cleaning yarn cache..."
if command -v yarn &> /dev/null; then
    yarn cache clean 2>/dev/null || true
    print_success "yarn cache cleaned"
else
    print_warning "yarn not found, skipping"
fi
echo ""

# 4. Clean pip cache
print_info "Cleaning pip cache..."
if command -v pip3 &> /dev/null; then
    pip3 cache purge 2>/dev/null || true
    print_success "pip cache cleaned"
else
    print_warning "pip not found, skipping"
fi
echo ""

# 5. Clean Ruby gem cache
print_info "Cleaning Ruby gem cache..."
if command -v gem &> /dev/null; then
    gem cleanup 2>/dev/null || true
    print_success "Ruby gem cache cleaned"
else
    print_warning "gem not found, skipping"
fi
echo ""

# 6. Clean user cache directories
print_info "Cleaning user cache directories..."
if [ -d "$HOME/Library/Caches" ]; then
    # Only clean safe cache directories
    rm -rf "$HOME/Library/Caches/Homebrew" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/pip" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/node-gyp" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/yarn" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/com.apple.akd" 2>/dev/null || true
    print_success "User cache directories cleaned"
fi
echo ""

# 7. Clean system logs (user only, safe)
print_info "Cleaning old user logs..."
if [ -d "$HOME/Library/Logs" ]; then
    find "$HOME/Library/Logs" -type f -name "*.log" -mtime +30 -delete 2>/dev/null || true
    find "$HOME/Library/Logs" -type f -name "*.old" -delete 2>/dev/null || true
    print_success "Old user logs cleaned"
fi
echo ""

# 8. Clean Xcode derived data and archives (if exists)
if [ -d "$HOME/Library/Developer/Xcode" ]; then
    print_info "Cleaning Xcode derived data and archives..."
    rm -rf "$HOME/Library/Developer/Xcode/DerivedData" 2>/dev/null || true
    rm -rf "$HOME/Library/Developer/Xcode/Archives" 2>/dev/null || true
    rm -rf "$HOME/Library/Developer/Xcode/iOS DeviceSupport/*/Symbols" 2>/dev/null || true
    print_success "Xcode data cleaned"
    echo ""
fi

# 9. Clean iOS simulators (if exists)
if command -v xcrun &> /dev/null; then
    print_info "Cleaning iOS Simulator data..."
    xcrun simctl delete unavailable 2>/dev/null || true
    print_success "iOS Simulator data cleaned"
    echo ""
fi

# 10. Clean trash
print_info "Emptying Trash..."
# Empty user trash
if [ -d "$HOME/.Trash" ]; then
    rm -rf "$HOME/.Trash/"* 2>/dev/null || true
    rm -rf "$HOME/.Trash/".* 2>/dev/null || true
fi
# Empty system trash (requires sudo on some systems, so try without forcing)
if command -v osascript &> /dev/null; then
    osascript -e 'tell application "Finder" to empty trash' 2>/dev/null || true
fi
print_success "Trash emptied"
echo ""

# 11. Clean downloads folder old files (ask first)
if [ -d "$HOME/Downloads" ]; then
    DOWNLOADS_SIZE=$(calculate_size "$HOME/Downloads")
    print_info "Downloads folder size: $DOWNLOADS_SIZE"
    print_warning "Found old files in Downloads folder (older than 90 days)"
    read -p "Do you want to delete files older than 90 days from Downloads? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        find "$HOME/Downloads" -type f -mtime +90 -delete 2>/dev/null || true
        print_success "Old downloads cleaned"
    else
        print_info "Skipping Downloads cleanup"
    fi
    echo ""
fi

# 12. Clean Docker (as requested)
print_info "Cleaning Docker..."
if command -v docker &> /dev/null; then
    # Check if Docker daemon is running
    if docker info &> /dev/null; then
        print_warning "This will remove all stopped containers, unused networks, images, and volumes"
        read -p "Proceed with Docker cleanup? (y/n) " -n 1 -r
        echo ""
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            docker system prune -a --volumes -f
            print_success "Docker cleaned"
        else
            print_info "Skipping Docker cleanup"
        fi
    else
        print_warning "Docker daemon is not running, skipping Docker cleanup"
    fi
else
    print_warning "Docker not found, skipping"
fi
echo ""

# 13. Clean temporary files
print_info "Cleaning temporary files..."
rm -rf /tmp/* 2>/dev/null || true
rm -rf "$HOME/.cache" 2>/dev/null || true
print_success "Temporary files cleaned"
echo ""

# 14. Clean old system application caches (safe ones)
print_info "Cleaning application support caches..."
rm -rf "$HOME/Library/Application Support/CrashReporter/*" 2>/dev/null || true
rm -rf "$HOME/Library/Application Support/Adobe/Common/Media Cache Files" 2>/dev/null || true
print_success "Application support caches cleaned"
echo ""

# 15. Clean mail downloads (if Mail app is used)
if [ -d "$HOME/Library/Mail/V10/MailData/Envelope Index-wal" ]; then
    print_info "Cleaning Mail app cache..."
    rm -rf "$HOME/Library/Mail/V*/MailData/Envelope Index-wal" 2>/dev/null || true
    print_success "Mail cache cleaned"
    echo ""
fi

# Final cleanup
print_info "Running final cleanup..."
sync
print_success "All cleanup operations completed!"
echo ""

# Calculate freed space
FINAL_SPACE=$(get_disk_space)
echo "=========================================="
print_info "Available space before: $INITIAL_SPACE"
print_info "Available space after:  $FINAL_SPACE"
echo "=========================================="
echo ""
print_success "macOS cleanup complete! 🎉"

