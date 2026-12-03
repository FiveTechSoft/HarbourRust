// t563: an EMPTY hash with the flag set clones to an empty hash that
// still has the flag and matches case-insensitively after an insert.
// Rewritten in HCASE1: LOCAL first (the old file was not valid Harbour)
// and the logical .F. flag (an integer flag is now ignored).
function main()
    local h := {=>}, c := {=>}
    hb_HSetCaseMatch(h, .F.)
    c := hb_HClone(h)
    ? hb_HCaseMatch(c)
    c["A"] := 7
    ? hb_HHasKey(c, "a")
return nil
