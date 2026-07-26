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

				Receive-Job -Name $jid -Keep -erroraction silentlycontinue 2>&1 | Out-PWELog -Name "dag-$DagName-$jid" -Level INFO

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

				Complete-PWEDagIfFinished -Name $DagName
			}
			Failed {
				Write-Host ('Job [{0}] failed.' -f $sender.Name) -ForegroundColor Red
				$jid = $Event.MessageData.jid
				$DagName = $Event.MessageData.DagName

				Receive-Job -Name $jid -Keep -erroraction silentlycontinue 2>&1 | Out-PWELog -Name "dag-$DagName-$jid" -Level ERROR

				# An unhandled `throw` inside the task's scriptblock never shows up via
				# Receive-Job - PowerShell only records it on the (child) job's own
				# JobStateInfo.Reason, so it has to be logged separately here.
				$reason = $sender.ChildJobs[0].JobStateInfo.Reason
				if($null -ne $reason){
					Write-PWELog -Name "dag-$DagName-$jid" -Level ERROR -String "$($reason.Message)"
				}

				Complete-PWEDagIfFinished -Name $DagName
			}
		}
	}
	}
	
}