#!/system/bin/env sh
pass() { :; } # pass() is a no-op function that does nothing. It is used as a placeholder for future code or to indicate that a certain block of code should be skipped. sign: pass() -> void
dprint() { # dprint(string msg) -> void
    if [ "$XTCPROOT_DEBUG" = "1" ] || [ "$XTCPROOT_DEBUG" = "true" ]; then
        echo "$1"
    fi
}

SU=""
isDRed() {
    if [ "$(id -u)" = "0" ]; then
        return 0
    fi
    if [ -x "/system/bin/su" ]; then
        SU="/system/bin/su"
        return 0
    elif [ -x "/system/xbin/su" ]; then
        SU="/system/xbin/su"
        return 0
    elif [ -x "/sbin/su" ]; then
        SU="/sbin/su"
        return 0
    else
        return 1
    fi
}

runByRoot() {
    if [ "$(id -u)" = "0" ]; then
        return 0
    fi
    if [ -z "$SU" ]; then
        return 1
    fi
    exec "$SU" -c "sh \"$0\" \"$@\""
}

installTermux() {
    ${XTCPROOT_DOWNLOADER} ${XTCPROOT_DOWNLOADER_ARGS} "$TMPDIR/termux.apk" "$GITHUB_PREFIX/termux/termux-app/releases/download/v0.118.3/termux-app_v0.118.3+github-debug_armeabi-v7a.apk"
    pm install "$TMPDIR/termux.apk"
    EXITCODE=$?
    return $EXITCODE
}

main() {
    # Fix 1: Removed $() around grep -q. grep -q sets exit code directly.
    if pm list packages 2>/dev/null | grep -q 'com.termux'; then
        dprint "Termux is already installed."
    else
        echo "Termux is not installed. Installing Termux..."
        installTermux
        if [ $? -ne 0 ]; then
            echo "Failed to install Termux. Please install it manually and try again."
            return 1
        fi
    fi
    am start -n com.termux/.app.TermuxActivity
    sleep 20
    am force-stop com.termux
    sleep 5
    mkdir -p /data/data/com.termux/files/usr
    chmod -R 777 /data/data/com.termux/files/usr
    mkdir -p /data/data/com.termux/files/usr/bin
    chmod -R 777 /data/data/com.termux/files/usr/bin
    mkdir -p /data/data/com.termux/files/usr/lib
    chmod -R 777 /data/data/com.termux/files/usr/lib
    mkdir -p /data/data/com.termux/files/usr/share
    chmod -R 777 /data/data/com.termux/files/usr/share
    mkdir -p /data/data/com.termux/files/usr/etc
    chmod -R 777 /data/data/com.termux/files/usr/etc
    mkdir -p /data/data/com.termux/files/usr/tmp
    chmod -R 777 /data/data/com.termux/files/usr/tmp
    mkdir -p /data/data/com.termux/files/usr/var
    chmod -R 777 /data/data/com.termux/files/usr/var
    mkdir -p /data/data/com.termux/cache
    chmod -R 777 /data/data/com.termux/cache

    export PATH="/data/data/com.termux/files/usr/bin:/data/data/com.termux/files/usr/lib:$PATH"
    export PREFIX="/data/data/com.termux/files/usr"
    echo "Termux ready."
    echo "NOTE: Installation is incomplete. Run 'export XTCPROOT_STEP=1; sh $0' in adb unrooted shell to continue the installation."
    return 0
}

