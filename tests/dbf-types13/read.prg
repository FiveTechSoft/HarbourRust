PROCEDURE ReadPersistedCompactMemo()
LOCAL cEndOfValue := "|"
USE pinned READONLY
? ValType(MEM), FieldGet(2) + cEndOfValue, LABEL + cEndOfValue
CLOSE
RETURN NIL
