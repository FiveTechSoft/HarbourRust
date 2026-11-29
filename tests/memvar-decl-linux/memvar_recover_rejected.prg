// own fixture S13-amended (C2 gap 2): the bare MEMVAR declaration is observable -
// a declared name trips the RECOVER-must-be-LOCAL gate
FUNCTION Main()
   MEMVAR m_r
   BEGIN SEQUENCE
   RECOVER USING m_r
   END
RETURN NIL
