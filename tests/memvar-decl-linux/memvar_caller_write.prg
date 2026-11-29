FUNCTION Main()
   PRIVATE m_x := 10
   probefn()
   ? m_x
RETURN NIL
FUNCTION probefn()
   MEMVAR m_x
   m_x := m_x + 1
RETURN NIL
