var $event:=FORM Event
Case of
	: ($event.code=On Load)
		SET WINDOW TITLE("アセスメントシート")
		OBJECT SET ENABLED(*; "bEditConsultation"; Form.selectedConsultation#Null)
		OBJECT SET ENABLED(*; "bDeleteConsultation"; Form.selectedConsultation#Null)
		OBJECT SET ENABLED(*; "bExportConsultation"; Form.selectedConsultation#Null)
		OBJECT SET ENABLED(*; "bEditIssue"; Form.selectedIssue#Null)
		OBJECT SET ENABLED(*; "bDeleteIssue"; Form.selectedIssue#Null)

	: ($event.code=On Selection Change)
		Case of
			: ($event.objectName="lbConsultations")
				OBJECT SET ENABLED(*; "bEditConsultation"; Form.selectedConsultation#Null)
				OBJECT SET ENABLED(*; "bDeleteConsultation"; Form.selectedConsultation#Null)
				OBJECT SET ENABLED(*; "bExportConsultation"; Form.selectedConsultation#Null)
			: ($event.objectName="lbIssues")
				OBJECT SET ENABLED(*; "bEditIssue"; Form.selectedIssue#Null)
				OBJECT SET ENABLED(*; "bDeleteIssue"; Form.selectedIssue#Null)
		End case

	: ($event.code=On Double Clicked)
		Case of
			: ($event.objectName="lbConsultations")
				Form.onEditConsultation()
			: ($event.objectName="lbIssues")
				Form.onEditIssue()
		End case
End case
