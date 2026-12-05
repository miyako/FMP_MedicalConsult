// Returns the next free 相談者ID (consultantNo), matching the FileMaker
// serial-number behaviour of the original app.
#DECLARE -> $ret : Integer

var $first := ds.Consultant.query("consultantNo > 0").orderBy("consultantNo desc").first()
If ($first=Null)
	$ret:=1
Else 
	$ret:=$first.consultantNo+1
End if 
