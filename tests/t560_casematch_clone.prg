// t560: hb_HClone propagates the CaseMatch flag: the clone reads a
// case variant of its own key. Rewritten in HCASE1: the old file had a
// LOCAL after a statement (not valid Harbour) and an integer flag, which is
// now ignored, so the flag is the logical .F. here.
function main()
    local h := {"a" => 1}, c := {=>}
    hb_HSetCaseMatch(h, .F.)
    c := hb_HClone(h)
    ? hb_HCaseMatch(c)
    ? c["A"]
return nil
