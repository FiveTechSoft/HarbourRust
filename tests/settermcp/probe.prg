PROCEDURE ProbeTerminalEnBytes()
   LOCAL packet := Chr(65) + Chr(130) + Chr(164) + Chr(176) + Chr(219) + Chr(255)
   LOCAL setting, hostBefore
   hb_gtInfo(25, 255)
   hostBefore := hb_cdpSelect("EN")
   OutStd("host:" + hostBefore + Chr(10))
   OutStd("before:" + packet + Chr(10))
   setting := hb_setTermCP("EN")
   OutStd("result:" + ValType(setting) + ":")
   ? setting
   OutStd(Chr(10) + "after:" + packet + Chr(10))
RETURN NIL
