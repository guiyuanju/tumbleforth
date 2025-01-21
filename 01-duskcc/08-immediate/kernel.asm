; Register usage
; SP=Return Stack
; BP=Parameter Stack

; Macros
%macro pspush 1		; src
	sub bp, 2
	mov [bp], %1
%endmacro
%macro pspop 1		; dst
	mov %1, [bp]
	add bp, 2
%endmacro

%macro firstword 2     ; name namelen
	db %1
	dw 0
	db %2
	%push dict
	%$prev_word:
%endmacro

%macro defword 2       ; name namelen
	db %1
	dw %$prev_word-3
	db %2
	%pop
	%push dict
	%$prev_word:
%endmacro

%macro lastword 2       ; name namelen
	db %1
	lastentry: dw %$prev_word-3
	db %2
%endmacro

; Beginning of the code
BITS 16
org 0x500
	cld			; make string instructions go in the "forward" direction
	mov sp, 0
	mov bp, 0xf800
loop:
	call readword
	mov si, curword
	call parsedecimal
	jnz .nan
	pspush ax
	jmp loop
.nan:
	mov di, curword
	call strlen
	mov ax, cx
	mov dx, curword
	call dictfind
	cmp bx, 0
	jz wordnotfound
	add bx, 3
	call bx
	call newline
	jmp loop

wordnotfound:
	mov di, curword
	call printmsg
	mov di, .msg
	call printmsg
	call newline
	jmp loop
.msg: db ' word not found!', 0

strlen:		; in: di=null-terminated string out: cx=len
	mov cx, 0xffff
	mov ax, 0
	repnz scasb
	neg cx
	sub cx, 2	; 1 because we started at 0xffff, 1 because of the null
	ret

spitchar:	; in: al=char preserves: bx
	push bx
	mov ah, 0x02	; Function: write char at pos
	mov bh, 0		; page number
	mov dl, [col]
	mov dh, [row]
	inc word [col]
	int 0x10
	mov ah, 0x09	; Function: write char at pos
	mov bl, [color]
	mov cx, 1		; repetitions
	int 0x10
	pop bx
	ret

newline:	; we assume a 80x24 grid
	mov byte [col], 0
	mov al, [row]
	inc al
	mov cl, 24
	div cl
	mov [row], ah
	ret

spitspc:
	mov al, 0x20
	jmp spitchar

printmsg:	; di=null-terminated msg
	mov al, [di]	; dereference msg pointer
	inc di
	cmp al, 0
	jnz .nonzero
	jmp spitspc			; zero? we're finished, end with space and return
.nonzero:
	call spitchar
	jmp printmsg

readkey:	; out: al=char preserves: bx
	mov ah, 0		; Function: Read Key
	int 0x16
	cmp al, 0x21	; space + 1
	jb .skip		; don't spit whitespaces, it messes the output
	call spitchar
.skip:
	ret

readword:	; resulting name in curword, null-terminated
	mov bx, curword
.loop1:	; skip whitespaces, first non-WS in AL
	call readkey
	cmp al, 0x21	; space + 1
	jb .loop1
.loop2: ; accumulate until whitespace
	mov [bx], al	; write char to curword
	inc bx
	call readkey
	cmp al, 0x21	; space + 1
	jnb .loop2
	mov byte [bx], 0	; null-terminate
	jmp spitspc

dictfind:	; in: dx=name ax=namelen out: bx=entry-or-0
	mov bx, [dictionary]
.loop:
	mov cl, [bx+2]
	and cl, 0x7f
	cmp al, cl		; same length?
	jnz .skip		; no? skip full string cmp
	mov si, dx
	mov di, bx
	sub di, ax		; di now points to beginning of name
	mov cx, ax
	repz cmpsb
	jz .ret			; match!
.skip:
	mov bx, [bx]	; next entry
	cmp bx, 0
	jnz .loop
	; not found! bx is already 0, we can return
.ret:
	ret

parsedecimal:	; in: si=zname out: ax=num zf: success
	xor ax, ax	; like "mov ax, 0", but more compact
	xor bh, bh	; must stay 0
	mov cx, 10	; we can't call mul with an immediate
.loop:
	mul cx		; ax is always mul's dest operand
	mov bl, [si]
	inc si
	sub bl, '0'
	jc .nan
	cmp bl, 10
	jnc .nan
	add ax, bx
	cmp byte [si], 0
	jnz .loop
	; success! ZF is set
	ret
