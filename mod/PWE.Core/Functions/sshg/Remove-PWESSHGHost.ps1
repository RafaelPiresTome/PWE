Function Remove-PWESSHGHost {
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[Parameter(Mandatory=$True)]
		[String]$HostName
	)

	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"

	$group = $yaml.groups | where-object { $_.Name -eq $Name }

	if($null -eq $group){
		write-output "Group $Name doesn't exist ..."
	}
	else{
		$group.hosts = @($group.hosts | where-object { $_ -ne $HostName })
		set-yaml -yaml $yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	}
}

Export-ModuleMember -Function Remove-PWESSHGHost
