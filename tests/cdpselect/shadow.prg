PROCEDURE ProbeCdpOverride()
   LOCAL sample := CdpShadowBox():New()
   ? CdpDirectCall(), sample:Chosen(), sample:initial
RETURN NIL

STATIC FUNCTION CdpDirectCall()
RETURN hb_cdpSelect("EN")

STATIC FUNCTION hb_cdpSelect(value)
RETURN value + "-local"

CREATE CLASS CdpShadowBox
   DATA initial INIT hb_cdpSelect("EN")
   METHOD Chosen()
ENDCLASS

METHOD Chosen() CLASS CdpShadowBox
RETURN hb_cdpSelect("EN")
