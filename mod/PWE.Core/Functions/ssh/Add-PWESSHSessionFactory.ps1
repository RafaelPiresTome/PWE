function Add-PWESSHSessionFactory{
	param(
		[Parameter(Mandatory=$True)]
		[String]$HostName,
		[Parameter(Mandatory=$True)]
		[Int]$Size
	)
	if(Get-PWESSHHostnameAccess -HostName $HostName){
	
		if(($null -eq $Size) -or ($size -eq 0)){
			$Size=1
		}
	
		# Create SSH Session
		for($i=0; $i -lt $Size; $i++){
			if($null -eq $pwe.ssh){ $pwe.ssh = [System.Collections.ArrayList]@() }
			if($null -ne ($pwe.ssh | where-object {$_.SID -eq "$($HostName)-$($i)"})){
				write-host "Session $SID already exists"
			}
			else{
				$ssh_yaml = get-yaml -path "$($pwe.env.confpath)/ssh.yaml"
				[System.Collections.ArrayList]$pwe.ssh += @(@{SID = "$($HostName)-$($i)"; HostName = $HostName; Session = (New-PSSession -Name "$($HostName)-$($i)" -HostName $HostName -Options $ssh_yaml)})
			}
		}
	}
}

Export-ModuleMember -Function Add-PWESSHSessionFactory