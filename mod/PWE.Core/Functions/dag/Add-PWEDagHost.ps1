function Add-PWEDagHost{
	param(
		[Parameter(Mandatory=$True)]
		[string]$Name,
		[Parameter(Mandatory=$True)]
		[string]$hostname
	)
	
	$path = "$($pwe.env.repopath)/pwe/dag/$($name).yaml"
	$yaml = get-yaml -path $path

	$yaml.global.hosts += @($hostname)

	set-yaml -yaml $yaml -path $path
}