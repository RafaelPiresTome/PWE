Function Remove-PWEDagSchedule{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name
	)

	$path = "$($pwe.env.storepath)/pwe/dag/schedules.yaml"
	if(!(Test-Path $path)){ return }

	$yaml = get-yaml -path $path
	if($null -eq $yaml.list){ return }

	$yaml.list = @($yaml.list | where-object { $_.DagName -ne $Name })

	set-yaml -yaml $yaml -path $path
}
