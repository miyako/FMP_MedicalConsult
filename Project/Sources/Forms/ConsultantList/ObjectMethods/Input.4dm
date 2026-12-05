// Search field - debounce via timer, like the original keyword search.
var $event:=FORM Event
Case of
	: ($event.code=On After Keystroke)
		SET TIMER(0)
		Form.search:=Get edited text
		SET TIMER(Form.delaySearch)
End case
