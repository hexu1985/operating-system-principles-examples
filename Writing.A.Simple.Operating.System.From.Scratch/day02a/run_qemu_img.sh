#!/usr/bin/bash

#qemu-system-x86_64 \
#    -bios /usr/share/ovmf/OVMF.fd \
#    -drive file=disk.img,format=raw,media=disk \
#    -m 256

DISK_IMG=disk.img
# cp /usr/share/OVMF/OVMF_CODE.fd /tmp
# cp /usr/share/OVMF/OVMF_VARS.fd /tmp
OVMF_DIR=/tmp

qemu-system-x86_64 \
    -m 1G \
    -drive if=pflash,format=raw,readonly=on,file=$OVMF_DIR/OVMF_CODE.fd \
    -drive if=pflash,format=raw,file=$OVMF_DIR/OVMF_VARS.fd \
    -drive if=ide,index=0,media=disk,format=raw,file=$DISK_IMG \
    -device nec-usb-xhci,id=xhci \
    -device usb-mouse -device usb-kbd \
    -monitor stdio 
