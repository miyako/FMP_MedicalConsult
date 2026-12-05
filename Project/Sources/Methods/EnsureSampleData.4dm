// Seeds the sample data extracted from the original FileMaker app
// ("SOAP 相談記録表" app0119) when the Consultant table is empty.
// Data lives in Resources/sampleData.json at the package root.

If (ds.Consultant.all().length>0)
	return 
End if 

var $file : 4D.File

// fk resources folder resolves to the package Resources folder under both
// tool4d and the IDE; the HFS paths returned by Get 4D folder are rejected
// by File().
$file:=Folder(fk resources folder).file("sampleData.json")
If (Not($file.exists))
	return 
End if 

var $json : Object
$json:=JSON Parse($file.getText())

var $c : Object
For each ($c; $json.consultants)
	var $e := ds.Consultant.new()
	$e.uuid:=$c.uuid
	$e.consultantNo:=$c.consultantNo
	$e.name:=$c.name
	$e.nameKana:=$c.nameKana
	$e.birthDate:=Date($c.birthDate)
	$e.age:=$c.age
	$e.gender:=$c.gender
	$e.tel:=$c.tel
	$e.postalCode:=$c.postalCode
	$e.address:=$c.address
	$e.receptionDate:=Date($c.receptionDate)
	$e.staff:=$c.staff
	$e.route:=$c.route
	$e.chiefComplaint:=$c.chiefComplaint
	$e.consultationTopics:=$c.consultationTopics
	$e.duplicateNameSearch:=$c.duplicateNameSearch
	$e.familyMarital:=$c.familyMarital
	$e.familyChildren:=$c.familyChildren
	$e.familyDependents:=$c.familyDependents
	$e.familyDetail:=$c.familyDetail
	$e.economyHouseholdIncome:=$c.economyHouseholdIncome
	$e.economySelfIncome:=$c.economySelfIncome
	$e.economyIncomeType:=$c.economyIncomeType
	$e.economyIncomeMonthly:=$c.economyIncomeMonthly
	$e.economyDebt:=$c.economyDebt
	$e.economyDebtDetail:=$c.economyDebtDetail
	$e.jobStatus:=$c.jobStatus
	$e.occupation:=$c.occupation
	$e.jobDuties:=$c.jobDuties
	$e.employmentType:=$c.employmentType
	$e.workYears:=$c.workYears
	$e.workMonths:=$c.workMonths
	$e.urgentNeeded:=$c.urgentNeeded
	$e.urgentDetail:=$c.urgentDetail
	$e.healthNotes:=$c.healthNotes
	$e.issueNos:=$c.issueNos
	$e.issueContents:=$c.issueContents
	$e.issuePlans:=$c.issuePlans
	$e.issueOrgs:=$c.issueOrgs
	$e.issueNotes:=$c.issueNotes
	$e.save()
End for each 

var $k : Object
For each ($k; $json.consultations)
	var $ce := ds.Consultation.new()
	$ce.uuid:=$k.uuid
	$ce.consultantNo:=$k.consultantNo
	$ce.consultDate:=Date($k.consultDate)
	$ce.startTime:=Time($k.startTime)
	$ce.format:=$k.format
	$ce.staff:=$k.staff
	$ce.content:=$k.content
	$ce.soapS:=$k.soapS
	$ce.soapO:=$k.soapO
	$ce.soapA:=$k.soapA
	$ce.soapP:=$k.soapP
	$ce.save()
End for each 

var $i : Object
For each ($i; $json.issues)
	var $ie := ds.Issue.new()
	$ie.consultantNo:=$i.consultantNo
	$ie.issue:=$i.issue
	$ie.plan:=$i.plan
	$ie.detail:=$i.detail
	$ie.note:=$i.note
	$ie.save()
End for each 
