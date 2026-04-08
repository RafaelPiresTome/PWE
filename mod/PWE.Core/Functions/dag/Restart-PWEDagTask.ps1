Function Restart-PWEDagTask{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[Parameter(Mandatory=$True)]
		[string]$jid,
		[string]$kind,
		[switch]$RemoveOnly
	)
	if($null -eq $env:PWE_DAG_LOCK -or $env:PWE_DAG_LOCK -eq "$Name"){
	if($null -eq (get-job -name "$jid" -erroraction silentlycontinue)){
		write-host "no job was found"
		Invoke-PWEDagTask -Name $Name -jid $jid
		return $false
	}
	
	if($null -eq $kind -or $kind -eq ""){
		if($null -ne (get-job -Name $jid -erroraction silentlycontinue)){
			write-output "suppressing $jid ..."
			stop-job -name $jid
			Remove-job -name $jid
		}
		if($null -ne (get-job -Name "$($jid)_trigger" -erroraction silentlycontinue)){
			write-output "suppressing $($jid)_trigger ..."
			stop-job -name "$($jid)_trigger"
			#unregister-event -SourceIdentifier "$($jid)_trigger"
			Remove-job -name "$($jid)_trigger"
		}
	}
	elseif($kind -eq "recurse"){
		$list = $pwe.dag.$Name | where-object { ($_.dependencies.count -ne 0) -and $_.dependencies.contains($jid) }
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
		foreach($elem in $list){
			Restart-PWEDagTask -Name $Name -jid $elem.jid -kind "recurse" -RemoveOnly
		}
	}
	
	if(!($RemoveOnly)){Invoke-PWEDagTask -Name $Name -jid $jid}
	}else{
		Write-output "PWE_DAG_LOCK error : you cannot restart a task from another DAG. You have to stop the current running DAG !"
	}
}