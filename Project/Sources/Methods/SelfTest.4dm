//%attributes = {"invisible":true}
// Headless smoke test: exercises the same class methods the forms call.
ON ERR CALL("SelfTestErr"; ek local)

var $fails:=0

// --- ConsultantListForm -------------------------------------------------
var $list:=cs.ConsultantListForm.new()
If ($list.consultants.length#10)
	LOG EVENT(Into system standard outputs; "FAIL list count="+String($list.consultants.length))
	$fails:=$fails+1
End if 
If ($list.selected=Null)
	LOG EVENT(Into system standard outputs; "FAIL selected null")
	$fails:=$fails+1
End if 
$list.search:="なかじま"
$list.loadConsultants()
If ($list.consultants.length#1)
	LOG EVENT(Into system standard outputs; "FAIL search kana="+String($list.consultants.length))
	$fails:=$fails+1
End if 
$list.search:=""
$list.loadConsultants()

// --- ConsultantDetailForm (edit existing) -------------------------------
var $c:=ds.Consultant.query("consultantNo = :1"; 1).first()
var $detail:=cs.ConsultantDetailForm.new($c)
If ($detail.name="")
	LOG EVENT(Into system standard outputs; "FAIL detail name empty")
	$fails:=$fails+1
End if 
If ($detail.consultations.length#5)
	LOG EVENT(Into system standard outputs; "FAIL consultations="+String($detail.consultations.length))
	$fails:=$fails+1
End if 
If ($detail.issues.length#2)
	LOG EVENT(Into system standard outputs; "FAIL issues="+String($detail.issues.length))
	$fails:=$fails+1
End if 

// --- save round-trip -----------------------------------------------------
var $old:= $detail.healthNotes
$detail.healthNotes:="SELFTEST"
$detail.save()   // CANCEL inside save is harmless outside a dialog? verify no error
$detail.entity.reload()
If ($detail.entity.healthNotes#"SELFTEST")
	LOG EVENT(Into system standard outputs; "FAIL save roundtrip")
	$fails:=$fails+1
End if 
$detail.healthNotes:=$old
$detail.save()

// --- new consultant ------------------------------------------------------
var $no : Integer
$no:=NextConsultantNo()
If ($no#11)
	LOG EVENT(Into system standard outputs; "FAIL nextNo="+String($no))
	$fails:=$fails+1
End if 
var $newDetail:=cs.ConsultantDetailForm.new(Null)
$newDetail.name:="セルフテスト"
$newDetail.save()
If ($newDetail.entity.id=0)
	LOG EVENT(Into system standard outputs; "FAIL new consultant not saved")
	$fails:=$fails+1
Else 
	$newDetail.entity.drop()
End if 

// --- consultation detail --------------------------------------------------
var $ce:=ds.Consultation.all().first()
var $cd:=cs.ConsultationDetailForm.new($ce; $ce.consultantNo)
If ($cd.consultantName="")
	LOG EVENT(Into system standard outputs; "FAIL consult name empty")
	$fails:=$fails+1
End if 
var $cn:=cs.ConsultationDetailForm.new(Null; 1)
$cn.content:="SELFTEST 相談"
$cn.save()
If ($cn.entity.id=0)
	LOG EVENT(Into system standard outputs; "FAIL new consultation not saved")
	$fails:=$fails+1
Else 
	$cn.entity.drop()
End if 

// --- issue detail ----------------------------------------------------------
var $ie:=ds.Issue.all().first()
var $id:=cs.IssueDetailForm.new($ie; $ie.consultantNo)
If ($id.issue="")
	LOG EVENT(Into system standard outputs; "FAIL issue empty")
	$fails:=$fails+1
End if 

// --- export -----------------------------------------------------------------
ExportConsultation($ce)

If ($fails=0)
	LOG EVENT(Into system standard outputs; "SELFTEST PASS")
Else 
	LOG EVENT(Into system standard outputs; "SELFTEST FAIL count="+String($fails))
End if 
QUIT 4D
