// t564: owned key temporaries (hb_HKeys(h)[i] element copies) through
// the insensitive compare path of hb_HHasKey and hb_HDel, and a miss on an
// empty flagged hash. Rewritten in HCASE1: the old file called hb_memcheck,
// which the oracle does not have; the balance check is now
// tests/hcase1/mem/t564_m.prg (instrumented build). Logical .F. flags.
function wrap()
    local h := {"a" => 1, "A" => 2}
    local ks := hb_HKeys(h)
    local e := {=>}
    hb_HSetCaseMatch(h, .F.)
    hb_HSetCaseMatch(e, .F.)
    ? hb_HHasKey(h, ks[1])
    hb_HDel(h, ks[2])
    ? len(h)
    ? hb_HHasKey(e, "zz")
    return 0
function main()
    ? wrap()
    ? hb_memcheck()
return nil
