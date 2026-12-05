Class extends Entity

// Label shown in lists and reports.
Function get displayName() : Text
	var $n:=This.name
	var $k:=This.nameKana
	If ($n=Null)
		$n:=""
	End if 
	If ($k=Null)
		$k:=""
	End if 
	If ($k="")
		return $n
	End if 
	return $n+"（"+$k+"）"

Function saveConsultant() : Object
	If (This.name="")
		return {success: False; statusText: "氏名は必須です。"}
	End if 
	If (This.consultantNo=0)
		return {success: False; statusText: "相談者IDが不正です。"}
	End if 
	return This.save()

Function removeConsultant() : Object
	return This.drop(dk force drop if stamp changed)
