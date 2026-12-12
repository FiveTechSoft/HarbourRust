procedure Main()
 local text := Upper("ffffffffffffffff")
 ? ft_hex2dec(text), text
 ? ft_hex2dec(ReadHex())
 ? ft_hex2dec("7F" + Chr(0) + "invalid")
 return
function ReadHex()
 ? "computed once"
 return Upper("7fffffffffffffff")
