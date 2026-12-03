// t566: a FLOAT flag in hb_HSetCaseMatch is a declared limit of this
// increment (named rejection). Harbour accepts and ignores it; logical,
// integer, string literal and NIL flags compile (HCASE1).
function main()
    local h := {"a" => 1}
    hb_HSetCaseMatch(h, 1.5)
return nil
