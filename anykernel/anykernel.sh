### AnyKernel3 Script for Xiaomi 14 (houji) - DesireKiss Memcomp Edition
## Pure boot_a/boot_b kernel-only flash — leaves vendor_boot and init_boot untouched!

### AnyKernel setup
properties() { '
kernel.string=Xiaomi 14 (houji) GKI 6.1 - DesireKiss Memcomp (LZ4KDS + BBRv3 + ROCCET + Zstd1.6 + FullLTO)
do.devicecheck=0
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=houji
device.name2=
device.name3=
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties

### AnyKernel install
# Targets ONLY boot partition (no vendor_boot or init_boot modification needed,
# because kernel patch 0032 returns -EEXIST for external zram/zsmalloc modules).
BLOCK=boot;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

# Import functions/variables and setup patching (DO NOT REMOVE)
. tools/ak3-core.sh;

split_boot;
flash_boot;
## end boot install
