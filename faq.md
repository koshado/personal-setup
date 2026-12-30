# Partition and boot FAQ

For drivers, Wi-Fi, packages and ROS, see [Problems after installing](troubleshooting.md).

`DISK` and `DISKpN` stand for your own disk and partition names. `DISKpN` is partition number N on an NVMe disk; a SATA
disk has no `p`, as in `/dev/sda3`. Find yours by size and model each time you start the PC:

```
lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINT
```

- [How do I merge several Ubuntu partitions into one?](#how-do-i-merge-several-ubuntu-partitions-into-one)
- [How do I restore the full backup?](#how-do-i-restore-the-full-backup)
- [I queued GParted operations in the wrong order](#i-queued-gparted-operations-in-the-wrong-order)
- [GParted shows a red "!" on some partitions](#gparted-shows-a-red--on-some-partitions)
- [GParted reports an error during Apply](#gparted-reports-an-error-during-apply)
- [How do I look at the Ubuntu partition from the installer stick?](#how-do-i-look-at-the-ubuntu-partition-from-the-installer-stick)
- [I mounted a partition on `/` instead of `/mnt`](#i-mounted-a-partition-on--instead-of-mnt)
- [The disk name changed after a restart](#the-disk-name-changed-after-a-restart)
- [The USB stick is missing from the boot menu](#the-usb-stick-is-missing-from-the-boot-menu)
- [Ubuntu does not start after moving partitions](#ubuntu-does-not-start-after-moving-partitions)
- [The PC stops at a `grub>` prompt after I removed an Ubuntu](#the-pc-stops-at-a-grub-prompt-after-i-removed-an-ubuntu)
- [An old "ubuntu" entry is still in the boot menu](#an-old-ubuntu-entry-is-still-in-the-boot-menu)
- [Windows or another Ubuntu is missing from the GRUB menu](#windows-or-another-ubuntu-is-missing-from-the-grub-menu)
- [Can I keep a data partition that both systems use?](#can-i-keep-a-data-partition-that-both-systems-use)

## How do I merge several Ubuntu partitions into one?

This moves the partition Ubuntu runs from, so it needs the installer stick and a full backup. The partitions must be on
the same disk. The example merges a partition mounted at `~/ws` into the main one, which needs enough free space for the
copy.

**1. Copy the files into the main partition.** In the installed Ubuntu, close every program that uses the folder, then:

```
sudo rsync -aHAX --info=progress2 --exclude='lost+found' --exclude='.Trash-*' ~/ws/ ~/ws_new/
```

Compare the two. This changes nothing and should print nothing:

```
sudo rsync -aHAXni --delete --exclude='lost+found' --exclude='.Trash-*' ~/ws/ ~/ws_new/
```

**2. Remove the old mount.** Open `/etc/fstab` and delete the line for the old partition:

```
sudo cp /etc/fstab /etc/fstab.before-merge
sudo nano /etc/fstab
sudo findmnt --verify
```

A warning about the swap file is normal. Restart. `~/ws` should now be an empty folder. Put the copy in its place:

```
rmdir ~/ws && mv ~/ws_new ~/ws && df -h ~/ws
```

The `df` line should end in `/`. If `rmdir` refuses, stop: the old partition is still mounted or the folder isn't empty.
Open your projects and check that they work before you go on.

**3. Back up the main partition** to an external drive. A copy of the workspace is not enough, because the main
partition is about to move. Run this in the installed Ubuntu, not from the installer stick, which would back up itself.

```
sudo tar --one-file-system --acls --xattrs --exclude=./swapfile --exclude=./swap.img -cpf /media/$USER/BACKUP/ubuntu-full.tar -C / . ./boot/efi
```

"Socket ignored" and "file changed as we read it" are fine. "Cannot write" or "No space left" means the backup failed.
The backup leaves out other partitions. If you have a separate `/home`, or a data partition you will shrink, copy its
files to the drive too.

Check that the whole backup file can be read:

```
sudo tar -tf /media/$USER/BACKUP/ubuntu-full.tar > /dev/null && echo OK
```

The file holds your saved logins and SSH keys unencrypted, so keep the drive somewhere safe. Eject and unplug it now.
If you need the backup later, see [How do I restore the full backup?](#how-do-i-restore-the-full-backup)

**4. Queue the changes in GParted.** Start from the installer stick, choose Try Ubuntu, open GParted and select the disk
by size. Queue in this order:

1. Delete the old partition you copied.
2. Shrink any data partition that should give up space. Do this **before** moving anything, or the space ends up in the
   wrong place.
3. Move the small EFI partition fully left, if it is between the free space and the main partition. Its size must not
   change.
4. Extend the main ext4 partition: drag only its **left edge** fully left.

**5. Check before you click Apply:**

- The correct disk is selected.
- The operations are in the order above.
- The final sizes are right, with only a few MiB unallocated.
- No partition on that disk has a key icon, which means it is in use. Right-click it > Unmount or Swapoff.
- The charger is connected and the backup drive is unplugged.

Nothing is written to the disk until you click Apply. Moving a large partition can take a long time and may look
stuck. Don't cancel it, close the lid or let the PC sleep.

**6. Start Ubuntu and check.** Both lines should show the new size and end in `/`:

```
df -h / ~/ws
```

## How do I restore the full backup?

This is for `ubuntu-full.tar`, made in step 3 of
[the merge entry](#how-do-i-merge-several-ubuntu-partitions-into-one). To restore `home.tar`, see section 8 of
[install_ubuntu.md](install_ubuntu.md).

### Only some files

In the installed Ubuntu, plug in the backup drive. Unpack the folder you need beside your current files, then copy back
what you want. The path starts with `./`, and searching a large backup takes a few minutes:

```
mkdir ~/restored
tar -xf /media/$USER/BACKUP/ubuntu-full.tar -C ~/restored ./home/YOUR_NAME/FOLDER
```

### The whole system

Use this when Ubuntu's partition is damaged or gone. It erases that partition, so first copy off any newer files
[you can still read](#how-do-i-look-at-the-ubuntu-partition-from-the-installer-stick).

**1. Start from an installer stick with the same Ubuntu version as the backup.** A newer one can create a partition that
the old Ubuntu's GRUB can't read. Choose Try Ubuntu, plug in the backup drive and open it in Files.

**2. Find the old UUID.** This prints the old `/etc/fstab`. You need the UUID on the line for `/`:

```
tar --occurrence=1 -xOf /media/$USER/BACKUP/ubuntu-full.tar ./etc/fstab
```

**3. Find Ubuntu's partition** by size and model. If it is gone, make a new ext4 partition in the unallocated space with
GParted.

```
lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINT
```

**4. Format it with the old UUID,** so the boot files and `/etc/fstab` still find it. This erases the partition, so
check the name again before you press Enter:

```
sudo mkfs.ext4 -U OLD_UUID /dev/DISKpN
```

**5. Mount it.** The second command must show your partition. If it prints nothing, stop, or the backup unpacks into the
live session:

```
sudo mount /dev/DISKpN /mnt
findmnt /mnt
```

**6. Unpack the backup.** This leaves the EFI partition as it is, because Windows may use it too:

```
sudo tar --acls --xattrs --xattrs-include='*' --numeric-owner --exclude=./boot/efi -xpf /media/$USER/BACKUP/ubuntu-full.tar -C /mnt
sudo mkdir -p /mnt/boot/efi
sudo umount /mnt
```

`tar` should print no errors. `umount` can take a few minutes while the last files are written. Then restart without the
stick. If the PC doesn't find Ubuntu, see [the entry on that](#ubuntu-does-not-start-after-moving-partitions).

**7. Make the swap file again.** The backup leaves it out. In the restored Ubuntu, see its name, which is `/swapfile` or
`/swap.img`:

```
grep swap /etc/fstab
```

Put that name in all four places:

```
sudo fallocate -l 4G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile
```

**If the EFI partition was erased too,** make a 512 MB FAT32 partition in GParted and give it the `boot` and `esp`
flags. Do this after step 6. `DISKpN` is Ubuntu's partition and `DISKpE` the new EFI partition:

```
sudo mount /dev/DISKpN /mnt
sudo mount /dev/DISKpE /mnt/boot/efi
sudo tar -xf /media/$USER/BACKUP/ubuntu-full.tar -C /mnt ./boot/efi/EFI/ubuntu
lsblk -f
sudo nano /mnt/etc/fstab
```

In the `/boot/efi` line, put the new EFI partition's UUID from `lsblk -f`. Then run `sudo umount -R /mnt` and create the
boot entry as in [the entry on Ubuntu not starting](#ubuntu-does-not-start-after-moving-partitions). This brings
back only Ubuntu; if Windows started from the same EFI partition, repair it with a Windows installer stick.

## I queued GParted operations in the wrong order

If you haven't clicked Apply, nothing has changed. Use Undo to remove operations from the end of the list, or close
GParted and start again.

## GParted shows a red "!" on some partitions

Often this is harmless. A "Microsoft reserved partition" has no normal filesystem, so the warning is expected there.

For a FAT32 EFI partition, start from the installer stick, find the partition's name with `lsblk -f`, and run a
read-only check:

```
sudo fsck.fat -n -v /dev/DISKpN
```

If it ends with a file and cluster count and reports no errors, the filesystem is healthy. If it reports errors, fix
them before you move the partition.

## GParted reports an error during Apply

Don't retry, restart or format anything. Save the details from GParted to a USB drive, because files saved in the live
session are lost at a restart. Take a photo of the window too. Leave the PC on until you know which operation failed,
and show that file to anyone you ask for help. If Ubuntu's partition can't be saved,
[restore the full backup](#how-do-i-restore-the-full-backup).

## How do I look at the Ubuntu partition from the installer stick?

Choose Try Ubuntu, find the partition's name with `lsblk -f`, and mount it read-only at `/mnt`:

```
sudo mount -o ro,noload /dev/DISKpN /mnt
sudo ls /mnt/home
```

Unmount it when you are done. The second command should print nothing:

```
sudo umount /mnt
findmnt -S /dev/DISKpN
```

## I mounted a partition on `/` instead of `/mnt`

This happens when you type `/` instead of `/mnt` on the installer stick. It gives no error, and the partition stays
mounted even after `umount /mnt`.

Don't click Apply in GParted, and don't run `umount /`. Close GParted without applying and start the installer stick
again. Queued operations are lost, so add them again.

## The disk name changed after a restart

This is normal on a PC with more than one NVMe disk: their numbers can swap at each start. Find the disk by size and
model before every command that needs a name:

```
lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINT
```

## The USB stick is missing from the boot menu

1. Plug the stick directly into the PC, not through a hub.
2. Turn the PC fully off, wait 10 seconds, then start it and open the boot menu.
3. Try another USB port.
4. If it is still missing, look for it in the boot options in the BIOS.

## Ubuntu does not start after moving partitions

**The PC doesn't find Ubuntu:** its boot entry may need to be created again. Start from the installer stick, choose Try
Ubuntu, and find the disk and the number of its "EFI System" partition:

```
sudo fdisk -l
```

On 20.04, connect to the internet and run `sudo apt install efibootmgr` first. Then put in your disk and partition
number:

```
sudo efibootmgr -c -d /dev/DISK -p EFI_PARTITION_NUMBER -L ubuntu -l '\EFI\ubuntu\shimx64.efi'
```

**Ubuntu starts in emergency mode:** `/etc/fstab` probably still has a line for a partition you deleted. Emergency mode
often gives no way to log in, so fix it from the installer stick. Choose Try Ubuntu, find Ubuntu's partition with
`lsblk -f`, and open the file:

```
sudo mount /dev/DISKpN /mnt
sudo nano /mnt/etc/fstab
```

Delete the line, save, and unmount:

```
sudo umount /mnt
```

## The PC stops at a `grub>` prompt after I removed an Ubuntu

The PC still starts the menu of the Ubuntu you deleted. Your other systems are not damaged.

**Windows is left:** open the PC's boot menu and pick Windows Boot Manager. Then put it first in the BIOS boot order.

**Another Ubuntu is left:** list the partitions at the prompt:

```
ls
```

Try each one, such as `(hd0,gpt4)`, until this lists a file named `grub.cfg`:

```
ls (hd0,gpt4)/boot/grub/
```

Open that Ubuntu's menu with the same name:

```
configfile (hd0,gpt4)/boot/grub/grub.cfg
```

Once Ubuntu has started, make the change permanent:

```
sudo grub-install && sudo update-grub
```

## An old "ubuntu" entry is still in the boot menu

It does no harm. To delete it, start the Ubuntu you kept. Use the installer stick with Try Ubuntu only if no Ubuntu is
left on the PC. List the entries:

```
sudo efibootmgr -v
```

If the command is missing, connect to the internet and run `sudo apt install efibootmgr`. Two Ubuntus can both be called
"ubuntu". `BootCurrent` is the one running now, so don't delete that one. On the installer stick it is the stick itself.
If you can't tell which entry is old, leave them all.

Then put in the four characters after `Boot` in the old entry:

```
sudo efibootmgr -b NUMBER -B
```

## Windows or another Ubuntu is missing from the GRUB menu

GRUB is the menu that lists the systems when the PC starts. You can always start Windows from the PC's own boot menu
instead. To add a missing system to GRUB, start the Ubuntu whose menu shows and open the settings file:

```
sudo nano /etc/default/grub
```

Set or add this line, then save:

```
GRUB_DISABLE_OS_PROBER=false
```

Then run:

```
sudo update-grub
```

## Can I keep a data partition that both systems use?

Yes, formatted as NTFS. Shut Windows down fully before you resize it from Linux. If GParted refuses, the usual causes
are hibernation, Fast Startup, BitLocker or filesystem errors. Fix those in Windows, then try again. Windows may check
the disk at its next start after a resize.
