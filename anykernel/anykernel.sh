### AnyKernel3 Script for Xiaomi 14 (houji) - GKI 2.0 (android14-6.1)
## Targets boot partition (kernel-only on init_boot devices)

### AnyKernel setup
properties() { '
kernel.string=Xiaomi 14 (houji) GKI 6.1 - DesireKiss (BBRv3 + FQ/CAKE + Zstd1.6 + FullLTO)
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
# Xiaomi 14 uses A/B slots and a separate init_boot partition for ramdisk.
# Using BLOCK=boot + split_boot + flash_boot replaces ONLY the kernel Image
# in boot_a/boot_b, leaving init_boot (KernelSU LKM / Magisk / APatch) untouched.
BLOCK=boot;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

# Import functions/variables and setup patching (DO NOT REMOVE)
. tools/ak3-core.sh;

# Kernel-only install (no ramdisk unpack needed on GKI 2.0 boot partition)
split_boot;
flash_boot;
## end boot install
