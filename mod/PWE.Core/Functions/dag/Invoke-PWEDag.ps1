Function Invoke-PWEDag{
	param(
		[Parameter(Mandatory=$True)]
		[string]$Name
	)
	
	$DagName = $Name
	if($null -eq $env:PWE_DAG_LOCK -or $env:PWE_DAG_LOCK -eq "$DagName"){

		$env:PWE_DAG_LOCK="$DagName"
		
		if($null -eq $pwe.dag.$DagName){
			write-host "DAG was not initialized, please run : pwe dag init @{name=`"$($name)`"}"
		}
		else{
			$starting_tasks = $pwe.dag.$DagName | where-object { $_.dependencies.count -eq 0 }
			
			$starting_tasks.jid | foreach {
				Invoke-PWEDagTask -Name $Name -jid $_
			}
		}
	}else{
		Write-output "PWE_DAG_LOCK error : DAG $($env:PWE_DAG_LOCK) is currently running. You have to stop it in order to run the wanted DAG ! "
	}
}