Function Get-PWEDagScheduleList{

	$path = "$($pwe.env.storepath)/pwe/dag/schedules.yaml"
	if(!(Test-Path $path)){ return @() }

	$yaml = get-yaml -path $path
	if($null -eq $yaml.list){ return @() }

	return @($yaml.list | foreach-object { [PSCustomObject]$_ })
}
