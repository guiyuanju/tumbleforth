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

\ Tokenizer
: isWS? ( c -- f ) SPC <= ;
create symbols ,"+(){};,"
: isSym? ( c -- f ) symbols 7 cidx dup if nip then ;
: boundary? ( c -- f ) dup isWS? over -1 = or swap isSym? or ;

$40 const MAXTOKSZ \ maximum size for tokens
create buf MAXTOKSZ 1+ allot

: tonws ( -- c ) begin ( ) in< dup isWS? while drop repeat ;
: nextt ( -- str-or-0 )
  buf 1+ tonws ( a c )
  dup isSym? if swap c! 1 else begin ( a c )
      dup boundary? not while ( a c )
      swap c!+ in< repeat ( a c )
    drop stepback ( a )
    buf - 1- then ( length )
  dup buf c! ( length ) if buf str>pool else 0 then ;
: tokstype ( -- ) begin nextt ?dup while stype nl> repeat ;
