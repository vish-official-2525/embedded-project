#!/usr/bin/env bash
set -e

echo "========================================"
echo " Arch Linux Embedded Dev Environment Setup"
echo " (STM32 + ESP + PlatformIO + OpenOCD)"
echo "========================================"

# ---------- Update System ----------
echo "[1/10] Updating system..."
sudo pacman -Syu --noconfirm

# ---------- Base Development Tools ----------
echo "[2/10] Installing base development tools..."
sudo pacman -S --needed --noconfirm \
    base-devel \
    git \
    wget \
    curl \
    unzip \
    zip \
    cmake \
    ninja \
    make \
    pkgconf

# ---------- Core Embedded Toolchains ----------
echo "[3/10] Installing ARM & embedded toolchains..."
sudo pacman -S --needed --noconfirm \
    arm-none-eabi-gcc \
    arm-none-eabi-binutils \
    arm-none-eabi-newlib \
    gcc \
    clang \
    lld \
    gdb \
    openocd \
    dfu-util \
    stlink \
    avrdude

# ---------- Python Environment (for PlatformIO, ESP, ELRS) ----------
echo "[4/10] Installing Python & embedded Python tools..."
sudo pacman -S --needed --noconfirm \
    python \
    python-pip \
    python-virtualenv \
    python-setuptools \
    python-wheel \
    python-pyserial \
    python-click \
    python-intelhex

# ---------- PlatformIO ----------
echo "[5/10] Installing PlatformIO..."
if ! command -v platformio &> /dev/null; then
    pip install --user platformio
fi

# Add PlatformIO to PATH automatically
if ! grep -q 'platformio' ~/.bashrc; then
    echo 'export PATH=$PATH:$HOME/.local/bin' >> ~/.bashrc
fi

# ---------- ESP Development Tools ----------
echo "[6/10] Installing ESP tools..."
pip install --user esptool

# ---------- USB & Debug Tools ----------
echo "[7/10] Installing USB and debug utilities..."
sudo pacman -S --needed --noconfirm \
    usbutils \
    udev \
    minicom \
    screen \
    picocom

# ---------- VS Code (Recommended IDE) ----------
echo "[8/10] Installing VS Code..."
sudo pacman -S --needed --noconfirm code || true

# ---------- Udev Rules for Embedded Devices ----------
echo "[9/10] Setting up udev rules for STM32, STLink, and USB devices..."

# STLink
sudo bash -c 'cat > /etc/udev/rules.d/49-stlinkv2.rules <<EOF
SUBSYSTEM=="usb", ATTR{idVendor}=="0483", MODE="0666"
EOF'

# USB Serial (CP210x, CH340, FTDI)
sudo bash -c 'cat > /etc/udev/rules.d/50-usb-serial.rules <<EOF
SUBSYSTEM=="tty", ATTRS{idVendor}=="10c4", MODE="0666"
SUBSYSTEM=="tty", ATTRS{idVendor}=="1a86", MODE="0666"
SUBSYSTEM=="tty", ATTRS{idVendor}=="0403", MODE="0666"
EOF'

sudo udevadm control --reload-rules
sudo udevadm trigger

# ---------- AUR Helper (yay) ----------
echo "[10/10] Installing yay (AUR helper)..."
if ! command -v yay &> /dev/null; then
    cd /tmp
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
fi

echo "========================================"
echo " ✅ Embedded Development Setup Complete!"
echo "========================================"
echo ""
echo "Installed:"
echo "- ARM GCC Toolchain"
echo "- OpenOCD + STLink + DFU"
echo "- PlatformIO"
echo "- ESPTool"
echo "- VS Code"
echo "- USB Flashing Permissions"
echo ""
echo "Next steps:"
echo "1. Reboot system: sudo reboot"
echo "2. Open VS Code and install PlatformIO extension"
echo "3. Test toolchain: arm-none-eabi-gcc --version"
echo "4. Test platformio: platformio --version"
