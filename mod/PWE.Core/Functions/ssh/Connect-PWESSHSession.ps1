function Connect-PWESSHSession{
	param(
		[Parameter(Mandatory=$True)]
        	[string]$SID
	)
	
	$myssh = $pwe.ssh | where-object {$_.SID -eq $SID}
	
	Enter-PSSession -Session $myssh.Session
	
}

Export-ModuleMember -Function Connect-PWESSHSession