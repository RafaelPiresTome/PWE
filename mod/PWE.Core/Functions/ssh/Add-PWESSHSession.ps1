function Add-PWESSHSession{
	param([Parameter(Mandatory=$True)]
		[String]$SID,
		[Parameter(Mandatory=$True)]
		[String]$HostName,
		[Parameter(Mandatory=$True)]
        	[String]$Password
	)
	if(Get-PWESSHHostnameAccess -HostName $HostName){
	
		# Create SSH Session
		if($null -eq $pwe.ssh){ $pwe.ssh = [System.Collections.ArrayList]@() }
		if($null -ne ($pwe.ssh | where-object {$_.SID -eq $SID})){
			write-host "Session $SID already exists"
		}
		else{
			$ssh_yaml = get-yaml -path "$($pwe.env.confpath)/ssh.yaml"
			[System.Collections.ArrayList]$pwe.ssh += @(@{SID = $SID; HostName = $HostName; Session = (New-PSSession -HostName $HostName -Options $ssh_yaml)})
		}
	}
}

Export-ModuleMember -Function Add-PWESSHSession