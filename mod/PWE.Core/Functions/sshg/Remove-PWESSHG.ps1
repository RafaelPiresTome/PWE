Function Remove-PWESSHG {
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)
	
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"

	$yaml.groups = @($yaml.groups | where-object { $_.Name -ne $Name })

	set-yaml -yaml $yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"

}

Export-ModuleMember -Function Remove-PWESSHG