# Mendeley Desktop 1.19.8 - Linux x86_64

[![License](https://img.shields.io/badge/license-Proprietary-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Linux%20x86__64-orange.svg)](https://www.mendeley.com/download-desktop/)
[![Version](https://img.shields.io/badge/version-1.19.8-green.svg)](https://www.mendeley.com/release-notes/)

Mendeley Desktop is a reference manager and academic social network designed to help researchers organize their research, collaborate with others online, and discover the latest research.

## Table of Contents

- [About Mendeley Desktop](#about-mendeley-desktop)
- [Features](#features)
- [System Requirements](#system-requirements)
- [Installation](#installation)
- [The Install Script](#the-install-script)
- [Usage](#usage)
- [Package Structure](#package-structure)
- [GTK Theme Fix](#gtk-theme-fix)
- [Uninstallation](#uninstallation)
- [Troubleshooting](#troubleshooting)
- [Privacy & License](#privacy--license)
- [Support](#support)

## About Mendeley Desktop

Mendeley Desktop is a software for managing and sharing research papers, creating citations, and bibliographies. It allows researchers to:

- Automatically generate citations and bibliographies
- Read, annotate, and highlight PDFs
- Collaborate with other researchers online
- Discover relevant papers based on your research
- Organize your research into collections and groups

This package contains version 1.19.8 for Linux x86_64 architecture.

## Features

### Core Features
- **PDF Management**: Organize, read, and annotate PDF documents
- **Citation Generation**: Automatic citation and bibliography creation in 1000+ styles
- **Collaboration**: Share references and documents with colleagues
- **Research Discovery**: Get personalized article recommendations
- **Cross-Platform Sync**: Access your library from any device
- **Web Importer**: Import papers directly from browser
- **Note Taking**: Add notes and highlights to documents
- **Full-Text Search**: Search across your entire library
- **Word Processor Integration**: Plugins for Microsoft Word, LibreOffice, and OpenOffice.org

### Citation Styles Included
- APA (American Psychological Association)
- MLA (Modern Language Association)
- Chicago (Author-Date and Note-Bibliography)
- Harvard
- IEEE (Institute of Electrical and Electronics Engineers)
- Vancouver
- Nature
- American Medical Association (AMA)
- American Sociological Association (ASA)
- American Political Science Association (APSA)
- Modern Humanities Research Association (MHRA)
- National Library of Medicine (NLM)

### Localization
Support for 50+ languages including:
- English (US, GB)
- Spanish (ES, MX, CL)
- French (FR, CA)
- German (DE, AT, CH)
- Portuguese (PT, BR)
- Chinese (CN, TW)
- Japanese
- Korean
- Arabic
- Russian
- And many more...

## System Requirements

### Minimum Requirements
- **Operating System**: Linux (tested on Ubuntu, Fedora, Debian, Arch Linux)
- **Architecture**: x86_64 (64-bit)
- **Memory**: 1GB RAM minimum, 2GB recommended
- **Disk Space**: 200MB for application, additional space for your library

### Dependencies
The following dependencies are included in the package:
- Qt 4.x libraries (included in `lib/qt/`)
- OpenSSL libraries (included in `lib/ssl/`)
- libpng12 (included in `lib/`)

### Optional Dependencies
- `gconf2` or `gsettings`: For mendeley:// URL scheme handler
- `wmctrl`: For window management features in the launcher
- LibreOffice or OpenOffice.org: For citation plugin

## Installation

### Quick Install

Extract the tarball and run the install script:

```bash
# Extract the archive
tar -xzf mendeleydesktop-1.19.8-linux-x86_64.tar.gz

# Navigate to the extracted directory
cd mendeleydesktop-1.19.8-linux-x86_64

# Run the install script (requires sudo)
sudo bash bin/install-mendeley-link-handler.sh bin/mendeleydesktop
```

### Manual Installation

If you prefer to install Mendeley without the script:

```bash
# Create installation directory
sudo mkdir -p /opt/mendeley

# Copy all files
sudo cp -r * /opt/mendeley/

# Make the binary executable
sudo chmod +x /opt/mendeley/bin/mendeleydesktop
sudo chmod +x /opt/mendeley/lib/mendeleydesktop/libexec/mendeleydesktop.x86_64

# Create a desktop entry
cat > ~/.local/share/applications/mendeleydesktop.desktop <<EOF
[Desktop Entry]
Name=Mendeley Desktop
GenericName=Research Paper Manager
Comment=Manage and share research papers
Exec=/opt/mendeley/bin/mendeleydesktop %f
Icon=mendeleydesktop
Terminal=false
Type=Application
Categories=Education;Literature;Qt;
EOF

# Update desktop database
update-desktop-database ~/.local/share/applications
```

### Running Without Installation

You can run Mendeley directly from the extracted directory:

```bash
cd mendeleydesktop-1.19.8-linux-x86_64
./bin/mendeleydesktop
```

## The Install Script

The `bin/install-mendeley-link-handler.sh` script provides automated installation with several enhancements:

### Script Overview

The script performs the following operations:

1. **System Check**: Verifies `gconftool-2` availability for URL scheme handling
2. **Directory Creation**: Creates `/opt/mendeley` installation directory
3. **File Installation**: Copies Mendeley files to the installation location
4. **Permission Setup**: Sets proper execute permissions on binaries
5. **GTK Theme Configuration**: Applies theme fixes for better appearance
6. **Launcher Creation**: Generates a custom launcher script
7. **Desktop Entry**: Creates the .desktop file for application menu
8. **URL Handler**: Registers the `mendeley://` URL scheme

### Script Options

```bash
# Install Mendeley (default)
bin/install-mendeley-link-handler.sh <path-to-binary>

# Uninstall Mendeley and cleanup
bin/install-mendeley-link-handler.sh -u
```

### Enhanced Features

#### GTK Theme Fix
The script includes a sophisticated GTK theme workaround that:

- Forces Mendeley to use a light theme (default: WhiteSur-Light)
- Creates theme symlinks in Mendeley's installation directory
- Falls back to Adwaita if the preferred theme is not found
- Uses `GTK_DATA_PREFIX` environment variable to isolate Mendeley's theme

**Supported Theme Locations:**
- `/usr/share/themes/` (system-wide)
- `/usr/local/share/themes/` (local system)
- `~/.themes/` (user themes)

#### Custom Launcher Script
The installer creates `/opt/mendeley/mendeley-desktop-launcher` which:

```bash
#!/bin/bash
cd /opt/mendeley

# Force Mendeley to use GTK themes from its own directory
export GTK_DATA_PREFIX=/opt/mendeley

# Fix Qt/Window manager issues
export QT_AUTO_SCREEN_SCALE_FACTOR=0
export QT_QPA_PLATFORM=xcb
export LD_LIBRARY_PATH=/opt/mendeley/lib:$LD_LIBRARY_PATH

# Launch Mendeley
/opt/mendeley/bin/mendeleydesktop --log-to-stderr "$@" &

# Window management to prevent visibility issues
if command -v wmctrl &> /dev/null; then
    MENDELEY_WINDOW=$(wmctrl -l | grep -i "mendeley" | head -n 1 | cut -d' ' -f1)
    if [ -n "$MENDELEY_WINDOW" ]; then
        wmctrl -i -r "$MENDELEY_WINDOW" -b add,above
        sleep 1
        wmctrl -i -r "$MENDELEY_WINDOW" -b remove,above
    fi
fi

wait $MENDELEY_PID
```

**Environment Variables Explained:**
- `GTK_DATA_PREFIX`: Isolates Mendeley's GTK theme from system themes
- `QT_AUTO_SCREEN_SCALE_FACTOR=0`: Disables automatic screen scaling
- `QT_QPA_PLATFORM=xcb`: Forces X11 backend for better compatibility
- `LD_LIBRARY_PATH`: Ensures bundled libraries are used

### Installation Process Details

When you run the script:

1. **Pre-check** (lines 7-13):
   - Checks for `gconftool-2` for GNOME URL handler integration
   - Warns if missing but continues with installation

2. **Directory Setup** (lines 14-25):
   - Creates `~/.local/share/applications/` if needed
   - Creates `/opt/mendeley/` with sudo

3. **Uninstall Mode** (lines 27-55):
   - Removes desktop entry
   - Updates desktop database
   - Removes GNOME URL handler configuration
   - Optionally removes `/opt/mendeley/` directory

4. **Binary Verification** (lines 58-70):
   - Validates the provided binary path exists

5. **File Installation** (lines 72-87):
   - Copies all files from source to `/opt/mendeley/`
   - Sets execute permissions on binaries

6. **GTK Theme Configuration** (lines 89-141):
   - Creates theme directory structure
   - Detects current system GTK theme
   - Forces WhiteSur-Light theme for Mendeley
   - Creates symlinks to trick Mendeley into using the correct theme

7. **Launcher Creation** (lines 143-189):
   - Creates the custom launcher script with all fixes
   - Makes it executable

8. **Desktop Entry Creation** (lines 191-208):
   - Creates `.desktop` file with proper MIME types
   - Registers `mendeley://`, PDF, and BibTeX handlers

9. **GNOME Integration** (lines 212-214):
   - Registers URL handler with GNOME using `gconftool-2`

## Usage

### Starting Mendeley Desktop

**From Application Menu:**
- Look for "Mendeley Desktop" in your desktop environment's application menu

**From Command Line:**
```bash
# Using the installed launcher
/opt/mendeley/mendeley-desktop-launcher

# Direct execution
/opt/mendeley/bin/mendeleydesktop
```

**With Arguments:**
```bash
# Open specific PDF
/opt/mendeley/bin/mendeleydesktop /path/to/document.pdf

# Open with logging
/opt/mendeley/bin/mendeleydesktop --log-to-stderr
```

### Word Processor Plugin Installation

**LibreOffice/OpenOffice.org:**

1. Open Mendeley Desktop
2. Go to **Tools** → **Install LibreOffice Plugin**
3. The plugin will be automatically installed

Or manually:

```bash
# Copy the plugin to LibreOffice extension directory
libreoffice --accept="socket,host=localhost,port=2002;urp;" \
  /opt/mendeley/share/mendeleydesktop/openOfficePlugin/Mendeley-1.19.8.oxt
```

**Microsoft Word (via Wine):**

Mendeley can install the Word plugin through Wine, though this is experimental.

## Package Structure

```
mendeleydesktop-1.19.8-linux-x86_64/
├── bin/
│   ├── install-mendeley-link-handler.sh    # Installation script with GTK fixes
│   └── mendeleydesktop                     # Main executable
├── lib/
│   ├── cpp/                                # C++ standard library
│   ├── libMendeley.so*                     # Mendeley shared libraries
│   ├── libPDFNetC.so                      # PDF processing library
│   ├── libpng12.so.0                       # PNG library
│   ├── mendeleydesktop/                    # Mendeley-specific libraries
│   │   └── libexec/mendeleydesktop.x86_64  # Native executable
│   ├── qt/                                 # Qt 4.x libraries
│   └── ssl/                                # OpenSSL libraries
├── share/
│   ├── applications/                      # Desktop entry
│   │   └── mendeleydesktop.desktop
│   ├── doc/                                # Documentation
│   ├── icons/                              # Application icons (multiple sizes)
│   │   └── hicolor/.../mendeleydesktop.png
│   └── mendeleydesktop/                    # Application data
│       ├── citationStyles-1.0/             # Citation styles (CSL)
│       ├── citationLocales/                # Localization files
│       ├── citeproc-js/                    # JavaScript citation processor
│       ├── generated-svm-models/           # Machine learning models
│       ├── openOfficePlugin/               # LibreOffice/OpenOffice plugin
│       ├── webContent/                     # Web interface components
│       ├── word-lists/                     # Word lists for metadata extraction
│       └── ... (additional resources)
├── LICENSE                                  # License agreement
├── README                                   # Original README
└── INSTALL                                  # Installation notes
```

## GTK Theme Fix

### The Problem

Mendeley Desktop has known issues with dark GTK themes:
- Text becomes unreadable
- UI elements have poor contrast
- Window visibility problems when other applications take focus

### The Solution

The install script implements a multi-layered theme fix:

#### 1. Theme Isolation (GTK_DATA_PREFIX)
By setting `GTK_DATA_PREFIX=/opt/mendeley`, Mendeley is forced to look for themes in its own directory rather than system-wide theme directories.

#### 2. Theme Symlink Trick
The script creates a symlink that tricks Mendeley:
```
/opt/mendeley/share/themes/$CURRENT_GTK_THEME → /path/to/$MENDELEY_GTK_THEME
```

When Mendeley requests the current system theme (e.g., "WhiteSur-Dark"), it actually gets the light theme (e.g., "WhiteSur-Light") instead.

#### 3. Priority Theme Selection
```bash
MENDELEY_GTK_THEME="WhiteSur-Light"  # Default
```

The script searches for the theme in order:
1. `/usr/share/themes/WhiteSur-Light`
2. `/usr/local/share/themes/WhiteSur-Light`
3. `~/.themes/WhiteSur-Light`

If not found, it falls back to "Adwaita".

### Customizing the Theme

To use a different theme, edit the install script at line 106:

```bash
# Change this line in the script
MENDELEY_GTK_THEME="Your-Preferred-Light-Theme"
```

Then reinstall:

```bash
sudo bin/install-mendeley-link-handler.sh -u  # First uninstall
sudo bin/install-mendeley-link-handler.sh bin/mendeleydesktop
```

### Recommended Light Themes

- **Adwaita**: Default GNOME theme (always available)
- **WhiteSur-Light**: Modern, macOS-inspired design
- **Pop-Light**: Clean and simple (Pop!_OS)
- **Arc-Light**: Minimalist design
- **Yaru-Light**: Ubuntu's default light theme

## Uninstallation

### Using the Script

```bash
cd mendeleydesktop-1.19.8-linux-x86_64
sudo bash bin/install-mendeley-link-handler.sh -u
```

The script will:
1. Remove the desktop entry
2. Update the desktop database
3. Remove GNOME URL handler configuration
4. Ask if you want to remove the `/opt/mendeley` directory

### Manual Uninstallation

```bash
# Remove desktop entry
rm -f ~/.local/share/applications/mendeleydesktop.desktop
update-desktop-database ~/.local/share/applications

# Remove URL handler (if gconftool-2 is available)
gconftool-2 -u /desktop/gnome/url-handlers/mendeley

# Remove installation directory
sudo rm -rf /opt/mendeley
```

## Troubleshooting

### Mendeley won't start

**Check dependencies:**
```bash
ldd /opt/mendeley/bin/mendeleydesktop
```

**Run with verbose output:**
```bash
/opt/mendeley/bin/mendeleydesktop --log-to-stderr
```

### Theme issues persist

**Verify theme setup:**
```bash
ls -la /opt/mendeley/share/themes/
```

**Force a specific theme:**
```bash
GTK_THEME=Adwaita /opt/mendeley/bin/mendeleydesktop
```

### Plugin won't install

**LibreOffice:**
```bash
# Check LibreOffice version
libreoffice --version

# Manually install plugin
unopkg add /opt/mendeley/share/mendeleydesktop/openOfficePlugin/Mendeley-1.19.8.oxt
```

### URL scheme not working

**Verify installation:**
```bash
# Check desktop entry
cat ~/.local/share/applications/mendeleydesktop.desktop

# Check MIME associations
xdg-mime query default x-scheme-handler/mendeley
```

**Re-register handler:**
```bash
xdg-mime default mendeleydesktop.desktop x-scheme-handler/mendeley
update-desktop-database ~/.local/share/applications
```

### Window visibility issues

**Install wmctrl for window management:**
```bash
# Ubuntu/Debian
sudo apt-get install wmctrl

# Fedora
sudo dnf install wmctrl

# Arch
sudo pacman -S wmctrl
```

### Performance issues

**Disable PDF indexing:**
1. Open Mendeley Desktop
2. Go to **Tools** → **Options** → **File Organizer**
3. Uncheck "Watch folders for new files"

**Reduce sync frequency:**
1. Go to **Tools** → **Options** → **Sync**
2. Increase sync interval

## Privacy & License

### Privacy Policy

Mendeley is committed to protecting your research privacy. Key points:

- **Data Control**: You decide what to share and with whom
- **Private Profile**: Basic profile information remains public, but research activities can be private
- **Usage Data**: Anonymous usage data collected to improve the service
- **Third-Party**: Some third-party account data (e.g., Facebook) may be collected if used
- **Cross-Border Transfer**: Data may be transferred to other countries
- **Safe Harbor**: Complies with U.S.-EU and U.S.-Swiss Safe Harbor Frameworks

For complete privacy details, see the [LICENSE](LICENSE) file included in this package.

### License

Mendeley Desktop is proprietary software. By using this software, you agree to the terms and conditions outlined in the LICENSE file.

Key components have their own licenses:
- **Mendeley Library**: See `share/mendeleydesktop/libMendeley.COPYING`
- **OpenOffice Plugin**: Educational Community License

### Data Collection

Mendeley may collect:
- Registration information (name, email, field of study)
- Profile information (public profile, groups)
- Articles and papers you manage
- Comments and feedback
- Device and usage data (IP, OS, browser)
- Reading patterns and article access

## Support

### Official Resources

- **Website**: https://www.mendeley.com
- **Blog**: https://www.mendeley.com/blog/
- **Support Email**: support@mendeley.com
- **Privacy Contact**: privacy@mendeley.com
- **Release Notes**: https://www.mendeley.com/release-notes/

### Community Resources

- **Mendeley Community**: https://www.mendeley.com/community/
- **Research Guides**: https://www.mendeley.com/guides/
- **API Documentation**: https://dev.mendeley.com/

### Getting Help

When reporting issues, please include:

- Distribution and version (e.g., Ubuntu 22.04, Fedora 37)
- Mendeley Desktop version (1.19.8)
- Steps performed before the issue
- Any error messages received
- System specifications

### Common Issues

For common installation and usage issues, see:
- **Ask Ubuntu**: https://askubuntu.com/questions/tagged/mendeley
- **Unix Stack Exchange**: https://unix.stackexchange.com/questions/tagged/mendeley
- **Mendeley Forums**: https://forum.mendeley.com/

## Changelog

### Version 1.19.8
- Latest stable release for Linux
- Bug fixes and performance improvements
- Updated citation styles
- Security updates

## Acknowledgments

Mendeley Desktop was developed by Mendeley Ltd., now part of Elsevier. This package includes:

- **Qt Framework**: Qt 4.x for cross-platform GUI
- **PDFTron**: PDF processing library
- **citeproc-js**: Citation style processor
- **jQuery**: Web interface components

## Contributing

This is a distribution package of Mendeley Desktop. For development:

- **Source Code**: Not publicly available (proprietary)
- **API**: Available at https://dev.mendeley.com/
- **Plugin Development**: See Mendeley API documentation

## Disclaimer

This package is provided as-is from the official Mendeley download. The installation script has been enhanced with GTK theme fixes and additional features to improve the Linux user experience. For official support, please contact Mendeley directly.

---

**Mendeley Desktop** - Your Research, Organized

We hope you enjoy using Mendeley Desktop!
