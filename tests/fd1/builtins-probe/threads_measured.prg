FUNCTION W( n )
RETURN n
PROCEDURE Main()
   LOCAL th := hb_threadStart( {|n| W(n) }, 100 )
   LOCAL r
   LOCAL j := hb_threadJoin( th, @r )
   QOut( ValType( th ), ValType( j ), r )
RETURN
