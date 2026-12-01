// neg: only the inert switches -es<N>, -b- and linenumber=on are accepted (PRAGMA1); any
// other #pragma payload stays a named rejection (-b+ here: the oracle accepts it).
#pragma -b+
function main()
    return nil
