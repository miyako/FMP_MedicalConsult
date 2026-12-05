//%attributes = {"invisible":true}
// Throw-away factory for dialog_screenshot_with_data captures.
#DECLARE($formName : Text) : Object

Case of
	: ($formName="ConsultantList")
		return cs.ConsultantListForm.new()
	: ($formName="ConsultantDetail")
		return cs.ConsultantDetailForm.new(ds.Consultant.query("consultantNo = :1"; 1).first())
	: ($formName="ConsultationDetail")
		var $ce:=ds.Consultation.all().first()
		If ($ce#Null)
			return cs.ConsultationDetailForm.new($ce; $ce.consultantNo)
		End if 
	: ($formName="IssueDetail")
		var $ie:=ds.Issue.all().first()
		If ($ie#Null)
			return cs.IssueDetailForm.new($ie; $ie.consultantNo)
		End if 
End case 
return {}
