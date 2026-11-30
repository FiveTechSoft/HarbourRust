// t800: a non-string path is a clean compile error.
function main()
    local d
    hb_FNameSplit(123, @d)
return nil
