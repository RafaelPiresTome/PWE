function Register-PWESSHHostname{
	param(
		[Parameter(Mandatory=$True)]
		[String]$HostName,
		[Parameter(Mandatory=$True)]
		[String]$OS = "linux"
	)
	
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	
	if(!$yaml.hosts.contains($Hostname)){
		$yaml.hosts += $HostName
		set-yaml -yaml $yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
		
		$agent = $pwe.env.agent
		ssh-copy-id -RemoteHost $HostName -KeyFile "$HOME/.ssh/$($agent).pub" -OS $OS | out-null
	}
	else{
		write-output "Hostname $Hostname already registered !"
	}
}

Export-ModuleMember -Function Register-PWESSHHostname