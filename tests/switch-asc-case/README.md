# ASCII `Asc()` as a SWITCH label

The parser folds `CASE Asc(<one ASCII string literal>)` to an integer
label. Empty string returns zero; otherwise the first byte determines
its value. Labels containing ampersands, non-ASCII bytes, a dynamic
argument, or extra arguments do not use this path. A declaration of an
external `Asc` prevents folding. Duplicate checks see the folded value.
No runtime function or key-code behavior changes.

The pinned file-lock example expands its `hb_keyCode()` helper into this
form. It still cannot compile after this change because typed `FOpen`
rejects its second argument. This does not implement file locking or
count the original as a success.
