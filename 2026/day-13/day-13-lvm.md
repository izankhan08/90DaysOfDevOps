# Day 13 – Linux Volume Management (LVM)

**Date:** December 13, 2026  
**Environment:** Ubuntu 24.04 (WSL2)  
**Challenge:** 90 Days of DevOps – TrainWithShubham  
**Practical Status:** Completed and Verified

## Objective

Understand Linux Logical Volume Management by creating a physical volume, volume group and logical volume, mounting an EXT4 filesystem, and extending it online while preserving existing test data.

## Task 1 – Check Current Storage

```bash
sudo -i
whoami
lsblk
pvs
vgs
lvs
df -h
losetup -f
dmsetup version
```

Observations:
- Root access was confirmed.
- No existing LVM volumes were listed.
- `/dev/sdd` hosted the root filesystem, `/dev/sdc` was swap, and `/dev/sdb` was used for WSL kernel headers.
- A free loop device and device-mapper support were available.
- Existing system disks were not modified.

![Initial storage check](initial-storage-check.png)

## Virtual Disk Setup

A dedicated 1 GiB image was used instead of an existing system disk.

```bash
dd if=/dev/zero of=/tmp/disk1.img bs=1M count=1024 conv=excl
ls -lh /tmp/disk1.img
losetup --find --show -P /tmp/disk1.img
losetup -a
lsblk
losetup -j /tmp/disk1.img
```

Result: `/tmp/disk1.img` was successfully attached to `/dev/loop0` with a capacity of 1 GiB (1,073,741,824 bytes).

![Virtual disk setup](virtual-disk-setup.png)

## Task 2 – Create Physical Volume (PV)

```bash
pvcreate /dev/loop0
pvs
pvdisplay /dev/loop0
lsblk
```

Result: `/dev/loop0` was successfully initialized as an LVM2 physical volume of approximately 1 GiB.

![Physical volume](physical-volume.png)

## Task 3 – Create Volume Group (VG)

```bash
vgcreate devops-vg /dev/loop0
vgs
vgdisplay devops-vg
pvs
lsblk
```

Result:
- Volume group: `devops-vg`
- Physical volumes: 1
- Allocatable capacity: 1020 MiB
- Physical extent size: 4 MiB
- Total extents: 255

![Volume group](volume-group.png)

## Task 4 – Create Logical Volume (LV)

```bash
lvcreate -L 500M -n app-data devops-vg
lvs
vgs
lsblk
ls -l /dev/devops-vg/app-data
```

Result: `app-data` was created with a size of 500 MiB, leaving 520 MiB free in the volume group. The logical volume device resolved to `/dev/dm-0`.

![Logical volume](logical-volume.png)

## Task 5 – Format and Mount

```bash
mkfs.ext4 /dev/devops-vg/app-data
mkdir -p /mnt/app-data
mount /dev/devops-vg/app-data /mnt/app-data
df -h /mnt/app-data
lsblk -f
findmnt /mnt/app-data
echo "Day 13 - LVM Storage Test" > /mnt/app-data/test.txt
cat /mnt/app-data/test.txt
ls -lh /mnt/app-data/
```

Result:
- Filesystem: EXT4
- Mount point: `/mnt/app-data`
- Mount mode: read/write
- Filesystem size reported by `df`: 452M
- Available space: 417M
- Test file: `test.txt` (26 bytes)

![Format and mount](format-and-mount.png)

## Task 6 – Extend the Volume

```bash
lvs
vgs
df -h /mnt/app-data
cat /mnt/app-data/test.txt
lvextend -L +200M /dev/devops-vg/app-data
resize2fs /dev/devops-vg/app-data
lvs
vgs
df -h /mnt/app-data
lsblk
cat /mnt/app-data/test.txt
ls -lh /mnt/app-data/
findmnt /mnt/app-data
```

The logical volume was extended from 500 MiB (125 extents) to 700 MiB (175 extents). The mounted EXT4 filesystem was resized online to 179200 blocks of 4 KiB each. The existing test file remained readable with unchanged content.

| Parameter | Before | After |
|---|---:|---:|
| Logical volume | 500 MiB | 700 MiB |
| VG capacity | 1020 MiB | 1020 MiB |
| VG free space | 520 MiB | 320 MiB |
| Filesystem size (`df -h`) | 452M | 637M |
| Available filesystem space | 417M | 594M |
| Mount point | /mnt/app-data | /mnt/app-data |
| Test file size | 26 bytes | 26 bytes |

The filesystem capacity reported by `df` differs from the raw LV size because of filesystem overhead and accounting.

![Volume extension](volume-extension.png)

## Final Verification

```bash
whoami
losetup -j /tmp/disk1.img
pvs
vgs
lvs
lsblk
df -h /mnt/app-data
findmnt /mnt/app-data
cat /mnt/app-data/test.txt
```

```text
Day 13 - LVM Storage Test
```

Final storage hierarchy:

```text
/tmp/disk1.img (1 GiB)
└── /dev/loop0 (PV)
    └── devops-vg (VG: 1020 MiB)
        └── app-data (LV: 700 MiB)
            └── EXT4 → /mnt/app-data
```

![Final verification](final-verification.png)

## Troubleshooting and Lessons from Mistakes

| Mistake | Correct command or action |
|---|---|
| `dd` with `bs=1m` returned an invalid number error | Use `bs=1M` |
| `losetup -` returned a device error | Use `losetup -a` to list loop devices |
| `lvsdisplay` was not found | The detailed command is `lvdisplay`; `lvs` verified the volume successfully |
| `df -f /mnt/app-data` returned an invalid option error | Use `df -h /mnt/app-data` |

These command-entry mistakes did not prevent successful creation, mounting or extension of the practice volume.

## What I Learned

1. LVM separates physical storage (PV), pooled storage (VG), and flexible logical storage (LV), making capacity allocation easier.
2. `lvextend` increases the logical volume capacity, while `resize2fs` expands the EXT4 filesystem to use the additional space.
3. A mounted EXT4 filesystem can be expanded online when sufficient VG space is available. Verification with `lvs`, `vgs`, `df`, `findmnt`, and a test file helps confirm the result.

## Conclusion

All six practical tasks were completed. A 500 MiB logical volume was created on a dedicated virtual disk, formatted, mounted, and extended to 700 MiB without unmounting it. The existing test data was preserved. This lab used a temporary loop-backed disk; persistent mounting across reboots was not configured.
