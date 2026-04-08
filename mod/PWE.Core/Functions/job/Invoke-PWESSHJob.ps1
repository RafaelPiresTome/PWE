function Invoke-PWESSHJob{
	param(
		[Parameter(Mandatory=$True)]
        [String]$SID,
		[Parameter(Mandatory=$True)]
        [String]$JID,
		[Parameter(Mandatory=$True)]
        [ScriptBlock]$ScriptBlock
	)
	
	$myssh = $pwe.ssh | where-object {$_.SID -eq $SID}
	
	if($null -eq (pwe job.get @{jid="$JID"}).job){
		Invoke-Command -Session $myssh.Session -ScriptBlock $ScriptBlock -asjob -jobname $JID
	}else{
		write-output "job $JID already runned !"
	}
	
}

Export-ModuleMember -Function Invoke-PWESSHJob