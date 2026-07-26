Function Add-PWEDagSchedule{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[Parameter(Mandatory=$True)]
		[String]$Cron
	)

	$path = "$($pwe.env.storepath)/pwe/dag/schedules.yaml"
	if(!(Test-Path $path)){
		set-yaml -yaml @{list=@()} -path $path
	}

	$yaml = get-yaml -path $path
	if($null -eq $yaml.list){ $yaml.list = @() }

	$existing = $yaml.list | where-object { $_.DagName -eq $Name }
	if($null -ne $existing){
		$existing.Cron = $Cron
		$existing.Enabled = $true
	}
	else{
		$yaml.list += @(@{DagName=$Name; Cron=$Cron; Enabled=$true})
	}

	set-yaml -yaml $yaml -path $path
}
