BITS 16
org 0x500
	mov sp, 0	; setup hardware stack
loop:
	call readword
	mov bp, curword
	call printmsg
	jmp loop
printmsg:	; bp=msg
	mov al, [bp]	; dereference msg pointer
	inc bp
	cmp al, 0
	jnz .nonzero
	ret				; zero? we're finished, return
.nonzero:
	mov ah, 0x0e	; Function: Teletype output
	mov bh, 0		; page number
	mov bl, 0xf		; color: white
	int 0x10
	jmp printmsg
times 500 db 0 ; ensure that we span across 2 sectors to test bootloader
readkey:	; out: al=char
	mov ah, 0		; Function: Read Key
	int 0x16
	ret
readword: ; resulting word in curword, null-terminated
	mov bp, curword
.loop1:	; skip whitespaces, first non-WS in AL
	call readkey
	cmp al, 0x21 ; space + 1
	jb .loop1
.loop2: ; accumulate until whitespace
	mov [bp], al	; write char to curword
	inc bp
	call readkey
	cmp al, 0x21 ; space + 1
	jnb .loop2
	mov byte [bp], 0	; null-terminate
	ret
curword:
