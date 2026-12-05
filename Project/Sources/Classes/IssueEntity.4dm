Class extends Entity

Function saveIssue() : Object
	If (This.consultantNo=0)
		return {success: False; statusText: "相談者が選択されていません。"}
	End if 
	return This.save()

Function removeIssue() : Object
	return This.drop(dk force drop if stamp changed)
