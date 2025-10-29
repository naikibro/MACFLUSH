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

# 6. Clean user cache directories (comprehensive)
print_info "Cleaning user cache directories..."
if [ -d "$HOME/Library/Caches" ]; then
    CACHE_SIZE_BEFORE=$(calculate_size "$HOME/Library/Caches")
    print_info "Current cache size: $CACHE_SIZE_BEFORE"
    
    # Development tool caches
    rm -rf "$HOME/Library/Caches/Homebrew" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/pip" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/node-gyp" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/yarn" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/CocoaPods" 2>/dev/null || true
    
    # Browser caches (safe to delete)
    rm -rf "$HOME/Library/Caches/Google/Chrome/Default/Cache" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/Google/Chrome/Default/Code Cache" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/com.apple.Safari" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/Firefox/Profiles/*/cache2" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/Brave-Browser" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/Microsoft Edge" 2>/dev/null || true
    
    # System and app caches
    rm -rf "$HOME/Library/Caches/com.apple.akd" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/com.apple.bird" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/com.apple.iCloudHelper" 2>/dev/null || true
    rm -rf "$HOME/Library/Caches/cloudkit" 2>/dev/null || true
    
    # Font cache
    rm -rf "$HOME/Library/Caches/com.apple.FontRegistry" 2>/dev/null || true
    
    print_success "User cache directories cleaned"
fi
echo ""

# 6a. Clean Browser data (optional, ask first)
print_warning "Browser cache cleanup can free significant space"
read -p "Clean ALL browser caches completely? This will log you out of websites. (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_info "Cleaning comprehensive browser data..."
    # Safari
    rm -rf "$HOME/Library/Safari/LocalStorage" 2>/dev/null || true
    rm -rf "$HOME/Library/Safari/Databases" 2>/dev/null || true
    # Chrome
    rm -rf "$HOME/Library/Application Support/Google/Chrome/Default/Service Worker" 2>/dev/null || true
    rm -rf "$HOME/Library/Application Support/Google/Chrome/Default/Storage" 2>/dev/null || true
    # Firefox
    rm -rf "$HOME/Library/Application Support/Firefox/Profiles/*/storage" 2>/dev/null || true
    print_success "Browser data cleaned"
else
    print_info "Skipping browser data cleanup"
fi
echo ""

# 6b. Clean iOS device backups
if [ -d "$HOME/Library/Application Support/MobileSync/Backup" ]; then
    BACKUP_SIZE=$(calculate_size "$HOME/Library/Application Support/MobileSync/Backup")
    print_info "iOS device backups size: $BACKUP_SIZE"
    print_warning "Found iOS device backups"
    read -p "Delete old iOS device backups? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$HOME/Library/Application Support/MobileSync/Backup/"* 2>/dev/null || true
        print_success "iOS backups cleaned"
    else
        print_info "Skipping iOS backups"
    fi
    echo ""
fi

# 6c. Clean Saved Application States (safe, will be recreated)
print_info "Cleaning saved application states..."
if [ -d "$HOME/Library/Saved Application State" ]; then
    STATES_SIZE=$(calculate_size "$HOME/Library/Saved Application State")
    print_info "Saved states size: $STATES_SIZE"
    rm -rf "$HOME/Library/Saved Application State/"* 2>/dev/null || true
    print_success "Saved application states cleaned"
fi
echo ""

# 6d. Clean Containers folder (comprehensive)
if [ -d "$HOME/Library/Containers" ]; then
    print_info "Checking Containers folder..."
    CONTAINERS_SIZE=$(calculate_size "$HOME/Library/Containers")
    print_info "Containers folder size: $CONTAINERS_SIZE"
    
    # Clean caches within all containers
    print_info "Cleaning container caches..."
    find "$HOME/Library/Containers" -type d -name "Caches" -exec rm -rf {} + 2>/dev/null || true
    find "$HOME/Library/Containers" -type d -name "*.cache" -exec rm -rf {} + 2>/dev/null || true
    
    # Clean saved application states within containers
    find "$HOME/Library/Containers" -type d -name "Saved Application State" -exec rm -rf {} + 2>/dev/null || true
    
    # Clean temporary files
    find "$HOME/Library/Containers" -type d -name "Temporary Items" -exec rm -rf {} + 2>/dev/null || true
    find "$HOME/Library/Containers" -type d -path "*/Data/tmp" -exec rm -rf {} + 2>/dev/null || true
    
    # Clean logs within containers
    find "$HOME/Library/Containers" -type d -name "Logs" -exec find {} -type f -name "*.log" -mtime +30 -delete \; 2>/dev/null || true
    
    print_success "Container caches cleaned"
    
    # Offer more aggressive cleanup
    print_warning "Containers can hold app data, downloads, and preferences"
    read -p "Clean container downloads and temporary storage? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        find "$HOME/Library/Containers" -type d -name "Downloads" -exec rm -rf {} + 2>/dev/null || true
        find "$HOME/Library/Containers" -type d -name "WebKit" -exec find {} -type d -name "LocalStorage" -exec rm -rf {} + \; 2>/dev/null || true
        find "$HOME/Library/Containers" -type d -name "WebKit" -exec find {} -type d -name "Databases" -exec rm -rf {} + \; 2>/dev/null || true
        print_success "Container downloads and storage cleaned"
    else
        print_info "Skipping container downloads cleanup"
    fi
    echo ""
