// Exports one consultation record as a printable HTML "SOAP 相談記録表"
// (the 相談記録表のデータ出力 feature of the original FileMaker app).
// Writes the file under Data/Export/ and reveals it in the Finder.

#DECLARE($entity : cs.ConsultationEntity)

var $c : cs.ConsultantEntity
$c:= $entity.consultant
If ($c=Null)
	ALERT("相談者が見つかりません。")
	return 
End if 

var $dir : 4D.Folder
$dir:=Folder(fk database folder).folder("Data").folder("Export")
$dir.create()

var $stamp : Text
$stamp:=Replace string(String($entity.consultDate);"/";"-")

// startTime is stored as seconds since midnight.
var $t:= $entity.startTime
var $hm : Text
If ($t=Null)
	$hm:=""
Else 
	$hm:=String(Int($t/3600);"00")+":"+String(Int(Mod($t;3600)/60);"00")
End if 

var $title : Text
$title:="SOAP_"+$stamp+"_"+SafeText($entity.consultantNo)+".html"

var $h : Text
$h:="<!DOCTYPE html><html lang=\"ja\"><head><meta charset=\"utf-8\"><title>SOAP 相談記録表</title>"
$h:=$h+"<style>body{font-family:sans-serif;max-width:720px;margin:24px auto}h1{font-size:20px}table{border-collapse:collapse;width:100%}td{border:1px solid #999;padding:6px;vertical-align:top}td.k{background:#eee;width:110px}.sec{font-weight:bold;background:#dde}</style>"
$h:=$h+"</head><body><h1>SOAP 相談記録表</h1><table>"
$h:=$h+"<tr><td class=\"k\">相談者</td><td>"+SafeText($c.name)+"（"+SafeText($c.nameKana)+"）</td></tr>"
$h:=$h+"<tr><td class=\"k\">相談者ID</td><td>"+SafeText($entity.consultantNo)+"</td></tr>"
$h:=$h+"<tr><td class=\"k\">生年月日</td><td>"+SafeText($c.birthDate)+"（"+SafeText($c.age)+"歳）</td></tr>"
$h:=$h+"<tr><td class=\"k\">日付</td><td>"+SafeText($entity.consultDate)+" "+$hm+" "+SafeText($entity.format)+" "+SafeText($entity.staff)+"</td></tr>"
$h:=$h+"<tr><td class=\"k\">内容</td><td>"+Replace string(SafeText($entity.content);"\r";"<br>")+"</td></tr>"
$h:=$h+"<tr><td class=\"sec\" colspan=\"2\">S（Subjective）</td></tr><tr><td colspan=\"2\">"+Replace string(SafeText($entity.soapS);"\r";"<br>")+"</td></tr>"
$h:=$h+"<tr><td class=\"sec\" colspan=\"2\">O（Objective）</td></tr><tr><td colspan=\"2\">"+Replace string(SafeText($entity.soapO);"\r";"<br>")+"</td></tr>"
$h:=$h+"<tr><td class=\"sec\" colspan=\"2\">A（Assessment）</td></tr><tr><td colspan=\"2\">"+Replace string(SafeText($entity.soapA);"\r";"<br>")+"</td></tr>"
$h:=$h+"<tr><td class=\"sec\" colspan=\"2\">P（Plan）</td></tr><tr><td colspan=\"2\">"+Replace string(SafeText($entity.soapP);"\r";"<br>")+"</td></tr>"
$h:=$h+"</table></body></html>"

var $out := $dir.file($title)
$out.setText($h)

If (Not(Application info.headless))
	SHOW ON DISK($out.path)
End if 
