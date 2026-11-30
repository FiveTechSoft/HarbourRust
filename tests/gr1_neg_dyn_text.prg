// gr1: PadL with a dynamic (untyped) text variable is a named compile error.
function main()
    local d
    d := "Hello"
    ? PadL(d, 3)
return nil
