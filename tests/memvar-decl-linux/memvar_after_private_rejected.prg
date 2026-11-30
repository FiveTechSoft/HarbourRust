// own fixture S13-amend2 (C2 gap B): PRIVATE is executable in Harbour,
// so a later MEMVAR is E0004 (oracle mb1-mb3; bare PRIVATE, PRIVATE
// with initializer and PUBLIC alike).
FUNCTION Main()
   PRIVATE x
   MEMVAR y
RETURN NIL
