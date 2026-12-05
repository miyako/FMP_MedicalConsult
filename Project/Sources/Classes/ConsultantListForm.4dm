// Consultant list (相談者一覧) -- the root window of the app.
property consultants : cs.ConsultantSelection
property selected : cs.ConsultantEntity
property search : Text
property delaySearch : Integer
property __page
property __screenshotPath
property __hop

Class constructor
	
	This.delaySearch:=400
	This.search:=""
	This.loadConsultants()
	

Function loadConsultants()
	
	var $s:=This.search
	If ($s="")
		This.consultants:=ds.Consultant.all().orderBy("consultantNo")
	Else 
		var $n:=Num($s)
		If ($n>0)
			This.consultants:=ds.Consultant.query("consultantNo = :1 or name = :2 or nameKana = :2 or tel = :2"; $n; "@"+$s+"@").orderBy("consultantNo")
		Else 
			This.consultants:=ds.Consultant.query("name = :1 or nameKana = :1 or tel = :1"; "@"+$s+"@").orderBy("consultantNo")
		End if 
	End if 
	
	This.selected:=This.consultants.first()
	

Function openDetail($entity : cs.ConsultantEntity)
	
	var $win:=Open form window("ConsultantDetail"; Movable form dialog box; Horizontally centered; Vertically centered)
	DIALOG("ConsultantDetail"; cs.ConsultantDetailForm.new($entity))
	CLOSE WINDOW($win)
	This.loadConsultants()
	

Function onNew()
	This.openDetail(Null)
	

Function onEdit()
	If (This.selected#Null)
		This.openDetail(This.selected)
	End if 
	

Function onRemove()
	
	If (This.selected=Null)
		return 
	End if 
	
	CONFIRM("「"+This.selected.name+"」を削除しますか？")
	If (OK=0)
		return 
	End if 
	
	var $st:=This.selected.removeConsultant()
	If (Not($st.success))
		ALERT($st.statusText)
	Else 
		This.loadConsultants()
	End if 
	
