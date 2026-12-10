PROCEDURE ProbeDefaultCodepageSetter()
   LOCAL prior := hb_cdpSelect("EN")
   ? "previous", ValType(prior), prior
   ? "still running"
RETURN NIL
