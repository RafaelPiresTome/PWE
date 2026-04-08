Function New-PWESSHG {
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[Parameter(Mandatory=$True)]
		[String[]]$Hosts
	)
	
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	
	$yaml.groups += @(@{Name=$Name; hosts=$Hosts})

	set-yaml -yaml $yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"

}

Export-ModuleMember -Function New-PWESSHG