fi

# 6d2. Clean Group Containers
if [ -d "$HOME/Library/Group Containers" ]; then
    print_info "Checking Group Containers..."
    GROUP_CONTAINERS_SIZE=$(calculate_size "$HOME/Library/Group Containers")
    print_info "Group Containers size: $GROUP_CONTAINERS_SIZE"
    
    # Clean caches within group containers
    find "$HOME/Library/Group Containers" -type d -name "Caches" -exec rm -rf {} + 2>/dev/null || true
    find "$HOME/Library/Group Containers" -type d -name "*.cache" -exec rm -rf {} + 2>/dev/null || true
    find "$HOME/Library/Group Containers" -type d -name "Logs" -exec find {} -type f -name "*.log" -mtime +30 -delete \; 2>/dev/null || true
    
    print_success "Group Container caches cleaned"
    echo ""
fi

# 6e. Clean CloudStorage cache
if [ -d "$HOME/Library/Application Support/CloudDocs" ]; then
    print_info "Cleaning iCloud cache..."
    find "$HOME/Library/Application Support/CloudDocs" -type f -name ".*.icloud" 2>/dev/null | wc -l | xargs -I {} echo "Found {} iCloud placeholder files"
    print_success "iCloud cache checked"
    echo ""
fi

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

# 11a. Clean Mail downloads and attachments
if [ -d "$HOME/Library/Mail" ]; then
    print_info "Checking Mail app data..."
    MAIL_SIZE=$(calculate_size "$HOME/Library/Mail")
    print_info "Mail data size: $MAIL_SIZE"
    print_warning "Found Mail app data (includes downloads and attachments)"
    read -p "Clean Mail downloads and message attachments? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$HOME/Library/Mail Downloads" 2>/dev/null || true
        find "$HOME/Library/Mail" -type f -name "*.emlxpart" -delete 2>/dev/null || true
        print_success "Mail downloads cleaned"
    else
        print_info "Skipping Mail cleanup"
    fi
    echo ""
fi

# 11b. Clean QuickLook thumbnails
if [ -d "$HOME/Library/Caches/com.apple.QuickLook.thumbnailcache" ]; then
    print_info "Cleaning QuickLook thumbnails..."
    QUICKLOOK_SIZE=$(calculate_size "$HOME/Library/Caches/com.apple.QuickLook.thumbnailcache")
    print_info "QuickLook cache size: $QUICKLOOK_SIZE"
    rm -rf "$HOME/Library/Caches/com.apple.QuickLook.thumbnailcache" 2>/dev/null || true
    print_success "QuickLook cache cleaned"
    echo ""
fi

# 11c. Clean Spotlight index cache (safe, will be rebuilt)
print_info "Cleaning Spotlight cache..."
if [ -d "$HOME/Library/Metadata/CoreSpotlight" ]; then
    rm -rf "$HOME/Library/Metadata/CoreSpotlight/index.spotlightV3" 2>/dev/null || true
    print_success "Spotlight cache cleaned"
fi
echo ""

# 11d. Clean more developer caches
if [ -d "$HOME/Library/Developer" ]; then
    print_info "Cleaning additional developer data..."
    # CocoaPods
    if [ -d "$HOME/.cocoapods" ]; then
        COCOAPODS_SIZE=$(calculate_size "$HOME/.cocoapods")
        print_info "CocoaPods cache size: $COCOAPODS_SIZE"
        rm -rf "$HOME/.cocoapods/repos/master" 2>/dev/null || true
    fi
    # Swift Package Manager
    if [ -d "$HOME/Library/Caches/org.swift.swiftpm" ]; then
        rm -rf "$HOME/Library/Caches/org.swift.swiftpm" 2>/dev/null || true
    fi
    # CoreSimulator caches
    if [ -d "$HOME/Library/Developer/CoreSimulator/Caches" ]; then
        SIMULATOR_CACHE_SIZE=$(calculate_size "$HOME/Library/Developer/CoreSimulator/Caches")
        print_info "Simulator cache size: $SIMULATOR_CACHE_SIZE"
        rm -rf "$HOME/Library/Developer/CoreSimulator/Caches" 2>/dev/null || true
    fi
    print_success "Developer caches cleaned"
    echo ""
fi

# 11e. Clean npm/node related caches in home directory
if [ -d "$HOME/.npm" ]; then
    print_info "Cleaning npm global cache..."
    NPM_SIZE=$(calculate_size "$HOME/.npm")
    print_info "npm cache size: $NPM_SIZE"
    rm -rf "$HOME/.npm/_cacache" 2>/dev/null || true
    print_success "npm global cache cleaned"
    echo ""
