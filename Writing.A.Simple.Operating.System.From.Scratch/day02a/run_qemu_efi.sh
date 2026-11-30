#!/usr/bin/bash

output_efi=${HOME}/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/Loader.efi
mkdir -p esp/EFI/BOOT
cp ${output_efi} esp/EFI/BOOT/BOOTX64.EFI

# cp /usr/share/OVMF/OVMF_CODE.fd /tmp
# cp /usr/share/OVMF/OVMF_VARS.fd /tmp
OVMF_DIR=/tmp

#    -monitor stdio \
qemu-system-x86_64 \
    -bios /usr/share/ovmf/OVMF.fd \
    -drive if=pflash,format=raw,readonly=on,file=$OVMF_DIR/OVMF_CODE.fd \
    -drive if=pflash,format=raw,file=$OVMF_DIR/OVMF_VARS.fd \
    -drive format=raw,file=fat:rw:esp
