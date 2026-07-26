Function Add-PWESSHGHost {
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
		if($null -eq $group.hosts){ $group.hosts = @() }
		if($group.hosts -contains $HostName){
			write-output "Host $HostName is already in group $Name ..."
		}
		else{
			$group.hosts += $HostName
			set-yaml -yaml $yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
		}
	}
}

Export-ModuleMember -Function Add-PWESSHGHost
