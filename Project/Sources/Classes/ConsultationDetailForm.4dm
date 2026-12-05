// Consultation record entry (相談記録の入力) -- the SOAP entry form of the
// original FileMaker app.
property consultDate : Date
property startTime : Time
property format : Text
property staff : Text
property content : Text
property soapS : Text
property soapO : Text
property soapA : Text
property soapP : Text

property entity : cs.ConsultationEntity
property isNew : Boolean
property consultantNo : Integer
property consultantName : Text
property __page
property __screenshotPath
property __hop

Class constructor($entity : cs.ConsultationEntity; $consultantNo : Integer)
	
	This.consultantNo:=$consultantNo
	
	If ($entity=Null)
		This.isNew:=True
		This.entity:=ds.Consultation.new()
		This.entity.consultantNo:=$consultantNo
		This.consultDate:=Current date
		This.format:="来所"
	Else 
		This.isNew:=False
		This.loadEntity($entity)
	End if 
	
	var $c:=ds.Consultant.query("consultantNo = :1"; This.consultantNo).first()
	If ($c#Null)
		This.consultantName:=$c.displayName
	End if 
	

Function loadEntity($e : cs.ConsultationEntity)
	
	This.entity:=$e
	This.consultDate:=$e.consultDate
	This.startTime:=$e.startTime
	This.format:=$e.format
	This.staff:=$e.staff
	This.content:=$e.content
	This.soapS:=$e.soapS
	This.soapO:=$e.soapO
	This.soapA:=$e.soapA
	This.soapP:=$e.soapP
	

Function save()
	
	var $e:=This.entity
	$e.consultDate:=This.consultDate
	$e.startTime:=This.startTime
	$e.format:=This.format
	$e.staff:=This.staff
	$e.content:=This.content
	$e.soapS:=This.soapS
	$e.soapO:=This.soapO
	$e.soapA:=This.soapA
	$e.soapP:=This.soapP
	
	var $st:=$e.saveConsultation()
	If (Not($st.success))
		ALERT($st.statusText)
	Else 
		CANCEL
	End if 
	

Function close()
	CANCEL
	

Function onExport()
	
	// Export needs a saved record; save first, then write the HTML file.
	var $e:=This.entity
	$e.consultDate:=This.consultDate
	$e.startTime:=This.startTime
	$e.format:=This.format
	$e.staff:=This.staff
	$e.content:=This.content
	$e.soapS:=This.soapS
	$e.soapO:=This.soapO
	$e.soapA:=This.soapA
	$e.soapP:=This.soapP
	
	var $st:=$e.saveConsultation()
	If (Not($st.success))
		ALERT($st.statusText)
		return 
	End if 
	
	ExportConsultation($e)
	
