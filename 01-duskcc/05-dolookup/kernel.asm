BITS 16
org 0x500
	cld			; make string instructions go in the "forward" direction
loop:
	call readword
	mov di, curword
	call strlen
	mov bx, cx
	mov dx, curword
	call dictfind
	cmp bp, 0
	jz .wordnotfound
	add bp, 3
	call bp
	call newline
	jmp loop
.wordnotfound:
	mov di, curword
	call printmsg
	mov di, .wordnotfoundmsg
	call printmsg
	call newline
	jmp loop
.wordnotfoundmsg: db ' word not found!', 0

strlen:		; in: di=null-terminated string out: cx=len
	mov cx, 0xffff
	mov ax, 0
	repnz scasb
	neg cx
	sub cx, 2	; 1 because we started at 0xffff, 1 because of the null
	ret

spitchar:	; al=char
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
	ret

newline:	; we assume a 80x24 grid
	mov byte [col], 0
	mov al, [row]
	inc al
	mov cl, 24
	div cl
	mov [row], ah
	ret

printmsg:	; di=null-terminated msg
	mov al, [di]	; dereference msg pointer
	inc di
	cmp al, 0
	jnz .nonzero
	ret		; zero? we're finished, newline then return
.nonzero:
	call spitchar
	jmp printmsg

readkey:	; out: al=char
	mov ah, 0		; Function: Read Key
	int 0x16
	cmp al, 0x21	; space + 1
	jb .skip		; don't spit whitespaces, it messes the output
	call spitchar
.skip:
	ret

readword:	; resulting name in curword, null-terminated
	mov bp, curword
.loop1:	; skip whitespaces, first non-WS in AL
	call readkey
	cmp al, 0x21	; space + 1
	jb .loop1
.loop2: ; accumulate until whitespace
	mov [bp], al	; write char to curword
	inc bp
	call readkey
	cmp al, 0x21	; space + 1
	jnb .loop2
	mov byte [bp], 0	; null-terminate
	ret

dictfind:	; in: dx=name bx=namelen out: bp=entry-or-0
	mov bp, dictionary
.loop:
	cmp bl, [bp+2]	; same length?
	jnz .skip		; no? skip full string cmp
	mov si, dx
	mov di, bp
	sub di, bx		; di now points to beginning of name
	mov cx, bx
	repz cmpsb
	jz .ret			; match!
.skip:
	mov bp, [bp]	; next entry
	cmp bp, 0
	jnz .loop
	; not found! bp is already 0, we can return
.ret:
	ret

; Variables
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
db 'hello'
hello: dw 0
db 5
	mov di, hellomsg
	call printmsg
	ret

goodbyemsg: db 'See ya!', 0
db 'goodbye'
goodbye: dw hello
db 7
	mov di, goodbyemsg
	call printmsg
	ret

archonmsg: db 'Power Overwhelming', 0
db 'archon'
archon: dw goodbye
db 6
	mov di, archonmsg
	call printmsg
	ret

db 'red'
red: dw archon
db 3
	mov byte [color], 0xc
	ret

db 'green'
green: dw red
db 5
	mov byte [color], 0xa
	ret

db 'blue'
dictionary: dw green
db 4
	mov byte [color], 0x9
	ret
