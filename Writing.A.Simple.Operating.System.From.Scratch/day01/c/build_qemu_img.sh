#!/usr/bin/bash

qemu-img create -f raw disk.img 200M
mkfs.fat -n 'MIKAN OS' -F 32 -s 1 -f 2 -R 32 disk.img
mkdir -p mnt
sudo mount -o loop disk.img mnt
sudo mkdir -p mnt/EFI/BOOT
sudo cp hello.efi mnt/EFI/BOOT/BOOTX64.EFI
sleep 1
sudo umount mnt
