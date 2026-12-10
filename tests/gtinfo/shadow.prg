PROCEDURE ProbeGtShadow()
   LOCAL widget := ProbeGtShadowBox():New()
   ? "function", FromGtFunction()
   ? "method", widget:MarkedCall()
   ? "initializer", widget:selected
RETURN

STATIC FUNCTION FromGtFunction()
RETURN hb_gtInfo(20)

STATIC FUNCTION hb_gtInfo(selector)
RETURN selector + 317

CREATE CLASS ProbeGtShadowBox
   DATA selected INIT hb_gtInfo(20)
   METHOD MarkedCall()
ENDCLASS

METHOD MarkedCall() CLASS ProbeGtShadowBox
RETURN hb_gtInfo(20)
