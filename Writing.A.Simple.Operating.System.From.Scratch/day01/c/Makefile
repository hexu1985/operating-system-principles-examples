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