.nan:
	cmp bl, 0	; failure, ZF is unset
	ret

writechar:		; in: al=char
	mov bx, [here]
	mov [bx], al
	inc word [here]
	ret

writeword:		; in: ax=word
	mov bx, [here]
	mov [bx], ax
	add word [here], 2
	ret

writestr:		; in: si=str cx=len
	mov di, [here]
	add [here], cx
	rep movsb
	ret

writecall:		; in: ax=absolute address to call
	push ax
	mov ax, 0xe8			; CALL opcode
	call writechar
	pop ax
	sub ax, [here]			; compute displacement from abs addr
	sub ax, 2				; ... starting from *after* the call
	jmp writeword

createentry:	; in: si=str cx=len
	push cx				; preserve length
	call writestr
	mov ax, [dictionary]
	mov bx, [here]
	mov [dictionary], bx
	call writeword
	pop ax				; restore length
	jmp writechar

; Number literal. The number to push to PS is at [sp]
litn:
	pop bx
	mov ax, [bx]
	pspush ax
	add bx, 2
	jmp bx

; Branch if PS top is zero
condbr:
	pop bx
	pspop ax
	cmp ax, 0
	jz .br
	add bx, 2
	jmp bx
.br:
	mov ax, [bx]
	jmp ax

; Variables
dictionary: dw lastentry
here: dw herestart
color: db 0xf	; white
col: db 0
row: db 0
curword: times 0x40 db 0

; Dictionary
; Xb name
; 2b link to prev
; 1b name length
; payload
hellomsg: db 'Hello there', 0
firstword 'hello', 5
	mov di, hellomsg
	call printmsg
	ret

goodbyemsg: db 'See ya!', 0
defword 'goodbye', 7
	mov di, goodbyemsg
	call printmsg
	ret

archonmsg: db 'Power Overwhelming', 0
defword 'archon', 6
power:
	mov di, archonmsg
	call printmsg
	ret

defword 'red', 3
	mov byte [color], 0xc
	ret

defword 'green', 5
	mov byte [color], 0xa
	ret

defword 'blue', 4
	mov byte [color], 0x9
	ret

defword 'color!', 6		; colornum --
	pspop ax
	mov [color], al
	ret

defword 'row!', 4		; newrow --
	pspop ax
	mov [row], al
	ret

defword 'dup', 3	; a -- a a
	mov ax, [bp]
	pspush ax
	ret

defword '+', 1		; a b -- a+b
	pspop bx
	pspop ax
	add ax, bx
	pspush ax
	ret

defword '-', 1		; a b -- a-b
	pspop bx
	pspop ax
	sub ax, bx
	pspush ax
	ret

defword '*', 1		; a b -- a*b
	pspop bx
	pspop ax
	mul bx
	pspush ax
	ret

defword '.', 1		; n --
	pspop ax
.digit:
	xor dx, dx
	mov bx, 10
	div bx		; quotient in ax, remainder in dx
	cmp ax, 0
	jz .zero
	push dx
	call .digit
	pop dx
.zero:
	push ax
	mov al, dl
	add al, '0'
	call spitchar
	pop ax
	ret

defword 'if', 0x82	; -- braddr
	mov ax, condbr
	call writecall
	mov ax, [here]
	pspush ax
	add word [here], 2
	ret

defword 'then', 0x84	; braddr --
	pspop bx
	mov ax, [here]
	mov [bx], ax
	ret

lastword ':', 1		; --
	call readword
	mov di, curword
	call strlen
	mov si, curword
	call createentry
.loop:
	call readword
	cmp word [curword], ';'		; 16-bit cmp means we check null-termination
	jz .stop
	mov si, curword
	call parsedecimal
	jz .writenumber
	mov di, curword
	call strlen
	mov ax, cx
	mov dx, curword
	call dictfind
	cmp bx, 0
	jz wordnotfound
	mov ax, bx
	add ax, 3		; AX=entry payload
	test byte [bx+2], 0x80
	jnz .immediate
	call writecall
	jmp .loop
.stop:
	mov al, 0xc3	; ret
	call writechar
	ret
.writenumber:
	push ax
	mov ax, litn
	call writecall
	pop ax
	call writeword
	jmp .loop
.immediate:		; AX=entry payload
	call ax
	jmp .loop
herestart:
