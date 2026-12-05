// Consultant detail (アセスメントシート) -- assessment sheet of the
// original FileMaker app. Scalar properties mirror the entity so the
// form binds to Form.<prop>; save() writes them back.

property name : Text
property nameKana : Text
property gender : Text
property tel : Text
property postalCode : Text
property address : Text
property staff : Text
property route : Text
property chiefComplaint : Text
property consultationTopics : Text
property duplicateNameSearch : Text
property familyMarital : Text
property familyChildren : Text
property familyDependents : Text
property familyDetail : Text
property economyHouseholdIncome : Text
property economySelfIncome : Text
property economyIncomeType : Text
property economyIncomeMonthly : Text
property economyDebt : Text
property economyDebtDetail : Text
property jobStatus : Text
property occupation : Text
property jobDuties : Text
property employmentType : Text
property urgentNeeded : Text
property urgentDetail : Text
property healthNotes : Text
property issueNos : Text
property issueContents : Text
property issuePlans : Text
property issueOrgs : Text
property issueNotes : Text
property consultantNo : Integer
property birthDate : Date
property age : Integer
property receptionDate : Date
property workYears : Integer
property workMonths : Integer

property entity : cs.ConsultantEntity
property isNew : Boolean
property consultations : cs.ConsultationSelection
property issues : cs.IssueSelection
property selectedConsultation : cs.ConsultationEntity
property selectedIssue : cs.IssueEntity
property __page
property __screenshotPath
property __hop

Class constructor($entity : cs.ConsultantEntity)
	
	If ($entity=Null)
		This.isNew:=True
		This.entity:=ds.Consultant.new()
		This.consultantNo:=NextConsultantNo()
		This.entity.consultantNo:=This.consultantNo
		This.age:=0
		This.receptionDate:=Current date
		This.workYears:=0
		This.workMonths:=0
		This.consultations:=ds.Consultation.newSelection()
		This.issues:=ds.Issue.newSelection()
	Else 
		This.isNew:=False
		This.loadEntity($entity)
	End if 
	
	This.selectedConsultation:=This.consultations.first()
	This.selectedIssue:=This.issues.first()
	

Function loadEntity($e : cs.ConsultantEntity)
	
	This.entity:=$e
	This.name:=$e.name
	This.nameKana:=$e.nameKana
	This.gender:=$e.gender
	This.tel:=$e.tel
	This.postalCode:=$e.postalCode
	This.address:=$e.address
	This.staff:=$e.staff
	This.route:=$e.route
	This.chiefComplaint:=$e.chiefComplaint
	This.consultationTopics:=$e.consultationTopics
	This.duplicateNameSearch:=$e.duplicateNameSearch
	This.familyMarital:=$e.familyMarital
	This.familyChildren:=$e.familyChildren
	This.familyDependents:=$e.familyDependents
	This.familyDetail:=$e.familyDetail
	This.economyHouseholdIncome:=$e.economyHouseholdIncome
	This.economySelfIncome:=$e.economySelfIncome
	This.economyIncomeType:=$e.economyIncomeType
	This.economyIncomeMonthly:=$e.economyIncomeMonthly
	This.economyDebt:=$e.economyDebt
	This.economyDebtDetail:=$e.economyDebtDetail
	This.jobStatus:=$e.jobStatus
	This.occupation:=$e.occupation
	This.jobDuties:=$e.jobDuties
	This.employmentType:=$e.employmentType
	This.urgentNeeded:=$e.urgentNeeded
	This.urgentDetail:=$e.urgentDetail
	This.healthNotes:=$e.healthNotes
	This.issueNos:=$e.issueNos
	This.issueContents:=$e.issueContents
	This.issuePlans:=$e.issuePlans
	This.issueOrgs:=$e.issueOrgs
	This.issueNotes:=$e.issueNotes
	This.consultantNo:=$e.consultantNo
	This.birthDate:=$e.birthDate
	This.age:=$e.age
	This.receptionDate:=$e.receptionDate
	This.workYears:=$e.workYears
	This.workMonths:=$e.workMonths
	This.consultations:=$e.consultations.orderBy("consultDate desc, startTime desc")
	This.issues:=$e.issues

