Function Add-PWEModPathProfile{
	param(
		[Parameter(Mandatory=$True)]
		[String]$Name,
		[Parameter(Mandatory=$True)]
		[String]$Path
	)

	$confpath = "$($pwe.env.confpath)/modprofiles.yaml"
	if(!(Test-Path $confpath)){
		set-yaml -yaml @{list=@()} -path $confpath
	}

	$yaml = get-yaml -path $confpath
	if($null -eq $yaml.list){ $yaml.list = @() }

	$existing = $yaml.list | where-object { $_.Name -eq $Name }
	if($null -ne $existing){
		$existing.Path = $Path
	}
	else{
		$yaml.list += @(@{Name=$Name; Path=$Path; Enabled=$true})
	}

	set-yaml -yaml $yaml -path $confpath
}
