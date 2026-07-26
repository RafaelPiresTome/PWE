Function Remove-PWEDag{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)

	# Stop and remove any jobs still running for this DAG's tasks. Unlike Stop-PWEDag,
	# only clears the global lock if it actually belongs to this DAG.
	if($null -ne $pwe.dag.$Name){
		foreach($jid in @($pwe.dag.$Name.jid)){
			if($null -ne (get-job -Name $jid -erroraction silentlycontinue)){
				stop-job -Name $jid -erroraction silentlycontinue
				remove-job -Name $jid -erroraction silentlycontinue
			}
			if($null -ne (get-job -Name "$($jid)_trigger" -erroraction silentlycontinue)){
				stop-job -Name "$($jid)_trigger" -erroraction silentlycontinue
				remove-job -Name "$($jid)_trigger" -erroraction silentlycontinue
			}
		}
		if($env:PWE_DAG_LOCK -eq $Name){
			$env:PWE_DAG_LOCK = $null
		}
	}

	# Remove any schedule registered for this DAG (no-op if there isn't one)
	Remove-PWEDagSchedule -Name $Name

	# Delete the DAG definition itself - repo/pwe/dag is the source of truth
	$path = "$($pwe.env.repopath)/pwe/dag/$($Name).yaml"
	if(Test-Path $path){
		Remove-Item -Path $path -Force
	}

	if($null -ne $pwe.dag){
		$pwe.dag.remove("$Name")
	}
}
