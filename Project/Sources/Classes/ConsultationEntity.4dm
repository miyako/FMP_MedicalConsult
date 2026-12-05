Class extends Entity

Function saveConsultation() : Object
	If (This.consultDate=Null)
		return {success: False; statusText: "日付は必須です。"}
	End if 
	If (This.consultantNo=0)
		return {success: False; statusText: "相談者が選択されていません。"}
	End if 
	return This.save()

Function removeConsultation() : Object
	return This.drop(dk force drop if stamp changed)