next() {
    echo "Continuing installation in unrooted shell..."
    export PATH="/data/data/com.termux/files/usr/bin:/data/data/com.termux/files/usr/lib:$PATH"
    # Optionally set LD_LIBRARY_PATH to include Termux libraries
    export LD_LIBRARY_PATH="/data/data/com.termux/files/usr/lib:$LD_LIBRARY_PATH"
    export PREFIX="/data/data/com.termux/files/usr"
    cp "$PREFIX/etc/apt/sources.list" "$PREFIX/etc/apt/sources.list_$(date +%Y-%m-%d_%H-%M-%S).bak"
    echo "deb https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-main stable main" > "$PREFIX/etc/apt/sources.list"
    echo "Sit down and relax, the installation will take a while..."
    pkg update -y
    pkg install proot-distro -y
    echo "=================================="
    echo "Choose a Linux distribution to install:"
    echo "1) Ubuntu"
    echo "2) Debian"
    echo "3) Kali NetHunter (minimal)"
    echo "4) Arch Linux"
    echo "5) Choose a custom distribution"
    echo "=================================="
    while true; do
        echo -n "Enter your choice (1-5): "
        read choice
        case $choice in
            1)
                DISTRO_URL="https://mirrors.tuna.tsinghua.edu.cn/ubuntu-cdimage/ubuntu-base/releases/24.04.4/release/ubuntu-base-24.04.4-base-armhf.tar.gz"
                ${XTCPROOT_DOWNLOADER} ${XTCPROOT_DOWNLOADER_ARGS} "/data/local/tmp/ubuntu.tar.gz" "$DISTRO_URL"
                if [ $? -ne 0 ]; then
                    echo "Failed to download Ubuntu. Please check your internet connection and try again."
                    return 1
                fi
                proot-distro install /data/local/tmp/ubuntu.tar.gz
                if [ $? -ne 0 ]; then
                    echo "Failed to install Ubuntu. Please check your internet connection and try again."
                    return 1
                fi
                # Exit the loop after successful installation
                break
                ;;
            2)
                DISTRO_URL="https://raw.githubusercontent.com/EXALAB/Anlinux-Resources/master/Rootfs/Debian/armhf/debian-rootfs-armhf.tar.xz"
                ${XTCPROOT_DOWNLOADER} ${XTCPROOT_DOWNLOADER_ARGS} "/data/local/tmp/debian.tar.gz" "$DISTRO_URL"
                if [ $? -ne 0 ]; then
                    echo "Failed to download Debian. Please check your internet connection and try again."
                    return 1
                fi
                proot-distro install /data/local/tmp/debian.tar.gz
                if [ $? -ne 0 ]; then
                    echo "Failed to install Debian. Please check your internet connection and try again."
                    return 1
                fi
                break
                ;;
            3)
                DISTRO_URL="https://old.kali.org/nethunter-images/kali-2026.1/rootfs/kali-nethunter-rootfs-minimal-armhf.tar.xz"
                ${XTCPROOT_DOWNLOADER} ${XTCPROOT_DOWNLOADER_ARGS} "/data/local/tmp/kali-nethunter.tar.gz" "$DISTRO_URL"
                if [ $? -ne 0 ]; then
                    echo "Failed to download Kali NetHunter. Please check your internet connection and try again."
                    return 1
                fi
                proot-distro install /data/local/tmp/kali-nethunter.tar.gz
                if [ $? -ne 0 ]; then
                    echo "Failed to install Kali NetHunter. Please check your internet connection and try again."
                    return 1
                fi
                break
                ;;
            4)
                DISTRO_URL="https://mirrors.tuna.tsinghua.edu.cn/archlinuxarm/os/ArchLinuxARM-armv7-latest.tar.gz"
                ${XTCPROOT_DOWNLOADER} ${XTCPROOT_DOWNLOADER_ARGS} "/data/local/tmp/archlinux.tar.gz" "$DISTRO_URL"
                if [ $? -ne 0 ]; then
                    echo "Failed to download Arch Linux. Please check your internet connection and try again."
                    return 1
                fi
                proot-distro install /data/local/tmp/archlinux.tar.gz
                if [ $? -ne 0 ]; then
                    echo "Failed to install Arch Linux. Please check your internet connection and try again."
                    return 1
                fi
                break
                ;;
            5)
                echo -n "Enter the URL of the custom distribution rootfs tarball: "
                read CUSTOM_DISTRO_URL
                echo -n "Enter the filename to save the custom distribution tarball as (e.g., custom-distro.tar.gz): "
                read CUSTOM_DISTRO_FILENAME
                ${XTCPROOT_DOWNLOADER} ${XTCPROOT_DOWNLOADER_ARGS} "/data/local/tmp/$CUSTOM_DISTRO_FILENAME" "$CUSTOM_DISTRO_URL"
                if [ $? -ne 0 ]; then
                    echo "Failed to download custom distribution. Please check your internet connection and try again."
                    continue
                fi
                proot-distro install /data/local/tmp/$CUSTOM_DISTRO_FILENAME
                if [ $? -ne 0 ]; then
                    echo "Failed to install custom distribution. Please check your internet connection and try again."
                    continue
                fi
                break
                ;;
            *)
                echo "Invalid choice. Please enter a number between 1 and 5."
                ;;
        
        esac
    done
    echo "Installing termux-env module..."
    MODULE_URL="$GITHUB_PREFIX/Starry2233/termux-env/archive/refs/tags/v1.0.0.tar.gz"
    ${XTCPROOT_DOWNLOADER} ${XTCPROOT_DOWNLOADER_ARGS} "/data/local/tmp/termux-env.tar.gz" "$MODULE_URL"
    # Unzip to /data/adb/modules/termux-env
    $SU -c "mkdir -p /data/adb/modules/termux-env"
    $SU -c "tar -xzf /data/local/tmp/termux-env.tar.gz -C /data/adb/modules/termux-env --strip-components=1"
    $SU -c "chmod 777 /data/adb/modules/termux-env/system/etc/mkshrc"
    $SU -c "chmod +x /data/adb/modules/termux-env/system/etc/mkshrc"
    echo "All done! Please reboot your device to apply changes, and then enjoy your new Linux environment in Imoo device!"
    return 0 
}

