\ i386 Assembler
0 const eax
1 const ecx
2 const edx
3 const ebx
4 const esp
5 const ebp
6 const esi
7 const edi

: ret, $c3 c, ;
: addr[], ( dst src -- ) $03 c, swap 3 lshift or c, ;
: addri, ( reg imm -- ) $81 c, swap $c0 or c, , ;
