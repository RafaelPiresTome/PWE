Function Stop-PWEDag{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)
	$list = $pwe.dag.$Name.jid
	foreach($jid in $list){
		if($null -ne (get-job -Name $jid -erroraction silentlycontinue)){
			write-host "suppressing $jid ..."
			stop-job -name $jid
			Remove-job -name $jid
		}
		if($null -ne (get-job -Name "$($jid)_trigger" -erroraction silentlycontinue)){
			write-host "suppressing $($jid)_trigger ..."
			stop-job -name "$($jid)_trigger"
			#unregister-event -SourceIdentifier "$($jid)_trigger"
			Remove-job -name "$($jid)_trigger"
		}
	}
	$env:PWE_DAG_LOCK = $null
}