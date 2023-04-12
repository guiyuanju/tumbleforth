bootloader.img: bootloader.asm
	nasm -o $@ bootloader.asm

payload.img: payload.asm
	nasm -o $@ payload.asm

disk.img: bootloader.img payload.img
	cat bootloader.img payload.img > $@

.PHONY: run
run: disk.img
	qemu-system-i386 -hda disk.img
