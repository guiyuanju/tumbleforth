: isWS? ( c -- f ) SPC <= ;
create symbols ," +(){};,"
: isSym? ( c -- f ) symbols 7 cidx dup if nip then ;
: boundary? ( c -- f ) dup isWS? over -1 = or swap isSym? or ;

$40 const MAXTOKSZ \ maximum size for tokens
create buf MAXTOKSZ 1+ allot

: tonws ( -- c ) begin ( ) file :getc dup isWS? while drop repeat ;
: nextt ( -- str-or-0 )
  buf 1+ tonws ( a c )
  dup isSym? if swap c! 1 else begin ( a c )
      dup boundary? not while ( a c )
      swap c!+ file :getc repeat ( a c )
    drop file pos 1- file :seek ( a )
    buf - 1- then ( length )
  dup buf c! ( length ) if buf syspad :s, else 0 then ;
: tokstype ( -- ) begin nextt ?dup while stype nl> repeat ;
