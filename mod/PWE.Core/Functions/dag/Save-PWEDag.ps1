Function Save-PWEDag{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)
	
	$yaml = get-yaml -path "$($pwe.env.repopath)/pwe/dag/$($name).yaml"
	
	$yaml.result = if($null -ne (pwe dag.status @{name="$Name"})){pwe dag.status @{name="$Name"}}else{"none"}
	
	set-yaml -yaml $yaml -path "$($pwe.env.storepath)/pwe/dag/$($name).yaml"
	
}