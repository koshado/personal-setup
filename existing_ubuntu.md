# Add, replace, upgrade or remove Ubuntu

For a PC that already has Ubuntu, with or without Windows.

## 1. Choose

| You want | Do | What happens to the old Ubuntu |
|---|---|---|
| A newer Ubuntu, and the old one until the new one works | Add a second one, section 2 | Stays; you can remove it later |
| A newer Ubuntu, and no space for two | Replace it, section 3 | Erased |
| A newer Ubuntu with your files and most programs in place | Upgrade it, section 4 | Becomes the new version; ROS must be reinstalled |
| No Ubuntu, or one Ubuntu fewer | Remove it, section 5 | Erased |

For ROS work, add or replace instead of upgrading. Each ROS release is built for one Ubuntu version, so an upgrade
breaks the installed ROS and every workspace built with it.

Back up first, whichever you choose: section 3 of [install_ubuntu.md](install_ubuntu.md).

The `grub-install` and `efibootmgr` commands here are for PCs that start in UEFI mode, which most do. On those,
`ls /sys/firmware/efi` lists some files.

## 2. Add a second Ubuntu

**Make space.** Leave at least 25 GB **unallocated**, or 100 GB if you build code. Ubuntu can't shrink the partition it
runs from, so use the installer stick:

1. Do sections 2 to 4 of [install_ubuntu.md](install_ubuntu.md), and section 5 if the PC also has Windows. Then start
   from the stick and choose Try Ubuntu.
2. Open GParted and select the disk by size and model.
3. Shrink the old Ubuntu's ext4 partition by dragging its **right edge** left. Don't move its left edge.
4. Click Apply and wait until it finishes. Keep the charger connected.

To take the space from Windows instead, follow section 4 of [windows_to_ubuntu.md](windows_to_ubuntu.md).

**Install.** Do section 7 of [install_ubuntu.md](install_ubuntu.md) and choose "Install Ubuntu alongside". It uses the
largest unallocated space it finds. If that isn't the space you made, use Manual installation (24.04) or Something else
(20.04):

- Add one Ext4 partition with mount point `/` in the unallocated space.
- Leave the old Ubuntu's partitions as they are. Don't format them or give them a mount point.
- Give each Ubuntu its own home folder. Settings files from one version can break programs in the other.

**Two Ubuntus on one disk share one GRUB menu.** The menu normally comes from the one installed last. A GRUB update in
the other one can switch it.

- To choose which Ubuntu's menu shows, start that Ubuntu and run:

  ```
  sudo grub-install && sudo update-grub
  ```

- After the other Ubuntu gets a new kernel, run `sudo update-grub` in the Ubuntu whose menu shows. Until then, the menu
  starts the other one with its old kernel.

If the menu lists only one of them, see [faq.md](faq.md#windows-or-another-ubuntu-is-missing-from-the-grub-menu).

## 3. Replace the old Ubuntu

This erases the old Ubuntu and keeps every other system. Do [install_ubuntu.md](install_ubuntu.md) from the start. In
section 7:

- **Ubuntu is the only system on the disk:** choose Erase disk and install Ubuntu.
- **Windows or another Ubuntu is on the disk too:** follow "To replace only the old Ubuntu". 20.04 may also offer "Erase
  Ubuntu ... and reinstall", which does the same. 24.04 doesn't.

If the old Ubuntu is split over several partitions, back them all up and delete them in the installer's partition list,
but not the EFI partition. Those that were next to each other become one unallocated space. Add one Ext4 partition with
mount point `/` there.

## 4. Upgrade in place

Ubuntu upgrades one LTS version at a time: 20.04 to 22.04, then 22.04 to 24.04. Repeat the steps for each one, and stop
at the version your ROS needs.

1. Remove ROS. Put in your release, such as `humble`:

   ```
   sudo apt remove '~nros-RELEASE-*' && sudo apt autoremove
   ```

2. Install all updates, then restart:

   ```
   sudo apt update && sudo apt full-upgrade -y
   ```

3. Allow upgrades. [install_ubuntu.md](install_ubuntu.md) may have turned them off:

   ```
   sudo sed -i 's/^Prompt=.*/Prompt=lts/' /etc/update-manager/release-upgrades
   ```

4. See which version it offers. This changes nothing:

   ```
   do-release-upgrade -c
   ```

5. Connect the charger and start the upgrade. Don't close the lid or turn the PC off until it asks to restart:

   ```
   sudo do-release-upgrade
   ```

Afterwards:

- Check the version with `lsb_release -d`.
- Turn the extra software sources you need back on. The upgrade disables all that don't come from Ubuntu, and each one
  must support the new version.
- Install the ROS release for the new version. Delete `build`, `install` and `log` in each ROS 2 workspace (`build` and
  `devel` for ROS 1), then build again.
- Create your Python virtual environments again, because the Python version changed.
- Stop further offers, as in section 8 of [install_ubuntu.md](install_ubuntu.md).

## 5. Remove Ubuntu

Change what the PC starts **before** you delete anything. Otherwise it can stop at a `grub>` prompt.

Never delete the EFI partition that the system you keep starts from. Windows and Ubuntu often share one.

### Keep only Windows

1. In the BIOS boot order, put Windows Boot Manager first. Restart and check that Windows starts by itself.
2. In Windows, right-click Start > Disk Management. Find the Ubuntu partitions by size; they have no drive letter.
3. Right-click each one > Delete Volume. Leave the EFI and Recovery partitions.
4. To give the space to C:, right-click C: > Extend Volume. This works only if the space is directly to the right of C:.
   Otherwise, make a new volume in it.

An "ubuntu" entry can stay in the boot menu. It does no harm. To delete it, see
[faq.md](faq.md#an-old-ubuntu-entry-is-still-in-the-boot-menu).

### Keep another Ubuntu

1. Start the Ubuntu you want to **keep**. Note its partitions, which must stay:

   ```
   findmnt / ; findmnt /boot/efi
   ```

2. If its `/etc/fstab` mounts a partition you are about to delete, remove that line.
3. Make the PC start from this Ubuntu's menu:

   ```
   sudo grub-install && sudo update-grub
   ```

4. Restart and check that the same Ubuntu starts.
5. Start from the installer stick, choose Try Ubuntu, and delete the other Ubuntu's partition in GParted.
6. To give the space to the Ubuntu you keep, extend its partition in GParted before you leave the stick. If the space is
   to its right, drag its **right edge**. If it is to its left, the whole partition has to move: follow steps 3 to 6 of
   [the merge entry in faq.md](faq.md#how-do-i-merge-several-ubuntu-partitions-into-one).
7. Start the Ubuntu you kept and run `sudo update-grub`, which takes the deleted one off the menu.
