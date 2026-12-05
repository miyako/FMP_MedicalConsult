// Issue / plan record (課題) entry.
property issue : Text
property plan : Text
property detail : Text
property note : Text

property entity : cs.IssueEntity
property isNew : Boolean
property consultantNo : Integer
property consultantName : Text
property __page
property __screenshotPath
property __hop

Class constructor($entity : cs.IssueEntity; $consultantNo : Integer)
	
	This.consultantNo:=$consultantNo
	
	If ($entity=Null)
		This.isNew:=True
		This.entity:=ds.Issue.new()
		This.entity.consultantNo:=$consultantNo
	Else 
		This.isNew:=False
		This.loadEntity($entity)
	End if 
	
	var $c:=ds.Consultant.query("consultantNo = :1"; This.consultantNo).first()
	If ($c#Null)
		This.consultantName:=$c.displayName
	End if 
	

Function loadEntity($e : cs.IssueEntity)
	
	This.entity:=$e
	This.issue:=$e.issue
	This.plan:=$e.plan
	This.detail:=$e.detail
	This.note:=$e.note
	

Function save()
	
	var $e:=This.entity
	$e.issue:=This.issue
	$e.plan:=This.plan
	$e.detail:=This.detail
	$e.note:=This.note
	
	var $st:=$e.saveIssue()
	If (Not($st.success))
		ALERT($st.statusText)
	Else 
		CANCEL
	End if 
	

Function close()
	CANCEL
	
