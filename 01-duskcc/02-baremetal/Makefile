hello.img: hello.asm
	nasm -o $@ hello.asm

.PHONY: run
run: hello.img
	qemu-system-i386 -hda hello.img
