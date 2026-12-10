dbCreate("made", {{"CHANGED", "=", 4, 2}, {"NOTE", "C", 6, 0}})
USE made READONLY
? ValType(CHANGED), ValType(FieldGet(1)), Empty(CHANGED), RecCount()
CLOSE
RETURN NIL
