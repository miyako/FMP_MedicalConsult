//%attributes = {"invisible":true}
ON ERR CALL(""; ek local)
var $e : Object
$e:=Last errors[0]
LOG EVENT(Into system standard outputs; "SELFTEST ERR in "+Error method+":"+String(Error line)+" ("+String($e.errCode)+"): "+$e.message+" | formula: "+Error formula)
