var $event:=FORM Event
Case of
	: ($event.code=On Load)
		SET WINDOW TITLE("課題")
		If (Form.consultantName#"")
			OBJECT SET TITLE(*; "t_who"; Form.consultantName)
		End if
End case
