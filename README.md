# exexe1
There are various bash scripts for emulating USB drives on Linux, similar in concept to the DriveDroid app on Android, though they often require more manual configuration

[![GitHub stars](https://img.shields.io/github/stars/rutorrent/exexe1)](https://github.com/rutorrent/exexe1)
[![GitHub forks](https://img.shields.io/github/forks/rutorrent/exexe1)](https://github.com/rutorrent/exexe1)
[![License](https://img.shields.io/github/license/rutorrent/exexe1)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20Android%20%7C%20Termux-blue)](#-running-in-termux)

### Realeases
[![Release](https://img.shields.io/github/v/release/rutorrent/exexe1)](https://github.com/rutorrent/exexe1/releases)


## 🚀 Overview
**exexe1** allows you to emulate USB storage devices directly from your device. Perfect for:
*   🧪 **Testing** bootable images on PCs.
*   🔄 **Recovery** operations.


---

## ⚙️ Requirements
Before running, ensure your device meets these criteria:
*   🔑 **Root Access:** Mandatory (for kernel module access).
*   🔌 **USB OTG Hub:** Highly recommended for Android (to avoid conflicts).
*   🛠️ **Kernel Support:** Must support `g_mass_storage` or `configfs`.
*   📦 **Optional Tools:** `mtools`, `ntfs-3g`, or `MNT-4GS` for advanced formatting.

---

## 📦 Installation (Termux & Android)
Run these commands to set up all dependencies:

```bash
pkg update && pkg upgrade -y
pkg install tsu git util-linux dosfstools ntfs-3g e2fsprogs mtools -y
```

```bash
cd exexe1
su -c "bash main.sh"
```
