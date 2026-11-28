// Harbour writes assignment THROUGH to the element (hk32). Linux native
// implements it (own oracle probe a_assign); Windows/Mac keep the
// registered limitation, so this row is posneg (per-target).
function main()
    local a := {}
    local x := 0
    AAdd(a, 1)
    for each x in a
        x := 99
    next
    ? a[1]
return nil
