// t556: hb_HCaseMatch is a logical, default .T.; an INTEGER flag given to
// hb_HSetCaseMatch is accepted and ignored (oracle hcm_i0, hcm_i1), so the
// read of "A" misses and the oracle raises BASE/1132, caught here (HCASE1).
function main()
    local h := {"a" => 1}
    ? hb_HCaseMatch(h)
    hb_HSetCaseMatch(h, 0)
    ? hb_HCaseMatch(h)
    ? hb_HHasKey(h, "A")
    BEGIN SEQUENCE WITH {|e| Break(e)}
        ? h["A"]
    RECOVER USING e
        ? "caught"
    END SEQUENCE
    hb_HSetCaseMatch(h, 1)
    ? hb_HHasKey(h, "A")
return nil