fi

# 11f. Clean Terraform plugin cache
if [ -d "$HOME/.terraform.d/plugin-cache" ]; then
    print_info "Checking Terraform plugin cache..."
    TERRAFORM_SIZE=$(calculate_size "$HOME/.terraform.d/plugin-cache")
    print_info "Terraform cache size: $TERRAFORM_SIZE"
    print_warning "Found Terraform plugin cache (providers will be re-downloaded when needed)"
    read -p "Clean Terraform plugin cache? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$HOME/.terraform.d/plugin-cache" 2>/dev/null || true
        print_success "Terraform cache cleaned"
    else
        print_info "Skipping Terraform cache"
    fi
    echo ""
fi

# 11g. Clean Expo cache
if [ -d "$HOME/.expo" ]; then
    print_info "Checking Expo cache..."
    EXPO_SIZE=$(calculate_size "$HOME/.expo")
    print_info "Expo cache size: $EXPO_SIZE"
    print_warning "Found Expo (React Native) cache"
    read -p "Clean Expo cache? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$HOME/.expo/android-localhost-cache" 2>/dev/null || true
        rm -rf "$HOME/.expo/ios-simulator-logs" 2>/dev/null || true
        rm -rf "$HOME/.expo/packager-info" 2>/dev/null || true
        rm -rf "$HOME/.expo/xdl-state" 2>/dev/null || true
        rm -rf "$HOME/.expo/web-cache" 2>/dev/null || true
        print_success "Expo cache cleaned"
    else
        print_info "Skipping Expo cache"
    fi
    echo ""
fi

# 11h. Clean Gradle cache (Android builds)
if [ -d "$HOME/.gradle/caches" ]; then
    print_info "Checking Gradle cache..."
    GRADLE_SIZE=$(calculate_size "$HOME/.gradle/caches")
    print_info "Gradle cache size: $GRADLE_SIZE"
    print_warning "Found Gradle cache (used for Android builds)"
    read -p "Clean Gradle cache? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$HOME/.gradle/caches" 2>/dev/null || true
        rm -rf "$HOME/.gradle/daemon" 2>/dev/null || true
        print_success "Gradle cache cleaned"
    else
        print_info "Skipping Gradle cache"
    fi
    echo ""
fi

# 11h2. Clean Android AVD and cache
if [ -d "$HOME/.android" ]; then
    print_info "Checking Android SDK data..."
    ANDROID_SIZE=$(calculate_size "$HOME/.android")
    print_info "Android folder size: $ANDROID_SIZE"
    
    # Clean AVD cache (safe)
    if [ -d "$HOME/.android/avd" ]; then
        AVD_SIZE=$(calculate_size "$HOME/.android/avd")
        print_info "Android AVD size: $AVD_SIZE"
        print_warning "Found Android Virtual Devices (emulator images can be very large)"
        read -p "Clean Android AVD cache files? (keeps AVD configs, removes .img cache) (y/n) " -n 1 -r
        echo ""
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            find "$HOME/.android/avd" -type f -name "*.img.qcow2" -delete 2>/dev/null || true
            find "$HOME/.android/avd" -type f -name "cache.img" -delete 2>/dev/null || true
            find "$HOME/.android/avd" -type f -name "userdata-qemu.img.qcow2" -delete 2>/dev/null || true
            rm -rf "$HOME/.android/avd/.lock" 2>/dev/null || true
            print_success "Android AVD cache cleaned"
        else
            print_info "Skipping Android AVD cache"
        fi
    fi
    
    # Clean build cache
    if [ -d "$HOME/.android/build-cache" ]; then
        BUILD_CACHE_SIZE=$(calculate_size "$HOME/.android/build-cache")
        print_info "Android build cache size: $BUILD_CACHE_SIZE"
        rm -rf "$HOME/.android/build-cache" 2>/dev/null || true
        print_success "Android build cache cleaned"
    fi
    
    # Clean cache directory
    if [ -d "$HOME/.android/cache" ]; then
        rm -rf "$HOME/.android/cache" 2>/dev/null || true
        print_success "Android cache cleaned"
    fi
    
    echo ""
fi

# 11i. Clean Maven cache
if [ -d "$HOME/.m2/repository" ]; then
    print_info "Checking Maven repository cache..."
    MAVEN_SIZE=$(calculate_size "$HOME/.m2/repository")
    print_info "Maven cache size: $MAVEN_SIZE"
    print_warning "Found Maven repository (Java dependencies)"
    read -p "Clean Maven cache? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$HOME/.m2/repository" 2>/dev/null || true
        print_success "Maven cache cleaned"
    else
        print_info "Skipping Maven cache"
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

# 15. Clean Mail envelope cache
if [ -d "$HOME/Library/Mail" ]; then
    rm -rf "$HOME/Library/Mail/V*/MailData/Envelope Index-wal" 2>/dev/null || true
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

