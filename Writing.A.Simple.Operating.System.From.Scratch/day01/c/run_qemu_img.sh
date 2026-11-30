#!/usr/bin/bash

qemu-system-x86_64 \
    -bios /usr/share/ovmf/OVMF.fd \
    -drive file=disk.img,format=raw,media=disk \
    -m 256

