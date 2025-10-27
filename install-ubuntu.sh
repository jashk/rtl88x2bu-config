#!/bin/bash
# Auto-install script for RTL88x2BU driver on Ubuntu/Debian

set -e

echo "RTL88x2BU Driver Installation Script for Ubuntu/Debian"
echo "======================================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run with sudo"
    exit 1
fi

# Detect Ubuntu version
UBUNTU_VERSION=$(lsb_release -rs 2>/dev/null || echo "unknown")
echo "Detected Ubuntu version: $UBUNTU_VERSION"
echo ""

# Install dependencies
echo "Installing dependencies..."
apt-get update
apt-get install -y dkms git build-essential bc linux-headers-$(uname -r)

# Clone driver if not already present
if [ ! -d "88x2bu-20210702" ]; then
    echo "Downloading driver..."
    git clone https://github.com/morrownr/88x2bu-20210702.git
fi

cd 88x2bu-20210702

# Build and install
echo "Building driver..."
make clean
make -j$(nproc)

echo "Installing driver..."
make install

# Configure auto-load
echo "Configuring auto-load on boot..."
echo "88x2bu" > /etc/modules-load.d/88x2bu.conf

# Load module
echo "Loading module..."
modprobe 88x2bu

# Update module dependencies
depmod -a

echo ""
echo "Installation complete!"
echo "Driver loaded: $(lsmod | grep 88x2bu | awk '{print $1}')"
echo ""
echo "Check your WiFi interface with: nmcli device status"
echo ""

# Check for SecureBoot
if mokutil --sb-state 2>/dev/null | grep -q "SecureBoot enabled"; then
    echo "WARNING: SecureBoot is enabled!"
    echo "You may need to sign the module. See README.md for instructions."
    echo ""
fi

echo "Done!"
