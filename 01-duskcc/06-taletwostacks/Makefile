bootloader.img: bootloader.asm
	nasm -o $@ bootloader.asm

kernel.img: kernel.asm
	nasm -o $@ kernel.asm

disk.img: bootloader.img kernel.img
	cat bootloader.img kernel.img > $@

.PHONY: run
run: disk.img
	qemu-system-i386 -hda disk.img
