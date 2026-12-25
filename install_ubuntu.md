# Install Ubuntu from USB

## 1. Choose the version

Each ROS release is built for one Ubuntu version, so choose the ROS first.

| Ubuntu | ROS | Supported until | Use it for |
|---|---|---|---|
| 24.04 | ROS 2 Jazzy | May 2029 | Anything new |
| 20.04 | ROS 1 Noetic | Ended May 2025 | Existing ROS 1 code only |

20.04 may have no Wi-Fi or graphics driver for a laptop newer than about 2022.

## 2. What you need

- **An empty USB stick, 8 GB or more**, used only for the installer. Everything on it is erased.
- **A second USB stick or external drive** for your backup, big enough for your files. Format it as NTFS and name it
  `BACKUP`. Formatting erases it.
  - Windows: right-click the drive > Format > NTFS.
  - Ubuntu: Disks > pick the drive > ⚙ > Format Partition > For use with Windows (NTFS).
- **A working PC** to download Ubuntu and write the stick. It can be the PC you are about to reinstall.
- **25 GB of free disk** for Ubuntu. Plan for 100 GB if you build code.
- **Your Wi-Fi password.** If you keep Windows, also the BitLocker recovery key:
  https://account.microsoft.com/devices/recoverykey

Download the `desktop-amd64.iso` for your version:

- 24.04: https://releases.ubuntu.com/24.04/
- 20.04: https://releases.ubuntu.com/20.04/

If you write the stick on Windows, also get Rufus: https://rufus.ie

## 3. Back up

Installing can erase the whole disk. Back up even if you plan to keep Windows.

**From Windows:** copy Documents, Desktop, Downloads, Pictures and any project folders to `BACKUP`.

**From an old Ubuntu:** push your git work, then:

```
tar --exclude=./.cache --exclude=./.local/share/Trash -cf /media/$USER/BACKUP/home.tar -C ~ .
apt-mark showmanual > /media/$USER/BACKUP/packages.txt
```

Check that it opens and is about the size you expect:

```
tar -tf /media/$USER/BACKUP/home.tar | tail -3
ls -lh /media/$USER/BACKUP
```

`home.tar` holds your SSH keys, so keep the drive somewhere safe. It doesn't hold files outside your home folder.

Eject the drive and **unplug it until section 8**. The installer can pick it as the disk to install on.

## 4. Write the installer stick

Check the download first. The result must match the line for your file in the `SHA256SUMS` file on the download page.

- Windows: `certutil -hashfile NAME_OF_FILE.iso SHA256`
- Ubuntu: `sha256sum NAME_OF_FILE.iso`

**On Windows:** open Rufus, pick the stick under Device, pick the `.iso` with SELECT, press START, and keep "Write in
ISO Image mode".

**On Ubuntu:** open Disks, pick the stick, then ⋮ > Restore Disk Image, and pick the `.iso`. Your system disk is in the
same list, so check the size and name.

## 5. Prepare Windows (only if you keep it)

1. Turn BitLocker off: Settings > Privacy & Security > Device Encryption. On older Windows: Control Panel > System and
   Security > BitLocker Drive Encryption. Wait until decryption finishes, then restart once. Some Windows versions
   can't turn it back on.
2. Turn off Fast Startup, which leaves the Windows disk locked. In a terminal run as administrator:
   `powercfg /h off`

## 6. Boot from the stick

Plug in the installer stick and restart. Press the boot menu key repeatedly as the PC starts, then pick the stick.

| Brand | Usual key |
|---|---|
| Dell, Lenovo, Acer, Gigabyte | F12 |
| HP | F9 or Esc |
| ASUS | F8 (desktop), Esc (laptop) |
| MSI | F11 |

If the screen stays black after you start Ubuntu, restart and choose "Ubuntu (safe graphics)".

## 7. Install

On a new laptop, choose Try Ubuntu first and check that Wi-Fi, sound and the touchpad work.

The two versions have different installers. Choose:

| Step | 24.04 | 20.04 |
|---|---|---|
| Installer update | Skip | not shown |
| Apps | Default selection | Normal installation |
| Third-party software (drivers, media) | Turn on both | Turn it on |
| Only Ubuntu on the disk | Erase disk and install Ubuntu | Erase disk and install Ubuntu |
| Keep Windows on the same disk | Install Ubuntu alongside Windows Boot Manager | Same |
| Keep the old Ubuntu, add this one | Install Ubuntu alongside, after [making space](existing_ubuntu.md#2-add-a-second-ubuntu) | Same |
| Keep Windows, replace the old Ubuntu | Manual installation, steps below | Something else, steps below |
| Keep an existing `/home` partition | Manual installation | Something else |

"Erase disk" also erases Windows if it is on that disk. When the installer finds an older Ubuntu, it preselects
"alongside", which keeps the old one too.

**To replace only the old Ubuntu:** in the partition list, select the partition labelled with the old Ubuntu version,
press Change, set Ext4 and mount point `/`, and tick Format if it isn't ticked. Leave every other partition as it is.

**With more than one disk, check the disk before every Next.** The list can start on the Windows disk, and 24.04 shows
only a name and a size. The last screen before installing names the disk that will change. If you are unsure, shut
down and unplug the disk you want to keep.

When it finishes, restart and remove the stick.

If the installer says:

- **Turn off BitLocker to continue:** do section 5, or erase the disk.
- **RST is enabled:** set the disk controller to AHCI in the BIOS. If you keep Windows, follow
  https://ubuntu.com/desktop/docs/en/latest/how-to/reconfigure-windows-to-use-ahci/ first, or Windows may not start.

## 8. First start

Update, then restart:

```
sudo apt update && sudo apt full-upgrade -y
```

**If Ubuntu offers a newer version** ("Ubuntu 26.04 LTS Upgrade Available"), choose Don't Upgrade. Your ROS release
doesn't run on it. To stop the offers:

```
sudo sed -i 's/^Prompt=.*/Prompt=never/' /etc/update-manager/release-upgrades
```

To upgrade on purpose later, see section 4 of [existing_ubuntu.md](existing_ubuntu.md).

**NVIDIA graphics card only.** Run `nvidia-smi`. If it doesn't list the card, install the driver and restart:

```
sudo ubuntu-drivers install
```

If it asks for a Secure Boot password, a blue screen appears at the next start: choose Enroll MOK and type that
password. If you skip it, the driver doesn't load.

**C++ and Python tools:**

```
sudo apt install -y build-essential cmake ninja-build gdb ccache git curl python3-venv clangd-18 clang-format-18 fonts-firacode
```

**ROS:** follow the official page for your version.

- ROS 2 Jazzy: https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html
- ROS 1 Noetic: https://wiki.ros.org/noetic/Installation/Ubuntu

**Restore your files.** Plug in `BACKUP`, unpack the old home folder beside the new one, and copy back only what you
need. Old settings files can break newer programs.

```
mkdir ~/old_home
tar -xf /media/$USER/BACKUP/home.tar -C ~/old_home
```

SSH keys and git settings:

```
mkdir -p ~/.ssh
cp -a ~/old_home/.ssh/. ~/.ssh/
cp ~/old_home/.gitconfig ~/
```

**New to git on this PC?** Set your name, make a key, and add the printed key to your GitHub account:

```
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
ssh-keygen -t ed25519
cat ~/.ssh/id_ed25519.pub
```

**Windows clock wrong after using Ubuntu?** Run `timedatectl set-local-rtc 1`.
