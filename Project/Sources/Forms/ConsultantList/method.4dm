var $event:=FORM Event
Case of
	: ($event.code=On Load)
		SET WINDOW TITLE("SOAP 相談記録表")
		LISTBOX SELECT ROWS(*; "lbConsultants"; Form.consultants.slice(0; 1); lk replace selection)
		OBJECT SET ENABLED(*; "bEdit"; Form.selected#Null)
		OBJECT SET ENABLED(*; "bDelete"; Form.selected#Null)

	: ($event.code=On Selection Change)
		If ($event.objectName="lbConsultants")
			OBJECT SET ENABLED(*; "bEdit"; Form.selected#Null)
			OBJECT SET ENABLED(*; "bDelete"; Form.selected#Null)
		End if

	: ($event.code=On Double Clicked)
		If ($event.objectName="lbConsultants")
			Form.onEdit()
		End if

	: ($event.code=On Timer)
		SET TIMER(0)
		Form.loadConsultants()
		LISTBOX SELECT ROWS(*; "lbConsultants"; Form.consultants.slice(0; 1); lk replace selection)
End case
