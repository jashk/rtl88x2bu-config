# Supported Devices

This driver works with various RTL88x2BU USB WiFi adapters. Below is a list of known supported devices.

## Confirmed Working Devices

### Realtek Demo Boards
- `0bda:b812` - Realtek Semiconductor Corp. RTL88x2bu [AC1200]
- `0bda:b82c` - Realtek Demo Board

### Consumer Devices

#### TP-Link
- `2357:0115` - TP-Link Archer T3U
- `2357:0116` - TP-Link Archer T4U v3
- `2357:0117` - TP-Link Archer T3U Plus
- `2357:012d` - TP-Link Archer T4U AC1300
- `2357:012e` - TP-Link Archer T3U Nano
- `2357:0138` - TP-Link AC1300 High Gain

#### ASUS
- `0b05:1841` - ASUS USB-AC53 Nano
- `0b05:184c` - ASUS USB-AC55 B1

#### D-Link
- `2001:331c` - D-Link DWA-182 Rev D
- `2001:331d` - D-Link DWA-183 Rev D

#### Edimax
- `7392:b822` - Edimax EW-7822ULC
- `7392:c822` - Edimax EW-7822UTC
- `7392:d822` - Edimax AC1200
- `7392:e822` - Edimax AC1200
- `7392:f822` - Edimax AC1200

#### TRENDnet
- `20f4:805a` - TRENDnet TEW-808UBM
- `20f4:808a` - TRENDnet AC1200

#### Linksys
- `13b1:0043` - Linksys WUSB6400M

#### Realtek Generic
- `35bc:0101` - Realtek 802.11ax WLAN Adapter ✅ **Verified Working**

#### Other Brands
- `2c4e:0107` - Generic AC1200
- `0846:9052` - Netgear A6150

## How to Check Your Device

```bash
# List all USB devices
lsusb

# Look for Realtek devices
lsusb | grep -i realtek

# Get detailed device info
lsusb -v -d XXXX:YYYY  # Replace with your vendor:product ID
```

## Device Not Listed?

If your device isn't listed but you suspect it uses the RTL88x2BU chipset:

1. Check the device ID:
   ```bash
   lsusb | grep -i realtek
   ```

2. Try installing the driver anyway - it may work

3. If it works, please report it by:
   - Opening an issue on this repository
   - Include output of: `lsusb -v -d YOUR:DEVICE`
   - Include output of: `modinfo 88x2bu | grep alias`

## Performance Notes

### Tested Configuration
- **Device:** Realtek 802.11ax (35bc:0101)
- **Max Speed:** 867 Mb/s
- **Frequency:** 2.4 GHz and 5 GHz (dual-band)
- **Standards:** 802.11a/b/g/n/ac
- **Tested on:** Ubuntu 24.04 LTS, Kernel 6.14.0

### Expected Performance
- **5 GHz band:** Up to 867 Mb/s (802.11ac)
- **2.4 GHz band:** Up to 300 Mb/s (802.11n)
- **Range:** Typical WiFi range (30-50m indoor)

## Troubleshooting Specific Devices

### Device shows as storage device
Some devices initially appear as USB storage containing Windows drivers. You may need to use `usb_modeswitch`:

```bash
sudo apt-get install usb-modeswitch
sudo usb_modeswitch -v 0bda -p 1a2b -K  # Replace with your IDs
```

### Device ID not recognized
If your device has a similar but different ID, you can add it manually:

```bash
# Add device ID to driver (temporary)
echo "VENDOR_ID PRODUCT_ID" | sudo tee /sys/bus/usb/drivers/rtl88x2bu/new_id

# Example:
echo "35bc 0101" | sudo tee /sys/bus/usb/drivers/rtl88x2bu/new_id
```

To make it permanent, you need to modify the driver source code and recompile.
