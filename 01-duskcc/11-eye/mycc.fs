f<< myasm.fs
f<< tok.fs
$100 const ARGSLEN
create args ARGSLEN allot
: err abort"CC error" ;
: assert ( f -- ) not if err then ;
: expect ( tok str -- ) s= not if err then ;
: parseType ( -- ) nextt "int" expect ;
: parseName ( -- ) sysdict nextt entry ;
: argscnt ( -- cnt ) 0 args begin dup c@ while swap 1+ swap s) repeat drop ;
: parseArgs ( -- )
  args nextt "(" expect begin ( a )
    parseType nextt over strmove s) nextt dup "," s= while ( a tok )
    drop repeat ( a tok )
  ")" expect 0 swap c! ;
: parseExpression ( -- )
  nextt args sfind assert nextt "+" expect
  nextt args sfind assert ( idx1 idx2 )
  ?swap 1 = assert 0 = assert ( )
  eax esi addr[], ;
: parseStatement ( -- )
  nextt "return" expect parseExpression nextt ";" expect
  esi argscnt 1- 4 * addri, ret, ;
: parseBody nextt "{" expect parseStatement nextt "}" expect ;
: cc parseType parseName parseArgs parseBody ;
: cc<< ['] cc exec<< ;
