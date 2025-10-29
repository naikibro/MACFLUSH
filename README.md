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
- npm cache
- yarn cache
- pip cache
- Ruby gem cache

### System Caches

- User cache directories (safe ones only)
- Application support caches
- Old log files (30+ days)

### Development Tools

- Xcode derived data and archives
- iOS Simulator unavailable devices
- Mail app cache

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

## Safety Features

- ✅ Asks for confirmation before cleaning
- ✅ Asks specifically before Docker cleanup
- ✅ Asks before deleting old downloads
- ✅ Only removes cache and temporary files
- ✅ Never touches user documents or important system files
- ✅ Skips operations if tools aren't installed

## Requirements

- macOS (tested on modern versions)
- Bash shell
- Optional: Docker, Homebrew, npm, yarn, pip, Xcode (only used if installed)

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
