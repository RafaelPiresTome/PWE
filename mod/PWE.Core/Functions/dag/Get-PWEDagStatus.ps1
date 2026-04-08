Function Get-PWEDagStatus{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)
	$list = $pwe.dag.$Name.jid
	$result = @()
	foreach($jid in $list){
		$result += @([PSCustomObject]@{
			jid = "$jid"
			job = (get-job -Name "$jid" -erroraction silentlycontinue).State
			trigger = (get-job -Name "$($jid)_trigger" -erroraction silentlycontinue).State
		})
	}
	return $result
}