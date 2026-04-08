Function Invoke-PWESSHGCall {
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[Parameter(Mandatory=$True)]
		[ScriptBlock]$ScriptBlock
	)
	
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	
	$group = $yaml.groups | where-object { $_.Name -eq $Name}

	if($null -ne $group){
		$script = $ScriptBlock.ToString()
		$group.hosts | foreach {
			. $PROFILE.AllUsersAllHosts
			$insider = $script
			[PSCustomObject]@{
				Name=$Name
				Host=$_
				result=(pwe ssh.call @{hostname=$_; scriptblock=[ScriptBlock]::Create("$($script)")})
			}
		}
	}else{
		write-output "Group $Name doesn't exist ..."
	}
}

Export-ModuleMember -Function Invoke-PWESSHGCall