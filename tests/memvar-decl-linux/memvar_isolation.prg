FUNCTION Main()
   MEMVAR m_q
   PUBLIC m_q := 7
   ? m_q
   ? probefn()
RETURN NIL
FUNCTION probefn()
   LOCAL m_q
   m_q := 3
   BEGIN SEQUENCE
      m_q := 4
   RECOVER USING m_q
   END
   RETURN m_q