Function save()
	
	var $e:=This.entity
	$e.name:=This.name
	$e.nameKana:=This.nameKana
	$e.gender:=This.gender
	$e.tel:=This.tel
	$e.postalCode:=This.postalCode
	$e.address:=This.address
	$e.staff:=This.staff
	$e.route:=This.route
	$e.chiefComplaint:=This.chiefComplaint
	$e.consultationTopics:=This.consultationTopics
	$e.duplicateNameSearch:=This.duplicateNameSearch
	$e.familyMarital:=This.familyMarital
	$e.familyChildren:=This.familyChildren
	$e.familyDependents:=This.familyDependents
	$e.familyDetail:=This.familyDetail
	$e.economyHouseholdIncome:=This.economyHouseholdIncome
	$e.economySelfIncome:=This.economySelfIncome
	$e.economyIncomeType:=This.economyIncomeType
	$e.economyIncomeMonthly:=This.economyIncomeMonthly
	$e.economyDebt:=This.economyDebt
	$e.economyDebtDetail:=This.economyDebtDetail
	$e.jobStatus:=This.jobStatus
	$e.occupation:=This.occupation
	$e.jobDuties:=This.jobDuties
	$e.employmentType:=This.employmentType
	$e.urgentNeeded:=This.urgentNeeded
	$e.urgentDetail:=This.urgentDetail
	$e.healthNotes:=This.healthNotes
	$e.issueNos:=This.issueNos
	$e.issueContents:=This.issueContents
	$e.issuePlans:=This.issuePlans
	$e.issueOrgs:=This.issueOrgs
	$e.issueNotes:=This.issueNotes
	$e.consultantNo:=This.consultantNo
	$e.birthDate:=This.birthDate
	$e.age:=This.age
	$e.receptionDate:=This.receptionDate
	$e.workYears:=This.workYears
	$e.workMonths:=This.workMonths
	
	var $st:=$e.saveConsultant()
	If (Not($st.success))
		ALERT($st.statusText)
	Else 
		CANCEL
	End if 
	

Function close()
	CANCEL

Function openConsultationDetail($e : cs.ConsultationEntity)
	
	var $win:=Open form window("ConsultationDetail"; Movable form dialog box; Horizontally centered; Vertically centered)
	DIALOG("ConsultationDetail"; cs.ConsultationDetailForm.new($e; This.consultantNo))
	CLOSE WINDOW($win)
	This.reloadChildren()

Function openIssueDetail($e : cs.IssueEntity)
	
	var $win:=Open form window("IssueDetail"; Movable form dialog box; Horizontally centered; Vertically centered)
	DIALOG("IssueDetail"; cs.IssueDetailForm.new($e; This.consultantNo))
	CLOSE WINDOW($win)
	This.reloadChildren()

Function reloadChildren()
	
	If (Not(This.isNew) && (This.entity.id>0))
		This.entity.reload()
		This.consultations:=This.entity.consultations.orderBy("consultDate desc, startTime desc")
		This.issues:=This.entity.issues
	End if 
	This.selectedConsultation:=This.consultations.first()
	This.selectedIssue:=This.issues.first()
	

Function onNewConsultation()
	This.openConsultationDetail(Null)

Function onEditConsultation()
	If (This.selectedConsultation#Null)
		This.openConsultationDetail(This.selectedConsultation)
	End if 

Function onRemoveConsultation()
	
	If (This.selectedConsultation=Null)
		return 
	End if 
	CONFIRM("この相談記録を削除しますか？")
	If (OK=0)
		return 
	End if 
	var $st:=This.selectedConsultation.removeConsultation()
	If (Not($st.success))
		ALERT($st.statusText)
	Else 
		This.reloadChildren()
	End if 

Function onNewIssue()
	This.openIssueDetail(Null)

Function onEditIssue()
	If (This.selectedIssue#Null)
		This.openIssueDetail(This.selectedIssue)
	End if 

Function onRemoveIssue()
	
	If (This.selectedIssue=Null)
		return 
	End if 
	CONFIRM("この課題を削除しますか？")
	If (OK=0)
		return 
	End if 
	var $st:=This.selectedIssue.removeIssue()
	If (Not($st.success))
		ALERT($st.statusText)
	Else 
		This.reloadChildren()
	End if 

Function onExportConsultation()
	If (This.selectedConsultation#Null)
		ExportConsultation(This.selectedConsultation)
	End if 

