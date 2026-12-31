# Problems after installing

Common problems once Ubuntu runs. For partitions, GRUB and booting, see the [FAQ](faq.md). Commands work on 20.04 and
24.04 unless an entry says otherwise.

If your problem isn't here, look for the first red line around the time it happened. The second command shows the
previous session, for after a freeze or crash:

```
journalctl -b -p err
journalctl -b -1 -e
```

**Screen and start**

- [The screen is black after a driver or kernel update](#the-screen-is-black-after-a-driver-or-kernel-update)
- [`nvidia-smi` couldn't communicate with the NVIDIA driver](#nvidia-smi-couldnt-communicate-with-the-nvidia-driver)
- [The login screen comes back after I type my password](#the-login-screen-comes-back-after-i-type-my-password)
- [The PC is frozen](#the-pc-is-frozen)

**Network and devices**

- [There is no Wi-Fi](#there-is-no-wi-fi)
- [The internet stops when I plug in a robot or sensor](#the-internet-stops-when-i-plug-in-a-robot-or-sensor)
- [Permission denied on `/dev/ttyUSB0`](#permission-denied-on-devttyusb0)

**Packages and disk**

- [Could not get lock `/var/lib/dpkg/lock-frontend`](#could-not-get-lock-varlibdpkglock-frontend)
- [Unmet dependencies, or held broken packages](#unmet-dependencies-or-held-broken-packages)
- [`EXPKEYSIG` or `NO_PUBKEY` from packages.ros.org](#expkeysig-or-no_pubkey-from-packagesrosorg)
- [`externally-managed-environment` from pip](#externally-managed-environment-from-pip)
- [The disk is full](#the-disk-is-full)

**ROS and building**

- [The build is killed, or the PC hangs while building](#the-build-is-killed-or-the-pc-hangs-while-building)
- [`No module named 'catkin_pkg'` or `'em'`](#no-module-named-catkin_pkg-or-em)
- [Two PCs don't see each other's ROS 2 topics](#two-pcs-dont-see-each-others-ros-2-topics)
- [RViz closes at once on 24.04](#rviz-closes-at-once-on-2404)
- [VS Code is unable to watch for file changes](#vs-code-is-unable-to-watch-for-file-changes)

## The screen is black after a driver or kernel update

Start the kernel that worked before. Press Esc repeatedly while the PC starts until the GRUB menu shows, then choose
Advanced options for Ubuntu and the second-newest version. If Esc opens a `grub>` prompt, type `normal` and press Enter,
then Esc once.

If every kernel gives a black screen, choose one that ends in "(recovery mode)", then "root", and remove the NVIDIA
driver:

```
mount -o remount,rw /
apt purge '~n^nvidia-'
reboot
```

Ubuntu then uses its built-in driver. Update the system and install the NVIDIA driver again as in section 8 of
[install_ubuntu.md](install_ubuntu.md).

## `nvidia-smi` couldn't communicate with the NVIDIA driver

The driver is installed but not loaded. Secure Boot blocks it when its key isn't enrolled, or it wasn't built for the
new kernel. Check whether Secure Boot is on, then install the driver again:

```
mokutil --sb-state
sudo apt update && sudo apt full-upgrade -y
sudo ubuntu-drivers install
```

Restart. If a blue screen appears, choose Enroll MOK and type the password you set. It appears only once. If you missed
it, ask for it again, set a new password and restart:

```
sudo mokutil --import /var/lib/shim-signed/mok/MOK.der
```

Don't use the `.run` installer from NVIDIA's website. It overwrites Ubuntu's driver files and has to be repeated after
kernel updates.

## The login screen comes back after I type my password

The desktop can't start. Press Ctrl+Alt+F3, log in there, and check the two usual causes:

```
df -h /
ls -l ~/.Xauthority
```

- **The disk is 100% full:** free some space as in [The disk is full](#the-disk-is-full).
- **`.Xauthority` belongs to root:** a graphical program was run with `sudo`. Run `sudo chown $USER: ~/.Xauthority`.

Press Ctrl+Alt+F1 to go back to the login screen. If neither is the cause, choose the other session type with the ⚙ on
the login screen.

## The PC is frozen

1. Wait a minute. A build that used all the memory often recovers.
2. Press Ctrl+Alt+F3. If a text login appears, log in, run `top`, note the PID of the busy program and run `kill PID`.
3. If nothing reacts, hold Alt+PrtSc and press S, U, B, one second apart. This saves open files to disk, makes the disk
   read-only and restarts. It is safer than holding the power button. On many laptops you also have to hold Fn.

Then see what happened with `journalctl -b -1 -e`.

## There is no Wi-Fi

Get online first: connect your phone by USB and turn on USB tethering. Then update, restart, and see which chip you have
and whether a driver is in use:

```
sudo apt update && sudo apt full-upgrade -y
lspci -nnk | grep -iA3 network
```

If there is no "Kernel driver in use" line, the kernel is too old for the chip. Install the newer one for your version
and restart:

- 24.04: `sudo apt install linux-generic-hwe-24.04`
- 20.04: `sudo apt install linux-generic-hwe-20.04`

A Wi-Fi chip newer than about 2022 may still not work on 20.04. Use a USB Wi-Fi adapter that lists Linux support.

## The internet stops when I plug in a robot or sensor

Ubuntu sends internet traffic to the cable, because wired connections come first. Give the cable a fixed address and
tell Ubuntu that it doesn't lead to the internet. Find the port's name, which starts with `en`:

```
nmcli device
```

Use an address in the same range as the device, but not the device's own. For a sensor at `192.168.1.50`:

```
sudo nmcli con add type ethernet con-name robot ifname PORT ipv4.method manual ipv4.addresses 192.168.1.10/24 ipv4.never-default yes ipv6.method disabled
sudo nmcli con up robot
ping -c 3 192.168.1.50
```

If your Wi-Fi also uses `192.168.1.x`, the two clash. Change the range of one of them.

## Permission denied on `/dev/ttyUSB0`

Your user isn't in the group that may use serial ports. Add it, then log out and back in:

```
sudo usermod -aG dialout $USER
```

`ttyUSB0` and `ttyUSB1` can swap when you plug things in again. In config files, use the fixed name from this list:

```
ls -l /dev/serial/by-id/
```

## Could not get lock `/var/lib/dpkg/lock-frontend`

Another program is installing something, usually Ubuntu's automatic updates just after you start the PC. Wait a few
minutes and try again. Don't delete the lock file: two installers at once can break the package system.

If it says "dpkg was interrupted", an earlier install was cut off. Finish it:

```
sudo dpkg --configure -a
```

## Unmet dependencies, or held broken packages

```
sudo apt --fix-broken install
apt-mark showhold
apt policy PACKAGE
```

The first repairs a half-finished install. The second lists packages you froze; release one with `sudo apt-mark unhold
PACKAGE`. The third shows where a package comes from. The usual cause is a source meant for another Ubuntu version. List
your extra sources and look for the wrong name (`focal` is 20.04, `noble` is 24.04):

```
grep -rE '^(deb|URIs|Suites)' /etc/apt/sources.list.d/
```

Delete that file from `/etc/apt/sources.list.d/`, then run `sudo apt update`. Read the list of packages apt wants to
remove before you confirm. If it includes `ubuntu-desktop` or your ROS packages, answer no.

## `EXPKEYSIG` or `NO_PUBKEY` from packages.ros.org

The key that signs the ROS packages expired, or yours is too old. It has happened twice, in 2021 and 2025. ROS now has a
package that keeps the key up to date. Delete the old ROS source first, because two files for the same source clash:

```
ls /etc/apt/sources.list.d/ | grep ros
sudo rm /etc/apt/sources.list.d/NAME_FROM_THE_LIST
```

- **ROS 2:** do the "Enable required repositories" step of the
  [Jazzy install page](https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html) again.
- **ROS 1 on 20.04:** download the newest `ros-apt-source_..focal_all.deb` from
  https://github.com/ros-infrastructure/ros-apt-source/releases and install it with
  `sudo apt install ~/Downloads/ros-apt-source_*.deb`.

Then run `sudo apt update`.

## `externally-managed-environment` from pip

24.04 doesn't let pip install into the system's Python, because that can break Ubuntu's own programs. Use a virtual
environment per project:

```
python3 -m venv .venv
source .venv/bin/activate
pip install PACKAGE
```

For ROS 2, make it in the workspace folder with `--system-site-packages`, so that it still finds the ROS packages. Build
with `python3 -m colcon`; after a plain `colcon build`, your nodes don't find what you installed with pip:

```
python3 -m venv --system-site-packages .venv
source .venv/bin/activate
pip install PACKAGE
python3 -m colcon build
```

Don't use `sudo pip` or `--break-system-packages`.

## The disk is full

See how full it is, then which folders are the largest:

```
df -h /
sudo du -xh --max-depth=2 / 2>/dev/null | sort -h | tail -20
```

These are safe to clear:

```
sudo apt autoremove --purge
sudo apt clean
sudo journalctl --vacuum-size=200M
rm -rf ~/.ros/log
```

With Docker, `docker system prune` removes stopped containers and unused images. Recordings (`.bag`, `.mcap`, `.db3`)
are often the largest files, so move those to another drive.

## The build is killed, or the PC hangs while building

The message is `c++: fatal error: Killed signal terminated program cc1plus`. The compiler ran out of memory because too
many files were built at once. Allow about 2 GB per job, so 4 jobs for 8 GB of free memory:

- **ROS 2:** `MAKEFLAGS=-j4 colcon build --executor sequential`
- **ROS 1:** `catkin_make -j4`
- **CMake:** `cmake --build build -j4`

## `No module named 'catkin_pkg'` or `'em'`

The build uses the wrong Python, usually conda's. ROS installed with apt doesn't work together with conda. Leave conda,
delete the build folders and build again:

```
conda deactivate
which python3
```

`which` must print `/usr/bin/python3`. If conda starts in every terminal, delete its block from `~/.bashrc` or
`~/.zshrc`.

## Two PCs don't see each other's ROS 2 topics

Both must be on the same network and print the same `ROS_DOMAIN_ID`. Empty counts as 0:

```
echo $ROS_DOMAIN_ID
```

Then test whether the network passes multicast, which ROS 2 uses to find other PCs. Start the first command on one PC,
then the second on the other. The first should print "Hello World!":

```
ros2 multicast receive
ros2 multicast send
```

If nothing arrives:

- **Firewall on:** check with `sudo ufw status`. If it is active, run both on each PC:

  ```
  sudo ufw allow in proto udp to 224.0.0.0/4
  sudo ufw allow in proto udp from 224.0.0.0/4
  ```

- **The Wi-Fi blocks multicast,** as office and school networks often do: use a cable or your own router, or name the
  other PC on each side with `export ROS_STATIC_PEERS=ITS_IP_ADDRESS`.

If you see a colleague's nodes instead, set your own number from 1 to 101 with `export ROS_DOMAIN_ID=42`.

## RViz closes at once on 24.04

The error says "Unable to create the rendering window". RViz can fail on Wayland, the display
system that 24.04 normally uses. Start it like this:

```
QT_QPA_PLATFORM=xcb rviz2
```

## VS Code is unable to watch for file changes

The folder holds more files than Ubuntu lets one user watch. Raise the limit:

```
echo fs.inotify.max_user_watches=524288 | sudo tee /etc/sysctl.d/60-watches.conf
sudo sysctl --system
```
