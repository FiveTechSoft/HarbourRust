// t802: repeated output variables are a clean compile error.
function main()
    local d
    hb_FNameSplit("a.txt", @d, @d)
return nil
