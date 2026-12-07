#!/bin/bash

# Default to 'host' if no argument provided
MODE="${1:-}"

# Show usage if no argument is provided
if [ -z "$MODE" ]; then
    echo "Usage: ./setup_dd.sh [MODE]"
    echo ""
    echo "Available modes:"
    echo "  bbb   - Setup BeagleBone Black development environment"
    echo "  host  - Setup host Linux kernel development environment"
    exit 1
fi


# Get the script's directory
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo $SCRIPT_DIR
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
echo $PARENT_DIR
# Always install packages
sudo apt-get update -y
sudo apt-get upgrade -y
sudo apt-get install build-essential lzop u-boot-tools net-tools bison flex libssl-dev libncurses5-dev libncursesw5-dev unzip chrpath xz-utils minicom wget git-core -y
sudo apt install iptables -y
sudo apt-get install u-boot-tools -y
sudo apt-get install libssl-dev sshfs -y
sudo apt-get install lz4 lzop lzma -y
sudo apt-get install ncurses5-dev bison flex gettext -y
sudo apt-get install build-essential git libmpc-dev -y
sudo apt-get install minicom -y
sudo apt install gcc-arm-none-eabi -y

# Check which setup mode
if [ "$MODE" == "bbb" ]; then

    echo "Downloading Linux kernel image..."

    if [ ! -d "$PARENT_DIR/linux" ]; then
        git clone https://github.com/beagleboard/linux.git \
            -b v5.10.168-ti-r72 --depth=1 "$PARENT_DIR/linux"
    else
        echo "Linux kernel already downloaded, skipping..."
    fi

    echo "Downloading U-Boot bootloader..."

    if [ ! -d "$PARENT_DIR/u-boot" ]; then
        git clone --depth=1 --branch v2023.04 \
            https://github.com/u-boot/u-boot.git "$PARENT_DIR/u-boot"
    else
        echo "U-Boot already downloaded, skipping..."
    fi

    echo "Setting up ARM cross-compilation toolchain..."

    sudo apt-get update
    sudo apt-get install gcc-arm-linux-gnueabihf \
        binutils-arm-linux-gnueabihf -y

    echo "Checking ARM GCC installation..."
    arm-linux-gnueabihf-gcc --version

    echo "Downloading Debian image from https://www.beagleboard.org/distros/"

    if [ ! -f "$PARENT_DIR/am335x-debian-11.7-iot-armhf-2023-09-02-4gb.img.xz" ]; then
        wget -P "$PARENT_DIR" \
            https://files.beagle.cc/file/beagleboard-public-2021/images/am335x-debian-11.7-iot-armhf-2023-09-02-4gb.img.xz
    else
        echo "Debian image already downloaded, skipping..."
    fi

    echo "BBB setup completed successfully!"

elif [ "$MODE" == "host" ]; then

    uname -r
    sudo apt-get install linux-headers-$(uname -r) -y

    echo "Host setup completed successfully!"

else
    echo "Invalid argument. Please use 'bbb' for BeagleBone Black setup or 'host' for host setup."
    exit 1
fi
