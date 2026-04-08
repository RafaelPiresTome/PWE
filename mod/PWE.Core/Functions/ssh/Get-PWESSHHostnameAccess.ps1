function Get-PWESSHHostnameAccess{
	param(
		[Parameter(Mandatory=$True)]
		[String]$HostName
	)
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	if($yaml.hosts.contains($Hostname)){
		return $true
	}
	else{
		write-host "Hostname $Hostname is not registered yet ! Please run : pwe ssh.register @{hostname=`"$($Hostname)`"; OS=`"`$WindowsOrLinux`"}" -foregroundcolor Red
		return $false
	}
}

Export-ModuleMember -Function Get-PWESSHHostnameAccess