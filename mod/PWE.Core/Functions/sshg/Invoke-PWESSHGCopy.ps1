Function Invoke-PWESSHGCopy {
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[Parameter(Mandatory=$True)]
		[String]$Path,
		[Parameter(Mandatory=$True)]
		[String]$Destination
	)
	
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	
	$group = $yaml.groups | where-object { $_.Name -eq $Name}

	if($null -ne $group){
		$group.hosts | foreach {
			. $PROFILE.AllUsersAllHosts
			pwe ssh.copy @{hostname=$_; path="$Path"; Destination="$Destination"}
		}
	}else{
		write-output "Group $Name doesn't exist ..."
	}
}

Export-ModuleMember -Function Invoke-PWESSHGCopy
