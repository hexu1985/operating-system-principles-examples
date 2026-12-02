
`Open` 没问题但文件不出现，说明问题不在你的代码逻辑，而在于 **QEMU 的 `fat:rw`（VVFAT）写回机制本身并不可靠**。它是一个长期处于 beta 状态的功能，存在已知的写入丢失或不同步问题。

### 根因：VVFAT 的写回是“尽力而为”，不是实时保证

QEMU 的 `fat:rw:` 依赖于 VVFAT 驱动来模拟 FAT 磁盘并尝试把客户机的块级写入“翻译”回宿主机文件。这个过程的复杂性在于，客户机（你的 UEFI 环境）并不知道底层是 VVFAT，它只是按标准 FAT 协议写数据块。VVFAT 需要事后推断哪些块对应哪个文件，这很容易出错。

有多个实际案例报告了与你完全相同的现象：
- 在 QEMU 中使用 `fat:rw:` 启动 ReactOS，**客户机内能成功创建和看到文件，但宿主机目录下就是没有**，最终被归因于 QEMU 的已知限制（例如不支持带空格的文件名，或写入被静默丢弃）。
- 另有报告指出，即使文件出现在宿主机上，**内容也可能是错误的**（例如超过 511 字节的文件被读回全零），而且客户机侧不会收到任何错误提示。

换句话说，你的 `Loader.efi` 可能确实“成功”写入了数据，但 VVFAT 在把数据刷回宿主机的 `esp/` 目录时失败了，或者根本没有触发写回。

### 如何绕过这个问题

既然 VVFAT 不可靠，就不应该依赖它来获取输出。改用 **真实的磁盘镜像** 是更稳妥的做法。

**推荐方案：制作一个 FAT 镜像文件，用完后挂载查看**

1.  **创建一个 FAT 镜像**（例如 64MB），把 `Loader.efi` 放进去。
    ```bash
    dd if=/dev/zero of=disk.img bs=1M count=64
    mkfs.vfat disk.img
    mkdir -p mnt
    sudo mount -o loop disk.img mnt
    sudo mkdir -p mnt/EFI/BOOT
    sudo cp ${output_efi} mnt/EFI/BOOT/BOOTX64.EFI
    sudo umount mnt
    ```
2.  **用这个镜像启动 QEMU**（去掉 `fat:rw:esp`，换成 `file=disk.img`）。
    ```bash
    qemu-system-x86_64 \
        -drive if=pflash,format=raw,readonly=on,file=$OVMF_DIR/OVMF_CODE.fd \
        -drive if=pflash,format=raw,file=$OVMF_DIR/OVMF_VARS.fd \
        -drive format=raw,file=disk.img
    ```
3.  **运行结束后挂载镜像查看 `memmap`**。
    ```bash
    sudo mount -o loop disk.img mnt
    cat mnt/memmap
    sudo umount mnt
    ```

这样，你的 `Loader.efi` 写入的是标准的 FAT 块设备，`memmap` 文件会被真实地保存在 `disk.img` 内部，挂载后就能可靠地看到。

另外，如果你在代码里给 `root_dir->Open` 加了错误打印但没有输出，这进一步说明文件系统层面的“打开/创建”在客户机看来是成功的，问题纯粹出在 QEMU 向宿主机同步这一步。换成镜像文件后，这个不确定性就消除了。
