compile: bootloader.asm payload.asm
	nasm -o bootloader.img bootloader.asm
	nasm -o payload.img payload.asm
	cat bootloader.img payload.img > disk.img
run:
	qemu-system-i386 -hda disk.img