if [ "$XTCPROOT_DEBUG" = "verbose" ]; then
    set -x
fi

HAS_ARIA2=$(command -v aria2c 2>/dev/null)
HAS_WGET=$(command -v wget 2>/dev/null)
HAS_CURL=$(command -v curl 2>/dev/null)

if [ -n "$HAS_ARIA2" ]; then
    export XTCPROOT_DOWNLOADER="$HAS_ARIA2"
    export XTCPROOT_DOWNLOADER_ABI="aria2c"
    export XTCPROOT_DOWNLOADER_ARGS="-s 4 -x 4 -o"
    dprint "Using aria2c ($HAS_ARIA2) for downloading."
elif [ -n "$HAS_WGET" ]; then
    export XTCPROOT_DOWNLOADER="$HAS_WGET"
    export XTCPROOT_DOWNLOADER_ABI="wget"
    export XTCPROOT_DOWNLOADER_ARGS="-O"
    dprint "Using wget ($HAS_WGET) for downloading."
elif [ -n "$HAS_CURL" ]; then
    export XTCPROOT_DOWNLOADER="$HAS_CURL"
    export XTCPROOT_DOWNLOADER_ABI="curl"
    export XTCPROOT_DOWNLOADER_ARGS="-L -o"
    dprint "Using curl ($HAS_CURL) for downloading."
else
    echo "Neither curl, aria2c nor wget is installed. Please install one of them and try again."
    exit 1
fi

# Fix 2: Corrected GITHUB_PREFIX logic. If empty, set default. If set, assume it's a proxy prefix.
if [ -z "$GITHUB_PREFIX" ]; then
    GITHUB_PREFIX="https://github.com"
fi

if [ -z "$TMPDIR" ]; then
    export TMPDIR="/data/local/tmp"
fi

isDRed
isRooted=$?

if [ "$XTCPROOT_STEP" = "1" ]; then
    if [ -n "$SU" ]; then
        next "$@"
        exit $?
    elif [ "$(id -u)" = "0" ]; then
        echo "Error: Already running as root. Please run this script in unrooted shell."
        exit 1
    else
        echo "Please set SU path."
        exit 1
    fi
fi

if [ $isRooted -ne 0 ]; then
    echo "Device is not rooted."
    echo "Please root your device via XTC EasyRoot, ATB or other methods and try again."
    exit 1
else
    if [ -n "$SU" ]; then
        dprint "Found su at: $SU"
        runByRoot "$@"
        exit $?
    else
        dprint "Already running as root."
        main "$@"
        exit $?
    fi
fi