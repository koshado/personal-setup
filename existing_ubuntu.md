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

This guide is for PCs that start in UEFI mode, which most do. To check, run `ls /sys/firmware/efi` in the installed
Ubuntu. If there is no such folder, don't follow section 5: deleting Ubuntu there can leave a PC that starts nothing.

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

- To choose which Ubuntu's menu shows, start that Ubuntu. On 24.04, first set `GRUB_DISABLE_OS_PROBER=false` as in
  [faq.md](faq.md#windows-or-another-ubuntu-is-missing-from-the-grub-menu), or the other systems can drop off the menu.
  Then run:

  ```
  sudo grub-install && sudo update-grub
  ```

- After the other Ubuntu gets a new kernel, run `sudo update-grub` in the Ubuntu whose menu shows. Until then, the menu
  starts the other one with its old kernel.

If the menu lists only one of them, see [faq.md](faq.md#windows-or-another-ubuntu-is-missing-from-the-grub-menu).

## 3. Replace the old Ubuntu

This erases the old Ubuntu and keeps every other system. Do [install_ubuntu.md](install_ubuntu.md) from the start. In
section 7:

- **The disk holds only this Ubuntu:** choose Erase disk and install Ubuntu. It erases every partition, data partitions
  included.
- **Anything else on the disk must stay,** such as Windows, another Ubuntu or a data partition: follow "To replace only
  the old Ubuntu". 20.04 may also offer "Erase Ubuntu ... and reinstall", which does the same. 24.04 doesn't.

If the old Ubuntu is split over several partitions, back them all up and delete them in the installer's partition list,
but not the EFI partition. Those that were next to each other become one unallocated space. Add one Ext4 partition with
mount point `/` there.

## 4. Upgrade in place

Ubuntu upgrades one LTS version at a time, so 20.04 goes to 22.04 first, then to 24.04. Do the steps once for each, and
stop at 24.04.

1. Remove ROS. Put in your release, such as `noetic`:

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

If it says "Could not calculate the upgrade", the file `/var/log/dist-upgrade/main.log` names the packages in the way.
Remove them and start it again.

Once you are on 24.04:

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

1. In the BIOS boot order, put Windows Boot Manager first. Restart and check that Windows starts by itself. If BitLocker
   is on, have the recovery key ready, because Windows may ask for it.
2. In Windows, right-click Start > Disk Management. Find the Ubuntu partitions by size; they have no drive letter.
3. Right-click each one > Delete Volume. Leave the EFI and Recovery partitions.
4. To give the space to C:, right-click C: > Extend Volume. This works only if the space is directly to the right of C:.
   Otherwise, make a new volume in it.

An "ubuntu" entry can stay in the boot menu. It does no harm. To delete it, see
[faq.md](faq.md#an-old-ubuntu-entry-is-still-in-the-boot-menu).

### Keep another Ubuntu

1. Start the Ubuntu you want to **keep**. Write down the UUIDs of its two partitions, which must stay. Don't rely on the
   device names, because they can change when you start from the stick:

   ```
   findmnt -no SOURCE,UUID / ; findmnt -no SOURCE,UUID /boot/efi
   ```

2. If its `/etc/fstab` mounts a partition you are about to delete, remove that line.
3. Make the PC start from this Ubuntu's menu. On 24.04, first set `GRUB_DISABLE_OS_PROBER=false` as in
   [faq.md](faq.md#windows-or-another-ubuntu-is-missing-from-the-grub-menu):

   ```
   sudo grub-install && sudo update-grub
   ```

4. Restart and check that the same Ubuntu starts.
5. Open the Disks app and see where the other Ubuntu's partition is. If it is to the **left** of the one you keep and
   you want its space, the partition you keep has to move. Back it up now, while it is running: step 3 of [the merge
   entry in faq.md](faq.md#how-do-i-merge-several-ubuntu-partitions-into-one).
6. Start from the installer stick, choose Try Ubuntu and open GParted. Right-click the other Ubuntu's partition >
   Information, and check that its UUID is **not** one you wrote down. Then delete it.
7. To give the space to the Ubuntu you keep:
   - Space to its right: drag its **right edge** fully right.
   - Space to its left: follow steps 4 and 5 of the merge entry. The partition you deleted is its "old partition".
8. Click Apply and wait until it finishes. Keep the charger connected.
9. Start the Ubuntu you kept and run `sudo update-grub`, which takes the deleted one off the menu.
