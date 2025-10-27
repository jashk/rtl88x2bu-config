# RTL88x2BU WiFi Driver Configuration

Complete installation and configuration guide for Realtek RTL88x2BU USB WiFi adapters on Linux.

## Supported Devices

This driver supports various USB WiFi adapters with the RTL88x2BU chipset, including:

- **Realtek 802.11ax WLAN Adapter** (35bc:0101)
- **Realtek RTL88x2bu [AC1200]** (0bda:b812)
- **TP-Link Archer T3U/T4U**
- **ASUS USB-AC53 Nano**
- **D-Link DWA-182**
- And many more (see full list in driver source)

### Check Your Device

```bash
lsusb | grep -i realtek
```

## Quick Installation

### Ubuntu/Debian

```bash
# Install dependencies
sudo apt-get update
sudo apt-get install -y dkms git build-essential bc

# Clone driver
git clone https://github.com/morrownr/88x2bu-20210702.git
cd 88x2bu-20210702

# Install with DKMS (recommended)
sudo ./install-driver.sh

# Or manual installation
make clean
make -j$(nproc)
sudo make install
sudo modprobe 88x2bu
```

### Arch Linux / Manjaro

```bash
# Install dependencies
sudo pacman -S base-devel linux-headers dkms git bc

# Clone driver
git clone https://github.com/morrownr/88x2bu-20210702.git
cd 88x2bu-20210702

# Install with DKMS
sudo ./install-driver.sh

# Or use AUR
yay -S rtl88x2bu-dkms-git
```

## Auto-load on Boot

Create a module load configuration:

```bash
echo "88x2bu" | sudo tee /etc/modules-load.d/88x2bu.conf
```

## Module Signing (for SecureBoot)

If you have SecureBoot enabled:

### Ubuntu/Debian

```bash
# Generate signing keys (if not already done)
sudo mkdir -p /var/lib/shim-signed/mok/
cd /var/lib/shim-signed/mok/
sudo openssl req -new -x509 -newkey rsa:2048 -keyout MOK.priv -outform DER -out MOK.der -nodes -days 36500 -subj "/CN=Custom Module Signing Key/"

# Sign the module
MODULE_PATH=$(modinfo -n 88x2bu)
sudo /usr/src/linux-headers-$(uname -r)/scripts/sign-file sha256 /var/lib/shim-signed/mok/MOK.priv /var/lib/shim-signed/mok/MOK.der $MODULE_PATH

# Enroll the key
sudo mokutil --import /var/lib/shim-signed/mok/MOK.der
# Enter a password when prompted, you'll need it on next boot

# Reboot and enroll the key in MOK Manager
sudo reboot
```

### Arch Linux

```bash
# Generate signing keys
sudo mkdir -p /var/lib/shim-signed/mok/
cd /var/lib/shim-signed/mok/
sudo openssl req -new -x509 -newkey rsa:2048 -keyout MOK.priv -outform DER -out MOK.der -nodes -days 36500 -subj "/CN=Custom Module Signing Key/"

# Sign the module
MODULE_PATH=$(modinfo -n 88x2bu)
sudo /usr/lib/modules/$(uname -r)/build/scripts/sign-file sha256 /var/lib/shim-signed/mok/MOK.priv /var/lib/shim-signed/mok/MOK.der $MODULE_PATH

# Enroll the key
sudo mokutil --import /var/lib/shim-signed/mok/MOK.der

# Reboot and enroll in MOK Manager
sudo reboot
```

## Compressed Module Signing (.zst files)

If your module is compressed (Ubuntu 24.04+):

```bash
cd /lib/modules/$(uname -r)/updates/dkms/

# Decompress
sudo zstd -d 88x2bu.ko.zst -o 88x2bu.ko

# Sign
sudo /usr/src/linux-headers-$(uname -r)/scripts/sign-file sha256 /var/lib/shim-signed/mok/MOK.priv /var/lib/shim-signed/mok/MOK.der 88x2bu.ko

# Recompress
sudo rm 88x2bu.ko.zst
sudo zstd 88x2bu.ko -o 88x2bu.ko.zst
sudo rm 88x2bu.ko

# Update dependencies
sudo depmod -a
```

## Verification

```bash
# Check if module is loaded
lsmod | grep 88x2bu

# Check module info
modinfo 88x2bu

# Check signature (should show sig_id: PKCS#7)
modinfo 88x2bu | grep sig_

# Check network interface
ip link show
iwconfig

# List available WiFi networks
nmcli device wifi list
```

## NetworkManager Configuration

The driver automatically integrates with NetworkManager. No additional configuration needed.

### Connect to WiFi via CLI

```bash
# List available networks
nmcli device wifi list

# Connect to a network
nmcli device wifi connect "SSID" password "PASSWORD"

# Show connection status
nmcli device status
```

## Troubleshooting

### Module not loading

```bash
# Check kernel messages
sudo dmesg | tail -30

# Try loading manually
sudo modprobe 88x2bu

# Check for errors
sudo journalctl -xe | grep 88x2bu
```

### WiFi adapter not detected

```bash
# Verify USB device is detected
lsusb | grep Realtek

# Check if driver recognizes device
sudo dmesg | grep -i rtl

# Rescan USB
sudo modprobe -r 88x2bu
sudo modprobe 88x2bu
```

### Poor performance or disconnections

```bash
# Disable power management
sudo iw dev wlxXXXXXXXXXXXX set power_save off

# Make permanent
echo "options 88x2bu rtw_power_mgnt=0" | sudo tee /etc/modprobe.d/88x2bu.conf
```

### After kernel update

```bash
# Rebuild driver with DKMS
sudo dkms autoinstall

# Or manually
cd /path/to/88x2bu-20210702
git pull
make clean
make -j$(nproc)
sudo make install
```

## Performance Tuning

### Module Options

Create `/etc/modprobe.d/88x2bu.conf`:

```bash
# Disable power management for better performance
options 88x2bu rtw_power_mgnt=0

# Enable/disable LED (0=off, 1=on)
options 88x2bu rtw_led_enable=1

# Set regulatory domain (e.g., US, EU, JP)
options 88x2bu rtw_country_code=US
```

Apply changes:

```bash
sudo modprobe -r 88x2bu
sudo modprobe 88x2bu
```

## Tested Configurations

- ✅ Ubuntu 24.04 LTS (Kernel 6.14.0)
- ✅ Device: Realtek 802.11ax (35bc:0101)
- ✅ Speed: 867 Mb/s on 5 GHz (802.11ac)
- ✅ NetworkManager integration
- ✅ Signed module (SecureBoot compatible)

## Additional Resources

- [Original Driver Source](https://github.com/morrownr/88x2bu-20210702)
- [Alternative Driver](https://github.com/cilynx/rtl88x2bu)
- [DKMS Documentation](https://wiki.archlinux.org/title/Dynamic_Kernel_Module_Support)

## License

This configuration guide is provided as-is. The driver itself is licensed under GPL by Realtek Semiconductor Corp.

## Authors

- **Fidel Aquino** - Initial work and configuration
- **GitHub Copilot** - Documentation and automation scripts

## Contributing

Feel free to submit issues or pull requests with improvements, additional device IDs, or distro-specific instructions.

---

**Tested and verified on:** 2024-10-27  
**Kernel:** 6.14.0-33-generic  
**Distro:** Ubuntu 24.04 LTS
