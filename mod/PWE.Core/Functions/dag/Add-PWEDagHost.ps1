function Add-PWEDagHost{
	param(
		[Parameter(Mandatory=$True)]
		[string]$Name,
		[Parameter(Mandatory=$True)]
		[string]$hostname
	)
	
	$yaml = get-yaml -path "$($pwe.env.repopath)/pwe/dag/$($name).yaml"
	
	$yaml.global.hosts += @($hostname)
	
	set-yaml -yaml $yaml -path $Path
}