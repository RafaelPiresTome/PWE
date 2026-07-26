Function Save-PWEDag{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)
	
	$yaml = get-yaml -path "$($pwe.env.repopath)/pwe/dag/$($name).yaml"

	$yaml.result = if($null -ne (pwe dag.status @{name="$Name"})){pwe dag.status @{name="$Name"}}else{"none"}
	$yaml.timestamp = get-date -format "yyyy-MM-dd HH:mm:ss"

	$rundir = "$($pwe.env.storepath)/pwe/dag/$($name)"
	if(!(test-path $rundir)){
		New-Item -Path $rundir -ItemType Directory | out-null
	}

	# One timestamped file per run - keeps run history instead of overwriting the last result.
	set-yaml -yaml $yaml -path "$rundir/$(get-date -format "yyyyMMdd-HHmmss").yaml"

}