//%attributes = {"invisible":true}
// Null-safe text conversion: String(Null) yields "null", empty text is "".
#DECLARE($v : Variant) : Text
If ($v=Null)
	return ""
End if 
return String($v)
