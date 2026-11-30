### 第 1 章 计算机工作原理和Hello World

### 1. 安装依赖
在 Ubuntu 上安装 QEMU、OVMF 固件以及用于制作 FAT 镜像的 `mtools`：

```bash
sudo apt update
sudo apt install qemu-system-x86 ovmf mtools
```

### 2. 修正 Makefile
你原来的 `run` 目标引用了一个不存在的 `../../devenv/run_qemu.sh`。建议改用下面的 Makefile，它会自动准备磁盘镜像并启动 QEMU。

```makefile
all: hello.efi

%.o: %.c
	clang -target x86_64-pc-win32-coff -o $@ -c $<

%.efi: %.o
	lld-link /subsystem:efi_application /entry:EfiMain /out:$@ $<

# 准备 ESP（EFI 系统分区）目录结构
esp: hello.efi
	mkdir -p esp/EFI/BOOT
	cp hello.efi esp/EFI/BOOT/BOOTX64.EFI

.PHONY: run
run: esp
	qemu-system-x86_64 \
		-bios /usr/share/ovmf/OVMF.fd \
		-drive file=fat:rw:esp,format=raw,media=disk \
		-m 256

clean:
	rm -f hello.efi hello.o
	rm -rf esp
```

### 3. 准备启动目录并运行
执行以下命令即可编译并启动：

```bash
make run
```

**发生了什么：**
- `make run` 会先依赖 `esp` 目标，创建 `esp/EFI/BOOT/` 目录，并把 `hello.efi` 复制为 `BOOTX64.EFI`（这是 UEFI 默认识别的 x64 启动文件名）。
- QEMU 使用 `-bios /usr/share/ovmf/OVMF.fd` 加载开源 UEFI 固件 OVMF。
- `-drive file=fat:rw:esp,format=raw` 将宿主机的 `esp` 目录直接映射为 QEMU 内的 FAT 磁盘，免去了手动制作镜像的麻烦。

### 4. 观察输出
QEMU 窗口启动后，OVMF 固件会自动扫描磁盘并执行 `EFI/BOOT/BOOTX64.EFI`。你应该会看到屏幕上输出 `Hello, world!`，然后程序进入 `while(1)` 死循环（这符合你代码的预期，用来保持显示）。

### 如果 QEMU 没有自动运行你的程序
偶尔 OVMF 可能会停留在 UEFI Shell 或启动管理器界面。如果发生这种情况，在 Shell 提示符下输入：
```
FS0:\EFI\BOOT\BOOTX64.EFI
```
即可手动执行。如果提示 `FS0` 不存在，可以输入 `map -r` 刷新设备列表，通常就能看到 `FS0` 了。

---
**补充一点小建议**：你的 `hello.c` 中 `while (1);` 会让程序无法返回 UEFI Shell。如果想观察程序正常退出，可以把它换成 `SystemTable->BootServices->Stall(5000000);` 之类的延迟，或者直接 `return 0;`（但那样窗口可能会立刻关闭，具体取决于固件行为）。目前保持死循环也是确认程序在运行的有效方式。
