#!/bin/bash
# Module signing script for compressed kernel modules

set -e

if [ "$EUID" -ne 0 ]; then 
    echo "Please run with sudo"
    exit 1
fi

MODULE_NAME="88x2bu"
MOK_DIR="/var/lib/shim-signed/mok"
KERNEL_VERSION=$(uname -r)

echo "Module Signing Script"
echo "===================="
echo ""

# Check if MOK keys exist
if [ ! -f "$MOK_DIR/MOK.priv" ] || [ ! -f "$MOK_DIR/MOK.der" ]; then
    echo "Generating MOK signing keys..."
    mkdir -p $MOK_DIR
    cd $MOK_DIR
    openssl req -new -x509 -newkey rsa:2048 -keyout MOK.priv -outform DER -out MOK.der -nodes -days 36500 -subj "/CN=Custom Module Signing Key/"
    chmod 600 MOK.priv
    
    echo ""
    echo "Keys generated. Enrolling MOK key..."
    mokutil --import MOK.der
    echo ""
    echo "You will need to reboot and complete MOK enrollment in the BIOS/UEFI screen."
    echo "After enrollment, run this script again to sign the module."
    exit 0
fi

# Find module path
MODULE_PATH=$(modinfo -n $MODULE_NAME 2>/dev/null)

if [ -z "$MODULE_PATH" ]; then
    echo "Error: Module $MODULE_NAME not found"
    exit 1
fi

echo "Module path: $MODULE_PATH"
MODULE_DIR=$(dirname $MODULE_PATH)
cd $MODULE_DIR

# Handle compressed modules
if [[ $MODULE_PATH == *.zst ]]; then
    echo "Decompressing module..."
    zstd -d ${MODULE_NAME}.ko.zst -o ${MODULE_NAME}.ko
    MODULE_FILE="${MODULE_NAME}.ko"
    COMPRESSED=true
else
    MODULE_FILE=$(basename $MODULE_PATH)
    COMPRESSED=false
fi

# Sign the module
echo "Signing module..."
if [ -f "/usr/src/linux-headers-${KERNEL_VERSION}/scripts/sign-file" ]; then
    /usr/src/linux-headers-${KERNEL_VERSION}/scripts/sign-file sha256 $MOK_DIR/MOK.priv $MOK_DIR/MOK.der $MODULE_FILE
elif [ -f "/usr/lib/modules/${KERNEL_VERSION}/build/scripts/sign-file" ]; then
    /usr/lib/modules/${KERNEL_VERSION}/build/scripts/sign-file sha256 $MOK_DIR/MOK.priv $MOK_DIR/MOK.der $MODULE_FILE
else
    echo "Error: sign-file script not found"
    exit 1
fi

# Recompress if needed
if [ "$COMPRESSED" = true ]; then
    echo "Recompressing module..."
    rm -f ${MODULE_NAME}.ko.zst
    zstd ${MODULE_NAME}.ko -o ${MODULE_NAME}.ko.zst
    rm -f ${MODULE_NAME}.ko
fi

# Update module dependencies
echo "Updating module dependencies..."
depmod -a

echo ""
echo "Module signed successfully!"
echo "Signature info:"
modinfo $MODULE_NAME | grep sig_
echo ""
echo "Done!"
