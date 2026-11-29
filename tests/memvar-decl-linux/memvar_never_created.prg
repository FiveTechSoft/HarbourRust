// own fixture S13-amend2: MEMVAR of a name nothing created compiles and
// raises BASE/1003 at runtime (oracle mm6: Harbour shows the same
// BASE/1003 "Variable does not exist" as an interactive dialog; its
// captured stdout is blank after the q keypress, so the pinned evidence
// is the error line and exit 1, not a byte-compare).
FUNCTION Main()
   MEMVAR m_y
   ? m_y
RETURN NIL
