// t313 corrected. The original is rejected by the oracle (LOCAL declared
// after an executable statement) and used hb_HKeys, whose front-end limit
// is not what this row is about. Same shape with a plain owned string:
// after take(s) a read-only string parameter is borrowed, so s is still usable.
function take(s)
    if s = "x"
        return 1
    endif
return 0
function main()
    local s := AllTrim(" x ")
    ? take(s)
    ? s
return nil
