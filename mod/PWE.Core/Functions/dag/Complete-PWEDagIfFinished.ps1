Function Complete-PWEDagIfFinished{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)

	$alljids = @($pwe.dag.$Name.jid)
	if($alljids.Count -eq 0){ return }

	$stillActive = @($alljids | where-object {
		$state = (get-job -Name $_ -erroraction silentlycontinue).State
		$state -eq "Running" -or $state -eq "NotStarted"
	})

	if($stillActive.Count -eq 0){
		Write-PWELog -Name "pwe-dag" -Level INFO -String "DAG $Name has no more active tasks, saving results and releasing the lock"
		Save-PWEDag -Name $Name
		if($env:PWE_DAG_LOCK -eq $Name){
			$env:PWE_DAG_LOCK = $null
		}
	}
}
