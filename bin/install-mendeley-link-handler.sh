#!/bin/sh

DESKTOP_PATH="$HOME/.local/share/applications/"
DESKTOP_FILE="$DESKTOP_PATH/mendeleydesktop.desktop"
MENDELEY_INSTALL_DIR="/opt/mendeley"
MENDELEYDESKTOP_BIN="$MENDELEY_INSTALL_DIR/mendeleydesktop"
GCONF_TOOL=$(which gconftool-2)

if [ $? -ne 0 ]; then
	echo "Unable to find gconftool-2.  The mendeley:// link handler may not be installed correctly." >&2
	echo "Mendeley Desktop will run normally. Some Web interactions might not work as expected (e.g. CSL Editor Save)." >&2
	echo "Install the package gconf2 to fix it. E.g. 'sudo apt-get install gconf2' or 'sudo yum install gconf2'." >&2
fi
if [ ! -d "$DESKTOP_PATH" ]; then
	mkdir -p "$DESKTOP_PATH"
fi

if [ ! -d "$MENDELEY_INSTALL_DIR" ]; then
	echo "Creating Mendeley installation directory: $MENDELEY_INSTALL_DIR"
	sudo mkdir -p "$MENDELEY_INSTALL_DIR"
	if [ $? -ne 0 ]; then
		echo "Error: Unable to create $MENDELEY_INSTALL_DIR. You may need sudo access."
		exit 1
	fi
fi

while getopts "u" flag
do
	case "$flag" in
	u)
		# Uninstall the link handler and clean up installation
		echo "Uninstalling Mendeley link handler and installation..."
		rm -f "$DESKTOP_FILE"
		update-desktop-database "$DESKTOP_PATH"
		"$GCONF_TOOL" -u /desktop/gnome/url-handlers/mendeley

		# Ask if user wants to remove the installed files
		if [ -d "$MENDELEY_INSTALL_DIR" ]; then
			echo ""
			echo "Mendeley installation directory exists: $MENDELEY_INSTALL_DIR"
			read -p "Remove Mendeley installation directory? (y/n): " -n 1 -r
			echo
			if [[ $REPLY =~ ^[Yy]$ ]]; then
				sudo rm -rf "$MENDELEY_INSTALL_DIR"
				echo "Removed $MENDELEY_INSTALL_DIR"
			fi
		fi

		exit 0
		;;
	\?)
		echo "Unknown option: -$OPTARG" >&2
		;;
  	esac
done

