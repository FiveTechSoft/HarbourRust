// own fixture S13: bare MEMVAR declaration statement (census: 7 files blocked on it)
FUNCTION Main()
   MEMVAR m_a, m_b
   PUBLIC m_a := 10
   PRIVATE m_b := "x"
   ? m_a, m_b
RETURN NIL
