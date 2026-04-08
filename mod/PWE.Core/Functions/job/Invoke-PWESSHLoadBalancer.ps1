function Invoke-PWESSHJobLoadBalancer{
	param(
		[Parameter(Mandatory=$True)]
        [String]$HostName,
		[Parameter(Mandatory=$True)]
        [String]$JID,
		[Parameter(Mandatory=$True)]
        [ScriptBlock]$ScriptBlock
	)
	
	$mysession = ($pwe.ssh | where-object { $_.hostname -eq "$HostName" } | sort-object -property SID | select -expand Session | where-object {$_.Availability -eq "available"})[0]
	if($null -eq $mysession){write-output "There is no runspace available for session $HostName"}
	else{
		write-output "running on $($mysession.name)"
		if($null -eq (pwe job.get @{jid="$JID"}).job){
			Invoke-Command -Session $mysession -ScriptBlock $ScriptBlock -asjob -jobname $JID
		}else{
			write-output "job $JID already runned !"
		}
	}
}

Export-ModuleMember -Function Invoke-PWESSHJobLoadBalancer