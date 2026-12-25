# From Windows to Ubuntu, keeping both

For a PC with Windows that should start either system. To erase Windows instead, use only
[install_ubuntu.md](install_ubuntu.md).

This guide adds the Windows steps and says when to use each section of the install guide.

## 1. Plan the disk

Use **one ext4 partition mounted at `/`** for all of Ubuntu. Keep workspaces as normal folders in your home folder.
Don't add a swap partition; Ubuntu uses a swap file.

Avoid separate partitions for workspaces or "extra" space. One fills up while another sits empty, and merging them later
means moving the whole system.

## 2. Check Windows

1. Press Win+R and run `msinfo32`. BIOS Mode must say **UEFI**. If it says Legacy, stop: this guide doesn't cover
   that PC.
2. See which drives are encrypted. In a terminal run as administrator:

   ```
   manage-bde -status
   ```

   Run it again after you turn BitLocker off in section 3. It should say Fully Decrypted.

3. Save the BitLocker recovery key somewhere off this PC: https://account.microsoft.com/devices/recoverykey

## 3. Back up and prepare

Do sections 1 to 5 of [install_ubuntu.md](install_ubuntu.md): choose the version, back up, write the installer stick,
turn off BitLocker and Fast Startup.

Don't skip `powercfg /h off` in section 5. Without it, Windows can leave its partitions in a state that Linux tools
refuse to resize.

## 4. Make space

**Ubuntu on the same disk as Windows:**

1. Right-click Start > Disk Management.
2. Right-click C: > Shrink Volume.
3. Enter the amount to shrink, in MB: the current size minus the size Windows should keep. 100 GB is 102400.
4. Leave the new space **unallocated**. Don't format it or give it a drive letter.

Shrink C: here, not with GParted. Don't move or delete the EFI, Microsoft reserved or Recovery partitions.

If Windows offers less space than you expect, files that can't be moved are in the way. Turn the page file off, restart,
shrink, then turn it back on.

**Ubuntu on its own disk:** leave the Windows disk alone. Write down the model and size of the disk Ubuntu will use.

## 5. Install

Start from the stick as in section 6 of [install_ubuntu.md](install_ubuntu.md). If the boot key doesn't work, use
Windows: Settings > System > Recovery > Advanced startup > Use a device. In the first menu, don't pick "OEM install".

Then do section 7, with these choices:

| Ubuntu goes on | 24.04 | 20.04 |
|---|---|---|
| The Windows disk | Install Ubuntu alongside Windows Boot Manager | Same |
| Its own disk | Erase disk and install Ubuntu, then pick that disk | Same |
| Space you want to pick yourself | Manual installation | Something else |

- **Alongside** uses the largest unallocated space it finds. If another disk also has unallocated space, use the manual
  option.
- **Erase disk** is only for a disk without Windows. Recognise the disk by **model and size**, not by its device name.
- **Manual:** select the unallocated space, add one Ext4 partition with mount point `/`, and set "Device for boot
  loader installation" to the disk Ubuntu goes on. Don't format an EFI partition that Windows uses.
  If the disk is blank, 20.04 also needs an EFI System Partition of 512 MB; 24.04 adds it for you.

With two disks, an EFI partition on the Ubuntu disk keeps the systems independent. 24.04 uses the one on the disk you
set, and creates it if there is none. 20.04 can use the one on the Windows disk
[whatever you choose](https://bugs.launchpad.net/bugs/1396379). To prevent that, unplug the Windows disk or turn it off
in the BIOS while you install.

## 6. Check

1. Start Ubuntu, then Windows, then Ubuntu again.
2. In Ubuntu, check that the size is what you planned:

   ```
   df -h /
   ```

If the GRUB menu doesn't list Windows, or something else is wrong, see [faq.md](faq.md). Then continue with section 8 of
[install_ubuntu.md](install_ubuntu.md).
