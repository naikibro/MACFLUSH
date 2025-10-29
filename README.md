# MACFLUSH 🧹

A comprehensive and safe bash script to free up disk space on macOS.

## Features

✅ **Safe Operations** - Only removes temporary files, caches, and truly unused data  
✅ **Docker Cleanup** - Runs `docker system prune -a --volumes` to clean Docker  
✅ **Interactive** - Asks for confirmation before potentially destructive operations  
✅ **Comprehensive** - Cleans multiple sources of disk usage  
✅ **Informative** - Shows before/after disk space usage

## What It Cleans

### Package Manager Caches

- Homebrew cache and old versions
- npm cache (local and global)
- yarn cache
- pip cache
- Ruby gem cache
- CocoaPods cache
- Terraform plugin cache (`.terraform.d`)
- Expo cache (`.expo`) - React Native
- Gradle cache (`.gradle`) - Android builds
- Android AVD cache (`.android`) - Emulator images
- Maven repository (`.m2`) - Java dependencies

### Library Folder (Comprehensive Cleanup) 🆕

**Caches:**

- Browser caches (Safari, Chrome, Firefox, Edge, Brave)
- Development tool caches (node-gyp, CocoaPods, Swift Package Manager)
- System caches (Font Registry, iCloud Helper, CloudKit)
- QuickLook thumbnails
- **Containers & Group Containers** (app sandboxed data):
  - Caches and temporary files
  - Saved Application States
  - Old logs (30+ days)
  - Downloads (optional, asks first)
  - WebKit storage (optional, asks first)

**Optional (asks for confirmation):**

- iOS device backups (can be GB of data!)
- Browser data (LocalStorage, Service Workers - logs you out)
- Mail downloads and attachments
- Old downloads (90+ days)

**Safe Auto-Cleanup:**

- Saved Application States (recreated automatically)
- Spotlight index cache (rebuilds automatically)
- Mail envelope cache

### Development Tools

- Xcode derived data and archives
- iOS Simulator unavailable devices and caches
- CoreSimulator caches

### Docker

- Stopped containers
- Unused networks
- All images
- Unused volumes

### Other

- Trash/Bin
- Temporary files
- Old downloads (90+ days, with confirmation)

## Usage

Simply run the script:

```bash
./macflush.sh
```

Or from anywhere:

```bash
/Users/naiki/TOOLS/MACFLUSH/macflush.sh
```

### Add to PATH (Optional)

To run `macflush.sh` from anywhere, add this to your `~/.zshrc`:

```bash
export PATH="$PATH:/Users/naiki/TOOLS/MACFLUSH"
```

Then you can just run:

```bash
macflush.sh
```

## Potential Space Savings

Depending on your system, you can typically free up:

| Category               | Typical Savings  |
| ---------------------- | ---------------- |
| **Containers folder**  | **10GB - 100GB** |
| Browser caches         | 500MB - 5GB      |
| iOS backups            | 5GB - 50GB+      |
| Xcode/Developer data   | 10GB - 100GB+    |
| Docker                 | 5GB - 50GB+      |
| Android AVD images     | 2GB - 30GB       |
| Mail attachments       | 1GB - 20GB       |
| Package manager caches | 1GB - 10GB       |
| Terraform plugins      | 500MB - 5GB      |
| Expo cache             | 500MB - 3GB      |
| Gradle cache           | 1GB - 10GB       |
| Maven repository       | 1GB - 20GB       |
| System caches          | 500MB - 5GB      |
| QuickLook thumbnails   | 100MB - 2GB      |

**Total potential savings: 30GB - 400GB+** depending on your usage patterns!

## Safety Features

- ✅ Asks for confirmation before cleaning
- ✅ Asks specifically before Docker cleanup
- ✅ Asks before deleting old downloads
- ✅ Asks before cleaning browser data (logs you out of sites)
- ✅ Asks before deleting iOS device backups
- ✅ Asks before cleaning Mail attachments
- ✅ Asks before cleaning Container downloads and storage
- ✅ Asks before cleaning Terraform, Expo, Gradle, Android AVD, Maven caches
- ✅ Shows size of data before cleaning large caches
- ✅ Only removes cache and temporary files
- ✅ Never touches user documents or important system files
- ✅ Skips operations if tools aren't installed

## Requirements

- macOS (tested on modern versions)
- Bash shell
- Optional: Docker, Homebrew, npm, yarn, pip, Xcode, Terraform, Expo, Gradle, Android SDK, Maven (only used if installed)

## What It Does NOT Delete

- User documents
- Application data
- System files
- Current/active logs
- Recent downloads (< 90 days)
- Running Docker containers

## Example Output

```
==========================================
   MACFLUSH - macOS Space Cleaner
==========================================

ℹ Available space before cleanup: 45.2Gi

⚠ This script will clean temporary files, caches, and Docker data.
Do you want to continue? (y/n) y

ℹ Cleaning Homebrew cache...
✓ Homebrew cache cleaned

ℹ Cleaning npm cache...
✓ npm cache cleaned

...

==========================================
ℹ Available space before: 45.2Gi
ℹ Available space after:  52.8Gi
==========================================

✓ macOS cleanup complete! 🎉
```

## License

Free to use and modify as needed.
