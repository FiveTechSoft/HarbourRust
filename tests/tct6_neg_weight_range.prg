// tct6: StrDiff weight literal above the safe range is a clean compile error.
function main()
    ? StrDiff("a", "b", 65536)
return nil
