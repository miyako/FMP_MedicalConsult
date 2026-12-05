// Returns the next free 相談者ID (consultantNo), matching the FileMaker
// serial-number behaviour of the original app.

var $first := ds.Consultant.query("consultantNo > 0").orderBy("consultantNo desc").first()
If ($first=Null)
	return 1
End if 
return $first.consultantNo+1
