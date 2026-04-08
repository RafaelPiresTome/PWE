Function Invoke-PWEDagTask{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[Parameter(Mandatory=$True)]
		[string]$jid
	)
	
	$DagName = $Name
	
	$dagtask = $pwe.dag.$DagName | where-object { $_.jid -eq $jid }
	$host = $pwe.global.hosts | where-object { $_ -eq $dagtask.hostname }
	
	if($dagtask.hostname -eq "localhost"){
		start-job -name "$jid" -scriptblock ([ScriptBlock]::create(($dagtask.Command | out-string)))
	}else{
		@{hostname="$($dagtask.hostname)"; jid="$jid"; scriptblock=([ScriptBlock]::create(($dagtask.Command | out-string)))} | pwe job.loadbalance
	}
	
	$MyJob = get-job -Name $jid
	
	$MyTrig = get-job -Name "$($jid)_trigger" -erroraction silentlycontinue
	
	if($null -eq $MyTrig){
	Register-ObjectEvent -InputObject $MyJob -EventName StateChanged -sourceIdentifier "$($jid)_trigger" -messagedata @{jid=$jid; DagName=$DagName } -Action {
		switch($EventArgs.JobStateInfo.State) {
			Completed {
				Write-Host ('Job [{0}] completed successfully.' -f $sender.Name) -ForegroundColor Green
				$jid = $Event.MessageData.jid
				$DagName = $Event.MessageData.DagName
				$child_task = @($global:pwe.dag.$DagName | where-object {$_.dependencies.count -ne 0} | where-object { $_.dependencies.contains("$jid") })
				
				if($child_task.count -ne 0){
					foreach($child in $child_task){
						$s = $true
						$dep = $child.dependencies | sort-object | get-unique
						foreach($item in $dep){
							if((get-job -name "$item" -erroraction silentlycontinue).State -eq "Completed"){
								$s = $s -and $true
							}
							else{
								$s = $s -and $false
							}
						}
						
						if($s -and ($null -eq (get-job -name $child.jid -erroraction silentlycontinue))){
							Invoke-PWEDagTask -Name $DAGName -jid $child.jid
						}
					}
				}
			}
			Failed { Write-Host ('Job [{0}] failed.' -f $sender.Name) -ForegroundColor Red }
		}
	}
	}
	
}