shift $(($OPTIND - 1))
if [ $# -ne 1 ]; then
	echo "Usage: $(basename $0) [options] <path>"
	echo " -u : Uninstall the mendeley:// link handler"
	echo ""
	echo "Install the mendeley:// link handler to launch <path>"
	echo ""
	exit 1
fi

if [ ! -f "$1" ]; then
	echo "Mendeley Desktop binary '$1' does not exist"
	exit 1
fi

# Copy Mendeley binaries to permanent installation location
MENDELEYDESKTOP_REAL_BIN="$1"
# Get the parent directory that contains bin, lib, share directories
MENDELEY_SOURCE_DIR=$(dirname "$(dirname "$MENDELEYDESKTOP_REAL_BIN")")

echo "Installing Mendeley Desktop to $MENDELEY_INSTALL_DIR..."
sudo cp -r "$MENDELEY_SOURCE_DIR"/* "$MENDELEY_INSTALL_DIR/"
if [ $? -ne 0 ]; then
	echo "Error: Failed to copy Mendeley files to $MENDELEY_INSTALL_DIR"
	exit 1
fi

# Set proper permissions - the installed binary is at MENDELEY_INSTALL_DIR/bin/mendeleydesktop
INSTALLED_BIN="$MENDELEY_INSTALL_DIR/bin/mendeleydesktop"
sudo chmod +x "$INSTALLED_BIN"
sudo chmod +x "$MENDELEY_INSTALL_DIR/lib/mendeleydesktop/libexec/mendeleydesktop.x86_64"

# GTK Theme Fix from Ask Ubuntu solution
# This trick Mendeley into using a light theme instead of dark system themes
# $MENDELEY_FOLDER is $MENDELEY_INSTALL_DIR
# $CURRENT_GTK_THEME is the name of the GTK theme you are currently using
# $MENDELEY_GTK_THEME is the name of the theme you'd like to use with Mendeley

# Create themes directory structure
sudo mkdir -p "$MENDELEY_INSTALL_DIR/share/themes"

# Get the current GTK theme name if available
if command -v gsettings &> /dev/null; then
    CURRENT_GTK_THEME=$(gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null | tr -d "'")
else
    CURRENT_GTK_THEME="Adwaita"
fi

# Force Mendeley to use WhiteSur-Light theme specifically
MENDELEY_GTK_THEME="WhiteSur-Light"

# Check if WhiteSur-Light theme is available in common locations
# Look in system-wide themes and user themes
THEME_FOUND=0

if [ -d "/usr/share/themes/$MENDELEY_GTK_THEME" ]; then
    THEME_FOUND=1
elif [ -d "/usr/local/share/themes/$MENDELEY_GTK_THEME" ]; then
    THEME_FOUND=1
elif [ -d "$HOME/.themes/$MENDELEY_GTK_THEME" ]; then
    THEME_FOUND=1
fi

if [ "$THEME_FOUND" -eq 0 ]; then
    echo "Warning: $MENDELEY_GTK_THEME theme not found. Falling back to Adwaita."
    MENDELEY_GTK_THEME="Adwaita"
fi

# Create symlink: ln -s <path_to_theme> $MENDELEY_INSTALL_DIR/share/themes/$CURRENT_GTK_THEME
# This tricks Mendeley into thinking that $CURRENT_GTK_THEME (e.g., WhiteSur-Dark) is actually $MENDELEY_GTK_THEME (e.g., WhiteSur-Light)
# Find the actual theme location
THEME_SOURCE=""
if [ -d "/usr/share/themes/$MENDELEY_GTK_THEME" ]; then
    THEME_SOURCE="/usr/share/themes/$MENDELEY_GTK_THEME"
elif [ -d "/usr/local/share/themes/$MENDELEY_GTK_THEME" ]; then
    THEME_SOURCE="/usr/local/share/themes/$MENDELEY_GTK_THEME"
elif [ -d "$HOME/.themes/$MENDELEY_GTK_THEME" ]; then
    THEME_SOURCE="$HOME/.themes/$MENDELEY_GTK_THEME"
else
    THEME_SOURCE="/usr/share/themes/$MENDELEY_GTK_THEME"
fi

sudo ln -sf "$THEME_SOURCE" "$MENDELEY_INSTALL_DIR/share/themes/$CURRENT_GTK_THEME"

echo "Configured Mendeley to use GTK theme: $MENDELEY_GTK_THEME (tricking it to think it's $CURRENT_GTK_THEME)"

# Create launcher with GTK theme fix from Ask Ubuntu solution
# This forces Mendeley to use its own theme directory instead of system themes
sudo tee "$MENDELEY_INSTALL_DIR/mendeley-desktop-launcher" > /dev/null << 'LAUNCHER_EOF'
#!/bin/bash
# Mendeley Desktop Launcher - Fixes GTK theme and window visibility issues
# Uses GTK_DATA_PREFIX to force Mendeley to use specific GTK theme
# This prevents issues with dark system themes and window visibility problems

cd /opt/mendeley

# Force Mendeley to use GTK themes from its own directory
# This is the key fix from Ask Ubuntu to avoid dark theme problems
export GTK_DATA_PREFIX=/opt/mendeley

# Set environment variables to fix Qt/Window manager issues
export QT_AUTO_SCREEN_SCALE_FACTOR=0
export QT_QPA_PLATFORM=xcb
export LD_LIBRARY_PATH=/opt/mendeley/lib:$LD_LIBRARY_PATH

# Launch Mendeley Desktop
/opt/mendeley/bin/mendeleydesktop --log-to-stderr "$@" &

MENDELEY_PID=$!

# Wait for Mendeley window to appear
sleep 2

# Try to find the Mendeley window and keep it accessible
# This helps prevent the window from becoming invisible when LibreOffice takes focus
if command -v wmctrl &> /dev/null; then
    # Find Mendeley window and set it as always on top temporarily
    # to prevent it from getting lost behind other windows
    MENDELEY_WINDOW=$(wmctrl -l | grep -i "mendeley" | head -n 1 | cut -d' ' -f1)
    if [ -n "$MENDELEY_WINDOW" ]; then
        # Set window type to normal dialog to prevent it from being hidden
        wmctrl -i -r "$MENDELEY_WINDOW" -b add,above
        sleep 1
        wmctrl -i -r "$MENDELEY_WINDOW" -b remove,above
    fi
fi

# Wait for Mendeley to finish
wait $MENDELEY_PID
LAUNCHER_EOF

sudo chmod +x "$MENDELEY_INSTALL_DIR/mendeley-desktop-launcher"
LAUNCHER_BIN="$MENDELEY_INSTALL_DIR/mendeley-desktop-launcher"

# install .desktop file and re-build mime cache to enable
# mendeley:// link handler.
# If the contents of the .desktop file are changed, the X-Mendeley-Version
# key needs to be incremented
cat > "$DESKTOP_PATH/mendeleydesktop.desktop" <<EOF
[Desktop Entry]
Name=Mendeley Desktop
GenericName=Research Paper Manager
Comment=Mendeley Desktop is software for managing and sharing research papers
Exec=env GTK_DATA_PREFIX=$MENDELEY_INSTALL_DIR $LAUNCHER_BIN %f
Icon=mendeleydesktop
Terminal=false
Type=Application
Categories=Education;Literature;Qt;
X-SuSE-translate=false
MimeType=x-scheme-handler/mendeley;application/pdf;text/x-bibtex;
X-Mendeley-Version=1
EOF

update-desktop-database "$DESKTOP_PATH"

# install the gnome link handler
"$GCONF_TOOL" -s /desktop/gnome/url-handlers/mendeley/command "$LAUNCHER_BIN %s" --type String
"$GCONF_TOOL" -s /desktop/gnome/url-handlers/mendeley/enabled --type Boolean true

