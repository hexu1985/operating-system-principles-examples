#!/usr/bin/bash

sudo mount -o loop disk.img mnt
cat mnt/memmap
#sudo umount mnt
